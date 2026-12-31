extends SceneTree
## Render catalogue thumbnails in small batches so GPU render-target textures
## are released between batches instead of allocating 76 SubViewports at once.
## Asset identity is checked from registry source hashes, never pixel variance alone.

const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const Registry = preload("res://scripts/asset_assignment_registry.gd")
const MainScene = preload("res://scripts/main.gd")
const COLUMNS := 8
const BATCH_SIZE := 8
const OUTPUT_PREFIX := "/tmp/tiger-city-building-catalogue-batch-"
var batch_index := 0
var batch_start := 0
var batch_end := 0
var batch_output_path := ""
var batch_report_path := ""

func _initialize() -> void:
	call_deferred("_capture_catalogue_thumbnails")


func _capture_catalogue_thumbnails() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--batch-index="):
			batch_index = int(argument.trim_prefix("--batch-index="))
	batch_start = batch_index * BATCH_SIZE
	var catalog_size := BuildingCatalog.CATALOG.size()
	if batch_index < 0 or batch_start >= catalog_size:
		_fail("Invalid catalogue batch index: %d" % batch_index)
		return
	batch_end = mini(batch_start + BATCH_SIZE, catalog_size)
	batch_output_path = OUTPUT_PREFIX + "%02d.png" % batch_index
	batch_report_path = OUTPUT_PREFIX + "%02d.json" % batch_index
	var preview_builder := MainScene.new()
	var ui_root := Control.new()
	ui_root.name = "CatalogueThumbnailAuditRoot"
	ui_root.size = Vector2(1200, 900)
	root.add_child(ui_root)
	var grid := GridContainer.new()
	grid.name = "BuildCatalogueGrid"
	grid.columns = COLUMNS
	grid.size = Vector2(1200, 900)
	ui_root.add_child(grid)

	var images: Array[Image] = []
	var signatures := {}
	var duplicate_images: Array[String] = []
	var model_hash_owners := {}
	var duplicate_models: Array[String] = []
	var missing_models: Array[String] = []
	var missing_source_files: Array[String] = []
	var non_glb_assignments: Array[String] = []
	var unverified_registry: Array[String] = []
	var thumbnail_source_mismatches: Array[String] = []
	var thumbnail_source_match_count := 0
	var items: Array[Dictionary] = []
	var catalog := BuildingCatalog.CATALOG

	for start in range(batch_start, batch_end, BATCH_SIZE):
		for child in grid.get_children():
			child.queue_free()
		await process_frame
		for index in range(start, mini(start + BATCH_SIZE, catalog.size())):
			preview_builder._add_catalog_tool(grid, catalog[index])
		await process_frame

		var cards: Array[Control] = []
		for child in grid.get_children():
			if child is Control and str(child.name).begins_with("BuildingCard_"):
				cards.append(child as Control)
		var expected_batch := mini(BATCH_SIZE, catalog.size() - start)
		if cards.size() != expected_batch:
			await _cleanup(ui_root, preview_builder)
			_fail("Expected %d cards in batch, found %d" % [expected_batch, cards.size()])
			return

		for card in cards:
			var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
			var viewport := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
			if viewport == null:
				await _cleanup(ui_root, preview_builder)
				_fail("Missing thumbnail viewport for " + str(card.name))
				return
			# SubViewportContainer.stretch otherwise resizes the audit viewport to the compact 112x96 in-game tile.
			# Disable stretching for evidence capture so the authored 320x240 viewport is retained.
			frame.stretch = false
			viewport.size = Vector2i(320, 240)
			viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw

		for card in cards:
			var kind := str(card.name).trim_prefix("BuildingCard_")
			var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
			var viewport := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
			if viewport == null:
				await _cleanup(ui_root, preview_builder)
				_fail("Missing thumbnail viewport while collecting " + kind)
				return
			var thumbnail := viewport.get_texture().get_image()
			if thumbnail == null or thumbnail.is_empty():
				await _cleanup(ui_root, preview_builder)
				_fail("Empty rendered image for " + kind)
				return
			var actual_size := thumbnail.get_size()
			if actual_size.x < 32 or actual_size.y < 32:
				await _cleanup(ui_root, preview_builder)
				_fail("Invalid thumbnail dimensions %s for %s" % [actual_size, kind])
				return
			var background := (thumbnail.get_pixel(0, 0) + thumbnail.get_pixel(actual_size.x - 1, 0) + thumbnail.get_pixel(0, actual_size.y - 1) + thumbnail.get_pixel(actual_size.x - 1, actual_size.y - 1)) * 0.25
			var foreground_pixels := 0
			for y in range(4, actual_size.y - 4, 4):
				for x in range(4, actual_size.x - 4, 4):
					var pixel := thumbnail.get_pixel(x, y)
					var delta := absf(pixel.r - background.r) + absf(pixel.g - background.g) + absf(pixel.b - background.b)
					if delta > 0.12:
						foreground_pixels += 1
			var silhouette_status := "PASS" if foreground_pixels >= 8 else "MISSING"
			if silhouette_status == "MISSING":
				missing_models.append(kind)
				var diagnostic_path := "/tmp/tiger-city-building-catalogue-failure-" + kind + ".png"
				thumbnail.save_png(diagnostic_path)

			var model := viewport.get_node_or_null("BuildingThumbnailRoot/Preview_" + kind) as Node3D
			var mesh_count := _count_mesh_instances(model) if model != null else 0
			# Unavailable catalogue entries intentionally render an empty viewport.
			# Do not classify identical empty canvases as duplicate model thumbnails:
			# the missing-model list below is the authoritative failure signal.
			var image_hash := _sha256(thumbnail.get_data()) if mesh_count > 0 else ""
			if mesh_count > 0:
				if signatures.has(image_hash):
					duplicate_images.append("%s = %s" % [signatures[image_hash], kind])
				else:
					signatures[image_hash] = kind
			images.append(thumbnail)

			var assignment := Registry.get_assignment(kind)
			var source_path := str(assignment.get("source_path", ""))
			var source_type := str(assignment.get("source_type", "unassigned"))
			var source_exists := not source_path.is_empty() and FileAccess.file_exists(source_path)
			if not source_exists:
				missing_source_files.append(kind)
			if source_type != "glb":
				non_glb_assignments.append("%s (%s)" % [kind, source_type])
			var source_hash := FileAccess.get_sha256(source_path) if source_exists else ""
			var thumbnail_source_matches_assignment := not source_path.is_empty() and model != null and preview_builder._has_assignment_source(model, source_path)
			var identity_status := "NO_AUTHORED_SOURCE"
			if not source_hash.is_empty():
				identity_status = "RENDERED_ASSIGNED_SOURCE" if thumbnail_source_matches_assignment else "SOURCE_NOT_RENDERED"
			if thumbnail_source_matches_assignment:
				thumbnail_source_match_count += 1
			elif not source_path.is_empty():
				thumbnail_source_mismatches.append(kind)
			var registry_status := str(assignment.get("verification_status", "NOT_VERIFIED"))
			if registry_status != "VERIFIED":
				unverified_registry.append(kind)
			if not source_hash.is_empty():
				if model_hash_owners.has(source_hash):
					duplicate_models.append("%s = %s" % [model_hash_owners[source_hash], kind])
				else:
					model_hash_owners[source_hash] = kind
			items.append({
					"kind": kind,
					"source_type": source_type,
					"source_path": source_path,
					"source_sha256": source_hash,
					"mesh_instances": mesh_count,
					"thumbnail_sha256": image_hash,
					"thumbnail_size": [actual_size.x, actual_size.y],
					"thumbnail_render_status": silhouette_status,
					"asset_identity_status": identity_status,
					"thumbnail_source_matches_assignment": thumbnail_source_matches_assignment,
					"registry_status": registry_status
				})

		# Release GPU-backed SubViewports before creating the next batch. Only
		# CPU Image copies are retained for the final contact sheet.
		for child in grid.get_children():
			child.queue_free()
		await process_frame
		await RenderingServer.frame_post_draw

	var expected_batch_count := batch_end - batch_start
	if images.size() != expected_batch_count:
		await _cleanup(ui_root, preview_builder)
		_fail("Batch %d expected %d captured images, got %d" % [batch_index, expected_batch_count, images.size()])
		return
	if not duplicate_images.is_empty():
		await _cleanup(ui_root, preview_builder)
		_fail("Pixel-identical thumbnails: " + "; ".join(PackedStringArray(duplicate_images)))
		return

	var tile_size := images[0].get_size()
	var rows := 1
	var montage := Image.create(COLUMNS * tile_size.x, rows * tile_size.y, false, Image.FORMAT_RGBA8)
	for index in range(images.size()):
		if images[index].get_size() != tile_size:
			await _cleanup(ui_root, preview_builder)
			_fail("Inconsistent thumbnail size for " + str(items[index].kind))
			return
		var row := int(index / COLUMNS)
		var column := index % COLUMNS
		montage.blit_rect(images[index], Rect2i(Vector2i.ZERO, tile_size), Vector2i(column * tile_size.x, row * tile_size.y))
	var save_result := montage.save_png(batch_output_path)
	if save_result != OK:
		await _cleanup(ui_root, preview_builder)
		_fail("Could not save thumbnail montage, error=%d" % save_result)
		return

	var report := {
		"catalogue_total": catalog.size(),
		"batch_index": batch_index,
		"batch_start": batch_start,
		"batch_end": batch_end,
		"rendered_thumbnails": images.size(),
		"batch_size": BATCH_SIZE,
		"unique_thumbnail_hashes": signatures.size(),
		"duplicate_thumbnail_hashes": duplicate_images,
		"unique_model_source_hashes": model_hash_owners.size(),
		"duplicate_model_source_hashes": duplicate_models,
		"missing_model_previews": missing_models,
		"missing_source_files": missing_source_files,
		"non_glb_assignments": non_glb_assignments,
		"unverified_registry_entries": unverified_registry,
		"source_type_counts": {"glb": catalog.size() - non_glb_assignments.size(), "non_glb": non_glb_assignments.size()},
		"thumbnail_source_matches": thumbnail_source_match_count,
		"thumbnail_source_mismatches": thumbnail_source_mismatches,
		"asset_identity_policy": "The thumbnail scene must contain the exact assigned source path; SHA-256 and pixel uniqueness are supplementary checks only",
		"source_render_match_count": thumbnail_source_match_count,
		"source_render_match_unverified_count": catalog.size() - thumbnail_source_match_count,
		"semantic_verification_pending_count": unverified_registry.size(),
		"semantic_verification_policy": "Source rendering, unique hashes and non-empty thumbnails do not prove that the model semantically matches its catalogue kind; VERIFIED requires separate visual/runtime evidence.",
		"items": items
	}
	var report_file := FileAccess.open(batch_report_path, FileAccess.WRITE)
	if report_file == null:
		await _cleanup(ui_root, preview_builder)
		_fail("Could not write asset identity report: " + batch_report_path)
		return
	report_file.store_string(JSON.stringify(report, "\t"))
	report_file.close()

	print("BUILDING_CATALOGUE_BATCH_AUDIT=PASS")
	print("BUILDING_CATALOGUE_BATCH_INDEX=", batch_index)
	print("BUILDING_CATALOGUE_BATCH_RANGE=", batch_start, "-", batch_end - 1)
	print("BUILDING_CATALOGUE_BATCH_PREVIEW=", batch_output_path)
	print("BUILDING_CATALOGUE_BATCH_REPORT=", batch_report_path)
	print("BUILDING_CATALOGUE_THUMBNAIL_AUDIT=PASS")
	print("BUILDING_CATALOGUE_THUMBNAILS_RENDERED=", images.size())
	print("BUILDING_CATALOGUE_THUMBNAIL_SIZE=", tile_size)
	print("BUILDING_CATALOGUE_THUMBNAIL_MONTAGE=", batch_output_path)
	print("BUILDING_CATALOGUE_ASSET_IDENTITY_REPORT=", batch_report_path)
	print("BUILDING_CATALOGUE_UNIQUE_MODEL_HASHES=", model_hash_owners.size())
	print("BUILDING_CATALOGUE_SOURCE_RENDER_MATCHES=", thumbnail_source_match_count)
	print("BUILDING_CATALOGUE_SEMANTIC_VERIFICATION_PENDING=", unverified_registry.size())
	print("BUILDING_CATALOGUE_MISSING_MODEL_PREVIEWS=", missing_models.size())
	print("BUILDING_CATALOGUE_MISSING_SOURCE_FILES=", missing_source_files.size())
	print("BUILDING_CATALOGUE_NON_GLB_ASSIGNMENTS=", non_glb_assignments.size())
	print("BUILDING_CATALOGUE_UNVERIFIED_REGISTRY_ENTRIES=", unverified_registry.size())
	await _cleanup(ui_root, preview_builder)
	# Thumbnail/source audit and semantic sign-off are separate gates.
	# Pending semantic review must remain visible in the report, but must not
	# make the renderer/import audit fail: rendering the assigned source cannot
	# prove that it is the correct kind of building.
	if not unverified_registry.is_empty():
		print("BUILDING_CATALOGUE_SEMANTIC_SIGNOFF=BLOCKED")
		print("BUILDING_CATALOGUE_SEMANTIC_REVIEW_REQUIRED=", unverified_registry.size())
	if not missing_models.is_empty() or not missing_source_files.is_empty() or not non_glb_assignments.is_empty() or not duplicate_models.is_empty() or not thumbnail_source_mismatches.is_empty():
		_fail("Thumbnail/source audit failed: missing previews=%d, missing source files=%d, non-GLB assignments=%d, duplicate source hashes=%d, thumbnail/source mismatches=%d" % [missing_models.size(), missing_source_files.size(), non_glb_assignments.size(), duplicate_models.size(), thumbnail_source_mismatches.size()])
		return
	print("BUILDING_CATALOGUE_THUMBNAIL_SOURCE_AUDIT=PASS")
	quit(0)


func _sha256(bytes: PackedByteArray) -> String:
	var context := HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	if context.update(bytes) != OK:
		return ""
	return context.finish().hex_encode()


func _count_mesh_instances(node: Node) -> int:
	if node == null:
		return 0
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total


func _cleanup(ui_root: Control, preview_builder: Node) -> void:
	if is_instance_valid(ui_root):
		ui_root.queue_free()
	await process_frame
	await RenderingServer.frame_post_draw
	if is_instance_valid(preview_builder):
		preview_builder.free()


func _fail(message: String) -> void:
	push_error("BUILDING_CATALOGUE_THUMBNAIL_AUDIT_FAILED: " + message)
	quit(1)
