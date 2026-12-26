extends RefCounted
## Cross-system economy and operations layer for transit, maritime trade, defence and aviation.
## State is dictionary-only so it can be persisted alongside the city save payload.
const BusTransit = preload("res://scripts/bus_transit.gd")
const Port = preload("res://scripts/port_operations.gd")
const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")
const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const AviationFlightOperations = preload("res://scripts/aviation_flight_operations.gd")

static func create_state(starting_treasury: int = 100000) -> Dictionary:
	return {
		"treasury": maxi(0, starting_treasury),
		"finance_ledger": [],
		"total_income": 0,
		"total_expenses": 0,
		"transit": {"buses": [], "routes": [], "fare_revenue": 0, "operating_cost": 0},
		"port": Port.create_state(),
		"trade": {"imports": 0, "exports": 0, "import_cost": 0, "export_revenue": 0, "stock": {}},
		"military": {"bases": [], "units": [], "aircraft": [], "personnel": 0, "fuel": 0, "spares": 0, "ammunition": 0, "budget": 0, "upkeep": 0},
		"airport": {"runways": 0, "taxiways": 0, "terminals": 0, "gates": 0, "staff": 0, "fuel": 0, "aircraft": [], "flights": [], "flight_ops": AviationFlightOperations.new().save_state(), "passengers": 0, "cargo": 0, "revenue": 0, "operating_cost": 0}
	}

static func sanitize_state(source: Variant) -> Dictionary:
	var state := create_state()
	if typeof(source) != TYPE_DICTIONARY:
		return state
	state.treasury = maxi(0, int(source.get("treasury", state.treasury)))
	state.finance_ledger = source.get("finance_ledger", []).duplicate(true) if source.get("finance_ledger", []) is Array else []
	state.total_income = maxi(0, int(source.get("total_income", 0)))
	state.total_expenses = maxi(0, int(source.get("total_expenses", 0)))
	for key in ["transit", "trade", "military", "airport"]:
		if typeof(source.get(key, {})) == TYPE_DICTIONARY:
			state[key] = source[key].duplicate(true)
	state.port = Port.sanitize_state(source.get("port", {}))
	for key in ["buses", "routes"]:
		if typeof(state.transit.get(key, [])) != TYPE_ARRAY:
			state.transit[key] = []
	for key in ["bases", "units", "aircraft"]:
		if typeof(state.military.get(key, [])) != TYPE_ARRAY:
			state.military[key] = []
	for key in ["aircraft", "flights"]:
		if typeof(state.airport.get(key, [])) != TYPE_ARRAY:
			state.airport[key] = []
	if typeof(state.airport.get("flight_ops", {})) != TYPE_DICTIONARY:
		state.airport.flight_ops = AviationFlightOperations.new().save_state()
	return state


static func post_transaction(source: Dictionary, system: String, category: String, income: int = 0, expense: int = 0) -> Dictionary:
	var state := sanitize_state(source)
	if system.strip_edges().is_empty() or category.strip_edges().is_empty() or income < 0 or expense < 0 or int(state.treasury) + income < expense:
		return state
	var before := int(state.treasury)
	state.treasury = before + income - expense
	state.total_income += income
	state.total_expenses += expense
	if income > 0:
		state.finance_ledger.append({"system": system, "category": category, "type": "income", "amount": income, "balance_after": before + income})
	if expense > 0:
		state.finance_ledger.append({"system": system, "category": category, "type": "expense", "amount": expense, "balance_after": before + income - expense})
	if state.finance_ledger.size() > 500:
		state.finance_ledger = state.finance_ledger.slice(state.finance_ledger.size() - 500)
	return state

static func get_finance_audit(source: Dictionary) -> Dictionary:
	var state := sanitize_state(source)
	return {"treasury": int(state.treasury), "total_income": int(state.total_income), "total_expenses": int(state.total_expenses), "ledger": state.finance_ledger.duplicate(true)}

