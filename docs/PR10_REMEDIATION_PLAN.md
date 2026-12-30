# PR #10 — Production gap remediation

## Purpose

This is the remediation branch building on the PR #9 integration layer, now merged into `feature/tigress-mission-director` by merge commit `a28cdd0c848b41310e8b58064c5bb18e4e60ce9c`. PR #10 is retargeted to that updated base branch. It must close the known production gaps without replacing existing systems or merging into `main`.

## Execution rule: implementation first, one final validation pass

- Do **not** run the full test suite while implementing this remediation.
- Fix and integrate the listed issues first; keep a change log and record the exact files/assets changed.
- At the final stage only, run one consolidated Godot 4.4.1 validation pass. It must include static resource-path checks, clean/incremental import validation, all focused regression tests, project/editor parse and resource loading, gameplay smoke test, visual screenshots, Android export validation where credentials/tooling permit, and artifact upload.
- If the final pass fails, fix the diagnosed cause and rerun only the failed validation stage(s), not the entire successful suite.
- Do not label a feature complete based on file presence alone. Require code + scene wiring + runtime evidence; require model import and screenshot evidence for 3D assets.
- Never merge PR #9, PR #10, or any branch into `main` without explicit user approval.

## Confirmed gaps from the repository audit

### 1. TIGRESS character production asset
- Source the canonical TIGRESS character matching the user's approved reference; do not redesign or substitute an unrelated character.
- Obtain a usable licensed 3D model, document source/author/license, validate skeleton/rig, and create Idle, Walk, Run, Talk and mission-gesture animations.
- Integrate the character into the mission director/HUD/world scene and verify animation transitions.
- If the approved reference image or required source asset is unavailable in the repository/workspace, record that dependency explicitly; do not fabricate a matching model or claim completion.

### 2. Aviation vertical slice
- [x] Correct all 11 catalogue model paths to committed passenger, cargo and military GLBs; all paths are distinct and present in the repository tree.
- [x] Strengthen catalogue regression assertions to require actual resource paths.
- [x] Add `aviation_flight_operations.gd`: airport registration, aircraft registration, origin/destination validation, passenger/cargo capacity, range, flight phases, and save/load.
- [x] Connect flight state to central treasury: dispatch costs are debited and completed-flight revenue is credited once.
- [ ] Wire the flight service into the actual 3D airport scene, aircraft placement/movement, UI, passenger/cargo demand and military airbase logistics.
- [ ] Validate GLB import, provenance, thumbnails, previews and runtime flight visuals in the final pass.
- [ ] Integrate the service into actual airport 3D placement, aircraft animation/movement, airport UI, passenger/cargo demand, manufacturing inventory and military airbase logistics.
- [ ] Add runway/taxiway/apron scene wiring, fuel/maintenance loops and full airport save compatibility. Existing asset packs include 12 buildings, 10 runway/infrastructure assets and aircraft GLBs; imports and visual fit remain unverified.

### 3. Connected utility/service simulation
- [x] Existing code already performs flood-fill connectivity for power lines, water pipes and sewer lines, and road-connected coverage for health and transit. Do not replace this working foundation.
- [x] Add active facility capacity accounting, persistent facility outage timers and automatic recovery; integrate capacity limits into power, water and sewage coverage in main.gd.
- [ ] Complete per-connected-component supply routing, transformer/pump throughput, maintenance costs and road-access validation.
- [ ] Connect service buildings to road access and validate disconnected islands, loops, save/load and mobile performance.
- [ ] Ensure map overlays and service percentages use the same authoritative network calculation.

### 4. Rail operations
- [x] Existing code includes block occupancy, red/green signal decisions, switch routing, station dwell and timetable staggering; main.gd calls the block, switch, signal and dwell helpers.
- [ ] Audit and close remaining edge cases: opposing-direction conflicts, junction reservation/deadlock recovery, multi-train headway under save/load and derailment prevention.
- [x] Implement freight cargo capacity, industry-inventory loading, market unloading and central-treasury revenue settlement on the live freight consist; persist onboard cargo across save/load.
- [ ] Add explicit freight origin/destination contracts, route scheduling, cargo-specific demand/contract pricing and station stockpiles.
- [ ] Capture final visual evidence for track alignment, signals, switches, station stops and train spacing.

