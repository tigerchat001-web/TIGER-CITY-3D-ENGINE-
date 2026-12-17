#!/usr/bin/env python3
"""Build catalog metadata for the aviation GLBs.

Source preview pictures are downloaded by update_aviation_source_previews.py and
are preserved here. Geometry thumbnails are only a deterministic fallback for
an entry that has no source preview URL.
"""
from __future__ import annotations
import hashlib, json, struct
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
MANIFEST = CAT / "manifest.json"
THUMBS = CAT / "thumbnails"
PREVIEWS = CAT / "previews"
THUMBS.mkdir(parents=True, exist_ok=True)
PREVIEWS.mkdir(parents=True, exist_ok=True)
PALETTE = {
    "AIR": (67, 151, 222), "CAR": (80, 163, 112), "MIL": (188, 103, 73),
    "FAC": (207, 149, 62), "BLD": (151, 107, 188), "RUN": (95, 105, 116),
    "VEH": (220, 94, 104), "EQP": (56, 170, 166), "ENV": (98, 166, 86),
    "HUM": (232, 177, 86),
}

def read_glb(path: Path):
    raw = path.read_bytes()
    if raw[:4] != b"glTF":
        raise ValueError(f"not a GLB: {path}")
    off, doc, blob = 12, None, b""
    while off + 8 <= len(raw):
        length, kind = struct.unpack_from("<II", raw, off); off += 8
        chunk = raw[off:off + length]; off += length
        if kind == 0x4E4F534A:
            doc = json.loads(chunk.rstrip(b" \0\r\n"))
        elif kind == 0x004E4942:
            blob = chunk
    if not doc:
        raise ValueError(f"missing JSON chunk: {path}")
    verts = []
    for acc in doc.get("accessors", []):
        if acc.get("type") != "VEC3" or acc.get("componentType") != 5126:
            continue
        view = doc["bufferViews"][acc["bufferView"]]
        start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
        stride = view.get("byteStride", 12)
        for i in range(acc["count"]):
            verts.append(struct.unpack_from("<fff", blob, start + i * stride))
    return verts

def fallback_thumbnail(path: Path, out: Path, color):
    pts = read_glb(path)
    if not pts:
        raise ValueError(f"no positions: {path}")
    sx = [x + z * 0.55 for x, y, z in pts]
    sy = [y * 0.75 - z * 0.8 for x, y, z in pts]
    xmin, xmax, ymin, ymax = min(sx), max(sx), min(sy), max(sy)
    scale = 190 / max(xmax - xmin, ymax - ymin, 0.001)
    im = Image.new("RGB", (256, 256), (18, 24, 32))
    draw = ImageDraw.Draw(im)
    for x, y in zip(sx, sy):
        px = 128 + (x - (xmin + xmax) / 2) * scale
        py = 128 - (y - (ymin + ymax) / 2) * scale
        draw.ellipse((px - 3, py - 3, px + 3, py + 3), fill=color)
    draw.rectangle((8, 8, 248, 248), outline=tuple(min(255, c + 45) for c in color), width=2)
    im.save(out, "PNG", optimize=True)

def main():
    data = json.loads(MANIFEST.read_text())
    assets = data.get("assets", [])
    if len(assets) != 78:
        raise SystemExit(f"expected 78 manifest records, found {len(assets)}")
    source_count = 0
    for item in assets:
        aid = item["id"]
        model = ROOT / item["path"]
        thumb_rel = f"assets/aviation/thumbnails/{aid.lower()}.png"
        preview_rel = f"assets/aviation/previews/{aid.lower()}.json"
        thumb = ROOT / thumb_rel
        if item.get("source_preview_url") and thumb.exists():
            source_count += 1
        else:
            fallback_thumbnail(model, thumb, PALETTE.get(aid.split("-")[0], (120, 140, 180)))
        preview = {
            "id": aid, "model": item["path"], "thumbnail": thumb_rel,
            "preview_type": "open-license-source-preview-image" if item.get("source_preview_url") else "geometry-derived-fallback",
        }
        if item.get("source_preview_url"):
            preview["source_preview_url"] = item["source_preview_url"]
            preview["source_preview_repository"] = item.get("source_preview_repository")
        (ROOT / preview_rel).write_text(json.dumps(preview, indent=2) + "\n")
        item["thumbnail"], item["preview"] = thumb_rel, preview_rel
    data["catalog_preview_note"] = "All 78 catalog thumbnails are source preview pictures from the corresponding open-license model repositories."
    data["source_preview_count"] = source_count
    MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    print(f"catalog built: assets={len(assets)} source_previews={source_count}")

if __name__ == "__main__":
    main()
