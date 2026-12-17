# TIGER CITY industry audit and live production chains

## Audit result

The previous repository had industrial building placement and a separate aviation manufacturing class, but ordinary factories were not connected to a runtime supply chain. `scripts/city_industry.gd` now runs from the main game loop, rebuilds its facility counts from placed city buildings, advances production every simulation minute, and persists inventory and active batches in the city save.

## Production chain

| Chain | Input models/resources | Factory | Output model/resource |
|---|---|---|---|
| Food | Grain + process water | Food processing plant (`industrial_food`) | Packaged food |
| Fuel | Crude oil | Refinery (`industrial_refinery`) | Industrial fuel |
| Metal | Iron ore + coal | Steel plant (`industrial_steel`) | Refined metal |
| Bricks | Stone + coal | Brick factory (`industrial_brick`) | Construction bricks |
| Electronics | Refined metal + silicon + water | Modern factory (`industrial_modern`) | Electronics |
| Vehicle parts | Metal + electronics + fuel | Advanced workshop (`industrial_workshop`) | Vehicle parts |
| Aircraft parts | Metal + electronics + fuel | Advanced industry (`industrial_advanced`) | Aircraft parts |

Raw-resource entries and product entries each point to a real GLB already present in the repository. The catalog is in `scripts/industry_catalog.gd`; the deterministic runtime is in `scripts/city_industry.gd`.

## Runtime behavior

Raw-resource buildings generate stock over time. Processing factories reserve their required inputs before starting a batch. If an input is missing, production stops and `blocked_facilities` reports the exact missing resources. Completed batches add products to city inventory and increment `produced_totals`. The state is saveable and backward compatible: older saves without `city_industry` rebuild the chain from placed buildings.

## Verification

`CITY_INDUSTRY_TESTS_PASSED` was verified with Godot headless. The test proves that source model files exist, raw resources feed factories, missing inputs block production, and save/load preserves inventory and facility state. The existing aviation manufacturing tests remain separate and unchanged.

A full project editor import still reports pre-existing legacy GLB compatibility warnings for several vehicle/transit assets using `EXT_meshopt_compression` and `KHR_mesh_quantization`; no new script parse error was introduced by the industry system.
