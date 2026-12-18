extends SceneTree

const Integration = preload("res://scripts/city_economy_integration.gd")
const BusTransit = preload("res://scripts/bus_transit.gd")

var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("CITY SYSTEM INTEGRATION FAILED: " + message)

func _run() -> void:
	var state := Integration.create_state(100000)
	_test_multi_bus_treasury(state)
	_test_port_trade_and_treasury(state)
	_test_military_base_supply_and_aircraft(state)
	_test_airport_end_to_end(state)
	_test_airport_route_lifecycle(state)
	_test_catalogue_and_save_round_trip(state)
	_test_central_treasury_ledger(state)
	if _failed:
		push_error("CITY_SYSTEM_INTEGRATION_TESTS: FAIL")
	else:
		print("CITY_SYSTEM_INTEGRATION_TESTS: PASS")
	quit(1 if _failed else 0)

func _test_multi_bus_treasury(source: Dictionary) -> void:
	var state := source.duplicate(true)
	var route_a := BusTransit.create_route(1, ["A1", "A2"], ["0:0", "1:0"], 40, 3)
	var route_b := BusTransit.create_route(2, ["B1", "B2", "B3"], ["2:0", "3:0", "4:0"], 25, 5)
	state = Integration.add_bus_route(state, route_a)
	state = Integration.add_bus_route(state, route_b)
	state = Integration.add_bus(state, "BUS-001", 40, 3, 1)
	state = Integration.add_bus(state, "BUS-002", 25, 5, 2)
	state = Integration.add_bus(state, "BUS-003", 30, 4, 1)
	_expect(state.transit.buses.size() == 3, "three buses must be individually tracked")
	_expect(state.transit.routes.size() == 2, "multiple routes must coexist")
	var before := int(state.treasury)
	state = Integration.serve_bus(state, "BUS-001", 10, 0, 2)
	state = Integration.serve_bus(state, "BUS-002", 8, 0, 2)
	_expect(int(state.transit.fare_revenue) == 70, "fares must be calculated per bus and route (30 + 40)")
	_expect(int(state.transit.operating_cost) == 72, "each active bus must accrue its own two-minute operating cost")
	_expect(int(state.treasury) == before - 2, "bus fares and operating expenses must post to the same treasury")
	_expect(int(state.transit.buses[0].revenue) == 30 and int(state.transit.buses[1].revenue) == 40, "each bus must retain its own lifetime revenue")

func _test_port_trade_and_treasury(source: Dictionary) -> void:
	var state := source.duplicate(true)
	state.port = Integration.Port.add_facility(state.port, "cargo-terminal", "container_terminal")
	state.port = Integration.Port.add_berth(state.port, "cargo-berth", "cargo")
	state.port = Integration.Port.dock_vessel(state.port, "cargo-vessel", "cargo", "cargo-berth", 60)
	var before := int(state.treasury)
	state = Integration.advance_port_operations(state, 8.0)
	_expect(int(state.port.cargo_revenue) == 300, "cargo vessel unloading must create port cargo revenue")
	_expect(int(state.treasury) == before + 300, "port cargo revenue must be posted into the city treasury")
	state = Integration.port_import(state, "metal", 20, 10)
	_expect(int(state.trade.stock.metal) == 20 and int(state.treasury) == before + 100, "imports must consume treasury and add usable stock")
	state = Integration.port_export(state, "metal", 5, 30)
	_expect(int(state.trade.stock.metal) == 15 and int(state.treasury) == before + 250, "exports must consume stock and credit treasury")
	var unchanged := Integration.port_export(state, "metal", 99, 30)
	_expect(int(unchanged.treasury) == int(state.treasury), "export cannot sell stock that is not available")

func _test_military_base_supply_and_aircraft(source: Dictionary) -> void:
	var state := source.duplicate(true)
	state = Integration.add_military_base(state, "BASE-01", ["coast_guard", "shipyard"])
	state = Integration.enlist_military_asset(state, "BASE-01", "military_m1a2", 4, 100, 20, 80, 18000)
	state = Integration.enlist_military_asset(state, "BASE-01", "aircraft_military_transport", 6, 200, 30, 0, 25000)
	_expect(state.military.units.size() == 1, "military ground vehicle must be assigned to its base")
	_expect(state.military.aircraft.size() == 1, "military aircraft must be enlisted through the military asset system")
	_expect(state.military.personnel == 10 and state.military.fuel == 300, "personnel and fuel requirements must aggregate")
	state = Integration.set_military_budget(state, 5000)
	state = Integration.consume_military_supply(state, 50, 5, 10, 2, 1200)
	_expect(state.military.fuel == 250 and state.military.spares == 45 and state.military.ammunition == 70, "military operations must consume actual supplies")
	_expect(state.military.personnel == 8 and state.military.upkeep == 1200, "military staffing and upkeep must be tracked")
	_expect(state.military.budget == 3800, "military budget must fund upkeep before city treasury")
	_expect(state.military.bases[0].facilities.size() == 2, "military naval port facilities must be associated with the base")
	var rejected := Integration.consume_military_supply(state, 99999, 0, 0, 0, 0)
	_expect(rejected.military.fuel == state.military.fuel, "insufficient fuel must reject an operation without partial mutation")