### 5. Catalogue-wide 3D asset audit
- Audit all 80 current building catalogue entries, recording catalogue ID, intended model, source/license, scene/resource path, unique thumbnail and 3D preview. Reconcile this count against `BuildingCatalog.CATALOG` and the assignment registry in final validation.
- Identify duplicates, generic fallbacks, missing assets and failed imports; replace only confirmed unsuitable/missing assets.
- Implement resumable per-asset import checkpoints so a failed batch resumes from failed/pending items only.
- Never mark an item available until import, PackedScene/Node3D resource loading and visual inspection succeed.

### 6. Android production evidence
- Validate landscape layout, touch controls, startup, save/load, memory and frame pacing on Android.
- Export a debug APK and retain it as a workflow artifact. Release signing/AAB must be reported as blocked if signing credentials are unavailable.
- Physical-device testing must be reported as unavailable unless a real device test is actually performed; a headless build is not device QA.

### 7. CI execution gate
- PR #9's final observed workflows on head `149fd9b9f4ffe254d2330acadca41683fa91c742` completed successfully: gameplay validation run `50339702345`, Android build run `50339702443`, and water motion regression run `50339702559`. These results validate PR #9's head, not PR #10's current head.
- Resolve repository Actions approval/authorization for PR #10's current head. Its latest observed runs were `action_required` with no job records, so they are not test results. This is a repository/account permission gate, not a code defect; if the connected GitHub permissions cannot approve it, report the exact manual action required rather than pretending it was fixed.
- Final validation must run on the final PR #10 head SHA and report run IDs, conclusions, artifacts and screenshots.

## Latest diagnosed failure and code correction

- The latest gameplay run failed in the airport route lifecycle integration test. The test invokes the aircraft model-availability guard before the workflow's later full editor import step. The guard relied only on `ResourceLoader.exists`, which can return false for a committed GLB before import metadata exists; this rejected aircraft registration, prevented route dispatch and caused a later unsafe `[0]` array access.
- Corrected `AviationCatalog.model_is_available` to check the committed `res://` file with `FileAccess.file_exists` as well as the imported resource lookup. Actual scene instantiation remains subject to Godot's resource loader after import.
- Hardened the route lifecycle regression test to avoid indexing an empty flight list after an earlier assertion fails. Corrected its idempotency expectation: advancing an already completed flight must not credit revenue a second time.
- These are source-level corrections only. The test has deliberately not been run manually; final validation remains deferred as requested. The current branch still needs a fresh authorized workflow run on its latest head before any verification claim.

## Required evidence ledger

For each item above, update the table below as work progresses. Allowed statuses: `not_started`, `implementing`, `blocked_external_dependency`, `implemented_unverified`, `verified`.

| Area | Status | Required evidence |
|---|---|---|
| TIGRESS rig and animation | blocked_external_dependency | Canonical reference image not present in current repo/library search; cannot create a matching character without the approved reference |
| Aviation catalogue and flight lifecycle | implemented_unverified | 11 distinct aircraft GLB paths, flight phase service, save/load and treasury settlement code; 3D/UI integration and final import/runtime validation deferred |
| Utility capacity/outage simulation | implemented_unverified | New utility simulation accounts for active power/water/sewage facility capacity, persisted outage timers, expiry/recovery and service coverage limits; integrated in main.gd and covered by a focused test script. Must pass Godot final validation and runtime outage scenario. |
| Rail edge cases and freight operations | implemented_unverified | Live freight consist now loads food/electronics/metal from industry inventory, respects an 80-unit capacity, unloads at a subsequent station, credits treasury and persists cargo/last-station state. Dedicated freight rules test is wired into gameplay CI. Explicit freight contracts and adversarial block/deadlock tests remain. |
| 80-entry asset catalogue | implementing | Current workflow enumerates 80 entries in ten batches of eight. Latest run reports 80 thumbnails rendered, 80 assigned-source render matches, zero missing previews/source files, zero non-GLB assignments and zero duplicate source hashes; all 80 entries still require semantic sign-off. All entries remain NOT_VERIFIED until per-kind provenance, import/resource-load and visual evidence is approved. |
| Android release readiness | not_started | APK artifact, landscape QA, device evidence or explicit external blocker |
| CI authorization | blocked_external_dependency | Successful workflow dispatch on final head SHA |

## Scope discipline

