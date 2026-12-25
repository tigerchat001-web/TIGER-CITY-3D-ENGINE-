extends Node3D
## Visible battlefield units, animated movement, and touch-friendly command panel.
signal unit_deployed(cost: int, personnel: int, fuel: int, unit_id: String)
signal defense_incident_requested(domain: String, severity: int, position: Vector3)

const Simulation = preload("res://scripts/battlefield_simulation.gd")
const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
var state: Dictionary = {}
var unit_nodes: Dictionary = {}
var selected_unit_id := ""
var treasury := 25000
var personnel := 80
var fuel := 500
var _ui: CanvasLayer
var _ai_elapsed := 0.0
var _defense_status := "DEFENCE • NOT SCANNED"
var deployment_authorizer: Callable

func _ready() -> void:
	state = Simulation.create_state()
	_build_command_panel()

func load_state(saved: Dictionary) -> void:
	state = Simulation.sanitize_state(saved)
	for unit in state.units:
		_create_visual(unit)

func save_state() -> Dictionary:
	return Simulation.sanitize_state(state)

func set_resources(balance: int, available_personnel: int, available_fuel: int) -> void:
	treasury = maxi(0,balance)
	personnel = maxi(0,available_personnel)
	fuel = maxi(0,available_fuel)

func set_deployment_authorizer(callback: Callable) -> void:
	deployment_authorizer = callback

func set_defense_status(value: String) -> void:
	_defense_status = value
	_refresh_panel()

func _request_defense_incident(domain: String, severity: int) -> void:
	var incident_position := Vector3.ZERO
	if domain == "sea":
		# The playable coastline sits on the southern/eastern edge of the city map.
		incident_position = Vector3(0.0, 0.0, 270.0)
	defense_incident_requested.emit(domain,severity,incident_position)
	_refresh_panel()

func deploy(kind: String, owner: String = "player", position: Vector3 = Vector3.ZERO) -> bool:
	var result := Simulation.deploy_unit(state,owner,kind,position,treasury,{"personnel":personnel,"fuel":fuel})
	if not bool(result.ok):
		return false
	# The city ledger authorizes and books the charge before the unit is committed.
	if deployment_authorizer.is_valid():
		if not bool(deployment_authorizer.call(int(result.cost),int(result.personnel),int(result.fuel))):
			return false
	else:
		treasury -= int(result.cost)
		personnel -= int(result.personnel)
		fuel -= int(result.fuel)
	state = result.state
	_create_visual(Simulation.get_unit(state,str(result.unit_id)))
	unit_deployed.emit(int(result.cost),int(result.personnel),int(result.fuel),str(result.unit_id))
	selected_unit_id = str(result.unit_id)
	_refresh_panel()
	return true

func spawn_rival_patrol() -> void:
	var result := Simulation.deploy_unit(state,"northfield","support_squad",Vector3(18,0,-18),999999,{"personnel":999999,"fuel":999999})
	if bool(result.ok):
		state = result.state
		var enemy_id := str(result.unit_id)
		_create_visual(Simulation.get_unit(state,enemy_id))
		# Rival AI patrol follows a defend order until a player unit enters range.
		_refresh_panel()

func issue_selected_order(order: String, destination: Vector3 = Vector3.ZERO, target_id: String = "") -> void:
	if selected_unit_id.is_empty():
		return
	state = Simulation.issue_order(state,selected_unit_id,order,destination,target_id)
	_refresh_panel()

func select_next_unit() -> void:
	var active: Array = []
	for unit in state.get("units",[]):
		if bool(unit.active) and str(unit.owner) == "player":
			active.append(str(unit.id))
	if active.is_empty():
		selected_unit_id = ""
	else:
		var index := active.find(selected_unit_id)
		selected_unit_id = active[(index+1)%active.size()]
	_refresh_panel()

func _process(delta: float) -> void:
	_ai_elapsed += delta
	if _ai_elapsed >= 0.75:
		_ai_elapsed = 0.0
		_update_rival_ai()
	state = Simulation.advance(state,delta)

	for unit in state.units:
		var node: Node3D = unit_nodes.get(str(unit.id))
		if not is_instance_valid(node):
			continue
		var target := Vector3(float(unit.position[0]),float(unit.position[1]),float(unit.position[2]))
		node.position = node.position.move_toward(target,delta*20.0)
		node.visible = bool(unit.active)
		if node.position.distance_squared_to(target) > 0.002:
			var direction := target-node.position
			if direction.length_squared() > 0.01:
				node.rotation.y = atan2(-direction.z,direction.x)