static func add_bus(source: Dictionary, bus_id: String, capacity: int = 40, fare: int = 3, route_id: int = 0) -> Dictionary:
	var state := sanitize_state(source)
	if bus_id.strip_edges().is_empty() or capacity <= 0 or fare < 0:
		return state
	for bus in state.transit.buses:
		if str(bus.get("id", "")) == bus_id:
			return state
	state.transit.buses.append({"id": bus_id, "capacity": capacity, "fare": fare, "route_id": route_id, "passengers": 0, "revenue": 0, "operating_cost": 0, "active": true})
	return state

static func add_bus_route(source: Dictionary, route: Dictionary) -> Dictionary:
	var state := sanitize_state(source)
	if route.is_empty():
		return state
	for existing in state.transit.routes:
		if int(existing.get("id", -1)) == int(route.get("id", -2)):
			return state
	state.transit.routes.append(route.duplicate(true))
	return state

static func serve_bus(source: Dictionary, bus_id: String, waiting: int, alighting: int, minutes: int = 1) -> Dictionary:
	var state := sanitize_state(source)
	for i in state.transit.buses.size():
		var bus: Dictionary = state.transit.buses[i]
		if str(bus.id) != bus_id or not bool(bus.active):
			continue
		var route: Dictionary = {}
		for candidate in state.transit.routes:
			if int(candidate.get("id", -1)) == int(bus.get("route_id", -2)):
				route = candidate.duplicate(true)
				break
		if route.is_empty():
			return state
		route.capacity = int(bus.capacity)
		route.fare = int(bus.fare)
		route.passengers = int(bus.passengers)
		var service: Dictionary = BusTransit.serve_stop(route, waiting, alighting)
		var revenue := int(service.revenue)
		var cost := BusTransit.operating_cost(route, minutes)
		if int(state.treasury) + revenue < cost:
			return state
		bus.passengers = int(service.passengers)
		bus.revenue = int(bus.revenue) + revenue
		bus.operating_cost = int(bus.operating_cost) + cost
		state.transit.buses[i] = bus
		state.transit.fare_revenue += revenue
		state.transit.operating_cost += cost
		state = post_transaction(state, "bus_transit", "fares_and_operations", revenue, cost)
		return state
	return state

static func port_import(source: Dictionary, item: String, quantity: int, unit_cost: int) -> Dictionary:
	var state := sanitize_state(source)
	if item.strip_edges().is_empty() or quantity <= 0 or unit_cost < 0:
		return state
	var total := quantity * unit_cost
	if int(state.treasury) < total:
		return state
	state = post_transaction(state, "port_trade", "imports", 0, total)
	state.trade.imports += quantity
	state.trade.import_cost += total
	state.trade.stock[item] = int(state.trade.stock.get(item, 0)) + quantity
	return state

static func port_export(source: Dictionary, item: String, quantity: int, unit_price: int) -> Dictionary:
	var state := sanitize_state(source)
	if item.strip_edges().is_empty() or quantity <= 0 or unit_price < 0:
		return state
	var available := int(state.trade.stock.get(item, 0))
	if available < quantity:
		return state
	var total := quantity * unit_price
	state.trade.stock[item] = available - quantity
	state.trade.exports += quantity
	state.trade.export_revenue += total
	state = post_transaction(state, "port_trade", "exports", total, 0)
	return state

static func add_military_base(source: Dictionary, base_id: String, port_facilities: Array[String] = []) -> Dictionary:
	var state := sanitize_state(source)
	if base_id.strip_edges().is_empty():
		return state
	for base in state.military.bases:
		if str(base.id) == base_id:
			return state
	var facilities: Array[String] = []
	for facility in port_facilities:
		if facility in ["coast_guard", "tugboat_depot", "marina", "shipyard"]:
			facilities.append(facility)
	state.military.bases.append({"id": base_id, "facilities": facilities, "budget": 0, "units": [], "aircraft": []})
	return state

