#!/usr/bin/env python3
"""Build catalog metadata for the preserved aviation GLBs.

The current 78 files are project-authored, not third-party downloads. This tool
never replaces them; it derives thumbnails and provenance records from them.
"""
from __future__ import annotations
import hashlib, json, math, struct
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
MANIFEST = CAT / "manifest.json"
THUMBS = CAT / "thumbnails"
LICENSES = CAT / "licenses"
THUMBS.mkdir(parents=True, exist_ok=True)
LICENSES.mkdir(parents=True, exist_ok=True)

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
        chunk = raw[off:off+length]; off += length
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

def thumbnail(path: Path, out: Path, color):
    pts = read_glb(path)
    if not pts:
        raise ValueError(f"no positions: {path}")
    # Isometric projection; geometry itself determines the silhouette.
    sx = [x + z * 0.55 for x, y, z in pts]
    sy = [y * 0.75 - z * 0.8 for x, y, z in pts]
    xmin, xmax, ymin, ymax = min(sx), max(sx), min(sy), max(sy)
    scale = 190 / max(xmax-xmin, ymax-ymin, 0.001)
    im = Image.new("RGB", (256, 256), (18, 24, 32))
    draw = ImageDraw.Draw(im)
    projected = []
    for x, y in zip(sx, sy):
        projected.append((128 + (x-(xmin+xmax)/2)*scale, 128 - (y-(ymin+ymax)/2)*scale))
    r = 3
    for x, y in projected:
        draw.ellipse((x-r, y-r, x+r, y+r), fill=color)
    # A restrained frame makes transparent/empty projections obvious in review.
    draw.rectangle((8, 8, 248, 248), outline=tuple(min(255, c+45) for c in color), width=2)
    im.save(out, "PNG", optimize=True)

def main():
    data = json.loads(MANIFEST.read_text())
    assets = data.get("assets", [])
    if len(assets) != 78:
        raise SystemExit(f"expected 78 manifest records, found {len(assets)}")
    for item in assets:
        aid = item["id"]
        model = ROOT / item["path"]
        stem = aid.lower()
        thumb_rel = f"assets/aviation/thumbnails/{stem}.png"
        preview_rel = f"assets/aviation/previews/{stem}.json"
        license_rel = f"assets/aviation/licenses/{stem}.json"
        thumbnail(model, ROOT / thumb_rel, PALETTE.get(aid.split("-")[0], (120, 140, 180)))
        lic = {
            "id": aid,
            "status": "PROJECT_AUTHORED",
            "downloaded_from_external_source": False,
            "source": "tools/generate_aviation_assets.py",
            "license": "NO-THIRD-PARTY-ASSET",
            "license_text": "Original project-authored low-poly mesh; no third-party license asserted.",
            "model_sha256": hashlib.sha256(model.read_bytes()).hexdigest(),
        }
        (ROOT / license_rel).write_text(json.dumps(lic, indent=2) + "\n")
        preview = {"id": aid, "model": item["path"], "thumbnail": thumb_rel, "preview_type": "geometry-derived-catalog-thumbnail"}
        (ROOT / preview_rel).write_text(json.dumps(preview, indent=2) + "\n")
        item.update({
            "status": "PROJECT_AUTHORED",
            "downloaded_from_external_source": False,
            "thumbnail": thumb_rel,
            "preview": preview_rel,
            "license_record": license_rel,
            "license": "NO-THIRD-PARTY-ASSET",
        })
    data.update({
        "actual_downloaded_count": 0,
        "project_authored_count": len(assets),
        "missing_external_downloads": len(assets),
        "source_note": "No external model downloads are represented. All 78 GLBs are preserved project-authored meshes.",
    })
    MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    print(f"catalog built: assets={len(assets)} thumbnails={len(list(THUMBS.glob('*.png')))} external_downloads=0")

if __name__ == "__main__":
    main()