- Preserve PR #9's bus, port, military logistics, airport economy and central-treasury integration.
- All system revenue must credit the central treasury; valid operating and capital expenses must debit it. Avoid duplicate postings on save/load or repeated simulation ticks.
- Keep the current flat coastal world and existing save data compatible.
- Do not add mock aircraft, fake screenshots, placeholder GLBs, invented licenses or simulated CI success.
- Keep this PR draft until the final validation evidence is complete.


## Implementation log — 2026-12-19

- Hardened three focused regression harnesses so assertion failures are accumulated, emitted as explicit errors, and cause a non-zero SceneTree exit instead of relying on a trailing PASS marker: `scripts/tests/test_aviation_industry.gd`, `scripts/tests/test_aviation_flight_operations.gd`, and `scripts/tests/test_rail_operations.gd`.
- This is a test-harness reliability change only; no test suite has been run manually during the implementation phase. The final consolidated pass remains deferred as specified above.
- Latest implementation commits: `bc58c89156888bb00369d25001a9d55d142eeae9`, `fb2a2e3c13a573cec88ef7334021bd089ae41d86`, and `9bc922559f71795021b8bce602be95ae2362e877`.
- Still blocked: canonical TIGRESS reference, true airport scene/UI/aircraft integration, utility capacity/outage simulation, rail freight settlement, the remaining 33 catalogue source assignments, visual/import evidence for all 80 entries, and Android/device QA.


## Gameplay validation failure remediation — 2026-12-19

The completed Android build passed on `42f349720871be67a80d9d930673a80ae9e8f6e1`. Gameplay validation reached the building-catalogue regression and failed on two concrete assertions:

1. `port_lighthouse` was assigned directly to a GLB builder while the maritime catalogue contract requires the dedicated maritime facility builder for both preview and placement. It now uses the maritime builder; the GLB is retained only as an unverified candidate path until its import, license and visual fit are reviewed.
2. The catalogue test incorrectly expected exactly one duplicate GLB group (the prior university family), while the registry now has no shared GLB source groups. The test now enforces the stronger invariant that every GLB assignment has a unique source path.

Changes committed:
- `598d31bc7da75c8557a55552f49b0196878090e8` — lighthouse preview/placement builder consistency.
- `168ec4050319cf4eb8b90692595b08d24007e9a1` — unique GLB assignment regression assertion.

These fixes are implementation changes only; the new head must pass the complete Godot gameplay workflow before this failure can be considered resolved. The other gameplay regression steps in the failed run passed through the catalogue stage. Thumbnail generation, dashboard capture, gameplay smoke test and 3D screenshots were skipped because the catalogue stage failed.

- Hardened `scripts/tests/test_building_catalog.gd` as well: every catalogue/terrain assertion now contributes to an explicit failure count, emits an error, and exits with status 1 instead of printing a success marker after failed assertions. Commit: `7c11b71ba2a3ff90d02fc073f9c5e40b3b95b6a2`.


## Utility network implementation — 2026-12-19

- Added `scripts/utility_network_simulation.gd` with sanitized, save-compatible outage state; facility-level outage activation/clearing; elapsed-time recovery; active generation/treatment capacity; and demand/network-limited service coverage.
- Integrated utility state into `scripts/main.gd`: outage timers advance with simulation time, saved cities persist active outages, legacy saves default to no outages, and power/water/sewage capacity now limits service coverage. Water towers and sewage plants are mapped to their respective utility facility capacity classes without changing their catalogue IDs.
- Added `scripts/tests/test_utility_network_simulation.gd` for multi-facility capacity, outage activation, partial-duration behavior, recovery, clearing and zero-demand behavior. As required by the implementation-first policy, this test has not yet been run manually; current-head CI is the source of validation evidence.
- Exposed `_set_utility_facility_outage(facility_id, duration_seconds)` as the internal integration point for future failure/maintenance events. Automatic probabilistic failures, maintenance cost scheduling and per-component transformer/pump flow remain outstanding.


## Rail freight implementation — 2026-12-19

- Added `scripts/rail_freight_operations.gd` with bounded cargo loading, inventory debits, per-resource market prices and deterministic unloading settlement.
- Added `scripts/tests/test_rail_freight_operations.gd` covering inventory debit, 80-unit capacity, partial loading and settlement totals.
- Integrated the live freight consist (train index 1) in `scripts/main.gd`: it loads available food, electronics or metal from `CityIndustry` inventory at a station, unloads at a later station, credits the central treasury exactly once per cargo batch, records freight revenue/delivered units, and saves cargo plus last-station state so reload does not duplicate a delivery.
- Added the freight regression command to `.github/workflows/game-validation.yml`. The focused test has not been run manually; validation is deferred to the authorized final CI pass.
- Remaining rail work: explicit freight contracts/origin-destination scheduling, station stockpiles and demand-based contract pricing; opposing-direction/junction reservation/deadlock edge-case validation and final track screenshots.

