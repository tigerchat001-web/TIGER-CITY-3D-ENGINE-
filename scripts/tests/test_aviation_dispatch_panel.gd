extends SceneTree

const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const AviationDispatchPanel = preload("res://scripts/aviation_dispatch_panel.gd")
const FlightOperations = preload("res://scripts/aviation_flight_operations.gd")

var _failures := 0

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _initialize() -> void:
	var panel := AviationDispatchPanel.new()
	root.add_child(panel)
	panel.configure(FlightOperations.new())

	var expected: Array[String] = []
	for entry in AviationCatalog.entries():
		var kind := str(entry.get("kind", ""))
		if str(entry.get("category", "")) != "military" and AviationCatalog.model_is_instantiable(kind):
			expected.append(kind)

	var actual: Array[String] = []
	for index in panel.aircraft_select.item_count:
		var kind := str(panel.aircraft_select.get_item_metadata(index))
		if not kind.is_empty():
			actual.append(kind)
			_expect(AviationCatalog.model_is_instantiable(kind), "dispatch panel must never list an unimported or invalid model: " + kind)

	_expect(actual.size() == expected.size(), "dispatch panel must expose every and only imported aircraft model")
	for kind in expected:
		_expect(actual.has(kind), "valid aircraft missing from dispatch panel: " + kind)

	if expected.is_empty():
		_expect(actual.is_empty(), "placeholder must not be treated as a dispatchable aircraft")
	_expect(panel.aircraft_select.disabled, "dispatch aircraft selector must remain disabled until two airports exist")

	if _failures == 0:
		print("AVIATION_DISPATCH_PANEL_TESTS_PASSED")
		quit(0)
	else:
		push_error("AVIATION_DISPATCH_PANEL_TESTS_FAILED=" + str(_failures))
		quit(1)
