extends SceneTree

const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")
const REQUIRED_MODELS := {
	"military_infantry":"assets/models/military/personnel/modern_infantry_soldier.glb",
	"military_special_forces":"assets/models/military/personnel/special_forces_soldier.glb",
	"military_m1a2":"assets/models/military/vehicles/type_m1a2.glb",
	"military_apc":"assets/models/military/vehicles/armored_personnel_carrier.glb",
	"military_transport_truck":"assets/models/military/vehicles/military_transport_truck.glb",
	"military_fighter_jet":"assets/aviation/aircraft/military/mil-002.glb",
	"military_attack_helicopter":"assets/models/military/aircraft/attack_helicopter.glb",
	"military_frigate":"assets/models/military/naval/military_frigate_type_054a.glb",
	"military_barracks":"assets/models/military/buildings/military_barracks.glb",
	"military_headquarters":"assets/models/military/buildings/military_headquarters.glb"
}

var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("MILITARY_ASSET_TEST_FAILED: " + message)

func _run() -> void:
	var entries := MilitaryCatalog.entries()
	_expect(entries.size() == 17, "catalogue should contain the base, seven existing military vehicles and nine first-wave entries")
	var seen_paths: Dictionary = {}
	for kind in REQUIRED_MODELS:
		var entry := MilitaryCatalog.get_entry(kind)
		_expect(not entry.is_empty(), "catalogue entry missing: " + kind)
		if entry.is_empty():
			continue
		var expected_path := str(REQUIRED_MODELS[kind])
		var model_path := str(entry.get("model", ""))
		_expect(model_path == expected_path, "catalogue path mismatch for " + kind + ": " + model_path)
		_expect(not seen_paths.has(model_path), "two requested roles unexpectedly share one model path: " + model_path)
		seen_paths[model_path] = kind
		var resource_path := "res://" + model_path
		_expect(ResourceLoader.exists(resource_path), "Godot cannot resolve model resource: " + resource_path)
		if not ResourceLoader.exists(resource_path):
			continue
		var packed := load(resource_path) as PackedScene
		_expect(packed != null, "GLB did not import as PackedScene: " + resource_path)
		if packed == null:
			continue
		var instance := packed.instantiate()
		_expect(instance is Node3D, "model root is not Node3D: " + resource_path)
		var meshes := _count_meshes(instance)
		_expect(meshes > 0, "model contains no MeshInstance3D: " + resource_path)
		print("MILITARY_ASSET_MODEL_OK kind=", kind, " meshes=", meshes, " path=", model_path)
		instance.free()
	var fighter := AviationCatalog.get_entry("aircraft_military_fighter_jet")
	_expect(not fighter.is_empty() and str(fighter.get("model", "")) == str(REQUIRED_MODELS["military_fighter_jet"]), "fighter jet must be registered in aviation manufacturing catalogue")
	var helicopter := AviationCatalog.get_entry("aircraft_military_attack_helicopter")
	_expect(not helicopter.is_empty() and str(helicopter.get("model", "")) == str(REQUIRED_MODELS["military_attack_helicopter"]), "attack helicopter must be registered in aviation manufacturing catalogue")
	var frigate := ShipCatalog.get_entry("ship_military_frigate")
	_expect(not frigate.is_empty() and str(frigate.get("model", "")) == str(REQUIRED_MODELS["military_frigate"]), "frigate must be registered in the ship catalogue")
	_expect(FileAccess.file_exists("res://assets/models/military/ASSET_SOURCES.md"), "asset source and license register is missing")
	if failed:
		push_error("MILITARY_ASSET_CATALOG_TESTS: FAIL")
	else:
		print("MILITARY_ASSET_CATALOG_TESTS: PASS models=10")
	quit(1 if failed else 0)

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