- Additional treasury audit: passenger rail fares are now posted to the central treasury at the same one-time station-arrival exchange point, rather than being counted only in the rail revenue statistic.


## Aviation dispatch-capacity remediation — 2026-12-19

- Flight dispatch now reserves both origin departure capacity and destination arrival capacity. Active inbound flights cannot exceed the destination's runway × gate slots; completed/cancelled flights release their reservations.
- Extended `scripts/tests/test_aviation_flight_operations.gd` with a multi-aircraft scenario that fills the destination's two arrival slots and verifies that a third inbound flight is rejected.
- Added the focused flight-operations regression to `.github/workflows/game-validation.yml` with timeout, error-log detection and an explicit PASS marker requirement.
- Commits: `adc62dc0f4bec664744651a2a2223ba37fbdc179` (dispatch capacity), `9afefc7beba8858d9614831eae6fe0e8bceb3156` (regression), `f70fe1c12ad2781eaa115c425a4a1130b3ddd9b8` (CI wiring).
- This closes only the dispatch-capacity logic gap. Airport scene/aircraft visual integration, passenger/cargo demand, treasury settlement, and runtime validation remain open. No tests were run manually; final validation remains deferred until implementation is complete.


## Airport runtime-state integration — 2026-12-19

- Connected `AviationFlightOperations` to `scripts/main.gd`: placed airports register unique operational airport IDs derived from their grid coordinates (one runway, two taxiways, four gates).
- Flight operations state, cumulative aviation revenue and completed-flight count are included in city save data and restored on load. Existing city saves without aviation state remain compatible; placed airport assets register during their normal reconstruction.
- The main simulation now advances flight phases and posts passenger/cargo receipts to the central treasury exactly once per completed flight. A persisted `treasury_settled` marker prevents revenue replay after save/load.
- Added a lifecycle regression asserting that a completed arrival releases destination capacity for a subsequent flight.
- Implementation commit: `4e8b98023c750ee5c3490c4be5f0a21e938850ed`; regression commit: `44f52a4c690c4f8bcddf78187bdae4e9d25c4980`.
- Scope still open: no player-facing dispatch/route UI, aircraft 3D spawning/movement, live airport runway/taxiway scene geometry, demand generation, cargo inventory linkage or fuel/maintenance expense model has been implemented. Flight receipts are currently deterministic per passenger/cargo unit and need balancing against the final economy design. CI validation is still pending; no manual tests were run.


## Idempotent aviation treasury settlement — 2026-12-19

- Moved completed-flight receipt calculation into `AviationFlightOperations.collect_completed_flight_receipts()`. The service marks each flight settled before returning its receipt, so repeated frames and save/reload cannot replay the same payment.
- Main simulation posts returned receipts to the central treasury and tracks aviation revenue/completed flights.
- Regression now checks the combined passenger/cargo receipt total across two completed flights and confirms a second collection returns no transactions.
- Commits: `fb6ad651f6a98f873b98177df77c3d99b1410854` (service), `cb5663be0603f51a67f8174e96d87d8ca4f94c53` (test), `4c8f2a23534c8eceb1278f78c4ec8c20d1868a84` (main integration), `1f61c2c5ec615314abb9e5988131d21146987d9b` (expected-value correction).
- No tests have been run manually. The latest head must pass the final Godot workflow before the settlement logic can be called verified.

- Follow-up regression commit `ce04e2d2da383944198a99be68be5c68f6408609` also verifies that the one-time treasury settlement marker survives serialization and reload, and that restored completed flights emit no second receipt.


## Player-facing aviation dispatch, aircraft visuals and cargo stock — 2026-12-19

