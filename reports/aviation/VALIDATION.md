# TIGER Aviation asset validation

The aviation catalogue now contains **78 external GLB downloads**, one for every manifest ID. The files come from public open-license sources: the Mint CC0-1.0 model catalogue and the amvlab aircraft repository under CC BY 4.0. The source URL, license, byte count, and SHA-256 are recorded per asset.

Validation results are **78/78** manifest records, **78/78** GLB files, **78/78** unique IDs, **78/78** unique SHA-256 values, and **78/78** structurally valid GLB 2 files. All 78 thumbnails and preview records are present. The local Android size budget check passed with every model below 8 MiB. `actual_downloaded_count` is **78** and `missing_external_downloads` is **0**.

The package workflow `.github/workflows/aviation-assets-package.yml` runs the same validation, imports the project with Godot 4.4.1 headlessly, creates `TIGER_CITY_AVIATION_78_MODELS.zip`, and uploads it as a GitHub Actions artifact.

## Source and quality note

The amvlab aircraft models are open-source CC BY 4.0 aircraft assets. The remaining catalogue files are CC0-1.0 models from Mint's public catalogue. The catalogue includes a mixture of realistic, stylized, and low-poly assets; some rare airport categories use the closest unused aviation/airport model available rather than a custom exact-match model. These are real downloaded files and no duplicate SHA-256 values remain, but final visual QA and any desired category-specific substitutions should still be reviewed before production release.
