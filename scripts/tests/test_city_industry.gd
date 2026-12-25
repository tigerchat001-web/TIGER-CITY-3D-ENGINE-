extends SceneTree

const IndustryCatalog = preload("res://scripts/industry_catalog.gd")
const CityIndustry = preload("res://scripts/city_industry.gd")

func _initialize() -> void:
	_test_catalog_models_and_recipes()
	_test_raw_materials_feed_factories()
	_test_blocked_factory_reports_missing_inputs()
	_test_save_load_round_trip()
	print("CITY_INDUSTRY_TESTS_PASSED")
	quit()

func _test_catalog_models_and_recipes() -> void:
	assert(IndustryCatalog.resources().size() >= 14)
	assert(IndustryCatalog.recipes().size() >= 7)
	for resource in IndustryCatalog.resources():
		assert(FileAccess.file_exists("res://" + str(resource.model)), "missing resource model: " + str(resource.model))
	for recipe in IndustryCatalog.recipes():
		assert(not IndustryCatalog.recipes_for_facility(str(recipe.facility)).is_empty())

func _test_raw_materials_feed_factories() -> void:
	var sim := CityIndustry.new()
	sim.rebuild_from_buildings([
		{"kind":"industrial_food"}, {"kind":"water"}, {"kind":"industrial_brick"},
		{"kind":"industrial_depot"}, {"kind":"industrial_steel"}, {"kind":"industrial_refinery"},
		{"kind":"industrial_modern"}, {"kind":"industrial_research"}, {"kind":"industrial_workshop"}, {"kind":"industrial_advanced"}
	])
	sim.tick(60.0)
	var state := sim.status()
	assert(int(state.inventory.grain) > 0)
	assert(int(state.inventory.food) > 0)
	assert(int(state.inventory.metal) > 0)
	assert(int(state.inventory.bricks) > 0)
	assert(int(state.inventory.electronics) > 0)

func _test_blocked_factory_reports_missing_inputs() -> void:
	var sim := CityIndustry.new()
	sim.rebuild_from_buildings([{"kind":"industrial_modern"}])
	sim.tick(1.0)
	assert(sim.status().blocked_facilities.has("industrial_modern"))
	assert(sim.status().blocked_facilities.industrial_modern.missing.has("metal"))

func _test_save_load_round_trip() -> void:
	var original := CityIndustry.new()
	original.rebuild_from_buildings([{"kind":"industrial_food"}, {"kind":"water"}])
	original.tick(20.0)
	var restored := CityIndustry.new()
	assert(restored.load_state(original.save_state()))
	assert(restored.inventory.grain == original.inventory.grain)
	assert(restored.facility_counts.industrial_food == original.facility_counts.industrial_food)
	assert(not restored.load_state({"inventory":{}}))
