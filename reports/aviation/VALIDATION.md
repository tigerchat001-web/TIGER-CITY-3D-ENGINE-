# TIGER Aviation asset validation

The aviation catalogue contains **78 external GLB downloads**, one for every manifest ID. The files come from public open-license sources: the Mint CC0-1.0 model catalogue and the amvlab aircraft repository under CC BY 4.0. The source URL, license, byte count, and SHA-256 are recorded per asset.

Validation results are **78/78** manifest records, **78/78** GLB files, **78/78** unique IDs, **78/78** unique SHA-256 values, and **78/78** structurally valid GLB 2 files. All 78 thumbnails and preview records are present. Each model has a deterministic, category-aware color scheme; all **78 color schemes are unique**. The local Android size budget check passed with every model below 8 MiB. `actual_downloaded_count` is **78** and `missing_external_downloads` is **0**.

The recolor implementation is in `tools/recolor_aviation_assets.py`. It changes only glTF PBR material color factors and roughness/metallic values while preserving the downloaded geometry and embedded textures. The package workflow `.github/workflows/aviation-assets-package.yml` runs the same validation, imports the project with Godot 4.4.1 headlessly, creates `TIGER_CITY_AVIATION_78_MODELS.zip`, and uploads it as a GitHub Actions artifact.

## Source and quality note

The amvlab aircraft models are open-source CC BY 4.0 aircraft assets. The remaining catalogue files are CC0-1.0 models from Mint's public catalogue. The catalogue includes a mixture of realistic, stylized, and low-poly assets; rare airport categories use the closest unused aviation/airport source available rather than a custom exact-match model. These are real downloaded files, no duplicate SHA-256 values remain, and color schemes are now distinct, but final visual QA and any desired category-specific substitutions should still be reviewed before production release.
