extends SceneTree
const PortVisualEnhancer = preload("res://scripts/port_visual_enhancer.gd")

func _initialize() -> void:
	var enhancer := PortVisualEnhancer.new()
	var enhancer_source := FileAccess.get_file_as_string("res://scripts/port_visual_enhancer.gd")
	assert(enhancer_source.contains('call_deferred("_try_enhance_port_instance", node.get_instance_id())'), "Deferred port enhancement must pass a primitive instance ID")
	assert(enhancer_source.contains("func _try_enhance_port_instance(instance_id: int)"), "Deferred callback must resolve the node by instance ID")
	assert(not enhancer_source.contains('call_deferred("_try_enhance_port", node)'), "Do not defer a typed Object argument")
	var harbor := Node3D.new()
	enhancer.build_port_facility(harbor, "harbor")
	assert(harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2")
	assert(int(harbor.get_meta("port_crane_count", 0)) == 1)
	assert(_count_meshes(harbor) >= 80, "Harbor must contain a quay, crane, fenders, lights and cargo stacks")
	harbor.free()
	var terminal := Node3D.new()
	enhancer.build_port_facility(terminal, "port_container_terminal")
	assert(terminal.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2")
	assert(_count_meshes(terminal) >= 100, "Container terminal must include a gantry crane and corrugated container stacks")
	terminal.free()
	var passenger := Node3D.new()
	enhancer.build_port_facility(passenger, "port_passenger_terminal")
	assert(_count_meshes(passenger) >= 35, "Passenger terminal needs a canopy, gates and passenger apron")
	passenger.free()
	enhancer.free()
	print("PORT VISUAL ENHANCER TESTS PASSED")
	quit()

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