- Added `scripts/aviation_dispatch_panel.gd` and mounted it in the live city-control dashboard. Players can select registered origin/destination airports, passenger count, cargo quantity and cargo resource, then request dispatch.
- The panel registers one regional passenger turboprop per airport only when the catalogue confirms its source model is present. The flight-operations service remains authoritative for aircraft state, airport capacity, passenger capacity and dispatch acceptance.
- Main simulation now instantiates the catalogue GLB for each active flight and animates it along the origin-to-destination corridor through taxi, takeoff, cruise, approach, landing and taxi-in phases. Completed/cancelled flight visuals are removed.
- Cargo dispatch is now tied to the city industry's live inventory: dispatch is rejected when the selected resource stock is insufficient; accepted cargo is deducted at dispatch and its resource identity is stored on the flight for save/load continuity. Passenger/cargo receipts still settle once on arrival through the existing treasury receipt service.
- Commits: `82a42c6c48cddbc98351b61474b62c79b7003678` (dispatch panel), `91550a820a4ac78363ea322e52bb50d75d30468c` (dashboard wiring), `ba74a0b0d3ab364c9b4703ff30d072deec6123a6` (3D flight visuals), `f7e84f9d1f1b9794aa4d9a223beac9bd18981a8e` (cargo selection and request signal), `5b9178d5b1d9a26fedac53fcda70bc4eaca7867f` (inventory reservation).
- Still open: runway/taxiway physical scene geometry and airport ground-service vehicles; demand generation, explicit passenger/cargo contracts, distance-based flight times, fuel/maintenance costs, and robust balancing; full runtime/device proof that each aircraft GLB imports and appears at correct scale/orientation. These additions are implementation only until the final validation workflow passes. No manual tests have been run; final consolidated validation remains deferred.


- Follow-up airport scene work: airport placement now adds visible runway shoulders/surface, runway centreline and threshold markings, a parallel taxiway, connector, terminal apron, taxiway centreline and four gate lead-ins. This is procedural ground infrastructure; collision/physics, runway lighting, airport service vehicles and aircraft pathfinding remain unimplemented. Commit: `9d04b473e0c673d08065b26ce405835f3ed66e83`.
- Save-restore hardening: the dispatch panel now rebinds to a replacement aviation service if invalid saved state forces a service reset. Dispatch selects any parked aircraft currently located at the origin, so an aircraft arriving at a new airport can be dispatched onward. Commits: `31fc9597f5defd34e120c23fd272d01d7e5b1cc0`, `80a26436395fb83f54f14940abb43475cbf40a5c`, `0ec12f43a167e6143abaa2b71a41c3669e899864`, `979256d97d8cc57944c42fe3e19d4a367e946778`.


- Regional flight timing: dispatch now derives a scaled regional route distance from airport separation, validates that distance against the aircraft's catalogue range, and computes cruise duration from the aircraft's listed speed (with a minimum cruise segment). This replaces the previous fixed cruise duration for player-created flights. Commits: `cd34aaa4b7ad2fdac5f8c7491a19622a390b4058`, `6d3cffc5d07039bf95da84496214932d45c46073`. The world-to-kilometre scale is a game-balance approximation, not real-world route data.


## Per-component utility supply — 2026-12-19

- Added `UtilityNetworkSimulation.network_coverage()`, which discovers connected power, water and sewage components from the placed pipe/facility graph, then applies each component's own active plant capacity to the population it can reach.
- Disconnected plants no longer contribute spare capacity to a separate district. Water towers, sewage plants, solar plants and wind turbines are normalized to their corresponding utility capacity class. Outage timers are applied to the individual facility before component supply is calculated.
- Integrated the new calculation into live city service coverage and happiness. The previous city-wide aggregate capacity calculation is no longer used for these three services.
- Added disconnected-vs-connected district regression cases and a facility-outage coverage case in `scripts/tests/test_utility_network_simulation.gd`; the existing workflow already runs this test.
- Commits: `b6b29bb88b239f8e618c374c76c4ea431a5fbb80` (component allocator), `b2e6eb10302a592961b2224cd7273b6a991a05f1` (main integration), `72ca2a5f5e7ea0a56bd998bfa4bc385a8a4be567` and `3df3514cc2bc159ec54afe7423e41c0932bf78bd` (regression cases), `aacd7254c2a451785099267662286127ac7da686` (cleanup), `428c66164fe5236047e3a63a8dc5383a65daba95` (test syntax cleanup).
- Remaining utility scope: explicit transformer/pump throughput, network pressure/voltage loss, maintenance costs, road access, and visual overlays. This allocator models population supply by connected component; it is not a full hydraulic/electrical solver. No manual tests have been run.


## Aviation cargo valuation follow-up — 2026-12-19

