# TIGER CITY 3D — DEVELOPMENT ROADMAP

Last updated: 2026-11-29  
Active branch: `autonomous/production-roadmap`  
Engine baseline: Godot 4.4.1

## Product objective
Deliver a stable, polished Android-first 3D city builder with deep construction, transport, economy, utilities, citizen simulation, progression, reliable saving and production-grade Android packaging. Existing functionality must be preserved unless a documented defect requires a compatible change.

## Milestones

### M0 — Repository safety and automated quality gates
- [x] Audit Godot version, project settings, assets, scenes, scripts, dependencies and Android workflows.
- [x] Create dedicated development branch.
- [x] Add static literal `res://` path validator to CI.
- [x] Run Godot import, gameplay smoke test and visual-audit capture on autonomous branch.
- [x] Protect the previous city save during replacement; add backup recovery.
- [x] Add automated save/load regression tests for atomic replacement, backup rotation, corrupt-primary recovery and missing-primary recovery (CI verification pending).
- [ ] Validate every scene independently and fail CI on parser/runtime errors.
- [ ] Add testable simulation modules and structured runtime diagnostics.

### M1 — Construction and mobile interaction
- [ ] Test one-shot placement, cancel, selection, demolition, plot ownership and save/load on touch and mouse.
- [ ] Improve clear selected-item/build-mode indication, preview and placement validation.
- [ ] Add undo/redo and robust input capture so UI taps cannot place objects.
- [ ] Verify responsive HUD layouts across common Android aspect ratios.

### M2 — Traffic and road network
- [ ] Replace deterministic vehicle wandering with route planning and destination selection.
- [ ] Add junction turn rules, lane direction, signals, congestion and safe dead-end recovery.
- [ ] Ensure vehicles remain grounded and correctly aligned on slopes, bridges and tunnels.
- [ ] Add regression tests for disconnected roads, loops, T-junctions and four-way junctions.

### M3 — Public transport and rail
- [x] Add player-defined bus routes, ordered stops, passenger demand, boarding/alighting, capacity, fares and operating costs. (implemented and CI-verified 2026-11-29; run 46237987510)
- [ ] Add rail blocks, signals, switches, station stopping, multi-train scheduling and freight handling.
- [ ] Verify train scale, track alignment, consist spacing and tunnel transitions with visual evidence.

### M4 — Citizens, economy and city services
- [ ] Add citizen household/workplace relationships, travel demand and service demand.
- [ ] Model utility production, consumption, network capacity, outages and coverage overlays.
- [ ] Improve tax, upkeep, commercial/industrial productivity, demand and growth balancing.
- [ ] Add actionable citizen feedback, alerts, milestones and service panels.

### M5 — World and content quality
- [ ] Improve visible water, rivers/canals, shorelines, drainage and bridges.
- [ ] Fix terrain intersections, floating structures, broken roads/rails and tunnel portals.
- [ ] Audit asset catalogue against all licensed GLB and reusable scenes; expose correct preview and placement.
- [ ] Expand building variety, public spaces, landmarks, emergencies and disasters.

### M6 — Android production readiness
- [ ] Export and verify debug APK through the Android workflow.
- [ ] Install and test on physical low/mid/high-range Android devices.
- [ ] Profile frame time, memory, thermal behavior, startup and long-session stability.
- [ ] Add protected release signing, release APK/AAB and reproducible versioning.
- [ ] Complete regression checklist and release documentation.

### M0 save-integrity implementation (2026-11-29)
- Extracted validated atomic storage into `scripts/city_save_store.gd` so save operations can be tested independently.
- `scripts/main.gd` now delegates save/load to the storage module; invalid temporary payloads are rejected before touching existing saves.
- Valid previous saves are retained as one-generation backups. A corrupt primary no longer overwrites a valid backup, and loading falls back when the primary is missing or invalid.
- Added `scripts/tests/test_city_save_store.gd` and wired it into `game-validation.yml`.
- Implementation commits: `e3261c8`, `8ffaf36`, `1ddf930`, `b88d9ef`.
- `AGENTS.md` added as permanent repository development instructions in commit `72c406b`.
- Validation of the new GDScript storage tests is pending; do not mark this task complete until Godot CI passes.

