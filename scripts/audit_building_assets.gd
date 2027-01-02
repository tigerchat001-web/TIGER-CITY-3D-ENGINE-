extends SceneTree
## Audits every registered building catalogue item without changing assets.
const Registry = preload("res://scripts/asset_assignment_registry.gd")
const OUTPUT_PATH := "user://tiger_city_asset_audit.json"

func _initialize() -> void:
	var report := {"total": 0, "unique_model_paths": 0, "verified": 0, "missing_model": 0, "procedural_or_unassigned": 0, "duplicate_model_paths": [], "items": []}
	var path_owners: Dictionary = {}
	for kind in Registry.catalogue_kinds():
		var assignment: Dictionary = Registry.get_assignment(str(kind))
		var path := str(assignment.get("source_path", ""))
		var source_type := str(assignment.get("source_type", "unassigned"))
		var exists := not path.is_empty() and ResourceLoader.exists(path)
		var loaded := ResourceLoader.load(path) if exists else null
		var is_scene := loaded is PackedScene
		var status := "procedural_or_unassigned"
		if source_type == "glb" and not path.is_empty():
			status = "verified_resource_load" if is_scene else "missing_or_not_a_scene"
		if not path.is_empty():
			if not path_owners.has(path):
				path_owners[path] = []
			path_owners[path].append(str(kind))
		report.items.append({"kind": str(kind), "source_type": source_type, "builder": str(assignment.get("builder", "")), "source_path": path, "resource_exists": exists, "packed_scene_loads": is_scene, "registry_status": str(assignment.get("verification_status", "NOT_VERIFIED")), "audit_status": status, "reason": str(assignment.get("reason", ""))})
		report.total += 1
		if status == "verified_resource_load":
			report.verified += 1
		elif status == "missing_or_not_a_scene":
			report.missing_model += 1
		else:
			report.procedural_or_unassigned += 1
	var duplicates: Array = []
	for path in path_owners:
		if path_owners[path].size() > 1:
			duplicates.append({"source_path": path, "catalogue_kinds": path_owners[path]})
	report.unique_model_paths = path_owners.size()
	report.duplicate_model_paths = duplicates
	var file := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write asset audit report: " + OUTPUT_PATH)
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print("ASSET_AUDIT_REPORT=" + OUTPUT_PATH)
	print("ASSET_AUDIT_TOTAL=%d UNIQUE_PATHS=%d RESOURCE_SCENES=%d MISSING=%d PROCEDURAL_OR_UNASSIGNED=%d DUPLICATE_PATHS=%d" % [report.total, report.unique_model_paths, report.verified, report.missing_model, report.procedural_or_unassigned, duplicates.size()])
	quit()