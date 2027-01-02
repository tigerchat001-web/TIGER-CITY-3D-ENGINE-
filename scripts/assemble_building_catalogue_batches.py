#!/usr/bin/env python3
"""Assemble ten independently rendered Godot batch checkpoints into one audit."""
import json
from pathlib import Path
from PIL import Image
PREFIX = "/tmp/tiger-city-building-catalogue-batch-"
OUT_IMAGE = Path("/tmp/tiger-city-building-catalogue-thumbnails.png")
OUT_REPORT = Path("/tmp/tiger-city-building-catalogue-thumbnail-audit-report.json")
def main():
    reports, images = [], []
    for index in range(10):
        stem = Path(PREFIX + f"{index:02d}")
        ip, rp = stem.with_suffix(".png"), stem.with_suffix(".json")
        if not ip.is_file() or not rp.is_file(): raise SystemExit(f"Missing checkpoint for batch {index}")
        report = json.loads(rp.read_text(encoding="utf-8"))
        if report.get("batch_index") != index or report.get("rendered_thumbnails") != len(report.get("items", [])):
            raise SystemExit(f"Invalid/incomplete batch report {index}")
        reports.append(report)
        with Image.open(ip) as im: images.append(im.convert("RGBA").copy())
    items = [item for report in reports for item in report["items"]]
    if len(items) != 80 or len({item["kind"] for item in items}) != 80: raise SystemExit(f"Expected 80 unique kinds, got {len(items)}")
    batch_image_w, tile_h = images[0].size
    if batch_image_w % 8:
        raise SystemExit(f"Batch image width {batch_image_w} is not divisible by 8 columns")
    tile_w = batch_image_w // 8
    for index, im in enumerate(images):
        expected_width = tile_w * len(reports[index]["items"])
        if im.size != (expected_width, tile_h):
            raise SystemExit(
                f"Batch {index} image dimensions {im.size} do not match "
                f"{len(reports[index]['items'])} reported items"
            )
        if int(reports[index]["batch_start"]) != index * 8:
            raise SystemExit(f"Batch {index} has an unexpected start offset")
    sheet = Image.new("RGBA", (tile_w * 8, tile_h * 10))
    for batch_index, im in enumerate(images):
        sheet.paste(im, (0, batch_index * tile_h))
    sheet.save(OUT_IMAGE)
    def unique_and_duplicates(key):
        owners, dup = {}, []
        for item in items:
            value = item.get(key, "")
            if value and value in owners: dup.append(f"{owners[value]} = {item['kind']}")
            elif value: owners[value] = item["kind"]
        return len(owners), dup
    unique_thumbs, duplicate_thumbs = unique_and_duplicates("thumbnail_sha256")
    unique_models, duplicate_models = unique_and_duplicates("source_sha256")
    flatten = lambda key: [x for report in reports for x in report.get(key, [])]
    pending = [item["kind"] for item in items if item.get("registry_status") != "VERIFIED"]
    matches = sum(bool(item.get("thumbnail_source_matches_assignment")) for item in items)
    report = {
      "catalogue_total":80,"rendered_thumbnails":80,"batch_size":8,
      "unique_thumbnail_hashes":unique_thumbs,"duplicate_thumbnail_hashes":duplicate_thumbs,
      "unique_model_source_hashes":unique_models,"duplicate_model_source_hashes":duplicate_models,
      "missing_model_previews":flatten("missing_model_previews"),"missing_source_files":flatten("missing_source_files"),
      "non_glb_assignments":flatten("non_glb_assignments"),"unverified_registry_entries":pending,
      "source_type_counts":{"glb":sum(x.get("source_type")=="glb" for x in items),"non_glb":sum(x.get("source_type")!="glb" for x in items)},
      "thumbnail_source_matches":matches,"thumbnail_source_mismatches":flatten("thumbnail_source_mismatches"),
      "asset_identity_policy":reports[0].get("asset_identity_policy",""),
      "source_render_match_count":matches,"source_render_match_unverified_count":80-matches,
      "semantic_verification_pending_count":len(pending),
      "semantic_verification_policy":reports[0].get("semantic_verification_policy",""),"items":items}
    OUT_REPORT.write_text(json.dumps(report,indent=2),encoding="utf-8")
    print(f"ASSEMBLED_BUILDING_CATALOGUE=80 batches=10 image={OUT_IMAGE} report={OUT_REPORT}")
if __name__=="__main__": main()