- Player-dispatched cargo receipts now use the same per-resource market values as rail freight: food 8, electronics 24, vehicle parts 32, aircraft parts 55, metal 14, bricks 5 and fuel 10 per unit. Legacy flights without a resource tag retain the previous flat tariff for backward-compatible test/save behavior.
- Extended `scripts/tests/test_aviation_flight_operations.gd` with a save/load case for an electronics cargo flight, verifying the resource tag survives persistence, the receipt equals 48 for two units, and repeated collection cannot pay twice.
- Clarified the UI rejection message to name the selected aircraft type rather than incorrectly claiming every rejected aircraft was a passenger plane.
- Commits: `ee704d58b559ef6189e1d575d37f5333495fc34b` (resource-priced receipts), `e71db02e3bccf3f3700e383a9a45ca3a38651ae3` (regression coverage), `607e21faeec6bae5dc6fd8c0a2211d31b4c8f37e` (dispatch feedback).
- Final consolidated validation remains deferred. Do not treat the new regression as passed until the current PR head's Godot workflow completes successfully.


## Aviation flight presentation and live fleet dashboard — 2026-12-19

- Aircraft now remain at terrain-relative ground height during taxi, climb through takeoff, cruise at altitude, descend on approach, and settle back to terrain-relative height during landing/taxi-in. This removes the previous sinusoidal altitude behavior that caused aircraft to float above the airport while taxiing.
- Added phase-transition assertions for taxi-out → takeoff → cruise → completed arrival in the flight lifecycle regression.
- The dispatch panel now reports live active-flight count, parked fleet count, completed flights and cumulative aviation revenue. The summary is refreshed after city-load restoration and during the simulation.
- Commits: `66eeeeb045196ef0bccee918613a8d697f67ea51` (terrain-relative flight phases), `552c74a20d953fc6b7e348766f812b12d91ef25b` (phase regression), `ff636a98ba07ed3be6e8d7b8da1ac76441725ba9` (dashboard metrics), `3ae1802c57a064c4f35f37c54ac0f7789be5ff5f` and `285d64a1e191b400ece126e3f4ce2ece0010e1ab` (main integration).
- Airport runway/taxiway geometry, ground-service operations and final GLB fit/orientation evidence remain outstanding. No manual tests have been run; the implementation is not verified until the final current-head Godot and Android workflows pass.


## City defence and battlefield integration — 2026-12-19

- Connected the existing 3D battlefield controller to the central city treasury through a pre-commit authorization callback. Unit state is committed only after treasury, personnel and fuel checks succeed; deployment no longer risks spawning an unpaid unit when ledger authorization fails.
- Fixed military supply initialization so personnel/fuel are granted only to a genuinely new city or a legacy save that predates military stock fields. A persisted zero remains depleted after restart.
- Added `scripts/city_defense_simulation.gd`: saved installation registry, air/ground/sea sensor coverage, threat alerts, timed response, interception/impact/untracked outcomes and bounded event history. Headquarters and military posts provide general detection; PAC-3/HQ-9 installations provide air response; police/barracks support ground protection; harbors provide coastal detection.
- Made PAC-3 and HQ-9 catalogue vehicles placeable so their GLB models can act as actual city defence installations rather than preview-only entries.
- Added AIR/GROUND/SEA alert controls to the battlefield command panel and connected them to the live city defence service. Defence state is restored and saved with the city; coverage appears in the command panel.
- Added `scripts/tests/test_city_defense_simulation.gd` and wired it into the gameplay validation workflow.
- Status: implementation committed; CI/runtime visual validation still required. Coastal frigate response data is supported by the service, but a complete player-facing naval base/frigate deployment workflow and military aircraft dispatch remain separate outstanding work. This is an abstract city-builder simulation, not a real-world weapons/tactics model.


## Follow-up validation fixes — 2026-12-19

- Resolved Godot 4.4.1 static type-inference failures in the new battlefield initialization and defence event-persistence code by explicitly typing booleans, event counts and guarded array reads.
- Corrected the aviation lifecycle test's final cargo flight distance so the 66-second test window can actually complete the route; added bounds guards so failed receipt assertions produce a clear test failure rather than an out-of-bounds crash/hang.
- Coastal alerts now originate at the coast; harbour security contributes a bounded sea-response score, while high-severity incidents can still exceed harbour-only protection. The dashboard reports coastal coverage at the coastline rather than at the inland city centre.
- Added a controller-level regression proving a rejected central-treasury authorization cannot spawn a unit and an approved deployment synchronizes the controller's funds/personnel/fuel.


