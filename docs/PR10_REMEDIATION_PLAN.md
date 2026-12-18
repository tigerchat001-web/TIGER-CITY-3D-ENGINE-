# PR #10 — Production gap remediation

## Purpose

This is a stacked remediation branch based on PR #9's exact head. It must close the known production gaps without replacing existing systems or merging into `main`. PR #9 remains the prerequisite integration layer.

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
- Add airport infrastructure prerequisites: runway, taxiway, apron/stands, terminal, hangar, fuel and control tower.
- Implement airport-to-airport route validation and aircraft states for taxi, takeoff, cruise, approach, landing and parking.
- Connect passenger/cargo demand, fares/contracts, fuel, maintenance, manufacturing inventory and military non-combat aviation to the central treasury.
- Persist aircraft, routes, factory orders and inventories in city saves. No aircraft may be shown as available until its dedicated model imports and loads.

### 3. Connected utility/service simulation
- [x] Existing code already performs flood-fill connectivity for power lines, water pipes and sewer lines, and road-connected coverage for health and transit. Do not replace this working foundation.
- [ ] Complete supply/demand capacity per connected component, transformer/pump throughput, outages, maintenance and recovery.
- [ ] Connect service buildings to road access and validate disconnected islands, loops, save/load and mobile performance.
- [ ] Ensure map overlays and service percentages use the same authoritative network calculation.

### 4. Rail operations
- [x] Existing code includes block occupancy, red/green signal decisions, switch routing, station dwell and timetable staggering; main.gd calls the block, switch, signal and dwell helpers.
- [ ] Audit and close remaining edge cases: opposing-direction conflicts, junction reservation/deadlock recovery, multi-train headway under save/load and derailment prevention.
- [ ] Implement freight origin/destination, cargo capacity, loading/unloading and treasury/industry settlement.
- [ ] Capture final visual evidence for track alignment, signals, switches, station stops and train spacing.

### 5. Catalogue-wide 3D asset audit
- Audit all 76 building catalogue entries, recording catalogue ID, intended model, source/license, scene/resource path, unique thumbnail and 3D preview.
- Identify duplicates, generic fallbacks, missing assets and failed imports; replace only confirmed unsuitable/missing assets.
- Implement resumable per-asset import checkpoints so a failed batch resumes from failed/pending items only.
- Never mark an item available until import, PackedScene/Node3D resource loading and visual inspection succeed.

### 6. Android production evidence
- Validate landscape layout, touch controls, startup, save/load, memory and frame pacing on Android.
- Export a debug APK and retain it as a workflow artifact. Release signing/AAB must be reported as blocked if signing credentials are unavailable.
- Physical-device testing must be reported as unavailable unless a real device test is actually performed; a headless build is not device QA.

### 7. CI execution gate
- PR #9's latest observed workflows were blocked with `action_required` and had no job records; they are not passing.
- Resolve repository Actions approval/authorization so workflows can execute. This is a repository/account permission gate, not a code defect; if the connected GitHub permissions cannot approve it, report the exact manual action required rather than pretending it was fixed.
- Final validation must run on the final PR #10 head SHA and report run IDs, conclusions, artifacts and screenshots.

## Required evidence ledger

For each item above, update the table below as work progresses. Allowed statuses: `not_started`, `implementing`, `blocked_external_dependency`, `implemented_unverified`, `verified`.

| Area | Status | Required evidence |
|---|---|---|
| TIGRESS rig and animation | blocked_external_dependency | Canonical reference image not present in current repo/library search; cannot create a matching character without the approved reference |
| Aviation catalogue and flight lifecycle | implemented_unverified | 11 distinct aircraft GLB paths, flight phase service, save/load and treasury settlement code; final import/runtime validation deferred |
| Utility capacity/outage simulation | implementing | Existing connected flood-fill coverage is present; capacity, outages and recovery remain |
| Rail edge cases and freight operations | implementing | Existing block/signal/switch/dwell/timetable code is wired; freight and adversarial safety validation remain |
| 76-entry asset catalogue | implementing | Registry has 76 entries but only 39 non-empty source paths and 37 unique paths; one university GLB is assigned three times; 76 registry entries are NOT_VERIFIED. Audit script added. |
| Android release readiness | not_started | APK artifact, landscape QA, device evidence or explicit external blocker |
| CI authorization | blocked_external_dependency | Successful workflow dispatch on final head SHA |

## Scope discipline

- Preserve PR #9's bus, port, military logistics, airport economy and central-treasury integration.
- All system revenue must credit the central treasury; valid operating and capital expenses must debit it. Avoid duplicate postings on save/load or repeated simulation ticks.
- Keep the current flat coastal world and existing save data compatible.
- Do not add mock aircraft, fake screenshots, placeholder GLBs, invented licenses or simulated CI success.
- Keep this PR draft until the final validation evidence is complete.
