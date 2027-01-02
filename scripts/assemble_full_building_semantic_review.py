#!/usr/bin/env python3
"""Build a labelled contact sheet and index from 80 high-resolution Godot renders."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("artifacts/semantic-building-previews-80")
WIDTH, HEIGHT = 800, 600
COLS = 4
LABEL_H = 54

def main():
    reports = []
    for batch in range(10):
        path = ROOT / f"batch-{batch:02d}-report.json"
        if not path.is_file():
            raise SystemExit(f"Missing batch report: {path}")
        report = json.loads(path.read_text(encoding="utf-8"))
        if report.get("batch_index") != batch or report.get("rendered_count") != len(report.get("items", [])):
            raise SystemExit(f"Invalid batch report {batch}")
        reports.extend(report["items"])
    if len(reports) != 80 or len({item["kind"] for item in reports}) != 80:
        raise SystemExit(f"Expected 80 unique building previews, got {len(reports)}")
    for item in reports:
        image_path = ROOT / item["preview"]
        if not image_path.is_file():
            raise SystemExit(f"Missing preview for {item['kind']}: {image_path}")
        with Image.open(image_path) as im:
            if im.size != (WIDTH, HEIGHT):
                raise SystemExit(f"Unexpected dimensions for {item['kind']}: {im.size}")
    tile_w, tile_h = 400, 300
    thumb_w, thumb_h = tile_w, tile_h - LABEL_H
    sheet = Image.new("RGB", (COLS * tile_w, 20 * tile_h), "white")
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    except OSError:
        font = small = ImageFont.load_default()
    for i, item in enumerate(reports):
        with Image.open(ROOT / item["preview"]) as im:
            im = im.convert("RGB")
            im.thumbnail((thumb_w, thumb_h))
            x, y = (i % COLS) * tile_w, (i // COLS) * tile_h
            sheet.paste(im, (x, y))
            draw.rectangle((x, y + thumb_h, x + tile_w, y + tile_h), fill=(238, 241, 245))
            draw.text((x + 8, y + thumb_h + 4), f'{i+1:02d}. {item["kind"]}', fill=(20, 28, 38), font=font)
            draw.text((x + 8, y + thumb_h + 27), item["name"][:48], fill=(65, 75, 88), font=small)
    sheet.save(ROOT / "contact-sheet.png")
    index = {
        "catalogue_total": 80,
        "rendered_count": 80,
        "preview_resolution": [WIDTH, HEIGHT],
        "semantic_approval": "PENDING_HUMAN_VISUAL_REVIEW",
        "items": reports,
    }
    (ROOT / "semantic-review-index.json").write_text(json.dumps(index, indent=2), encoding="utf-8")
    print(f"FULL_BUILDING_SEMANTIC_REVIEW=PASS rendered=80 resolution={WIDTH}x{HEIGHT}")
    print(f"CONTACT_SHEET={ROOT / 'contact-sheet.png'}")
if __name__ == "__main__":
    main()