## Frigate catalogue integration correction — 2026-12-19

- Added the actual ship-catalogue identifier `ship_military_frigate` to the city-defence facility registry. It retains the same bounded sea sensor and response profile as the previously supported `military_frigate` alias, so existing saved/legacy placements remain compatible.
- Added a regression using a placed `ship_military_frigate` at the coastal edge. It verifies catalogue-kind registration, coastal sensor coverage, naval response strength and interception of a severity-85 sea incident inside the frigate response radius.
- This closes the identifier mismatch in the abstract city-defence simulation. It does not by itself implement a naval-base purchase/deployment UI or prove a live rendered frigate; those remain dependent on the ship catalogue and gameplay visual audit.


## Catalogue audit hardening — 2026-12-25

- Corrected the stale catalogue ledger: the current registry has 76 entries with 76 source paths, comprising 69 GLB assignments and 7 scene assignments; it does not have 33 entries with no source path.
- Hardened `scripts/building_catalog_thumbnail_audit.gd` to report missing source files and non-GLB assignments as separate blocking conditions. The report includes both lists and counts, and final sign-off fails on either condition.
- Kept all semantic verification statuses unchanged (`NOT_VERIFIED`). File existence, GLB uniqueness and thumbnail rendering are not proof that a building represents its catalogue role.
- No tests are claimed by this implementation commit; consolidated Godot validation remains deferred to the final validation stage defined above.

## Current catalogue acceptance baseline — 2026-12-29

- The current branch contains 80 building catalogue entries. The earlier 76-entry statement in the 2026-12-25 historical note above describes the older registry snapshot and is superseded for current acceptance.
- Current-head visual/placement workflow must report 80 entries. A successful render/source audit does not clear semantic sign-off: each entry remains NOT_VERIFIED until its intended identity, provenance/license, Godot import, scene/resource load and visual evidence are reviewed.
- On head `1c3bc056480e7949e2e653aa650113b8613e3a4f`, run [52493606207](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/52493606207) rendered 80/80, with 80 unique thumbnail hashes, 80 unique model source hashes, 80 assigned-source render matches, zero missing previews/source files, zero non-GLB assignments and zero duplicate hashes. All 80 remained NOT_VERIFIED; semantic sign-off is still blocked.


## 2026-12-30 — Rendering backend and maritime candidate import diagnosis

- Re-read this plan and `PROGRESS.md` on the current PR branch before changing code. PR #10 remains Open, Draft and unmerged.
- Exact-head workflow logs on head `5aef71c4629e5d2d1a15e838d53bc5bb6e050f1b` show `Parameter "t" is null` from `servers/rendering/dummy/storage/texture_storage.h:107` during the catalogue workflow's `godot --headless --editor --path . --quit` import step. The error repeats across ordinary GLB imports, including truck/car assets, so it is not evidence of a coconut-palm-specific broken texture. The same workflow already uses Xvfb + software OpenGL for SubViewport rendering, but its initial import still selects the dummy renderer. Replace that import with Xvfb + llvmpipe and the editor's `--import` mode; keep the headless focused script tests unchanged.
- Exact-head logs also show seven maritime Kenney candidate GLBs failing import because both `EXT_meshopt_compression` and `KHR_mesh_quantization` are required. Direct GLB JSON inspection confirmed those two extensions in all seven files. The gameplay workflow's existing `gltf-transform copy` + `dequantize` normalization loop already targets this directory, but the catalogue-evidence workflow's corresponding loop omitted `assets/models/external_candidates/maritime_kenney/*.glb`. Add that directory to the same normalization loop before catalogue import. This normalizes only the CI working copy; the original candidate files remain unverified and must not be assigned/promoted until a durable Godot-compatible source/export and provenance review are available.
- Coconut-palm aliases were previously confirmed to exist and share blob SHA `589af743a566e346e977d3cf19cdc6df31b517db`; the current log does not show a missing coconut-palm path. A successful real-renderer import remains the required validation.
- No GLB geometry, textures, registry status, secrets, permissions or unrelated workflows are changed by this remediation. The workflow fix is limited to the catalogue evidence workflow and is intended to remove the dummy-renderer import path and ensure maritime candidates pass through the already-established compatibility conversion before import.
- Validation remains pending until fresh pull_request Actions complete on the new head. Do not call either issue fixed until exact-head logs confirm no dummy-renderer texture null errors and no maritime extension import errors.


