# TIGER CITY — Complete model-gap and source-candidate register

Audit ref: `c3d633ad8e10708ece6cc8a9e58185d151edff72` (PR #10 branch only)  
Audit date: 2026-12-26  
Scope: building catalogue/assignment registry, aviation manifest/catalogue, maritime ship catalogue, known visual-audit findings, and military asset audit. This is a source-candidate and static repository audit, not a Godot visual approval.

## 1. Confirmed repository facts

| Area | Result | Interpretation |
|---|---:|---|
| Building catalogue | 80 entries | All 80 kinds have registry assignments. |
| Building registry source files | 80/80 exist | No missing assigned building GLB was found. |
| Duplicate assigned building file blobs | 0 groups | No repeated Git blob content among the 80 assigned building paths. |
| Building semantic/runtime verification | 0/80 VERIFIED | All 80 remain NOT_VERIFIED; file existence and thumbnail rendering do not prove identity or runtime placement. |
| Aviation manifest | 78/78 assets and metadata entries | All model paths, thumbnail paths and preview paths exist in the tracked tree. |
| Aviation asset licenses | 70 CC0-1.0, 8 CC-BY-4.0 | Attribution must be preserved for the eight CC-BY entries. |
| Aviation duplicate manifest hashes | 0 groups | No duplicate manifest SHA-256 values found. |
| Aviation catalogue | 11/11 model paths exist | The 11 catalogue entries are a subset of the 78 manifest assets; four newly added aircraft candidates remain unassigned. |
| Maritime ship catalogue | 3/10 model paths exist | Seven model paths referenced by `scripts/ship_catalog.gd` are absent from the repository. |
| Military first-wave audit | 10 requested roles have files | Static audit says infantry and special-forces models are not rigged/animated; aircraft/attack-helicopter operation and frigate naval-base integration are separate unfinished work. |

## 2. Exact missing maritime ship files and CC0 source candidates

The upstream [Mint free-3d-models catalogue](https://github.com/mintdotgg/free-3d-models/tree/eb5fd7e6017228683ab1e2c8499e71567c10c5ed) states that its listed models are CC0 1.0 Universal. The pinned repository contains the full CC0 licence at [LICENSE](https://github.com/mintdotgg/free-3d-models/blob/eb5fd7e6017228683ab1e2c8499e71567c10c5ed/LICENSE). Each row below is a source candidate, not yet downloaded into TIGER CITY, imported or approved.

| Missing catalogue role | Missing local path | Exact source candidate | GLB direct download |
|---|---|---|---|
| Oil tanker | `assets/models/maritime/oil_tanker.glb` | [Oil Tanker Ship](https://mint.gg/free-3d-models/oil-tanker-ship) | [GLB](https://mint.gg/free-3d-models/download/oil-tanker-ship.glb?ref=github-free-3d-models) |
| Cruise ship | `assets/models/maritime/cruise_ship.glb` | [Cruise Ship](https://mint.gg/free-3d-models/cruise-ship) | [GLB](https://mint.gg/free-3d-models/download/cruise-ship.glb?ref=github-free-3d-models) |
| Passenger ferry | `assets/models/maritime/passenger_ferry.glb` | [Passenger Car Ferry](https://mint.gg/free-3d-models/passenger-car-ferry) | [GLB](https://mint.gg/free-3d-models/download/passenger-car-ferry.glb?ref=github-free-3d-models) |
| Bulk carrier | `assets/models/maritime/bulk_carrier.glb` | [Bulk Carrier Ship](https://mint.gg/free-3d-models/bulk-carrier-ship) | [GLB](https://mint.gg/free-3d-models/download/bulk-carrier-ship.glb?ref=github-free-3d-models) |
| Fishing trawler | `assets/models/maritime/fishing_trawler.glb` | [Fishing Trawler](https://mint.gg/free-3d-models/fishing-trawler) | [GLB](https://mint.gg/free-3d-models/download/fishing-trawler.glb?ref=github-free-3d-models) |
| Harbor tug | `assets/models/maritime/tugboat.glb` | [Harbor Tugboat](https://mint.gg/free-3d-models/harbor-tugboat) | [GLB](https://mint.gg/free-3d-models/download/harbor-tugboat.glb?ref=github-free-3d-models) |
| Luxury yacht | `assets/models/maritime/luxury_yacht.glb` | [Luxury Motor Yacht](https://mint.gg/free-3d-models/luxury-motor-yacht) | [GLB](https://mint.gg/free-3d-models/download/luxury-motor-yacht.glb?ref=github-free-3d-models) |

Additional suitable alternatives in the same CC0 catalogue: [LNG Tanker](https://mint.gg/free-3d-models/lng-tanker-ship), [Low Poly Cruise Ship](https://mint.gg/free-3d-models/low-poly-cruise-ship), [High Speed Catamaran Ferry](https://mint.gg/free-3d-models/high-speed-catamaran-ferry), [Harbor Tugboat alternatives](https://mint.gg/free-3d-models/vintage-steam-tugboat), and [Low Poly Yacht](https://mint.gg/free-3d-models/low-poly-yacht).

## 3. Remaining known building visual-review gaps and candidates

The previous full catalogue visual report (run 51884308097) flagged 12 entries. PR #10 subsequently introduced dedicated candidate assignments for mall, hotel, convention centre, technology campus, refinery, research centre and mountain resort. Those replacements still require visual/Godot evidence. The remaining visibly questionable entries from that review are:

| Catalogue kind | Current concern | New source candidate(s) | Assessment |
|---|---|---|---|
| `education_secondary` | Existing school thumbnail appears house-like; secondary-school identity unclear. | [Modern School Building](https://mint.gg/free-3d-models/modern-school-building), [School Campus Diorama](https://mint.gg/free-3d-models/school-campus-diorama), [Red Brick Schoolhouse](https://mint.gg/free-3d-models/red-brick-schoolhouse) | Direct candidates; inspect geometry before choosing. |
| `park` | Existing authored thumbnail is sparse block geometry, not a developed park. | [City Park Diorama](https://mint.gg/free-3d-models/city-park-diorama), [Low Poly Park](https://mint.gg/free-3d-models/low-poly-park) | Direct candidates; check whether diorama footprint suits map placement. |
| `park_botanical` | Existing botanic-garden candidate thumbnail is dominated by a building; planted-garden identity is unclear. | [Hobby Garden Greenhouse](https://mint.gg/free-3d-models/hobby-garden-greenhouse), [Polytunnel Greenhouse](https://mint.gg/free-3d-models/polytunnel-greenhouse) | Partial candidates only; neither is a full botanical garden. Do not substitute without a full garden/greenhouse scene review. |
| `transport_airport` | Current thumbnail does not establish a terminal building. | [Airport Terminal Building](https://mint.gg/free-3d-models/airport-terminal-building), [Low Poly Airport Terminal](https://mint.gg/free-3d-models/low-poly-airport-terminal) | Direct terminal candidates. |
| `airport` | Current thumbnail does not establish a complete airport identity. | [Airport with Runway](https://mint.gg/free-3d-models/airport-with-runway), [Airport Control Tower](https://mint.gg/free-3d-models/airport-control-tower) | Airport-scene candidates; verify runway, apron, taxiways and terminal as separate pieces. |

The Mint catalogue also provides useful separate airport ground assets: [airport jet bridge](https://mint.gg/free-3d-models/airport-jet-bridge), [baggage carousel](https://mint.gg/free-3d-models/airport-baggage-carousel), [belt loader](https://mint.gg/free-3d-models/airport-belt-loader), [catering truck](https://mint.gg/free-3d-models/airport-catering-truck), [passenger stairs truck](https://mint.gg/free-3d-models/airport-passenger-stairs-truck), and [windsock](https://mint.gg/free-3d-models/airport-windsock). All are source candidates from the same declared CC0 catalogue, not yet imported or checked.

## 4. Port facility candidate coverage

Four port models in `assets/models/catalogue_authored/` were recently upgraded, but their registry statuses remain NOT_VERIFIED. Candidate sources for comparison/replacement are:

| Port role | Source candidate | Direct model |
|---|---|---|
| Container terminal | [Container Port Terminal](https://mint.gg/free-3d-models/container-port-terminal) | [GLB](https://mint.gg/free-3d-models/download/container-port-terminal.glb?ref=github-free-3d-models) |
| Container crane | [Port Container Crane](https://mint.gg/free-3d-models/port-container-crane) | [GLB](https://mint.gg/free-3d-models/download/port-container-crane.glb?ref=github-free-3d-models) |
| Lighthouse | [White Stone Lighthouse](https://mint.gg/free-3d-models/white-stone-lighthouse) | [GLB](https://mint.gg/free-3d-models/download/white-stone-lighthouse.glb?ref=github-free-3d-models) |
| Coast guard | [Coast Guard Station](https://mint.gg/free-3d-models/coast-guard-station) | [GLB](https://mint.gg/free-3d-models/download/coast-guard-station.glb?ref=github-free-3d-models) |
| Marina / leisure craft | [Luxury Motor Yacht](https://mint.gg/free-3d-models/luxury-motor-yacht) | [GLB](https://mint.gg/free-3d-models/download/luxury-motor-yacht.glb?ref=github-free-3d-models) |

No exact source candidate was established in this pass for a port customs house, fish-market/cold-store building, or marine fuel-depot building. Do not mislabel a ship or generic warehouse as one of those structures. Search for a clearly matching model or create a detailed original multi-part model.

## 5. Newly imported aircraft candidates already in this PR

Four GLBs have been copied unchanged from pinned upstream commit `b125f785475b4f3acb85c01d11d1595c95335a36` of [chencheng666/great-powers-rts](https://github.com/chencheng666/great-powers-rts/tree/b125f785475b4f3acb85c01d11d1595c95335a36). Its third-party asset ledger attributes the original Fighter Jets release to Captain_Ahab_62 at OpenGameArt and records CC0 1.0.

- `aircraft_bomber.glb` — F-111-derived bomber candidate.
- `aircraft_ew_plane.glb` — EA-6B-derived electronic-warfare candidate.
- `aircraft_carrier_fighter.glb` — F-14-derived carrier fighter candidate.
- `aircraft_carrier_strike.glb` — A-6E-derived carrier strike candidate.

These files are in `assets/models/external_candidates/cc0/`, have valid GLB v2 headers and meshes, and remain unassigned / NOT_VERIFIED. They are candidates for expanding or replacing relevant military aircraft roles, not proof that all aircraft roles are covered.

## 6. Remaining production verification gaps

1. **All 80 building assignments:** semantic visual approval, Godot import/instantiation, placement/footprint, scale/orientation, collision, save/reload and evidence manifest remain outstanding. Prior thumbnail success alone is insufficient.
2. **All 78 aviation manifest assets:** manifest marks Godot import PENDING. Confirm GLB integrity, licence records, preview/thumbnail consistency and actual PackedScene instantiation for each.
3. **Aviation catalogue coverage:** only 11 aircraft are exposed as catalogue entries. Compare all 78 aviation assets against actual requested operational roles; do not assume every manifest asset is a distinct aircraft (the manifest includes buildings, environment, equipment, factories, runways, personnel and vehicles).
4. **Maritime ships:** seven missing ship GLB paths listed in section 2 must be acquired and validated before those catalogue entries can instantiate.
5. **Military character animation:** the first-wave audit says modern infantry and special-forces source models are static and have no rig/animation. Rigged locomotion and action animation remain a separate asset gap.
6. **Operational integration:** fighter/attack-helicopter operation and frigate naval-base/berth integration are not solved by merely adding a model file.
7. **Ports:** customs house, fish market/cold store and fuel-depot building still need exact semantic candidates; four upgraded local port models need visual review.
8. **Performance budget:** enforce the existing 500 MiB total model budget after new downloads, with texture and mesh optimisation where required.

## 7. Evidence gate

Do not set any candidate to VERIFIED or mark PR #10 ready to merge until:
- exact source page, author and licence are recorded;
- downloaded file SHA-256 and GLB/glTF structure are checked;
- no accidental duplicate content is introduced;
- a full-resolution visual review confirms semantic identity;
- Godot imports and instantiates the model as a Node3D/PackedScene with mesh content;
- labelled runtime evidence confirms scale, orientation, placement and scene use;
- Android build and relevant gameplay checks pass on the final commit.

**Current conclusion:** this audit found seven actual missing ship model files and identified source candidates for all seven; it also recorded five remaining known building visual-review gaps and candidates for four of them (botanical garden only has partial greenhouse candidates). It did not claim those candidates have been downloaded or verified. The PR remains draft and unmerged.


### Additional port-side partial candidates found in the same CC0 catalogue

- [Seafood Shack Restaurant](https://mint.gg/free-3d-models/seafood-shack-restaurant) — possible small fish-market frontage candidate only; it is listed as a restaurant, not a wholesale fish market or cold store. [GLB](https://mint.gg/free-3d-models/download/seafood-shack-restaurant.glb?ref=github-free-3d-models).
- [Fishing Harbor Diorama](https://mint.gg/free-3d-models/fishing-harbor-diorama) — possible scene/set-dressing candidate for a fishing harbour, not a standalone fish-market building. [GLB](https://mint.gg/free-3d-models/download/fishing-harbor-diorama.glb?ref=github-free-3d-models).

No exact CC0 catalogue match was found in the scanned Mint building/boat/construction categories for a port customs house or marine fuel-depot building. The existing project-authored `port_customs` and `port_fuel_depot` remain candidates but are not verified; otherwise author dedicated detailed models or continue source research. Do not relabel a generic office, warehouse or ship as either facility.
