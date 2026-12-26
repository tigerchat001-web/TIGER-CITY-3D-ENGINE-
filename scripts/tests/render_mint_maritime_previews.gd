extends SceneTree

const CANDIDATES := [
	{"name": "Oil tanker", "slug": "oil-tanker", "path": "res://assets/models/external_candidates/maritime_mint/oil-tanker-ship.glb"},
	{"name": "Cruise ship", "slug": "cruise-ship", "path": "res://assets/models/external_candidates/maritime_mint/cruise-ship.glb"},
	{"name": "Passenger car ferry", "slug": "passenger-car-ferry", "path": "res://assets/models/external_candidates/maritime_mint/passenger-car-ferry.glb"},
	{"name": "Bulk carrier", "slug": "bulk-carrier", "path": "res://assets/models/external_candidates/maritime_mint/bulk-carrier-ship.glb"},
	{"name": "Fishing trawler", "slug": "fishing-trawler", "path": "res://assets/models/external_candidates/maritime_mint/fishing-trawler.glb"},
	{"name": "Harbor tugboat", "slug": "harbor-tugboat", "path": "res://assets/models/external_candidates/maritime_mint/harbor-tugboat.glb"},
	{"name": "Luxury motor yacht", "slug": "luxury-motor-yacht", "path": "res://assets/models/external_candidates/maritime_mint/luxury-motor-yacht.glb"}
]

const OUTPUT_DIR := "artifacts/mint-maritime-previews"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var absolute_dir := ProjectSettings.globalize_path("res://").path_join(OUTPUT_DIR)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(absolute_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create preview output directory: %s" % mkdir_error)
		quit(1)
		return

	var failures: Array[String] = []
	for candidate in CANDIDATES:
		var packed := load(candidate.path) as PackedScene
		if packed == null:
			failures.append("%s: PackedScene load failed" % candidate.name)
			continue

		var viewport := SubViewport.new()
		viewport.size = Vector2i(960, 640)
		viewport.own_world_3d = true
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)

		var model := packed.instantiate()
		viewport.add_child(model)

		var combined := AABB()
		var has_bounds := false
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is MeshInstance3D and node.mesh != null:
				var world_bounds: AABB = (node as MeshInstance3D).get_aabb() * node.global_transform
				if not has_bounds:
					combined = world_bounds
					has_bounds = true
				else:
					combined = combined.merge(world_bounds)

		if not has_bounds or combined.size.length() < 0.0001:
			failures.append("%s: no usable world bounds" % candidate.name)
			viewport.queue_free()
			continue

		var center := combined.get_center()
		var radius := maxf(combined.size.length() * 0.5, 1.0)

		var environment := WorldEnvironment.new()
		environment.environment = Environment.new()
		environment.environment.background_mode = Environment.BG_COLOR
		environment.environment.background_color = Color(0.075, 0.105, 0.15)
		environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.environment.ambient_light_color = Color(0.72, 0.78, 0.88)
		environment.environment.ambient_light_energy = 0.8
		viewport.add_child(environment)

		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
		light.light_energy = 1.5
		viewport.add_child(light)

		var camera := Camera3D.new()
		camera.position = center + Vector3(radius * 1.9, radius * 1.25, radius * 2.2)
		camera.look_at(center, Vector3.UP)
		camera.near = 0.01
		camera.far = maxf(radius * 20.0, 100.0)
		camera.current = true
		viewport.add_child(camera)

		for frame in 4:
			await process_frame
		await RenderingServer.frame_post_draw

		var screenshot := viewport.get_texture().get_image()
		var output_path := absolute_dir.path_join("%s.png" % candidate.slug)
		var save_error := screenshot.save_png(output_path)
		if save_error != OK or screenshot.is_empty():
			failures.append("%s: screenshot save failed (%s)" % [candidate.name, save_error])
		else:
			print("MINT_GODOT_PREVIEW: PASS name=%s path=%s size=%s" % [candidate.name, output_path, screenshot.get_size()])

		viewport.queue_free()
		await process_frame

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		printerr("MINT_GODOT_PREVIEW_AUDIT: FAIL count=%d" % failures.size())
		quit(1)
	else:
		print("MINT_GODOT_PREVIEW_AUDIT: PASS candidates=%d" % CANDIDATES.size())
		quit(0)
