extends VBoxContainer
## Player-facing flight dispatch controls. The operations service remains the
## authority for aircraft, runway/gate capacity, range and passenger limits.

var operations: RefCounted
var origin_select: OptionButton
var destination_select: OptionButton
var passengers_input: SpinBox
var cargo_input: SpinBox
var status_label: Label
var flight_sequence := 1

func configure(service: RefCounted) -> void:
	operations = service
	name = "AviationDispatchPanel"
	add_theme_constant_override("separation", 5)
	var heading := Label.new()
	heading.text = "AIRPORT FLIGHT OPERATIONS"
	add_child(heading)
	var origin_label := Label.new()
	origin_label.text = "ORIGIN AIRPORT"
	add_child(origin_label)
	origin_select = OptionButton.new()
	origin_select.custom_minimum_size = Vector2(0, 34)
	add_child(origin_select)
	var destination_label := Label.new()
	destination_label.text = "DESTINATION AIRPORT"
	add_child(destination_label)
	destination_select = OptionButton.new()
	destination_select.custom_minimum_size = Vector2(0, 34)
	add_child(destination_select)
	var passenger_label := Label.new()
	passenger_label.text = "PASSENGERS"
	add_child(passenger_label)
	passengers_input = SpinBox.new()
	passengers_input.min_value = 0
	passengers_input.max_value = 70
	passengers_input.value = 35
	passengers_input.step = 1
	add_child(passengers_input)
	var cargo_label := Label.new()
	cargo_label.text = "CARGO UNITS"
	add_child(cargo_label)
	cargo_input = SpinBox.new()
	cargo_input.min_value = 0
	cargo_input.max_value = 4
	cargo_input.value = 0
	cargo_input.step = 1
	add_child(cargo_input)
	var dispatch := Button.new()
	dispatch.text = "DISPATCH FLIGHT"
	dispatch.custom_minimum_size = Vector2(0, 40)
	dispatch.pressed.connect(_dispatch_flight)
	add_child(dispatch)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.text = "Build two airports to open an air route."
	add_child(status_label)
	refresh()

func refresh() -> void:
	if operations == null or not is_instance_valid(origin_select):
		return
	var previous_origin := origin_select.get_item_id(origin_select.selected) if origin_select.item_count > 0 and origin_select.selected >= 0 else -1
	var previous_destination := destination_select.get_item_id(destination_select.selected) if destination_select.item_count > 0 and destination_select.selected >= 0 else -1
	origin_select.clear()
	destination_select.clear()
	var airport_ids: Array = operations.airports.keys()
	airport_ids.sort()
	for airport_id in airport_ids:
		var readable := str(airport_id).replace("AIRPORT_", "Airport ")
		origin_select.add_item(readable)
		origin_select.set_item_metadata(origin_select.item_count - 1, str(airport_id))
		destination_select.add_item(readable)
		destination_select.set_item_metadata(destination_select.item_count - 1, str(airport_id))
		var aircraft_id := "AIRCRAFT_" + str(airport_id) + "_TURBOPROP"
		if not operations.aircraft.has(aircraft_id):
			operations.register_aircraft(aircraft_id, "aircraft_passenger_turboprop", str(airport_id))
	_select_metadata(origin_select, previous_origin)
	_select_metadata(destination_select, previous_destination)
	var has_pair := airport_ids.size() >= 2
	origin_select.disabled = not has_pair
	destination_select.disabled = not has_pair
	passengers_input.editable = has_pair
	cargo_input.editable = has_pair
	if not has_pair:
		status_label.text = "Build at least two airports with a valid aircraft model."
	elif status_label.text == "Build two airports to open an air route.":
		status_label.text = "%d airport(s) registered. Select a route and dispatch." % airport_ids.size()

func _select_metadata(control: OptionButton, preferred_id: int) -> void:
	if control.item_count == 0:
		return
	for index in control.item_count:
		if str(control.get_item_metadata(index)) == str(preferred_id):
			control.select(index)
			return
	control.select(0)

func _dispatch_flight() -> void:
	if operations == null or origin_select.item_count < 2 or destination_select.item_count < 2:
		return
	var origin := str(origin_select.get_item_metadata(origin_select.selected))
	var destination := str(destination_select.get_item_metadata(destination_select.selected))
	if origin == destination:
		status_label.text = "Choose two different airports."
		return
	var aircraft_id := "AIRCRAFT_" + origin + "_TURBOPROP"
	var flight_id := "PLAYER_FLIGHT_%04d" % flight_sequence
	var accepted := operations.schedule_route(
		flight_id, aircraft_id, origin, destination,
		int(passengers_input.value), int(cargo_input.value), 0.0
	)
	if accepted:
		flight_sequence += 1
		status_label.text = "Flight %s dispatched: %d passengers, %d cargo units. Revenue is settled on arrival." % [
			flight_id, int(passengers_input.value), int(cargo_input.value)
		]
	else:
		status_label.text = "Dispatch rejected: check aircraft availability, model import and airport capacity."
