extends RefCounted
## Saveable passenger/cargo flight lifecycle. Uses real catalogue resources only.
const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const STATES := ["parked", "taxi_out", "takeoff", "cruise", "approach", "landing", "taxi_in", "complete"]
const CARGO_UNIT_PRICES := {
	"food": 8,
	"electronics": 24,
	"vehicle_parts": 32,
	"aircraft_parts": 55,
	"metal": 14,
	"bricks": 5,
	"fuel": 10
}

var airports: Dictionary = {}
var aircraft: Dictionary = {}
var flights: Dictionary = {}
var next_flight_number := 1

func register_airport(airport_id: String, runway_count: int, taxiway_count: int, gate_count: int, terminal: bool = true) -> bool:
	if airport_id.strip_edges().is_empty() or runway_count <= 0 or taxiway_count <= 0 or gate_count <= 0:
		return false
	if airports.has(airport_id):
		return false
	airports[airport_id] = {"runways": runway_count, "taxiways": taxiway_count, "gates": gate_count, "terminal": terminal}
	return true

func register_aircraft(aircraft_id: String, aircraft_kind: String, home_airport: String) -> bool:
	if aircraft_id.strip_edges().is_empty() or aircraft.has(aircraft_id) or not airports.has(home_airport):
		return false
	var entry := AviationCatalog.get_entry(aircraft_kind)
	if entry.is_empty() or str(entry.category) == "military" or not AviationCatalog.model_is_available(aircraft_kind):
		return false
	aircraft[aircraft_id] = {"kind": aircraft_kind, "airport": home_airport, "state": "parked", "flight_id": ""}
	return true

func schedule_route(flight_id: String, aircraft_id: String, origin: String, destination: String, passengers: int, cargo_units: int, distance_km: float = 0.0) -> bool:
	if flight_id.strip_edges().is_empty() or flights.has(flight_id) or not aircraft.has(aircraft_id):
		return false
	if origin == destination or not airports.has(origin) or not airports.has(destination):
		return false
	var plane: Dictionary = aircraft[aircraft_id]
	if str(plane.state) != "parked" or str(plane.airport) != origin:
		return false
	var entry := AviationCatalog.get_entry(str(plane.kind))
	if entry.is_empty() or not AviationCatalog.model_is_available(str(plane.kind)):
		return false
	if passengers < 0 or cargo_units < 0 or distance_km < 0.0 or passengers > int(entry.capacity) or cargo_units > int(entry.get("cargo_capacity", 0)) or (distance_km > 0.0 and distance_km > float(entry.range_km)):
		return false
	# Reserve capacity at both ends before dispatch. A destination with no
	# available runway/gate slot must not accept another inbound flight.
	var active_origin := 0
	var active_destination := 0
	for flight in flights.values():
		if str(flight.state) in ["complete", "cancelled"]:
			continue
		if str(flight.origin) == origin:
			active_origin += 1
		if str(flight.destination) == destination:
			active_destination += 1
	var origin_capacity := int(airports[origin].runways) * int(airports[origin].gates)
	var destination_capacity := int(airports[destination].runways) * int(airports[destination].gates)
	if active_origin >= origin_capacity or active_destination >= destination_capacity:
		return false
	var cruise_seconds := 30.0
	if distance_km > 0.0:
		cruise_seconds = maxf(30.0, distance_km / maxf(1.0, float(entry.speed_kmh)) * 3600.0)
	flights[flight_id] = {
		"aircraft_id": aircraft_id, "aircraft_kind": plane.kind,
		"origin": origin, "destination": destination,
		"passengers": passengers, "cargo": cargo_units, "distance_km": distance_km,
		"state": "taxi_out", "state_elapsed": 0.0,
		"state_durations": {"taxi_out": 8.0, "takeoff": 6.0, "cruise": cruise_seconds, "approach": 8.0, "landing": 6.0, "taxi_in": 8.0}
	}
	plane.state = "taxi_out"
	plane.flight_id = flight_id
	aircraft[aircraft_id] = plane
	return true