## Engineering rules
1. All work stays on `autonomous/production-roadmap` until explicitly integrated.
2. Preserve save compatibility and existing working gameplay.
3. Every change gets a commit, automated validation and an entry in `PROGRESS.md`.
4. A passing headless smoke test is not equivalent to visual QA or physical-device QA.
5. Never claim Android export, device compatibility or release readiness without the corresponding artifact/test evidence.


## M2 deterministic road-routing implementation (2026-11-29 — verification pending)
- Added `scripts/road_router.gd`: deterministic breadth-first shortest-path search over the orthogonal road-cell graph, with sorted-neighbor tie-breaking and optional first-step exclusion to avoid unnecessary U-turns.
- Integrated destination selection and route following into `scripts/main.gd`. Vehicles now receive stable destinations, follow shortest paths, select another reachable destination after arrival, and recalculate when the road-network revision changes.
- On topology changes, invalid current/next nodes are reanchored/replanned safely; an unreachable destination returns an empty route and the vehicle selects a reachable destination or safely holds position if no alternative exists.
- Added `scripts/tests/test_road_router.gd` covering straight roads, T-junction, four-way junction, loop, disconnected destinations, road removal, deterministic tie-breaking and dead-end U-turn fallback.
- Added the test to `.github/workflows/game-validation.yml`.
- Implementation commits: `13cf12b` (traffic integration), `34e962d` (router module), `8300b40` (tests), `6576956` (CI integration).
- Godot CI run [46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564) has passed resource-path validation, checkpoint tests, save-recovery tests and the new road-routing regression tests. Full editor import/GLB validation is still running; gameplay smoke test and visual audit have not started. Do not mark M2 verified until this run reaches a successful terminal conclusion.


## M2 deterministic road routing — VERIFIED (2026-11-29)
- Full GitHub Actions validation run [46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564) completed with conclusion `success` on implementation SHA `65769569a8e7a3d2caf9cce075629a6287aaef86`.
- Confirmed passing steps: Godot 4.4.1 installation, resource-path validation, autonomous checkpoint tests, save-recovery regression tests, deterministic road-routing regression tests, full Godot editor import/script/GLB validation, gameplay smoke test, 3D visual audit screenshot, and artifact upload. The autonomous checkpoint/recovery job also succeeded.
- Road routing tests cover straight, T-junction, four-way, loop, disconnected destination, route invalidation after road removal, deterministic tie-breaking and dead-end U-turn fallback.
- No merge to `main`; no Android APK export or physical-device QA was performed.
- **Next unfinished milestone:** player-configurable bus transit routes, passenger demand, boarding/alighting, capacity, fares and operating costs.


## M3 player-configurable bus transit — VERIFIED (2026-11-29)
- Added `scripts/bus_transit.gd` with ordered route creation, duplicate-stop filtering, route reversal, cyclic stop advancement, reachable-road validation, passenger boarding/alighting, capacity enforcement, fare accounting and per-minute operating cost.
- Integrated route creation from placed bus stops, reverse/stop service controls, bus route following and dwell at configured stops into `scripts/main.gd`. Passenger demand is simulated at stops, boarding fares are credited to city funds, operating cost is charged through transit upkeep, and route/revenue state is included in city save data.
- Added `scripts/tests/test_bus_transit.gd` and wired it into Godot CI. Tests cover route validity/order/editing, reachability after road removal, boarding/alighting, capacity, fares and operating costs.
- Full Godot 4.4.1 validation [run 46237987510](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46237987510) completed with conclusion `success` on SHA `b7a903aa4909ace7c5384c4b170a2ed9c1021a06`. Resource validation, checkpoint tests, save recovery, road routing, bus transit tests, editor import/script/GLB validation, gameplay smoke test, 3D visual audit and artifact upload all passed.
- No merge to `main`; no Android APK export or physical-device QA was performed.
- Scope note: the current UI creates a route from the placed bus stops in deterministic sorted order; manual stop reordering and player-editable fare/capacity controls are not implemented yet. The current capacity (40) and fare (3 coins) are defaults, and passenger demand is a lightweight population-based simulation rather than a household-level origin/destination model.
- **Next unfinished milestone:** rail blocks, signals, switches and station operations.

