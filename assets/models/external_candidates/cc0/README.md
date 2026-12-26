# External CC0 model intake

Imported as unassigned candidates on PR #10. These files are NOT catalogue-approved and must not be mapped to a building kind until visual identity, GLB integrity, Godot import/runtime, scale, orientation, materials, and a unique preview are checked.

All five source repositories publish the model files under CC0 1.0. Upstream source Git blob SHA values are recorded below for provenance.

| Candidate | Upstream source | License | Upstream Git blob SHA | Status |
|---|---|---|---|---|
| `industrial_warehouse_1.glb` | [kayquer/retro-town-buildings-low-poly-3d/models/industrial_warehouse_1.glb](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/models/industrial_warehouse_1.glb) | CC0 1.0 ([license](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/LICENSE)) | `5ad417906051ebc5e43b3c062d4ee5ea41ce6aed` | CANDIDATE_ONLY / NOT_VERIFIED |
| `downtown_office_building.glb` | [kayquer/retro-town-buildings-low-poly-3d/models/downtown_office_building.glb](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/models/downtown_office_building.glb) | CC0 1.0 ([license](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/LICENSE)) | `d034cd09a8ee2f94bb7484ba56d3ba9f51601017` | CANDIDATE_ONLY / NOT_VERIFIED |
| `cup_shaped_water_tower.glb` | [kayquer/retro-town-buildings-low-poly-3d/models/cup_shaped_water_tower.glb](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/models/cup_shaped_water_tower.glb) | CC0 1.0 ([license](https://github.com/kayquer/retro-town-buildings-low-poly-3d/blob/main/LICENSE)) | `258594b6feba6337b964015fc1625b033a60fc88` | CANDIDATE_ONLY / NOT_VERIFIED |
| `cooling-tower.glb` | [mintdotgg/free-low-poly-models/glb/cooling-tower.glb](https://github.com/mintdotgg/free-low-poly-models/blob/main/glb/cooling-tower.glb) | CC0 1.0 ([license](https://github.com/mintdotgg/free-low-poly-models/blob/main/LICENSE)) | `b61f92bf7a859b41877494c24c98b83b3998c23e` | CANDIDATE_ONLY / NOT_VERIFIED |
| `factory-smokestack.glb` | [mintdotgg/free-low-poly-models/glb/factory-smokestack.glb](https://github.com/mintdotgg/free-low-poly-models/blob/main/glb/factory-smokestack.glb) | CC0 1.0 ([license](https://github.com/mintdotgg/free-low-poly-models/blob/main/LICENSE)) | `95373424fc3bd058038e5cfeaedf5dfb17be76f0` | CANDIDATE_ONLY / NOT_VERIFIED |

No existing catalogue assignment was changed. No source asset was overwritten. These files are kept in a separate intake folder pending review.
## Additional candidates from kit-cidade-lowpoly

The upstream repository's LICENSE file is CC0 1.0 Universal. These are isolated intake candidates, not production assignments.

| Candidate | Upstream path | License | Source blob SHA | Status |
|---|---|---|---|---|
| `hotel.glb` — Hotel candidate | [kayquer/kit-cidade-lowpoly/models/comercial/hotel.glb](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/models/comercial/hotel.glb) | CC0 1.0 ([license](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/LICENSE)) | `bae89f4bf9a00cb32e96c001808ce1c9f438c7ad` | CANDIDATE_ONLY / NOT_VERIFIED |
| `research_center.glb` — Research laboratory/center candidate | [kayquer/kit-cidade-lowpoly/models/publicos/centro_pesquisa.glb](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/models/publicos/centro_pesquisa.glb) | CC0 1.0 ([license](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/LICENSE)) | `55ce8c14551ccde749e84b4f343c7f07a70b9bca` | CANDIDATE_ONLY / NOT_VERIFIED |
| `airport_terminal.glb` — Airport infrastructure candidate | [kayquer/kit-cidade-lowpoly/models/transporte/aeroporto.glb](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/models/transporte/aeroporto.glb) | CC0 1.0 ([license](https://github.com/kayquer/kit-cidade-lowpoly/blob/main/LICENSE)) | `a55b0469543b54a5d07d2226778c4b79da810d56` | CANDIDATE_ONLY / NOT_VERIFIED |

The airport GLB is a terminal/site candidate, not proof of a complete airport operations set (runway, taxiways, apron, hangars, aircraft, lighting and navigation). The research-center GLB is a research facility candidate, not proof of a specific industrial laboratory. Review geometry and semantic match before catalogue mapping.

## Additional CC0 shopping-centre candidate

- `shopping.glb` is sourced from [kayquer/kit-cidade-lowpoly](https://github.com/kayquer/kit-cidade-lowpoly), pinned commit `7936e2e069c0dee5804eff67b023a3f982af415d`, path `models/comercial/shopping.glb` (upstream Git blob `477c8e3ec349abc52261cbc1edf7421740c741cd`). The repository LICENSE declares CC0 1.0 Universal.
- Assigned provisionally to `mall` to replace an office-tower mismatch. It remains `NOT_VERIFIED` until Godot import, visual fit, scale, placement and runtime evidence pass.
- The existing CC0 `hotel.glb` and `research_center.glb` candidates are now provisionally mapped to `hotel` and `industrial_research`; both remain `NOT_VERIFIED` pending the same checks.


## New authored replacement and port candidates (PR #10)

These compact multi-part GLBs are original project-authored TIGER CITY candidates, not third-party CC0 downloads. All remain CANDIDATE_ONLY / NOT_VERIFIED pending Godot import, rendered inspection, scale/placement and runtime checks:

| Catalogue kind | Model | Intended identity | Status |
|---|---|---|---|
| commercial_convention | convention_center.glb | Event hall, wings and entry canopy | NOT_VERIFIED |
| commercial_tech | technology_campus.glb | Multi-block campus, link bridge and server block | NOT_VERIFIED |
| industrial_refinery | refinery_complex.glb | Tank farm, process tower, pipe run and stack | NOT_VERIFIED |
| leisure_mountain_resort | mountain_resort.glb | Lodge, wings, roof and balcony | NOT_VERIFIED |
| port_fuel_depot | port_fuel_depot.glb | Fuel tanks, pipework and pump | NOT_VERIFIED |
| port_marina | port_marina.glb | Pier, walkway, office and mooring posts | NOT_VERIFIED |
| port_crane | port_container_crane.glb | Gantry legs, beam, boom and hook | NOT_VERIFIED |
| port_container_yard | port_container_yard.glb | Warehouse and stacked cargo containers | NOT_VERIFIED |


## Additional CC0 aircraft intake — 2026-12-26

Four aircraft GLBs were copied unchanged from pinned commit `b125f785475b4f3acb85c01d11d1595c95335a36` of [chencheng666/great-powers-rts](https://github.com/chencheng666/great-powers-rts/tree/b125f785475b4f3acb85c01d11d1595c95335a36). Its third-party asset ledger identifies the original asset as Captain_Ahab_62's [Fighter Jets](https://opengameart.org/content/fighter-jets), licensed CC0 1.0 Universal. The original ZIP SHA256 recorded upstream is `d445e1fcd68e9771df5c646ccd737c2bd259f1f9c1cd584dc4a36a2e6ad42a67`.

| Candidate file | Intended identity | Upstream Git blob SHA | Status |
|---|---|---|---|
| `aircraft_bomber.glb` | F-111-derived bomber candidate | `e335ed3111fed196c6a584b0f3f39acc0a6a5a8f` | CANDIDATE_ONLY / NOT_VERIFIED |
| `aircraft_ew_plane.glb` | EA-6B-derived electronic-warfare aircraft candidate | `c39478241885cc68319acff6b512b9a2a9d7b821` | CANDIDATE_ONLY / NOT_VERIFIED |
| `aircraft_carrier_fighter.glb` | F-14-derived carrier fighter candidate | `c128fb5440082088095dcd1a40c615fb17ccf4ef` | CANDIDATE_ONLY / NOT_VERIFIED |
| `aircraft_carrier_strike.glb` | A-6E-derived carrier strike aircraft candidate | `2e626fdf2f49f36c9bc0912b792f2ec4560a1114` | CANDIDATE_ONLY / NOT_VERIFIED |

These are unassigned candidates. No aircraft registry or catalogue mapping changed. Godot import, semantic visual review, scale/orientation, unique thumbnails and runtime placement are still required before assignment or verification.
