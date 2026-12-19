extends SceneTree

const UtilityNetwork = preload("res://scripts/utility_network_simulation.gd")
var _failures := 0

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _initialize() -> void:
	var facilities := [
		{"kind": "power", "id": "plant_a"},
		{"kind": "power", "id": "plant_b"},
		{"kind": "water", "id": "pump_a"}
	]
	var state := UtilityNetwork.create_state()
	_expect(UtilityNetwork.active_capacity(facilities, "power", state) == 240, "two online power plants must provide 240 capacity")
	state = UtilityNetwork.set_outage(state, "plant_a", 30.0)
	_expect(UtilityNetwork.active_capacity(facilities, "power", state) == 120, "an offline power plant must not contribute capacity")
	_expect(UtilityNetwork.coverage(120, 180, 3, 3) == 66, "capacity shortage must constrain service coverage")
	state = UtilityNetwork.advance_outages(state, 29.0)
	_expect(UtilityNetwork.active_capacity(facilities, "power", state) == 120, "outage must remain active before its recovery time")
	state = UtilityNetwork.advance_outages(state, 1.0)
	_expect(UtilityNetwork.active_capacity(facilities, "power", state) == 240, "facility capacity must recover when outage expires")
	state = UtilityNetwork.set_outage(state, "pump_a", 0.0)
	_expect(not UtilityNetwork.sanitize_state(state).outages.has("pump_a"), "zero-duration outage must clear")
	_expect(UtilityNetwork.coverage(1000, 0, 0, 4) == 100, "zero demand must be fully served")
	var disconnected_district := [
		{"kind":"power","id":"plant_a","x":0.0,"z":0.0},
		{"kind":"power_line","x":4.0,"z":0.0},
		{"kind":"residential","x":8.0,"z":0.0},
		{"kind":"power","id":"isolated_plant","x":100.0,"z":0.0},
		{"kind":"power_line","x":104.0,"z":0.0},
		{"kind":"residential","x":108.0,"z":0.0}
	]
	var isolated_result := UtilityNetwork.network_coverage(disconnected_district, "power_line", ["power"], 240, 2, UtilityNetwork.create_state())
	_expect(int(isolated_result.coverage) == 50, "isolated plant capacity must not subsidize a disconnected residential district")
	_expect(int(isolated_result.connected_homes) == 1, "only homes attached to a live facility component count as connected")
	var fully_linked_district := disconnected_district.duplicate(true)
	fully_linked_district[3].x = 96.0
	var linked_result := UtilityNetwork.network_coverage(fully_linked_district, "power_line", ["power"], 240, 2, UtilityNetwork.create_state())
	_expect(int(linked_result.coverage) == 100, "each connected district must receive its own local plant capacity")
	var outage_state := UtilityNetwork.set_outage(UtilityNetwork.create_state(), "plant_a", 30.0)
	var outage_result := UtilityNetwork.network_coverage(disconnected_district, "power_line", ["power"], 240, 2, outage_state)
	_expect(int(outage_result.coverage) == 0, "an outage must remove the affected component's supply");

	if _failures == 0:
		print("UTILITY_NETWORK_SIMULATION_TESTS_PASSED")
		quit(0)
	else:
		push_error("UTILITY_NETWORK_SIMULATION_TESTS_FAILED=" + str(_failures))
		quit(1)
