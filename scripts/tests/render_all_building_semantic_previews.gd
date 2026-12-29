extends SceneTree
## High-resolution, per-entry semantic review renders for the complete building catalogue.
## Rendering proves that the assigned GLB can be visualized; it does NOT approve semantic identity.

const Catalog = preload("res://scripts/building_catalog.gd")
const Registry = preload("res://scripts/asset_assignment_registry.gd")
const WIDTH := 800
const HEIGHT := 600
const BATCH_SIZE := 8
const OUTPUT_DIR := "artifacts/semantic-building-previews-80"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var batch_index := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--batch-index="):
			batch_index = int(arg.trim_prefix("--batch-index="))
	var start := batch_index * BATCH_SIZE
	if batch_index < 0 or start >= Catalog.CATALOG.size():
		_fail("Invalid batch index %d" % batch_index)
		return
	var finish := mini(start + BATCH_SIZE, Catalog.CATALOG.size())
	var output_dir := ProjectSettings.globalize_path("res://").path_join(OUTPUT_DIR)
	var mk := DirAccess.make_dir_recursive_absolute(output_dir)
	if mk != OK and mk != ERR_ALREADY_EXISTS:
		_fail("Cannot create output directory: %s" % mk)
		return

	var items: Array[Dictionary] = []
	var failures: Array[String] = []
	for index in range(start, finish):
		var entry: Dictionary = Catalog.CATALOG[index]
		var kind := str(entry.get("kind", ""))
		var assignment := Registry.get_assignment(kind)
		var source := str(assignment.get("source_path", ""))
		if source.is_empty() or not FileAccess.file_exists(source):
			failures.append("%s: assigned GLB missing (%s)" % [kind, source])
			continue
		var packed := load(source) as PackedScene
		if packed == null:
			failures.append("%s: GLB could not load as PackedScene (%s)" % [kind, source])
			continue

		var viewport := SubViewport.new()
		viewport.name = "Review_" + kind
		viewport.size = Vector2i(WIDTH, HEIGHT)
		viewport.own_world_3d = true
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)
		var world := Node3D.new()
		world.name = "ReviewWorld"
		viewport.add_child(world)
		var model := packed.instantiate()
		model.name = "AssignedModel"
		world.add_child(model)
		await process_frame
		await process_frame

		var bounds := AABB()
		var has_bounds := false
		var mesh_count := 0
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
				var mesh_node := node as MeshInstance3D
				var mesh_bounds := mesh_node.get_aabb() * mesh_node.global_transform
				if not has_bounds:
					bounds = mesh_bounds
					has_bounds = true
				else:
					bounds = bounds.merge(mesh_bounds)
				mesh_count += 1
		if not has_bounds or mesh_count == 0 or bounds.size.length() < 0.001:
			failures.append("%s: no visible mesh bounds" % kind)
			viewport.queue_free()
			await process_frame
			continue

		var center := bounds.get_center()
		var extent := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
		var radius := maxf(bounds.size.length() * 0.5, 0.5)
		var env_node := WorldEnvironment.new()
		env_node.environment = Environment.new()
		env_node.environment.background_mode = Environment.BG_COLOR
		env_node.environment.background_color = Color(0.075, 0.095, 0.13)
		env_node.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env_node.environment.ambient_light_color = Color(0.84, 0.87, 0.94)
		env_node.environment.ambient_light_energy = 1.0
		world.add_child(env_node)
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
		light.light_energy = 1.5
		world.add_child(light)
		var camera := Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = maxf(extent * 1.55, 2.0)
		camera.near = 0.01
		camera.far = maxf(radius * 24.0, 200.0)
		world.add_child(camera)
		camera.position = center + Vector3(radius * 1.8, radius * 1.35, radius * 2.0)
		camera.look_at(center, Vector3.UP)
		camera.current = true
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := viewport.get_texture().get_image()
		var filename := "%02d-%s.png" % [index + 1, kind]
		var path := output_dir.path_join(filename)
		var save_err := img.save_png(path)
		if save_err != OK or img.is_empty():
			failures.append("%s: PNG save failed (%s)" % [kind, save_err])
		else:
			items.append({
				"catalogue_index": index + 1,
				"kind": kind,
				"name": str(entry.get("name", kind)),
				"category": str(entry.get("category", "")),
				"source_path": source,
				"source_sha256": FileAccess.get_sha256(source),
				"mesh_instances": mesh_count,
				"bounds_size": [bounds.size.x, bounds.size.y, bounds.size.z],
				"preview": filename,
				"preview_size": [WIDTH, HEIGHT],
				"semantic_status": "PENDING_HUMAN_VISUAL_REVIEW"
			})
			print("BUILDING_SEMANTIC_PREVIEW=PASS kind=%s meshes=%d file=%s" % [kind, mesh_count, filename])
		viewport.queue_free()
		await process_frame
		await RenderingServer.frame_post_draw

	var report := {
		"catalogue_total": Catalog.CATALOG.size(),
		"batch_index": batch_index,
		"batch_start": start,
		"batch_end": finish,
		"rendered_count": items.size(),
		"resolution": [WIDTH, HEIGHT],
		"semantic_approval": "NOT_GRANTED_BY_RENDERER",
		"items": items,
		"failures": failures
	}
	var report_path := output_dir.path_join("batch-%02d-report.json" % batch_index)
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file == null:
		failures.append("Could not write batch report")
	else:
		file.store_string(JSON.stringify(report, "\t"))
		file.close()
	if not failures.is_empty() or items.size() != finish - start:
		for failure in failures:
			push_error(failure)
		printerr("BUILDING_SEMANTIC_BATCH=FAIL batch=%d rendered=%d expected=%d" % [batch_index, items.size(), finish-start])
		quit(1)
	else:
		print("BUILDING_SEMANTIC_BATCH=PASS batch=%d rendered=%d range=%d-%d" % [batch_index, items.size(), start, finish-1])
		quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