func advance(delta: float) -> void:
	if delta <= 0.0:
		return
	for flight_id in flights.keys():
		var flight: Dictionary = flights[flight_id]
		if str(flight.state) in ["complete", "cancelled"]:
			continue
		flight.state_elapsed = float(flight.state_elapsed) + delta
		while str(flight.state) not in ["complete", "cancelled"]:
			var duration := float(flight.state_durations.get(str(flight.state), 0.0))
			if duration <= 0.0 or float(flight.state_elapsed) < duration:
				break
			flight.state_elapsed -= duration
			var index := STATES.find(str(flight.state))
			if index >= 0 and index < STATES.size() - 1:
				flight.state = STATES[index + 1]
			if str(flight.state) == "complete":
				var plane: Dictionary = aircraft.get(str(flight.aircraft_id), {})
				if not plane.is_empty():
					plane.state = "parked"
					plane.airport = flight.destination
					plane.flight_id = ""
					aircraft[str(flight.aircraft_id)] = plane
		flights[flight_id] = flight

func get_flight(flight_id: String) -> Dictionary:
	return flights.get(flight_id, {}).duplicate(true)

func save_state() -> Dictionary:
	return {"airports": airports.duplicate(true), "aircraft": aircraft.duplicate(true), "flights": flights.duplicate(true), "next_flight_number": next_flight_number}

func load_state(data: Dictionary) -> bool:
	for key in ["airports", "aircraft", "flights"]:
		if typeof(data.get(key, null)) != TYPE_DICTIONARY:
			return false
	var candidate_airports: Dictionary = data.airports.duplicate(true)
	var candidate_aircraft: Dictionary = data.aircraft.duplicate(true)
	var candidate_flights: Dictionary = data.flights.duplicate(true)
	for airport_id in candidate_airports:
		var airport: Dictionary = candidate_airports[airport_id]
		if str(airport_id).is_empty() or int(airport.get("runways", 0)) <= 0 or int(airport.get("taxiways", 0)) <= 0 or int(airport.get("gates", 0)) <= 0:
			return false
	for aircraft_id in candidate_aircraft:
		var plane: Dictionary = candidate_aircraft[aircraft_id]
		if not candidate_airports.has(str(plane.get("airport", ""))) or AviationCatalog.get_entry(str(plane.get("kind", ""))).is_empty():
			return false
		if not STATES.has(str(plane.get("state", ""))):
			return false
	for flight_id in candidate_flights:
		var flight: Dictionary = candidate_flights[flight_id]
		if not candidate_aircraft.has(str(flight.get("aircraft_id", ""))) or not candidate_airports.has(str(flight.get("origin", ""))) or not candidate_airports.has(str(flight.get("destination", ""))):
			return false
		if not (STATES.has(str(flight.get("state", ""))) or str(flight.state) in ["complete", "cancelled"]):
			return false
	airports = candidate_airports
	aircraft = candidate_aircraft
	flights = candidate_flights
	next_flight_number = maxi(1, int(data.get("next_flight_number", 1)))
	return true


func collect_completed_flight_receipts() -> Array[Dictionary]:
	var receipts: Array[Dictionary] = []
	for flight_id in flights.keys():
		var flight: Dictionary = flights[flight_id]
		if str(flight.get("state", "")) != "complete" or bool(flight.get("treasury_settled", false)):
			continue
		var passenger_receipts := maxi(0, int(flight.get("passengers", 0))) * 12
		var cargo_resource := str(flight.get("cargo_resource", ""))
		# Legacy/test flights without a resource retain the historical flat tariff.
		# Player-dispatched cargo uses the same market prices as rail freight.
		var cargo_unit_price := int(CARGO_UNIT_PRICES.get(cargo_resource, 25))
		var cargo_receipts := maxi(0, int(flight.get("cargo", 0))) * cargo_unit_price
		var revenue := passenger_receipts + cargo_receipts
		flight["treasury_settled"] = true
		flights[flight_id] = flight
		receipts.append({"flight_id": str(flight_id), "revenue": revenue})
	return receipts