func _test_airport_end_to_end(source: Dictionary) -> void:
	var state := source.duplicate(true)
	state = Integration.add_airport_infrastructure(state, 1, 2, 1, 2, 12, 5000)
	state = Integration.register_aircraft(state, "aircraft_passenger_regional_jet", 2, false)
	var rejected := Integration.schedule_flight(state, "aircraft_passenger_regional_jet", 101, 0, 100, 10, 0, 200)
	_expect(rejected.airport.flights.is_empty(), "flight must reject passengers above aircraft capacity")
	state = Integration.schedule_flight(state, "aircraft_passenger_regional_jet", 100, 5, 500, 10, 4, 200)
	_expect(state.airport.flights.size() == 1, "airport must schedule a flight only after infrastructure and aircraft are available")
	_expect(state.airport.passengers == 100 and state.airport.cargo == 5, "airport must account for passenger and cargo throughput")
	_expect(state.airport.fuel == 4500, "flight must consume aviation fuel")
	_expect(state.airport.revenue == 1020 and state.airport.operating_cost == 200, "airport revenue and costs must be itemized")
	_expect(state.treasury == source.treasury + 820, "airport net operating income must post to city treasury")
	var no_gate := Integration.add_airport_infrastructure(source, 1, 1, 1, 0, 4, 100)
	no_gate = Integration.register_aircraft(no_gate, "aircraft_passenger_turboprop", 1)
	no_gate = Integration.schedule_flight(no_gate, "aircraft_passenger_turboprop", 20, 0, 10, 10, 0, 1)
	_expect(no_gate.airport.flights.is_empty(), "airport cannot operate flights without gates")

func _test_airport_route_lifecycle(source: Dictionary) -> void:
	var state := source.duplicate(true)
	state = Integration.add_airport_infrastructure(state, 2, 3, 2, 4, 20, 500)
	state = Integration.airport_register(state, "DAR", 1, 2, 2, true)
	state = Integration.airport_register(state, "MWZ", 1, 1, 2, true)
	state = Integration.airport_register_aircraft(state, "AIR-001", "aircraft_passenger_turboprop", "DAR")
	var before := int(state.treasury)
	state = Integration.airport_schedule_route(state, "FLIGHT-001", "AIR-001", "DAR", "MWZ", 60, 2, 1200.0, 100, 10, 5, 200)
	_expect(state.airport.flights.size() == 1, "route-based flight must be recorded against the central airport state")
	_expect(int(state.treasury) == before - 200 and int(state.airport.fuel) == 400, "dispatch must debit operating costs and consume fuel")
	if state.airport.flights.size() == 1:
		state = Integration.advance_airport_flights(state, 66.0)
		_expect(str(state.airport.flights[0].get("state", "")) == "complete", "flight must progress through taxi, takeoff, cruise, approach, landing and taxi-in")
		_expect(int(state.treasury) == before + 410, "completed route must credit passenger and cargo revenue exactly once")
		state = Integration.advance_airport_flights(state, 120.0)
		_expect(int(state.treasury) == before + 410, "subsequent ticks must not double-credit completed flight revenue")
		var restored := Integration.sanitize_state(state)
		_expect(restored.airport.flight_ops.flights.has("FLIGHT-001"), "flight operations must survive finance-state save/load sanitization")

func _test_catalogue_and_save_round_trip(source: Dictionary) -> void:
	var catalogue := Integration.military_catalogue_entries()
	var military_aircraft := 0
	var military_vessels := 0
	var frigate_registered := false
	for entry in catalogue:
		if str(entry.get("category", "")) == "military_aircraft":
			military_aircraft += 1
		if str(entry.get("category", "")) == "military_vessel":
			military_vessels += 1
			if str(entry.get("kind", "")) == "ship_military_frigate":
				frigate_registered = str(entry.get("model", "")) == "assets/models/military/naval/military_frigate_type_054a.glb"
	_expect(military_aircraft == 5, "all five registered military aircraft must appear in the military catalogue")
	_expect(military_vessels == 1 and frigate_registered, "military frigate must appear in the unified military maritime catalogue")
	_expect(Integration.military_port_catalogue_entries().size() == 4, "military catalogue must expose coast guard, naval shipyard, tugboat depot and patrol marina facilities")
	var state := source.duplicate(true)
	state = Integration.add_bus(state, "SAVE-BUS", 35, 4, 0)
	state = Integration.add_military_base(state, "SAVE-BASE", ["coast_guard"])
	var restored := Integration.sanitize_state(state)
	_expect(restored.transit.buses.size() == 1 and restored.military.bases.size() == 1, "unified systems state must survive save/load sanitization")

func _test_central_treasury_ledger(source: Dictionary) -> void:
	var state := Integration.create_state(1000)
	state = Integration.post_transaction(state, "test_system", "sales", 500, 0)
	_expect(state.treasury == 1500, "every system income must be credited to the central treasury")
	state = Integration.post_transaction(state, "test_system", "maintenance", 0, 300)
	_expect(state.treasury == 1200, "approved system expenses must debit the central treasury")
	_expect(state.total_income == 500 and state.total_expenses == 300, "central finance totals must retain gross income and expenses")
	_expect(state.finance_ledger.size() == 2, "every income and expense must create an auditable ledger entry")
	var blocked := Integration.post_transaction(state, "test_system", "overspend", 0, 99999)
	_expect(blocked.treasury == state.treasury, "expenses above available treasury must be rejected")
	var audit := Integration.get_finance_audit(state)
	_expect(audit.ledger.size() == 2 and audit.treasury == 1200, "finance audit must expose central balance and transaction history")
