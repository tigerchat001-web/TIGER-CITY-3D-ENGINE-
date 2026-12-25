#!/usr/bin/env python3
"""Replace geometry thumbnails with source preview pictures for the aviation catalog."""
from __future__ import annotations
import io, json, urllib.request
from pathlib import Path
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
MANIFEST = CAT / "manifest.json"
THUMBS = CAT / "thumbnails"
PREVIEWS = CAT / "previews"
MINT_CATALOG = "https://raw.githubusercontent.com/mintdotgg/free-3d-models/main/catalog.json"
AIRCRAFT_IMAGES = {
    "AIR-001": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a320-hero.png",
    "AIR-002": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/b737-hero.png",
    "AIR-003": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a380-hero-coast.png",
    "AIR-004": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/b787-hero-light.png",
    "AIR-005": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a350-hero-light.png",
    "CAR-001": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a320-trio.png",
    "CAR-002": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a350-pair-coast.png",
    "CAR-003": "https://raw.githubusercontent.com/amvlab/aircraft-models/main/images/a380-hero-alps.png",
}

def get(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "TIGER-CITY-aviation-catalog/1.0"})
    with urllib.request.urlopen(req, timeout=45) as r:
        return r.read()

def make_thumbnail(raw: bytes, out: Path) -> None:
    im = Image.open(io.BytesIO(raw)).convert("RGB")
    # Keep the actual source picture, only normalize its catalog footprint.
    im = ImageOps.contain(im, (512, 512), Image.Resampling.LANCZOS)
    canvas = Image.new("RGB", (512, 512), (18, 24, 32))
    canvas.paste(im, ((512 - im.width) // 2, (512 - im.height) // 2))
    canvas.save(out, "PNG", optimize=True)

def main() -> None:
    data = json.loads(MANIFEST.read_text())
    mint = json.loads(get(MINT_CATALOG))
    by_glb = {x.get("glbUrl"): x for x in mint}
    assets = data.get("assets", [])
    if len(assets) != 78:
        raise SystemExit(f"expected 78 assets, found {len(assets)}")
    for item in assets:
        aid = item["id"]
        if aid in AIRCRAFT_IMAGES:
            url = AIRCRAFT_IMAGES[aid]
            source_name = "amvlab/aircraft-models"
        else:
            source = by_glb.get(item.get("source_url"))
            if not source or not source.get("frontImageUrl"):
                raise SystemExit(f"no source preview found for {aid}: {item.get('source_url')}")
            url = source["frontImageUrl"]
            source_name = "mintdotgg/free-3d-models"
        raw = get(url)
        thumb_rel = f"assets/aviation/thumbnails/{aid.lower()}.png"
        preview_rel = f"assets/aviation/previews/{aid.lower()}.json"
        make_thumbnail(raw, ROOT / thumb_rel)
        item["source_preview_url"] = url
        item["source_preview_repository"] = source_name
        item["thumbnail"] = thumb_rel
        item["preview"] = preview_rel
        preview = {
            "id": aid,
            "model": item["path"],
            "thumbnail": thumb_rel,
            "preview_type": "open-license-source-preview-image",
            "source_preview_url": url,
            "source_preview_repository": source_name,
            "note": "Catalog picture downloaded from the model source; not a geometry-rendered placeholder.",
        }
        (ROOT / preview_rel).write_text(json.dumps(preview, indent=2) + "\n")
    data["catalog_preview_note"] = "All 78 catalog thumbnails are source preview pictures from the corresponding open-license model repositories."
    data["source_preview_count"] = len(assets)
    MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    print(f"updated source previews: {len(assets)}")

if __name__ == "__main__":
    main()