static func enlist_military_asset(source: Dictionary, base_id: String, asset_kind: String, personnel: int, fuel: int, spares: int, ammunition: int, purchase_cost: int) -> Dictionary:
	var state := sanitize_state(source)
	if personnel < 0 or fuel < 0 or spares < 0 or ammunition < 0 or purchase_cost < 0 or int(state.treasury) < purchase_cost:
		return state
	var entry := MilitaryCatalog.get_entry(asset_kind)
	var is_aircraft := false
	if entry.is_empty():
		entry = AviationCatalog.get_entry(asset_kind)
		is_aircraft = not entry.is_empty() and str(entry.category) == "military"
	if entry.is_empty() or (not is_aircraft and not asset_kind.begins_with("military_")):
		return state
	var base_index := -1
	for i in state.military.bases.size():
		if str(state.military.bases[i].id) == base_id:
			base_index = i
			break
	if base_index < 0:
		return state
	state = post_transaction(state, "military", "asset_procurement", 0, purchase_cost)
	state.military.personnel += personnel
	state.military.fuel += fuel
	state.military.spares += spares
	state.military.ammunition += ammunition
	var record := {"kind": asset_kind, "personnel": personnel, "fuel": fuel, "spares": spares, "ammunition": ammunition, "purchase_cost": purchase_cost, "base_id": base_id}
	if is_aircraft:
		state.military.aircraft.append(record)
		state.military.bases[base_index].aircraft.append(asset_kind)
	else:
		state.military.units.append(record)
		state.military.bases[base_index].units.append(asset_kind)
	return state

static func set_military_budget(source: Dictionary, amount: int) -> Dictionary:
	var state := sanitize_state(source)
	if amount < 0 or int(state.treasury) < amount:
		return state
	state = post_transaction(state, "military", "budget_allocation", 0, amount)
	state.military.budget += amount
	return state

static func consume_military_supply(source: Dictionary, fuel: int, spares: int, ammunition: int, personnel: int, upkeep: int) -> Dictionary:
	var state := sanitize_state(source)
	if min(fuel, spares, ammunition, personnel, upkeep) < 0:
		return state
	if int(state.military.fuel) < fuel or int(state.military.spares) < spares or int(state.military.ammunition) < ammunition or int(state.military.personnel) < personnel:
		return state
	var covered := mini(int(state.military.budget), upkeep)
	if int(state.treasury) < maxi(0, upkeep - covered):
		return state
	state.military.fuel -= fuel
	state.military.spares -= spares
	state.military.ammunition -= ammunition
	state.military.personnel -= personnel
	state.military.budget -= covered
	state.military.upkeep += upkeep
	state = post_transaction(state, "military", "personnel_and_upkeep", 0, maxi(0, upkeep - covered))
	return state

static func add_airport_infrastructure(source: Dictionary, runways: int, taxiways: int, terminals: int, gates: int, staff: int, fuel: int) -> Dictionary:
	var state := sanitize_state(source)
	if min(runways, taxiways, terminals, gates, staff, fuel) < 0:
		return state
	state.airport.runways += runways
	state.airport.taxiways += taxiways
	state.airport.terminals += terminals
	state.airport.gates += gates
	state.airport.staff += staff
	state.airport.fuel += fuel
	return state

static func register_aircraft(source: Dictionary, aircraft_kind: String, count: int = 1, military: bool = false) -> Dictionary:
	var state := sanitize_state(source)
	if count <= 0:
		return state
	var entry := AviationCatalog.get_entry(aircraft_kind)
	if entry.is_empty() or (military and str(entry.category) != "military") or (not military and str(entry.category) == "military"):
		return state
	var found := false
	for aircraft in state.airport.aircraft:
		if str(aircraft.kind) == aircraft_kind and bool(aircraft.military) == military:
			aircraft.count = int(aircraft.count) + count
			found = true
			break
	if not found:
		state.airport.aircraft.append({"kind": aircraft_kind, "count": count, "military": military})
	return state

