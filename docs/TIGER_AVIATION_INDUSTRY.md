# TIGER AVIATION & AEROSPACE INDUSTRY

## Approved architecture

Use a hybrid progression: begin with a curated catalogue of passenger, cargo and military aircraft; add a modular Aircraft Designer after the airport, flight and manufacturing foundations are stable. This avoids blocking a playable first release on a complex free-form aircraft editor.

## Existing project integration points

- The current construction catalogue already contains regional and international airport building kinds.
- The project has a separate maritime catalogue and deterministic ship navigation/berth service, which are useful architectural precedents for aircraft operations.
- The city economy, save store, transport catalogue and Android Compatibility renderer are existing systems to preserve.
- The repository contains passenger, cargo and military aircraft GLBs with provenance, thumbnails and preview metadata. The catalogue now points to 11 existing aircraft assets; this is repository-presence evidence only, not Godot import/runtime proof.
- `aviation_flight_operations.gd` now provides a saveable airport-to-airport taxi/takeoff/cruise/approach/landing/taxi-in lifecycle with aircraft availability, passenger/cargo capacity and range checks.
- `city_economy_integration.gd` now stores flight-operation state with airport finance, debits operating costs at dispatch and credits flight revenue once on completion. Main-scene UI and world-geometry integration still need completion.

## System boundaries

1. aviation_catalog.gd: unique aircraft definitions, class, passenger/cargo capacity, range, speed, production workload and model path.
2. aviation_industry.gd: factory class, materials, production orders, progress, output inventory and save/load state.
3. Airport infrastructure: runways, taxiways, apron stands, terminals, cargo warehouses, hangars, fuel, control tower and safety systems.
4. Flight operations: airport-to-airport route graph, taxi/takeoff/cruise/approach/landing/parking states, fuel/range checks, schedule and aircraft persistence.
5. Airline and cargo economy: passenger demand, tickets, cargo contracts, airport fees, maintenance, fuel and factory sales.
6. Military aviation: airbase, transport, patrol, training and rescue roles, with non-combat logistics gameplay.
7. Aircraft Designer: modular fuselage, wing, engine and avionics choices with compatibility, mass, range, cost and performance validation.

## Aircraft catalogue baseline

- Passenger: regional turboprop, regional jet, single-aisle jet, widebody airliner.
- Cargo: regional cargo turboprop, heavy cargo jet.
- Military: transport aircraft, maritime patrol aircraft, trainer, fighter and attack helicopter (the flight-service API currently excludes military aircraft; integrate them through military logistics rather than civilian airline scheduling).
- Every aircraft has a unique model path. The path is not treated as an imported model until resource loading and visual QA pass.

## Manufacturing simulation

Factories require metal, electronics and engines. Each order validates factory class and stock before reserving materials. Production progress is deterministic and capacity-scaled. Completed orders add aircraft to factory inventory. Production orders, materials and inventory can be serialized for city saves.

## Delivery phases

- A0 — Catalogue and factory simulation foundation (implemented; runtime validation pending).
- A1 — Aircraft model provenance, GLB import validation, unique thumbnails and 3D previews (assets and metadata exist; import/visual audit pending).
- A2 — Airport infrastructure and placement/footprint/connection validation (catalogue assets exist; scene wiring and placement checks pending).
- A3 — Flight lifecycle service implemented; route-network graph, runway/taxiway scene integration and live aircraft movement pending.
- A4 — Treasury hooks and one-time flight settlement implemented; passenger/cargo demand, contracts, UI and full operational loop pending.
- A5 — Aircraft manufacturing buildings, supply chain and factory UI.
- A6 — Military airbases and non-combat aviation roles.
- A7 — Modular Aircraft Designer and advanced airline/industry management.

## Acceptance gates

- Each catalogue entry maps to a unique, licensed model asset and unique thumbnail; no generic placeholder counts as a real aircraft.
- Every model must import with Godot 4.4.1, instantiate as a valid 3D scene, and pass screenshot inspection before being marked available.
- Flight routes must use connected runway/taxiway/airport infrastructure; aircraft may not appear airborne before takeoff or land off-runway.
- Fuel, range, passenger/cargo capacity, factory materials, production, maintenance and save/load must be regression-tested.
- Keep the Android memory budget in view: LODs, texture compression, bounded active aircraft and asset streaming are required before large fleets.
- Do not merge to main until CI and visual evidence pass and the user explicitly approves the merge.