func _update_rival_ai() -> void:
	for enemy in state.get("units",[]):
		if not bool(enemy.active) or str(enemy.owner) == "player":
			continue
		var nearest: Dictionary = {}
		var nearest_distance := INF
		var enemy_position := Vector3(enemy.position[0],enemy.position[1],enemy.position[2])
		for candidate in state.units:
			if not bool(candidate.active) or str(candidate.owner) != "player":
				continue
			var candidate_position := Vector3(candidate.position[0],candidate.position[1],candidate.position[2])
			var distance := enemy_position.distance_to(candidate_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = candidate
		if nearest.is_empty():
			continue
		var weapon: Dictionary = Simulation.WEAPONS.get(str(enemy.weapon),{})
		var target_id := str(nearest.id)
		if nearest_distance <= float(weapon.get("range",20.0)):
			state = Simulation.issue_order(state,str(enemy.id),"attack",Vector3.ZERO,target_id)
		elif nearest_distance < 65.0:
			var destination := Vector3(nearest.position[0],nearest.position[1],nearest.position[2])
			state = Simulation.issue_order(state,str(enemy.id),"move",destination)

func _create_visual(unit: Dictionary) -> void:
	var id := str(unit.id)
	if unit_nodes.has(id):
		return
	var root := Node3D.new()
	root.name = id
	root.position = Vector3(float(unit.position[0]),float(unit.position[1]),float(unit.position[2]))
	add_child(root)
	var model_paths := {
		"infantry":"res://assets/models/military/personnel/modern_infantry_soldier.glb",
		"special_forces":"res://assets/models/military/personnel/special_forces_soldier.glb",
		"support_squad":"res://assets/models/military/personnel/special_forces_soldier.glb",
		"anti_armor_team":"res://assets/models/military/personnel/modern_infantry_soldier.glb",
		"m1a2":"res://assets/models/military/vehicles/type_m1a2.glb",
		"apc":"res://assets/models/military/vehicles/armored_personnel_carrier.glb",
		"military_truck":"res://assets/models/military/vehicles/military_transport_truck.glb"
	}
	var kind := str(unit.kind)
	var model_path := str(model_paths.get(kind, ""))
	var loaded_model := false
	if model_path != "" and ResourceLoader.exists(model_path):
		var packed := load(model_path) as PackedScene
		if packed != null:
			var copies := 3 if kind == "support_squad" else 1
			for index in range(copies):
				var model := packed.instantiate() as Node3D
				if model == null:
					continue
				root.add_child(model)
				var target_height := 1.85 if kind in ["infantry", "special_forces", "support_squad", "anti_armor_team"] else (2.9 if kind == "military_truck" else 2.65)
				_fit_imported_unit_model(model, target_height)
				if copies > 1:
					model.position += Vector3(float(index % 2) * 1.15 - 0.55, 0.0, float(index / 2) * 0.9 - 0.35)
			loaded_model = root.get_child_count() > 0
	if not loaded_model:
		_create_procedural_unit(root,kind,str(unit.owner))
	unit_nodes[id] = root

func _fit_imported_unit_model(model: Node3D, target_height: float) -> void:
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative := model.global_transform.affine_inverse() * mesh_node.global_transform
				var local_bounds: AABB = relative * mesh_node.mesh.get_aabb()
				bounds = local_bounds if not has_bounds else bounds.merge(local_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	if not has_bounds or bounds.size.y < 0.001:
		return
	var scale_factor := target_height / bounds.size.y
	model.scale = Vector3.ONE * scale_factor
	model.position = Vector3(-bounds.get_center().x * scale_factor, -bounds.position.y * scale_factor, -bounds.get_center().z * scale_factor)

func _create_procedural_unit(root: Node3D, kind: String, owner: String) -> void:
	var friendly := owner == "player"
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.18,0.32,0.19) if friendly else Color(0.42,0.18,0.14)
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.08,0.09,0.08)
	if kind == "m1a2":
		_add_box(root,Vector3(0,0.65,0),Vector3(3.4,0.8,5.0),body_mat)
		_add_box(root,Vector3(0,1.25,-0.1),Vector3(2.1,0.65,2.0),body_mat)
		_add_box(root,Vector3(0,1.35,1.55),Vector3(0.22,0.22,2.2),dark_mat)
		for side in [-1.0,1.0]:
			for wheel in range(5):
				_add_cylinder(root,Vector3(side*1.72,0.42,-1.7+wheel*0.85),0.34,0.22,dark_mat)
	else:
		for index in range(4 if kind == "infantry" else 5 if kind == "support_squad" else 3):
			var offset := Vector3(float(index%2)*0.75-0.35,0,float(index/2)*0.7)
			_add_capsule(root,Vector3(0.0,0.72,0.0)+offset,0.28,1.15,body_mat)
			_add_sphere(root,Vector3(0.0,1.52,0.0)+offset,0.2,body_mat)
			_add_box(root,Vector3(0.0,1.12,-0.28)+offset,Vector3(0.12,0.12,0.9),dark_mat)

