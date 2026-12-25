# First 10 Military Model Asset Audit

Branch: `feature/city-transport-defense-airport-integration`  
Engine target: Godot 4.4.1  
Audit date: 2026-12-18

## Scope

This audit covers the first ten requested roles only. Eight missing roles were added by Manus; the M1A2 tank and fighter jet were already present in the repository and were reused rather than duplicated.

## Model files and structural inspection

All ten source files were inspected as binary glTF 2.0 containers. Each had a valid `glTF` header, version 2, a readable JSON chunk, at least one mesh, and embedded image data.

| Requested role | Repository file | Size (bytes) | Meshes | Materials | Images | Animation / rig status |
|---|---|---:|---:|---:|---:|---|
| Modern Infantry Soldier | `assets/models/military/personnel/modern_infantry_soldier.glb` | 2,302,552 | 1 | 1 | 3 | Static; no skin or animation |
| Special Forces Soldier | `assets/models/military/personnel/special_forces_soldier.glb` | 1,833,908 | 1 | 1 | 3 | Static; no skin or animation |
| M1A2 Abrams Tank | `assets/models/military/vehicles/type_m1a2.glb` | 2,155,960 | 15 | 8 | 1 | Static model; 17 nodes |
| Armored Personnel Carrier | `assets/models/military/vehicles/armored_personnel_carrier.glb` | 2,131,100 | 1 | 1 | 3 | Static; no animation |
| Military Transport Truck | `assets/models/military/vehicles/military_transport_truck.glb` | 2,019,884 | 1 | 1 | 3 | Static; no animation |
| Fighter Jet | `assets/aviation/aircraft/military/mil-002.glb` | 1,235,652 | 1 | 1 | 3 | Static; no animation |
| Attack Helicopter | `assets/models/military/aircraft/attack_helicopter.glb` | 2,044,588 | 1 | 1 | 3 | Static; no animation |
| Type 054A Military Frigate | `assets/models/military/naval/military_frigate_type_054a.glb` | 987,876 | 6 | 6 | 6 | Static; compressed mesh extension present |
| Military Barracks | `assets/models/military/buildings/military_barracks.glb` | 1,846,608 | 1 | 1 | 3 | Static; no animation |
| Military Headquarters | `assets/models/military/buildings/military_headquarters.glb` | 3,432,552 | 1 | 1 | 3 | Static; no animation |

## Source and licensing register

See `assets/models/military/ASSET_SOURCES.md` and the vehicle attribution files.

- The eight newly added role models are sourced and attributed in `ASSET_SOURCES.md`.
- The infantry, special forces, APC, truck, attack helicopter, barracks and headquarters entries are recorded as CC0 1.0.
- The frigate is recorded as CC Attribution; retain the upstream credit record and verify the exact original license terms before commercial redistribution.
- The existing M1A2 uses the repository's upstream attribution record, which describes the license generically as CC Attribution; verify the original asset page and exact license version before commercial redistribution.
- The existing fighter jet is recorded as CC0-1.0 in the aviation manifest.

## Integration added

- Registered all first-wave roles in `scripts/military_catalog.gd`.
- Added soldier, special-forces, APC and military-truck deployment types to the battlefield simulation.
- Battlefield visuals now load the imported infantry, special-forces, APC, truck and M1A2 GLB models instead of using procedural placeholders for those unit types.
- Registered the fighter jet and attack helicopter in the aviation manufacturing catalogue.
- Registered the Type 054A frigate in the maritime ship catalogue.
- Added military barracks and headquarters as placeable city structures.
- Expanded the military catalogue visual audit to all 17 catalogue entries (Military Post, seven existing military vehicles and nine first-wave catalogue entries).
- Added model-import/catalogue and battlefield deployment regression audits.

## Verification status

- GLB container structure: **checked** for all ten requested roles.
- Godot 4.4.1 import as PackedScene and mesh presence: **pending current GitHub Actions validation**.
- All 17 catalogue 3D previews: **pending current GitHub Actions visual audit**.
- First-wave battlefield deployment with imported meshes: **pending current GitHub Actions visual audit**.
- Android export: **pending current GitHub Actions build**.
- Soldier rigging and walk/run/aim/shoot animations: **not included in these source models; requires a later rigged/animated replacement or animation-production pass**.
- Fighter jet and attack helicopter: registered in the aviation catalogue; deployment still requires the operational military airbase/aircraft-operation integration.
- Frigate: registered in the ship catalogue; naval-base, berth and combat integration remains separate work.

Do not mark this asset wave as fully verified until the pending Godot import, visual audit and Android build checks pass.
