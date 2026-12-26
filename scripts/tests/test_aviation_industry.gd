extends SceneTree

const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const AviationIndustry = preload("res://scripts/aviation_industry.gd")

var _failures := 0

func _expect(condition: bool, message: String = "assertion failed") -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _initialize() -> void:
	_test_catalogue_has_unique_aircraft_and_models()
	_test_factory_rejects_wrong_category_and_missing_materials()
	_test_production_consumes_materials_and_completes()
	_test_production_save_load_round_trip()
	if _failures == 0:
		print("AVIATION_INDUSTRY_TESTS_PASSED")
		quit(0)
	else:
		push_error("AVIATION_INDUSTRY_TESTS_FAILED=" + str(_failures))
		quit(1)

func _test_catalogue_has_unique_aircraft_and_models() -> void:
	var kinds := {}
	var models := {}
	for entry in AviationCatalog.entries():
		_expect(not kinds.has(entry.kind), "aircraft kind must be unique")
		_expect(not models.has(entry.model), "each aircraft must reserve a distinct model path")
		# This test runs before the editor import stage. Verify the committed GLB
		# source exists; ResourceLoader.exists() is only meaningful after import.
		_expect(AviationCatalog.model_is_available(str(entry.kind)), "catalogue model source must exist: " + str(entry.model))
		kinds[entry.kind] = true
		models[entry.model] = true
	_expect(AviationCatalog.entries_for_category("passenger").size() == 4)
	_expect(AviationCatalog.entries_for_category("cargo").size() == 2)
	_expect(AviationCatalog.entries_for_category("military").size() == 5)
	_expect(AviationCatalog.get_entry("aircraft_military_fighter_jet").model == "assets/aviation/aircraft/military/mil-002.glb")
	_expect(AviationCatalog.get_entry("aircraft_military_attack_helicopter").model == "assets/models/military/aircraft/attack_helicopter.glb")
	_expect(AviationCatalog.get_entry("unknown_aircraft").is_empty())
	_expect(not AviationCatalog.model_is_available("unknown_aircraft"))

func _test_factory_rejects_wrong_category_and_missing_materials() -> void:
	var factory := AviationIndustry.new()
	_expect(factory.configure("passenger", 2))
	_expect(not factory.start_order("wrong", "aircraft_cargo_jet", 1))
	_expect(not factory.start_order("missing", "aircraft_passenger_turboprop", 1))
	_expect(not factory.add_materials("metal", -1))
	_expect(not factory.add_materials("unknown", 10))

func _test_production_consumes_materials_and_completes() -> void:
	var factory := AviationIndustry.new()
	_expect(factory.configure("cargo", 1))
	_expect(factory.add_materials("metal", 230))
	_expect(factory.add_materials("electronics", 48))
	_expect(factory.add_materials("engines", 4))
	_expect(factory.start_order("cargo-001", "aircraft_cargo_jet", 1))
	_expect(int(factory.material_stock.metal) == 0)
	_expect(int(factory.material_stock.electronics) == 0)
	_expect(int(factory.material_stock.engines) == 0)
	factory.advance_production(229.0)
	_expect(str(factory.orders["cargo-001"].status) == "producing")
	_expect(int(factory.aircraft_inventory.get("aircraft_cargo_jet", 0)) == 0)
	factory.advance_production(1.0)
	_expect(str(factory.orders["cargo-001"].status) == "complete")
	_expect(int(factory.aircraft_inventory.aircraft_cargo_jet) == 1)

func _test_production_save_load_round_trip() -> void:
	var original := AviationIndustry.new()
	_expect(original.configure("military", 2))
	_expect(original.add_materials("metal", 440))
	_expect(original.add_materials("electronics", 104))
	_expect(original.add_materials("engines", 8))
	_expect(original.start_order("mil-001", "aircraft_military_transport", 2))
	original.advance_production(30.0)
	var restored := AviationIndustry.new()
	_expect(restored.load_state(original.save_state()))
	_expect(restored.orders["mil-001"].work_done == original.orders["mil-001"].work_done)
	_expect(restored.material_stock.metal == original.material_stock.metal)
	_expect(not restored.load_state({"factory_type":"passenger"}))