static func schedule_flight(source: Dictionary, aircraft_kind: String, passengers: int, cargo: int, fuel_required: int, ticket_price: int, cargo_price: int, operating_cost: int) -> Dictionary:
	var state := sanitize_state(source)
	if state.airport.runways < 1 or state.airport.taxiways < 1 or state.airport.terminals < 1 or state.airport.gates < 1 or state.airport.staff < 1:
		return state
	if passengers < 0 or cargo < 0 or fuel_required < 0 or ticket_price < 0 or cargo_price < 0 or operating_cost < 0 or int(state.airport.fuel) < fuel_required:
		return state
	var aircraft_count := 0
	var capacity := 0
	for aircraft in state.airport.aircraft:
		if str(aircraft.kind) == aircraft_kind and not bool(aircraft.military):
			aircraft_count = int(aircraft.count)
			capacity = int(AviationCatalog.get_entry(aircraft_kind).get("capacity", 0))
			break
	if aircraft_count <= 0 or passengers > capacity or int(state.airport.gates) <= state.airport.flights.size():
		return state
	var revenue := passengers * ticket_price + cargo * cargo_price
	var net := revenue - operating_cost
	if int(state.treasury) + revenue < operating_cost:
		return state
	state.airport.fuel -= fuel_required
	state.airport.passengers += passengers
	state.airport.cargo += cargo
	state.airport.revenue += revenue
	state.airport.operating_cost += operating_cost
	state.airport.flights.append({"aircraft": aircraft_kind, "passengers": passengers, "cargo": cargo, "revenue": revenue, "cost": operating_cost})
	state = post_transaction(state, "airport", "flight_operations", revenue, operating_cost)
	return state

static func airport_register(source: Dictionary, airport_id: String, runways: int, taxiways: int, gates: int, terminal: bool = true) -> Dictionary:
	var state := sanitize_state(source)
	var ops := AviationFlightOperations.new()
	if not ops.load_state(state.airport.flight_ops) or not ops.register_airport(airport_id, runways, taxiways, gates, terminal):
		return state
	state.airport.flight_ops = ops.save_state()
	state.airport.runways += runways
	state.airport.taxiways += taxiways
	state.airport.gates += gates
	if terminal:
		state.airport.terminals += 1
	return state

static func airport_register_aircraft(source: Dictionary, aircraft_id: String, aircraft_kind: String, home_airport: String) -> Dictionary:
	var state := sanitize_state(source)
	var ops := AviationFlightOperations.new()
	if not ops.load_state(state.airport.flight_ops) or not ops.register_aircraft(aircraft_id, aircraft_kind, home_airport):
		return state
	state.airport.flight_ops = ops.save_state()
	return register_aircraft(state, aircraft_kind, 1, false)

static func airport_schedule_route(source: Dictionary, flight_id: String, aircraft_id: String, origin: String, destination: String, passengers: int, cargo_units: int, distance_km: float, fuel_required: int, ticket_price: int, cargo_price: int, operating_cost: int) -> Dictionary:
	var state := sanitize_state(source)
	if min(fuel_required, ticket_price, cargo_price, operating_cost) < 0 or int(state.airport.fuel) < fuel_required:
		return state
	var revenue := passengers * ticket_price + cargo_units * cargo_price
	if int(state.treasury) + revenue < operating_cost:
		return state
	var ops := AviationFlightOperations.new()
	if not ops.load_state(state.airport.flight_ops) or not ops.schedule_route(flight_id, aircraft_id, origin, destination, passengers, cargo_units, distance_km):
		return state
	var flight: Dictionary = ops.flights[flight_id]
	flight.economics = {"revenue": revenue, "operating_cost": operating_cost, "fuel_required": fuel_required, "revenue_paid": false}
	ops.flights[flight_id] = flight
	state.airport.flight_ops = ops.save_state()
	state.airport.fuel -= fuel_required
	state.airport.operating_cost += operating_cost
	state.airport.flights.append({"id": flight_id, "aircraft_id": aircraft_id, "origin": origin, "destination": destination, "passengers": passengers, "cargo": cargo_units, "state": "taxi_out"})
	state = post_transaction(state, "airport", "flight_dispatch_and_fuel", 0, operating_cost)
	return state

