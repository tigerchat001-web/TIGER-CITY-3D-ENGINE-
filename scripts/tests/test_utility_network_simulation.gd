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
	if _failures == 0:
		print("UTILITY_NETWORK_SIMULATION_TESTS_PASSED")
		quit(0)
	else:
		push_error("UTILITY_NETWORK_SIMULATION_TESTS_FAILED=" + str(_failures))
		quit(1)