## M5 visual audit diagnostics — implementation pending CI
- Added deterministic 4-by-3 regional screenshot metrics and regression tests for missing, malformed, blank, undersized and varied captures.
- CI now runs the analyzer regression suite and preserves screenshot/JSON evidence.
- This is image-integrity and regional-variation QA, not semantic AI object recognition or autonomous source repair.
- Verify the new workflow on this branch before marking the diagnostics milestone complete.
- Full unattended screenshot-to-code-repair remains blocked on a configured vision-capable coding-agent runner; no paid API has been added.


## M3 rail operations — implementation in progress (2026-11-29)
- Added `scripts/rail_operations.gd` with deterministic undirected track-block IDs, occupancy ownership, red/green signal decisions, switch-route selection with safe fallback, and station dwell timing.
- Integrated block occupancy/signal state and five-second station dwell into `scripts/main.gd`; train routing now delegates to the rail operations module and accepts explicit switch-route selections through `rail_switch_routes`.
- Added `scripts/tests/test_rail_operations.gd` for opposing train block occupancy, signal states, switch selection/fallback and station dwell. Added the test to Godot CI.
- The visual-audit analyzer and regression tests were also added to this development branch to restore the full CI path after PR #7 exposed missing scripts on main.
- Implementation SHA: `665e0be5a7196039f70917f144d5d7c79fbcf9c4`. CI has not yet completed on this SHA; do not mark the rail milestone verified.
- Remaining rail scope: buildable/player-operable switch assets and UI, explicit signal visualization, station platform passenger operations, and multi-train timetable/scheduling. Existing 44 m train-spacing safeguard remains active. No Android APK/device QA performed.


## M3 rail passenger station service (2026-11-29 — CI verification pending)
- Added deterministic passenger exchange at station arrivals: passenger queues, capacity-limited boarding, alighting and fare accounting.
- Current baseline: 180 passengers per train, population-scaled station demand (3–12 per arrival), 25% alighting per stop and 2 coins per boarded passenger.
- Waiting queues and rail fare revenue are persisted in the city save. Train onboard passenger counts remain runtime state.
- Regression coverage includes normal boarding/fare accounting, capacity overflow with waiting queue retention, and invalid/negative input clamping.
- CI workflow now runs `scripts/tests/test_rail_passengers.gd`.
- This is a first-pass station service simulation, not yet a full origin/destination model. Player-operated switches, visible signals and timetable dispatch remain unfinished.


### M3 — Rail visual controls (2026-11-29)
- [x] Add visible 3D two-aspect red/green signal lenses to player-built rail tiles.
- [x] Add player-facing rail switch mode; tap a rail junction to cycle deterministic outgoing routes.
- [x] Persist player switch selections in city saves and restore them on load.
- [x] Add deterministic switch-cycle regression coverage; CI verification pending.


### M3 — Timetable and safe multi-train dispatch
- [x] Add deterministic 18-second headway staggering for the three train services.
- [x] Hold a train until its timetable countdown expires and its next track block is available to it.
- [x] Keep block occupancy ownership as the authority for opposing/same-block dispatch safety.
- [x] Add headless regression coverage for headway calculation, countdown behavior, occupied-block rejection, owner re-entry and free-block dispatch.
- [ ] Verify the integrated milestone with the full Godot 4.4.1 CI workflow before merging.


## M4 — SimCity-inspired city planning and control center (2026-11-29 — CI pending)
- Added a live City Control Center overview with treasury, population, housing, employment/joblessness, residential/commercial/industrial district counts, road/bus/rail network counts, utility coverage, transit coverage, happiness, income/upkeep and a city growth status.
- Added a player-adjustable city tax policy (5–20%, default 10%) to the management panel. Tax rate now scales tax income; rates above 10% reduce resident happiness while lower rates provide a small satisfaction bonus, creating a visible revenue-versus-growth trade-off.
- Tax policy is persisted in the existing city save payload and restored for existing/new saves with a safe 10% default. Existing save format remains backward compatible.
- The existing construction catalogue and placement modes remain intact; this is the first management layer, not a claim that all SimCity systems are complete.
- Implementation commits: `31d48f0` (dashboard/tax UI), `2b4e75f` (tax happiness and save-state UI restoration).
- CI verification and visual/mobile layout review are pending. Do not merge or mark verified until the Godot validation workflow passes.
- Next: add dedicated zoning demand/land-value feedback and service/transport overlays, then validate build placement, zoning and control-center usability on Android aspect ratios.


