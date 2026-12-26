# PR #10 catalogue visual audit findings

Audit source: GitHub Actions run 51884308097, artifact 17887384131,
generated from head `8fe0eb6586ce9c02216ca3e67e1d84f15349e9d0` on 2026-12-26.
The montage contains 76 catalogue thumbnails in catalogue order (8 columns,
112x96 px each). The accompanying JSON report records source paths, SHA-256
hashes, render status and registry status.

## What this audit proves

- 76/76 assigned GLBs were found and rendered into thumbnails.
- 76 source hashes and 76 thumbnail hashes were unique.
- 0 missing source files, 0 non-GLB assignments and 0 thumbnail/source mismatches.
- 76/76 registry entries remain `NOT_VERIFIED`.
- A successful thumbnail render proves that the assigned file rendered; it does
  not prove that the model depicts the catalogue kind.

## Visual review flags

The following entries are visibly questionable in the supplied contact sheet.
These are review findings, not approval decisions; inspect the full-resolution
source model and replace it where the intended identity is not demonstrated.

| Catalogue kind | Current source | Visual review finding | Required correction/evidence |
|---|---|---|---|
| mall | `real_city/commercial/office_ribbon.glb` | Office/tower-like massing, not an identifiable shopping mall | Dedicated mall with retail frontage/atrium; Godot import and runtime screenshot |
| hotel | `real_city/commercial/office_stone.glb` | Office-block appearance; hotel function not visually established | Dedicated hotel with guest-room facade/entrance; runtime screenshot |
| commercial_convention | `real_city/skyscrapers/sky_grid.glb` | Skyscraper silhouette, not a convention/exhibition centre | Low-rise exhibition halls and entrance/drop-off; runtime screenshot |
| commercial_tech | `real_city/skyscrapers/sky_octagon.glb` | Generic tower silhouette, not a technology campus | Campus/lab identity, multiple wings or distinctive research facilities |
| industrial_refinery | `real_city/industrial/depot_cladded.glb` | Depot/shed appearance; no visible refinery process structures | Process towers, pipework, tanks and stacks; runtime screenshot |
| industrial_research | `real_city/industrial/storage_yard.glb` | Storage-yard/container appearance, not a research facility | Laboratory/research building identity; runtime screenshot |
| leisure_mountain_resort | `supplemental_cc0/hotel.glb` | Generic hotel candidate; mountain-resort identity not established | Resort setting/building composition and semantic review |
| education_secondary | `real_city/civic/school.glb` | Thumbnail appears house-like and does not clearly read as a secondary school | Inspect source at full resolution; replace if school identity is not evident |
| park | `catalogue_authored/park.glb` | Thumbnail reads as sparse block geometry rather than a developed public park | Add visible paths, planted areas, seating/play/recreation elements |
| park_botanical | `civic_cc0/dc-botanic-garden.glb` | Thumbnail appears dominated by a pale building; botanical garden identity unclear | Verify gardens/greenhouse/planted grounds in full model and runtime |
| transport_airport | `aviation/buildings/bld-002.glb` | Thumbnail alone does not establish airport terminal identity | Verify terminal frontage, apron connection and scale |
| airport | `aviation/buildings/bld-001.glb` | Thumbnail alone does not establish airport identity | Verify airport-specific building role and placement in airport scene |

## Required verification protocol

1. Review the full model, not only its thumbnail, against the catalogue intent.
2. Confirm GLB v2 structure, dependencies, license/provenance and unique SHA-256.
3. Import with the pinned Godot version and instantiate the actual catalogue scene.
4. Capture a labelled runtime screenshot showing the model in context.
5. Record reviewer, source hash, catalogue kind, screenshot path and decision in
   a version-controlled evidence manifest.
6. Only then change that entry from `NOT_VERIFIED` to `VERIFIED`.
7. Re-run the catalogue audit and gameplay validation once, on the resulting
   immutable commit SHA.

Do not bulk-mark entries verified from render success, unique hashes, filenames,
or this contact-sheet review. Keep the 500 MiB asset budget and do not merge PR
#10 until the evidence gate passes.
