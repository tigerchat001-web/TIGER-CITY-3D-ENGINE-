extends SceneTree

const FlightOperations = preload("res://scripts/aviation_flight_operations.gd")

var _failures := 0

func _expect(condition: bool, message: String = "assertion failed") -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _initialize() -> void:
	var ops := FlightOperations.new()
	_expect(ops.register_airport("DAR", 2, 2, 4))
	_expect(ops.register_airport("MWZ", 1, 1, 2))
	_expect(not ops.register_airport("DAR", 1, 1, 1))
	_expect(not ops.register_airport("BAD", 0, 1, 1))
	_expect(ops.register_aircraft("plane-01", "aircraft_passenger_turboprop", "DAR"))
	_expect(not ops.register_aircraft("plane-01", "aircraft_passenger_turboprop", "DAR"))
	_expect(not ops.schedule_route("bad-origin", "plane-01", "XXX", "MWZ", 10, 0))
	_expect(not ops.schedule_route("bad-range", "plane-01", "DAR", "MWZ", 10, 0, 1501.0))
	_expect(ops.schedule_route("flight-01", "plane-01", "DAR", "MWZ", 60, 2, 1.0))
	_expect(not ops.schedule_route("flight-02", "plane-01", "DAR", "MWZ", 10, 0))
	# MWZ has one runway and two gates: its inbound capacity is two flights.
	_expect(ops.register_aircraft("plane-02", "aircraft_passenger_turboprop", "DAR"))
	_expect(ops.register_aircraft("plane-03", "aircraft_passenger_turboprop", "DAR"))
	_expect(ops.schedule_route("flight-02", "plane-02", "DAR", "MWZ", 20, 0, 1.0))
	_expect(not ops.schedule_route("flight-03", "plane-03", "DAR", "MWZ", 20, 0, 1.0))
	ops.advance(8.0)
	_expect(str(ops.get_flight("flight-01").state) == "takeoff", "taxi-out phase must transition to takeoff")
	ops.advance(6.0)
	_expect(str(ops.get_flight("flight-01").state) == "cruise", "takeoff phase must transition to cruise")
	ops.advance(52.0)
	_expect(str(ops.get_flight("flight-01").state) == "complete")
	_expect(str(ops.aircraft["plane-01"].airport) == "MWZ")
	_expect(str(ops.aircraft["plane-01"].state) == "parked")
	var receipts := ops.collect_completed_flight_receipts()
	_expect(receipts.size() == 2)
	if receipts.size() >= 2:
		_expect(int(receipts[0].revenue) + int(receipts[1].revenue) == 1010)
	_expect(ops.collect_completed_flight_receipts().is_empty())
	# A completed arrival releases destination capacity for a new inbound flight.
	_expect(ops.schedule_route("flight-03", "plane-03", "DAR", "MWZ", 0, 2, 1.0))
	var cargo_flight: Dictionary = ops.flights["flight-03"]
	cargo_flight["cargo_resource"] = "electronics"
	ops.flights["flight-03"] = cargo_flight
	var restored := FlightOperations.new()
	_expect(restored.load_state(ops.save_state()))
	_expect(str(restored.get_flight("flight-01").state) == "complete")
	_expect(restored.collect_completed_flight_receipts().is_empty())
	_expect(str(restored.get_flight("flight-01").get("treasury_settled", false)) == "true")
	restored.advance(66.0)
	var cargo_receipts := restored.collect_completed_flight_receipts()
	_expect(cargo_receipts.size() == 1)
	if cargo_receipts.size() >= 1:
		_expect(int(cargo_receipts[0].revenue) == 48, "electronics cargo must use market price 24 per unit")
	_expect(restored.collect_completed_flight_receipts().is_empty())
	_expect(not restored.load_state({"airports": [], "aircraft": {}, "flights": {}}))
	if _failures == 0:
		print("AVIATION_FLIGHT_OPERATIONS_TESTS_PASSED")
		quit(0)
	else:
		push_error("AVIATION_FLIGHT_OPERATIONS_TESTS_FAILED=" + str(_failures))
		quit(1)