## 2026-12-30 — Follow-up after PR #10 exact-head CI run 52752363385

- Catalogue evidence run `52752363306` and water run `52752363333` completed successfully; Android run `52752363407` completed successfully. Gameplay run `52752363385` was still in progress at the time of this check.
- The catalogue workflow's log confirms the Coconut Palms texture path is present and Godot detected `PalmLowPolyTexture.png` as a 3D texture. This removes the prior missing-path suspicion; visual/scene load proof remains separate.
- The gameplay job log still contains repeated `Parameter "t" is null` from the dummy renderer and unsupported glTF extension errors for maritime Kenney vessels, supplemental CC0, and transit assets. The failure is caused by ordering: many `godot --headless --script` regression steps run before the existing Xvfb/Compatibility editor import. Those early test invocations can trigger implicit project import with the dummy renderer. The later Compatibility import is therefore too late to prevent the errors.
- Added a dedicated Xvfb + llvmpipe Compatibility `--import` immediately after GLB normalization and before the first Godot script/test step in `.github/workflows/game-validation.yml`. The pre-import now fails if dummy-renderer null texture or unsupported meshopt/quantization errors are logged. The existing later comprehensive import and runtime tests remain in place.
- The catalogue workflow normalizes maritime Kenney candidates, and the gameplay workflow's normalization loop already includes maritime Kenney, supplemental CC0 and transit CC-BY. Original source GLBs are not changed/promoted by this change; CI normalization is workspace-only.
- Next validation must run on the new PR head. Acceptance requires fresh exact-head logs to show the early Compatibility pre-import passed, no targeted renderer/glTF errors, and all four main PR workflows passed. No merge; PR remains Draft.


## 2026-12-30 — Android import renderer root-cause correction

- On exact head `c98d40ccbe71df1ca94c447b9c6004e213474366`, Android export run `52756388318` passed but its log still contained 311 occurrences of `Parameter "t" is null` during the Android workflow's `godot --headless --editor --import` step. The first captured context identifies `servers/rendering/dummy/storage/texture_storage.h:107` while importing `military_transport_truck.glb`; subsequent errors occur during additional GLB imports. This is the dummy renderer import path, not proof that those individual model files are corrupt.
- The same Android run reported seven failed maritime Kenney candidate loads. Unlike gameplay/catalogue workflows, Android's normalization glob omitted `external_candidates/maritime_kenney`, `maritime_mint` and `semantic_buildings_mint`. That explains why candidate files normalized in other workflows remained compressed in the Android workspace.
- Corrected `.github/workflows/android-build.yml` on the authorized remediation branch: added those three candidate directories to the existing temporary `gltf-transform copy` + `dequantize` loop; installed Xvfb; replaced the dummy-renderer headless editor import with Xvfb + software OpenGL Compatibility `--import`; and added a hard log gate for null texture, unsupported meshopt/quantization and maritime Kenney load errors. The Android export itself remains headless after the real-renderer import has populated Godot's import cache.
- Workflow-only commit: `35d67fcfed48a081a306ffef873e671bca8a2755`. This changes only the CI working copy during normalization; original GLBs, registry assignments, model geometry, thumbnails and verification statuses are untouched.
- Validation is pending: do not mark the renderer or candidate import issue resolved until the new exact-head Android run passes the Compatibility pre-import gate and uploads the APK. This CI fix does not itself constitute Android physical-device QA.


## 2026-12-30 — 80-entry evidence review checkpoint

- Inspected the labelled 80-entry artifact `18244377640` from run `52756388189`: 80/80 previews rendered, 80 unique source hashes, 80 unique thumbnail hashes, 80/80 assigned-source render matches, zero missing previews/source files, zero non-GLB assignments, zero duplicate source hashes and zero source/thumbnail mismatches.
- The contact sheet is only a screening aid. At 112×96 per tile it cannot establish detailed semantic fit or licensing. All 80 registry statuses remain `NOT_VERIFIED`; no model was replaced or promoted.
- Registry cross-check: 53 explicit license fields, 25 license-record fields and 25 source URLs; 27 entries have no explicit license field in the registry and need provenance reconciliation. Do not interpret missing registry metadata alone as proof of an invalid license.
- Complete per-entry sign-off still requires full-resolution identity review, provenance/license verification, Godot import and scene/resource loading, plus visual evidence. Replace only a specifically demonstrated unsuitable or broken model; preserve all satisfactory assignments.