func _add_box(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)

func _add_cylinder(parent: Node3D, position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)

func _add_capsule(parent: Node3D, position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var mat := material.duplicate() as Material
	node.material_override = mat
	node.position = position
	parent.add_child(node)

func _add_sphere(parent: Node3D, position: Vector3, radius: float, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)

func _build_command_panel() -> void:
	_ui = CanvasLayer.new()
	_ui.name = "BattleCommandUI"
	add_child(_ui)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.position = Vector2(-365,-305)
	panel.size = Vector2(350,290)
	_ui.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "BATTLE COMMAND"
	column.add_child(title)
	var row1 := HBoxContainer.new()
	column.add_child(row1)
	_add_button(row1,"DEPLOY INFANTRY",func(): deploy("infantry","player",Vector3(-24,0,-18)))
	_add_button(row1,"DEPLOY TANK",func(): deploy("m1a2","player",Vector3(-24,0,-24)))
	var row2 := HBoxContainer.new()
	column.add_child(row2)
	_add_button(row2,"SELECT UNIT",select_next_unit)
	_add_button(row2,"DEFEND",func(): issue_selected_order("defend"))
	_add_button(row2,"RETREAT",func(): issue_selected_order("retreat",Vector3(-35,0,-35)))
	var row3 := HBoxContainer.new()
	column.add_child(row3)
	_add_button(row3,"MOVE NORTH",func(): issue_selected_order("move",Vector3(0,0,-45)))
	_add_button(row3,"ATTACK ENEMY",_order_attack_nearest)
	var row4 := HBoxContainer.new()
	column.add_child(row4)
	_add_button(row4,"RIVAL PATROL",spawn_rival_patrol)
	var row5 := HBoxContainer.new()
	column.add_child(row5)
	_add_button(row5,"SPECIAL FORCES",func(): deploy("special_forces","player",Vector3(-18,0,-24)))
	_add_button(row5,"DEPLOY APC",func(): deploy("apc","player",Vector3(-18,0,-30)))
	_add_button(row5,"SUPPLY TRUCK",func(): deploy("military_truck","player",Vector3(-18,0,-36)))
	var row6 := HBoxContainer.new()
	column.add_child(row6)
	_add_button(row6,"AIR ALERT",func(): _request_defense_incident("air",70))
	_add_button(row6,"GROUND ALERT",func(): _request_defense_incident("ground",55))
	_add_button(row6,"SEA ALERT",func(): _request_defense_incident("sea",60))
	var status := Label.new()
	status.name = "BattleStatus"
	column.add_child(status)
	_refresh_panel()

func _add_button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func _order_attack_nearest() -> void:
	var selected := Simulation.get_unit(state,selected_unit_id)
	if selected.is_empty():
		return
	var nearest_id := ""
	var nearest_distance := INF
	var origin := Vector3(selected.position[0],selected.position[1],selected.position[2])
	for unit in state.units:
		if bool(unit.active) and str(unit.owner) != str(selected.owner):
			var p := Vector3(unit.position[0],unit.position[1],unit.position[2])
			var distance := origin.distance_to(p)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_id = str(unit.id)
	if not nearest_id.is_empty():
		issue_selected_order("attack",Vector3.ZERO,nearest_id)

func _refresh_panel() -> void:
	if not is_instance_valid(_ui):
		return
	var status := _ui.find_child("BattleStatus",true,false) as Label
	if is_instance_valid(status):
		status.text = "Selected: %s | Units: %d | Balance: %d\n%s" % [selected_unit_id if not selected_unit_id.is_empty() else "none",state.units.size(),treasury,_defense_status]
