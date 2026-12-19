extends VBoxContainer
## Player-facing flight dispatch controls. The operations service remains the
## authority for aircraft, runway/gate capacity, range and passenger limits.

const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
var operations: RefCounted
var origin_select: OptionButton
var destination_select: OptionButton
var aircraft_select: OptionButton
var passengers_input: SpinBox
var cargo_input: SpinBox
var status_label: Label
var operations_summary_label: Label
var flight_sequence := 1
signal dispatch_requested(origin: String, destination: String, aircraft_kind: String, passengers: int, cargo_units: int, cargo_resource: String, flight_id: String)
var cargo_resource_select: OptionButton

func set_operations(service: RefCounted) -> void:
	operations = service
	refresh()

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
	var aircraft_label := Label.new()
	aircraft_label.text = "AIRCRAFT TYPE"
	add_child(aircraft_label)
	aircraft_select = OptionButton.new()
	_populate_aircraft_options("")
	aircraft_select.item_selected.connect(_on_aircraft_type_changed)
	aircraft_select.select(0)
	add_child(aircraft_select)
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
	_on_aircraft_type_changed(0)
	var cargo_type_label := Label.new()
	cargo_type_label.text = "CARGO TYPE FROM CITY INDUSTRY STOCK"
	add_child(cargo_type_label)
	cargo_resource_select = OptionButton.new()
	for resource_id in ["food", "electronics", "metal", "bricks", "fuel", "vehicle_parts", "aircraft_parts"]:
		cargo_resource_select.add_item(str(resource_id).replace("_", " ").to_upper())
		cargo_resource_select.set_item_metadata(cargo_resource_select.item_count - 1, str(resource_id))
	cargo_resource_select.select(0)
	add_child(cargo_resource_select)
	var dispatch := Button.new()
	dispatch.text = "DISPATCH FLIGHT"
	dispatch.custom_minimum_size = Vector2(0, 40)
	dispatch.pressed.connect(_dispatch_flight)
	add_child(dispatch)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.text = "Build two airports to open an air route."
	add_child(status_label)
	operations_summary_label = Label.new()
	operations_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	operations_summary_label.text = "FLEET: 0 • ACTIVE FLIGHTS: 0"
	add_child(operations_summary_label)
	refresh()

func refresh() -> void:
	if operations == null or not is_instance_valid(origin_select):
		return
	var previous_origin := str(origin_select.get_item_metadata(origin_select.selected)) if origin_select.item_count > 0 and origin_select.selected >= 0 else ""
	var previous_destination := str(destination_select.get_item_metadata(destination_select.selected)) if destination_select.item_count > 0 and destination_select.selected >= 0 else ""
	var previous_aircraft := str(aircraft_select.get_item_metadata(aircraft_select.selected)) if aircraft_select.item_count > 0 and aircraft_select.selected >= 0 else ""
	_populate_aircraft_options(previous_aircraft)
	_on_aircraft_type_changed(aircraft_select.selected)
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
		for aircraft_entry in AviationCatalog.entries():
			var aircraft_kind := str(aircraft_entry.get("kind", ""))
			if aircraft_kind.is_empty() or str(aircraft_entry.get("category", "")) == "military" or not AviationCatalog.model_is_instantiable(aircraft_kind):
				continue
			var aircraft_id := "AIRCRAFT_" + str(airport_id) + "_" + aircraft_kind
			if not operations.aircraft.has(aircraft_id):
				operations.register_aircraft(aircraft_id, aircraft_kind, str(airport_id))
	_select_metadata(origin_select, previous_origin)
	_select_metadata(destination_select, previous_destination)
	var has_pair := airport_ids.size() >= 2
	origin_select.disabled = not has_pair
	destination_select.disabled = not has_pair
	aircraft_select.disabled = not has_pair or aircraft_select.item_count == 0 or str(aircraft_select.get_item_metadata(aircraft_select.selected)) == ""
	passengers_input.editable = has_pair and aircraft_select.item_count > 0
	cargo_input.editable = has_pair and aircraft_select.item_count > 0
	if not has_pair:
		status_label.text = "Build at least two airports with a valid aircraft model."
	elif status_label.text == "Build two airports to open an air route.":
		status_label.text = "%d airport(s) registered. Select a route and dispatch." % airport_ids.size()