## M4/M5 — SimCity building progression and planning (2026-11-29 — verification pending)
- Added building inspection by tapping a placed structure, a visible operation-area ring, level details, upgrade action through three levels and demolition/refund action.
- Residential/commercial/industrial level 1–3 changes visual height and footprint scale, population/jobs capacity and business tax base. Older saves default missing building levels to 1.
- Added demand indicators for residential/commercial/industrial and average land-value calculation affected by road access, parks, utility/service scores and nearby industrial buildings.
- Added plot map modes for power, water, health and transit proximity. The current overlay is a distance-based planning aid and is not a claim of fully simulated service-network reach.
- Pending validation. Next: real network-connected service coverage, safe building relocation, and career progression that starts with a small empty/locked land parcel and unlocks new plots/building families through Tigress tasks.


## TIGER AVIATION & AEROSPACE INDUSTRY — A0 implementation in progress (2026-12-15)
- Approved hybrid architecture: curated passenger/cargo/military aircraft catalogue first; modular Aircraft Designer after core airport, flight and manufacturing systems.
- Repository audit found regional/international airport construction catalogue entries and a tested maritime navigation service, but no dedicated aircraft flight service or aircraft GLB catalogue integrated into gameplay.
- Added `scripts/aviation_catalog.gd` with nine aircraft definitions across passenger, cargo and military classes. Each entry has a distinct planned model path; runtime availability is based on actual ResourceLoader existence.
- Added `scripts/aviation_industry.gd` for factory class validation, metal/electronics/engine stock, production orders, deterministic work progression, completed aircraft inventory and save/load serialization.
- Added `scripts/tests/test_aviation_industry.gd` and wired it into `game-validation.yml`.
- Added `docs/TIGER_AVIATION_INDUSTRY.md` defining boundaries, phases and strict model/flight/Android acceptance gates.
- **Verification pending:** run the Godot 4.4.1 workflow on this feature branch. No aircraft GLBs, runway/taxiway infrastructure, flight simulation, airport UI or gameplay integration are claimed complete.
- Next: pass A0 regression CI, then audit/source licensed aircraft assets and implement airport infrastructure as the next vertical slice.

