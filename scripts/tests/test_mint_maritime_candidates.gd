extends SceneTree

const CANDIDATES := [
	{"name": "Oil tanker", "path": "res://assets/models/external_candidates/maritime_mint/oil-tanker-ship.glb"},
	{"name": "Cruise ship", "path": "res://assets/models/external_candidates/maritime_mint/cruise-ship.glb"},
	{"name": "Passenger car ferry", "path": "res://assets/models/external_candidates/maritime_mint/passenger-car-ferry.glb"},
	{"name": "Bulk carrier", "path": "res://assets/models/external_candidates/maritime_mint/bulk-carrier-ship.glb"},
	{"name": "Fishing trawler", "path": "res://assets/models/external_candidates/maritime_mint/fishing-trawler.glb"},
	{"name": "Harbor tugboat", "path": "res://assets/models/external_candidates/maritime_mint/harbor-tugboat.glb"},
	{"name": "Luxury motor yacht", "path": "res://assets/models/external_candidates/maritime_mint/luxury-motor-yacht.glb"}
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	for candidate in CANDIDATES:
		var path: String = candidate.path
		if not ResourceLoader.exists(path):
			failures.append("%s: imported resource missing" % candidate.name)
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			failures.append("%s: GLB did not load as PackedScene" % candidate.name)
			continue
		var instance := packed.instantiate()
		if instance == null:
			failures.append("%s: instantiate returned null" % candidate.name)
			continue
		var mesh_count := 0
		var surface_count := 0
		var material_count := 0
		var max_dimension := 0.0
		var min_dimension := INF
		var stack: Array[Node] = [instance]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is MeshInstance3D:
				var mesh_instance := node as MeshInstance3D
				if mesh_instance.mesh != null:
					mesh_count += 1
					surface_count += mesh_instance.mesh.get_surface_count()
					var bounds := mesh_instance.mesh.get_aabb()
					for dimension in [bounds.size.x, bounds.size.y, bounds.size.z]:
						if dimension > 0.0001:
							max_dimension = maxf(max_dimension, dimension)
							min_dimension = minf(min_dimension, dimension)
						if dimension < 0.0:
							failures.append("%s: invalid negative mesh bounds" % candidate.name)
					for surface in mesh_instance.mesh.get_surface_count():
						if mesh_instance.mesh.surface_get_material(surface) != null:
							material_count += 1
		if mesh_count == 0 or surface_count == 0:
			failures.append("%s: no renderable mesh surfaces" % candidate.name)
		if max_dimension <= 0.0001 or min_dimension == INF:
			failures.append("%s: zero-size geometry" % candidate.name)
		print("MINT_GODOT_CANDIDATE name=%s meshes=%d surfaces=%d materials=%d max_dimension=%.4f min_nonzero_dimension=%.4f" % [candidate.name, mesh_count, surface_count, material_count, max_dimension, min_dimension])
		instance.free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		printerr("MINT_GODOT_IMPORT_AUDIT: FAIL count=%d" % failures.size())
		quit(1)
	else:
		print("MINT_GODOT_IMPORT_AUDIT: PASS candidates=%d" % CANDIDATES.size())
		quit(0)