static func advance_airport_flights(source: Dictionary, delta: float) -> Dictionary:
	var state := sanitize_state(source)
	var ops := AviationFlightOperations.new()
	if not ops.load_state(state.airport.flight_ops):
		return state
	var previous_states: Dictionary = {}
	for flight_id in ops.flights:
		previous_states[flight_id] = str(ops.flights[flight_id].get("state", ""))
	ops.advance(delta)
	for flight_id in ops.flights:
		var flight: Dictionary = ops.flights[flight_id]
		var economics: Dictionary = flight.get("economics", {})
		for summary_index in state.airport.flights.size():
			if str(state.airport.flights[summary_index].get("id", "")) == str(flight_id):
				state.airport.flights[summary_index].state = str(flight.get("state", ""))
		if str(flight.get("state", "")) == "complete" and str(previous_states.get(flight_id, "")) != "complete" and not bool(economics.get("revenue_paid", false)):
			var revenue := maxi(0, int(economics.get("revenue", 0)))
			economics.revenue_paid = true
			flight.economics = economics
			ops.flights[flight_id] = flight
			state = post_transaction(state, "airport", "completed_flight_revenue", revenue, 0)
			state.airport.revenue += revenue
			state.airport.passengers += int(flight.get("passengers", 0))
			state.airport.cargo += int(flight.get("cargo", 0))
	state.airport.flight_ops = ops.save_state()
	return state

static func military_catalogue_entries() -> Array:
	var result := MilitaryCatalog.entries()
	for aircraft in AviationCatalog.entries_for_category("military"):
		result.append({"kind": aircraft.kind, "name": aircraft.name, "role": "Military aircraft • " + str(aircraft.category), "model": aircraft.model, "level": 8, "cost": 0, "category": "military_aircraft"})
	for ship in ShipCatalog.entries():
		if str(ship.get("class", "")) in ["patrol", "coast_guard", "military", "warship"]:
			result.append({"kind": ship.kind, "name": ship.name, "role": "Military maritime vessel", "model": ship.model, "level": int(ship.level), "cost": int(ship.cost), "category": "military_vessel"})
	return result

static func advance_port_operations(source: Dictionary, delta: float) -> Dictionary:
	var state := sanitize_state(source)
	var before_cargo := int(state.port.cargo_revenue)
	var before_passenger := int(state.port.passenger_revenue)
	state.port = Port.advance(state.port, delta)
	var earned := int(state.port.cargo_revenue) - before_cargo + int(state.port.passenger_revenue) - before_passenger
	state = post_transaction(state, "port", "cargo_and_passenger_operations", earned, 0)
	return state

static func military_port_catalogue_entries() -> Array:
	return [
		{"kind": "military_coast_guard_station", "name": "Coast Guard Station", "role": "Military maritime facility", "category": "military_port_facility"},
		{"kind": "military_naval_shipyard", "name": "Naval Shipyard", "role": "Military vessel maintenance facility", "category": "military_port_facility"},
		{"kind": "military_tugboat_depot", "name": "Naval Tugboat Depot", "role": "Harbor support facility", "category": "military_port_facility"},
		{"kind": "military_marina", "name": "Naval Patrol Marina", "role": "Patrol craft berth facility", "category": "military_port_facility"}
	]

static func get_financial_summary(source: Dictionary) -> Dictionary:
	var state := sanitize_state(source)
	return {
		"treasury": int(state.treasury),
		"total_income": int(state.total_income),
		"total_expenses": int(state.total_expenses),
		"bus_fares": int(state.transit.fare_revenue),
		"bus_costs": int(state.transit.operating_cost),
		"port_cargo_revenue": int(state.port.cargo_revenue),
		"port_passenger_revenue": int(state.port.passenger_revenue),
		"trade_exports": int(state.trade.export_revenue),
		"trade_import_cost": int(state.trade.import_cost),
		"airport_revenue": int(state.airport.revenue),
		"airport_costs": int(state.airport.operating_cost),
		"military_budget": int(state.military.budget),
		"military_upkeep": int(state.military.upkeep)
	}