- Additional hardening: factory save loading now rejects unknown aircraft, factory/category mismatches, invalid order statuses, invalid work progress and negative/unknown inventory entries.
- CI observation: workflow run `49624027851` (run #22) was created for this feature branch but ended `cancelled`; it produced no job records, so no aviation test result is available. Subsequent final-head checks currently show no completed workflow run/status. Treat verification as pending, not passed.


## TIGRESS AI Mission Director — implementation in progress (2026-12-17)
- Created isolated feature branch `feature/tigress-mission-director` from `main`; no changes were made to `main`.
- Extracted a data-driven campaign into `scripts/tigress_mission_director.gd`: 50 unique missions across ten five-mission chapters, with objective predicates, live metric evaluation, per-mission dialogue, coin rewards and XP rewards.
- Integrated mission evaluation into `scripts/main.gd`. The HUD displays the chapter, mission, guidance and each objective's actual city metric. Claiming a mission re-evaluates every requirement against current simulation state; the button/UI cannot be trusted as proof of completion.
- Added `scripts/tests/test_tigress_mission_director.gd` and a Godot CI step covering 50 mission definitions, unique titles, bounds checks, objective failure/pass, multi-objective gates and the final mission.
- **Verification pending:** GitHub Actions run [50066018850](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50066018850) on commit `9c23b088364d1fa42e33f3660e3724fef4af8934`. Do not call this implementation verified until the full workflow finishes successfully and the TIGRESS regression step is confirmed passed.
- Not implemented/verified in this milestone: 3D TIGRESS character, rig/skeleton, facial expressions, animations, voice, citizen-agent simulation. Repository tree audit found no TIGRESS/character asset. Preserve the user's earlier character design; do not invent a replacement. Obtain the original reference image/model before matching its appearance.


### TIGRESS integration correction — 2026-12-17
- The first full workflow run [50066018850](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50066018850) correctly exposed a pre-existing GDScript compile defect in `scripts/main.gd`: an `else` branch called waterborne-motion variables outside the scope where they were declared (`base_height`, `hull_length`, `hull_beam`, `heading_yaw`). This prevented the main script from compiling and caused unrelated coastline/rail geometry test scripts that preload the main scene to fail.
- Removed the invalid out-of-scope branch; invalid ship nodes are simply skipped. Also improved TIGRESS metrics so residential/commercial/industrial/park variants and all road types contribute to the corresponding objective counts.
- Fix commit: `e58ea5ea9a5e00d4f464c80a4a747cb4260aaed6`. New full validation run [50066894920](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50066894920) is in progress. The prior run is failed, not passed; do not mark the milestone verified until the new run succeeds.


### Godot import-cache correction — 2026-12-17
- Validation run [50066894920](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50066894920) passed TIGRESS tests, the main-script parser-dependent coastline tests, and other transport regressions, but failed the building catalogue tests because the conditional project-import step was skipped when the resumable fingerprint checkpoint said all 479 assets were previously validated. The tests then reported that existing source GLBs such as `house_bungalow.glb` and `cargo_ship.glb` were not loadable in the clean runner checkout.
- Corrected CI to always run Godot's incremental `--editor --import` pass (Godot still reuses its imported-resource cache) and added these two source GLBs to the import-sidecar verification list. Also removed unescaped Markdown backticks from shell summary echo commands that caused harmless command-not-found warnings.
- CI wiring commit: `028853ba5b44ce4f7255f7f12d7ed9557fa3cfc3`. New validation run [50067551981](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50067551981) queued/pending.



## TIGRESS City Needs — implementation in progress (2026-12-17)
- Implemented deterministic, priority-ranked analysis of live city deficiencies in `scripts/tigress_city_needs.gd`. Current metrics cover utility coverage, happiness, healthcare, education, public safety, waste management, employment/jobs, transit, residential road access and operating budget.
- Integrated the top three actionable needs into the TIGRESS mission HUD. The analyzer avoids population-dependent warnings for an empty starting city and reports no urgent issues when the available metrics show a healthy city.
- Added a headless Godot regression test for healthy/deficient states, priority sorting, unique alert IDs, actionable recommendations and empty-city behavior; CI now runs it after the 50-mission campaign test.
- Source commits: `1c1614070400cb70a84c497e97b9bbc679495ef5`, `5fe1795bb13fc3795fdc65d63b1027036601e495`, `3e8cf7dec9589ac42c662053e4dd21d77387e218`, `c252578dfc058760ff82f69d899806f4d39021cd`.
- Validation run [50072137940](https://github.com/tigerchat001-web/TIGER-CITY-3D-ENGINE-/actions/runs/50072137940) is pending. Do not claim this analyzer is verified until CI completes successfully.
- User confirmed the uploaded image is the original TIGRESS design reference. Next character milestone is to build a reference-matched procedural 3D model in Godot, then implement skeleton/rig and Idle, Walk, Run, Talk and Mission Gesture animations. No replacement design is allowed.


## PR #10 — production remediation (2026-12-18; implementation in progress)
- Active branch: `feature/pr10-production-gap-remediation`; stacked on PR #9 head `feature/city-transport-defense-airport-integration`.
- Aviation catalogue paths repaired for 11 distinct aircraft; route flight lifecycle and central treasury settlement implemented in dedicated saveable services. Airport scene/aircraft 3D movement/UI and military airbase flight integration remain.
- Power/water/sewer and road-based service connectivity already use flood-fill network logic. Remaining utility work is capacity per connected component, outages, maintenance/recovery and consistent overlays.
- Rail block occupancy, signals, switches, dwell and timetable code already exists and is wired. Remaining work is safety edge cases, freight logistics and final visual proof.
- 76 building kinds exist; current registry has 41 unique non-empty model/scene paths, with 35 kinds still lacking dedicated model paths. A resource audit report script has been added; all catalogue entries remain unverified pending import and visual review.
- TIGRESS 3D rig/animation work is blocked until the approved canonical reference image is accessible. Do not invent a replacement design.
- Final validation policy: no intermediate test runs; one consolidated Godot 4.4.1 pass after implementation is complete, with only failed stages rerun if necessary. Android device testing must be reported separately from headless export.
