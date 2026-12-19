extends SceneTree

const REQUIRED_UNITS := [
	{"catalogue_kind":"military_infantry","unit_kind":"infantry","name":"Modern Infantry Soldier"},
	{"catalogue_kind":"military_special_forces","unit_kind":"special_forces","name":"Special Forces Soldier"},
	{"catalogue_kind":"military_apc","unit_kind":"apc","name":"Armored Personnel Carrier"},
	{"catalogue_kind":"military_transport_truck","unit_kind":"military_truck","name":"Military Transport Truck"}
]

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: main scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(12):
		await process_frame
	game.set("creative_mode", true)
	game.set("player_level", 50)
	var controller := game.get("battlefield_controller") as Node3D
	if controller == null:
		push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: battlefield controller missing")
		quit(1)
		return
	var deployed := 0
	var imported_meshes := 0
	for entry in REQUIRED_UNITS:
		game.call("_on_military_catalogue_entry_selected", str(entry.catalogue_kind))
		for _frame in range(4):
			await process_frame
		var state_value: Variant = controller.get("state")
		var state: Dictionary = state_value if state_value is Dictionary else {}
		var units: Array = state.get("units", [])
		if units.is_empty():
			push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: no unit state after deploying " + str(entry.name))
			quit(1)
			return
		var unit: Dictionary = units[units.size() - 1]
		if str(unit.get("kind", "")) != str(entry.unit_kind):
			push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: wrong simulation unit for " + str(entry.name))
			quit(1)
			return
		var nodes_value: Variant = controller.get("unit_nodes")
		var unit_nodes: Dictionary = nodes_value if nodes_value is Dictionary else {}
		var visual := unit_nodes.get(str(unit.get("id", ""))) as Node3D
		if visual == null:
			push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: visual node missing for " + str(entry.name))
			quit(1)
			return
		var mesh_count := _count_meshes(visual)
		if mesh_count < 1:
			push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: imported model mesh missing for " + str(entry.name))
			quit(1)
			return
		deployed += 1
		imported_meshes += mesh_count
		print("MILITARY_BATTLEFIELD_ASSET_OK name=", entry.name, " kind=", entry.unit_kind, " meshes=", mesh_count)
	if deployed != REQUIRED_UNITS.size():
		push_error("MILITARY_BATTLEFIELD_ASSET_AUDIT_FAIL: not all first-wave ground assets deployed")
		quit(1)
		return
	print("MILITARY_BATTLEFIELD_ASSET_AUDIT_PASS deployed=", deployed, " imported_meshes=", imported_meshes)
	quit(0)

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
