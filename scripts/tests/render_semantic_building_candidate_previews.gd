extends SceneTree
## High-resolution, labelled-by-filename previews for semantic building candidates.
## A candidate is not approved by import/render success; this script records only
## geometry/render evidence for a separate human semantic decision.

const CANDIDATES := [
	{"name": "Modern school building", "slug": "modern-school-building", "path": "res://assets/models/external_candidates/semantic_buildings_mint/modern-school-building.glb"},
	{"name": "School campus diorama", "slug": "school-campus-diorama", "path": "res://assets/models/external_candidates/semantic_buildings_mint/school-campus-diorama.glb"},
	{"name": "City park diorama", "slug": "city-park-diorama", "path": "res://assets/models/external_candidates/semantic_buildings_mint/city-park-diorama.glb"},
	{"name": "Low poly park", "slug": "low-poly-park", "path": "res://assets/models/external_candidates/semantic_buildings_mint/low-poly-park.glb"},
	{"name": "Airport terminal building", "slug": "airport-terminal-building", "path": "res://assets/models/external_candidates/semantic_buildings_mint/airport-terminal-building.glb"},
	{"name": "Low poly airport terminal", "slug": "low-poly-airport-terminal", "path": "res://assets/models/external_candidates/semantic_buildings_mint/low-poly-airport-terminal.glb"},
	{"name": "Airport with runway", "slug": "airport-with-runway", "path": "res://assets/models/external_candidates/semantic_buildings_mint/airport-with-runway.glb"},
	{"name": "Hobby garden greenhouse", "slug": "hobby-garden-greenhouse", "path": "res://assets/models/external_candidates/semantic_buildings_mint/hobby-garden-greenhouse.glb"}
]

const OUTPUT_DIR := "artifacts/semantic-building-previews"
const WIDTH := 800
const HEIGHT := 600

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var absolute_dir := ProjectSettings.globalize_path("res://").path_join(OUTPUT_DIR)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(absolute_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create semantic preview directory: %s" % mkdir_error)
		quit(1)
		return

	var report_items: Array[Dictionary] = []
	var failures: Array[String] = []
	for candidate in CANDIDATES:
		var packed := load(candidate.path) as PackedScene
		if packed == null:
			failures.append("%s: cannot load PackedScene" % candidate.name)
			continue

		var viewport := SubViewport.new()
		viewport.name = "Preview_" + candidate.slug
		viewport.size = Vector2i(WIDTH, HEIGHT)
		viewport.own_world_3d = true
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)

		var world_root := Node3D.new()
		world_root.name = "CandidateWorld"
		viewport.add_child(world_root)
		var model := packed.instantiate()
		model.name = "CandidateModel"
		world_root.add_child(model)

		# Wait until imported scene nodes have entered the tree and transforms/bounds exist.
		await process_frame
		await process_frame

		var combined := AABB()
		var has_bounds := false
		var mesh_count := 0
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
				mesh_count += 1
				var mesh_node := node as MeshInstance3D
				var mesh_bounds: AABB = mesh_node.get_aabb() * mesh_node.global_transform
				if not has_bounds:
					combined = mesh_bounds
					has_bounds = true
				else:
					combined = combined.merge(mesh_bounds)

		if not has_bounds or mesh_count == 0 or combined.size.length() < 0.001:
			failures.append("%s: no usable mesh bounds (mesh_count=%d)" % [candidate.name, mesh_count])
			viewport.queue_free()
			await process_frame
			continue

		var center := combined.get_center()
		var extent := maxf(combined.size.x, maxf(combined.size.y, combined.size.z))
		var radius := maxf(combined.size.length() * 0.5, 0.5)

		var environment := WorldEnvironment.new()
		environment.environment = Environment.new()
		environment.environment.background_mode = Environment.BG_COLOR
		environment.environment.background_color = Color(0.075, 0.095, 0.13)
		environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.environment.ambient_light_color = Color(0.82, 0.86, 0.94)
		environment.environment.ambient_light_energy = 0.9
		world_root.add_child(environment)

		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
		light.light_energy = 1.4
		world_root.add_child(light)

		var camera := Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = maxf(extent * 1.65, 2.0)
		camera.near = 0.01
		camera.far = maxf(radius * 20.0, 100.0)
		world_root.add_child(camera)
		camera.position = center + Vector3(radius * 1.7, radius * 1.25, radius * 1.9)
		camera.look_at(center, Vector3.UP)
		camera.current = true

		for frame in 5:
			await process_frame
		await RenderingServer.frame_post_draw

		var screenshot := viewport.get_texture().get_image()
		var output_path := absolute_dir.path_join("%s.png" % candidate.slug)
		var save_error := screenshot.save_png(output_path)
		if save_error != OK or screenshot.is_empty():
			failures.append("%s: PNG save failed (%s)" % [candidate.name, save_error])
		else:
			print("SEMANTIC_BUILDING_PREVIEW: PASS name=%s meshes=%d bounds=%s file=%s" % [candidate.name, mesh_count, combined.size, output_path])
			report_items.append({
				"name": candidate.name,
				"slug": candidate.slug,
				"source_path": candidate.path,
				"mesh_instances": mesh_count,
				"bounds_size": [combined.size.x, combined.size.y, combined.size.z],
				"image": output_path.get_file(),
				"image_size": [WIDTH, HEIGHT],
				"semantic_status": "PENDING_HUMAN_VISUAL_REVIEW"
			})

		viewport.queue_free()
		await process_frame
		await RenderingServer.frame_post_draw

	var report := {
		"candidate_count": CANDIDATES.size(),
		"rendered_count": report_items.size(),
		"preview_resolution": [WIDTH, HEIGHT],
		"semantic_approval": "NOT_GRANTED_BY_RENDERER",
		"items": report_items,
		"failures": failures
	}
	var report_file := FileAccess.open(absolute_dir.path_join("semantic-building-preview-report.json"), FileAccess.WRITE)
	if report_file == null:
		failures.append("Could not write preview report")
	else:
		report_file.store_string(JSON.stringify(report, "\t"))
		report_file.close()

	if not failures.is_empty() or report_items.size() != CANDIDATES.size():
		for failure in failures:
			push_error(failure)
		printerr("SEMANTIC_BUILDING_PREVIEW_AUDIT: FAIL rendered=%d expected=%d" % [report_items.size(), CANDIDATES.size()])
		quit(1)
	else:
		print("SEMANTIC_BUILDING_PREVIEW_AUDIT: PASS candidates=%d resolution=%dx%d" % [report_items.size(), WIDTH, HEIGHT])
		quit(0)