func _populate_aircraft_options(preferred_kind: String) -> void:
	if not is_instance_valid(aircraft_select):
		return
	aircraft_select.clear()
	for entry in AviationCatalog.entries():
		var kind := str(entry.get("kind", ""))
		if kind.is_empty() or str(entry.get("category", "")) == "military" or not AviationCatalog.model_is_instantiable(kind):
			continue
		aircraft_select.add_item(str(entry.get("name", kind)))
		aircraft_select.set_item_metadata(aircraft_select.item_count - 1, kind)
	if aircraft_select.item_count == 0:
		aircraft_select.add_item("No imported aircraft models available")
		aircraft_select.set_item_metadata(0, "")
		return
	_select_metadata(aircraft_select, preferred_kind)

func _select_metadata(control: OptionButton, preferred_id: String) -> void:
	if control.item_count == 0:
		return
	for index in control.item_count:
		if str(control.get_item_metadata(index)) == preferred_id:
			control.select(index)
			return
	control.select(0)

func _dispatch_flight() -> void:
	if operations == null or origin_select.item_count < 2 or destination_select.item_count < 2:
		return
	if aircraft_select.item_count == 0 or str(aircraft_select.get_item_metadata(aircraft_select.selected)) == "":
		status_label.text = "Dispatch unavailable: no imported aircraft model is ready."
		return
	var origin := str(origin_select.get_item_metadata(origin_select.selected))
	var destination := str(destination_select.get_item_metadata(destination_select.selected))
	if origin == destination:
		status_label.text = "Choose two different airports."
		return
	var flight_id := "PLAYER_FLIGHT_%04d" % flight_sequence
	while operations.flights.has(flight_id):
		flight_sequence += 1
		flight_id = "PLAYER_FLIGHT_%04d" % flight_sequence
	var cargo_resource := str(cargo_resource_select.get_item_metadata(cargo_resource_select.selected))
	var aircraft_kind := str(aircraft_select.get_item_metadata(aircraft_select.selected))
	dispatch_requested.emit(origin, destination, aircraft_kind, int(passengers_input.value), int(cargo_input.value), cargo_resource, flight_id)
	flight_sequence += 1


func set_dispatch_result(accepted: bool, message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message


func _on_aircraft_type_changed(_index: int) -> void:
	if not is_instance_valid(aircraft_select) or aircraft_select.item_count == 0:
		return
	var entry := AviationCatalog.get_entry(str(aircraft_select.get_item_metadata(aircraft_select.selected)))
	if entry.is_empty():
		passengers_input.max_value = 0
		cargo_input.max_value = 0
		passengers_input.value = 0
		cargo_input.value = 0
		return
	passengers_input.max_value = int(entry.get("capacity", 0))
	cargo_input.max_value = int(entry.get("cargo_capacity", 0))
	passengers_input.value = minf(passengers_input.value, passengers_input.max_value)
	cargo_input.value = minf(cargo_input.value, cargo_input.max_value)


func update_operations_status(aviation_revenue: int, completed_flights: int) -> void:
	if operations == null or not is_instance_valid(operations_summary_label):
		return
	var active_flights := 0
	var parked_aircraft := 0
	for flight in operations.flights.values():
		if str(flight.get("state", "")) not in ["complete", "cancelled"]:
			active_flights += 1
	for plane in operations.aircraft.values():
		if str(plane.get("state", "")) == "parked":
			parked_aircraft += 1
	operations_summary_label.text = "ACTIVE FLIGHTS: %d • PARKED AIRCRAFT: %d\nCOMPLETED: %d • AIR REVENUE: $%s" % [
		active_flights, parked_aircraft, completed_flights, _format_amount(aviation_revenue)
	]


func _format_amount(amount: int) -> String:
	var raw := str(maxi(0, amount))
	var formatted := ""
	for index in raw.length():
		formatted += raw[index]
		var remaining := raw.length() - index - 1
		if remaining > 0 and remaining % 3 == 0:
			formatted += ","
	return formatted
