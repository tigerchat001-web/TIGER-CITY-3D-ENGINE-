extends SceneTree

const AviationCatalog = preload("res://scripts/aviation_catalog.gd")
const AviationIndustry = preload("res://scripts/aviation_industry.gd")

func _initialize() -> void:
	_test_catalogue_has_unique_aircraft_and_models()
	_test_factory_rejects_wrong_category_and_missing_materials()
	_test_production_consumes_materials_and_completes()
	_test_production_save_load_round_trip()
	print("AVIATION_INDUSTRY_TESTS_PASSED")
	quit()

func _test_catalogue_has_unique_aircraft_and_models() -> void:
	var kinds := {}
	var models := {}
	for entry in AviationCatalog.entries():
		assert(not kinds.has(entry.kind), "aircraft kind must be unique")
		assert(not models.has(entry.model), "each aircraft must reserve a distinct model path")
		# This test runs before the editor import stage. Verify the committed GLB
		# source exists; ResourceLoader.exists() is only meaningful after import.
		assert(AviationCatalog.model_is_available(str(entry.kind)), "catalogue model source must exist: " + str(entry.model))
		kinds[entry.kind] = true
		models[entry.model] = true
	assert(AviationCatalog.entries_for_category("passenger").size() == 4)
	assert(AviationCatalog.entries_for_category("cargo").size() == 2)
	assert(AviationCatalog.entries_for_category("military").size() == 5)
	assert(AviationCatalog.get_entry("aircraft_military_fighter_jet").model == "assets/aviation/aircraft/military/mil-002.glb")
	assert(AviationCatalog.get_entry("aircraft_military_attack_helicopter").model == "assets/models/military/aircraft/attack_helicopter.glb")
	assert(AviationCatalog.get_entry("unknown_aircraft").is_empty())
	assert(not AviationCatalog.model_is_available("unknown_aircraft"))

func _test_factory_rejects_wrong_category_and_missing_materials() -> void:
	var factory := AviationIndustry.new()
	assert(factory.configure("passenger", 2))
	assert(not factory.start_order("wrong", "aircraft_cargo_jet", 1))
	assert(not factory.start_order("missing", "aircraft_passenger_turboprop", 1))
	assert(not factory.add_materials("metal", -1))
	assert(not factory.add_materials("unknown", 10))

func _test_production_consumes_materials_and_completes() -> void:
	var factory := AviationIndustry.new()
	assert(factory.configure("cargo", 1))
	assert(factory.add_materials("metal", 230))
	assert(factory.add_materials("electronics", 48))
	assert(factory.add_materials("engines", 4))
	assert(factory.start_order("cargo-001", "aircraft_cargo_jet", 1))
	assert(int(factory.material_stock.metal) == 0)
	assert(int(factory.material_stock.electronics) == 0)
	assert(int(factory.material_stock.engines) == 0)
	factory.advance_production(229.0)
	assert(str(factory.orders["cargo-001"].status) == "producing")
	assert(int(factory.aircraft_inventory.get("aircraft_cargo_jet", 0)) == 0)
	factory.advance_production(1.0)
	assert(str(factory.orders["cargo-001"].status) == "complete")
	assert(int(factory.aircraft_inventory.aircraft_cargo_jet) == 1)

func _test_production_save_load_round_trip() -> void:
	var original := AviationIndustry.new()
	assert(original.configure("military", 2))
	assert(original.add_materials("metal", 440))
	assert(original.add_materials("electronics", 104))
	assert(original.add_materials("engines", 8))
	assert(original.start_order("mil-001", "aircraft_military_transport", 2))
	original.advance_production(30.0)
	var restored := AviationIndustry.new()
	assert(restored.load_state(original.save_state()))
	assert(restored.orders["mil-001"].work_done == original.orders["mil-001"].work_done)
	assert(restored.material_stock.metal == original.material_stock.metal)
	assert(not restored.load_state({"factory_type":"passenger"}))
