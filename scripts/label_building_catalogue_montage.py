#!/usr/bin/env python3
"""Add readable catalogue-kind and GLB-source labels to the Godot contact sheet."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


def main():
    if len(sys.argv) != 3:
        raise SystemExit("Usage: label_building_catalogue_montage.py INPUT.png REPORT.json")
    image_path, report_path = map(Path, sys.argv[1:])
    if not image_path.is_file() or not report_path.is_file():
        raise SystemExit("Thumbnail montage or its JSON report is missing")
    report = json.loads(report_path.read_text(encoding="utf-8"))
    items = report.get("items", [])
    columns = 8
    if not items or report.get("rendered_thumbnails") != len(items):
        raise SystemExit("Report does not contain a complete rendered catalogue")
    with Image.open(image_path) as source:
        image = source.convert("RGB")
    if image.width % columns:
        raise SystemExit(f"Montage width {image.width} is not divisible by {columns}")
    tile_w = image.width // columns
    rows = (len(items) + columns - 1) // columns
    if image.height % rows:
        raise SystemExit(f"Montage height {image.height} is not divisible by {rows}")
    tile_h = image.height // rows
    draw = ImageDraw.Draw(image)
    try:
        font = ImageFont.truetype("DejaVuSans.ttf", max(8, min(12, tile_w // 10)))
    except OSError:
        font = ImageFont.load_default()
    strip_h = min(30, max(22, tile_h // 3))
    for index, item in enumerate(items):
        x = (index % columns) * tile_w
        y = (index // columns) * tile_h
        kind = str(item.get("kind", "UNKNOWN"))
        source_name = Path(str(item.get("source_path", ""))).name or "NO_SOURCE"
        draw.rectangle((x, y + tile_h - strip_h, x + tile_w - 1, y + tile_h - 1), fill=(12, 16, 22))
        draw.text((x + 3, y + tile_h - strip_h + 2), kind[:30], fill=(255, 255, 255), font=font)
        draw.text((x + 3, y + tile_h - 13), source_name[:34], fill=(190, 215, 235), font=font)
    output = image_path.with_name("tiger-city-building-catalogue-thumbnails-labelled.png")
    image.save(output, optimize=True)
    print(f"LABELLED_CATALOGUE_MONTAGE={output}")
    print(f"LABELLED_TILES={len(items)} TILE_SIZE={tile_w}x{tile_h}")


if __name__ == "__main__":
    main()
