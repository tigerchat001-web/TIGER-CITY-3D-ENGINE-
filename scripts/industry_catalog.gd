extends RefCounted
## Shared city industry catalogue: raw resources, processing plants and finished goods.
## Every entry points to a real repository model already present in the project.

const RESOURCES := [
	{"id":"grain", "name":"Grain", "kind":"raw", "model":"assets/models/real_city/industrial/plant_food.glb", "producer":"industrial_food"},
	{"id":"stone", "name":"Stone", "kind":"raw", "model":"assets/models/real_city/industrial/storage_yard.glb", "producer":"industrial_depot"},
	{"id":"iron_ore", "name":"Iron ore", "kind":"raw", "model":"assets/models/real_city/industrial/factory_steel.glb", "producer":"industrial_steel"},
	{"id":"coal", "name":"Coal", "kind":"raw", "model":"assets/models/real_city/industrial/storage_yard.glb", "producer":"industrial_depot"},
	{"id":"crude_oil", "name":"Crude oil", "kind":"raw", "model":"assets/catalogue_verified/models/utilities/power-plant-innerscene.glb", "producer":"industrial_refinery"},
	{"id":"silicon", "name":"Silicon", "kind":"raw", "model":"assets/models/real_city/industrial/factory_modern.glb", "producer":"industrial_research"},
	{"id":"water", "name":"Process water", "kind":"utility", "model":"assets/models/real_city/civic/sewage_plant.glb", "producer":"water"},
	{"id":"fuel", "name":"Industrial fuel", "kind":"processed", "model":"assets/catalogue_verified/models/utilities/power-plant-innerscene.glb", "producer":"industrial_refinery"},
	{"id":"metal", "name":"Refined metal", "kind":"processed", "model":"assets/models/real_city/industrial/factory_steel.glb", "producer":"industrial_steel"},
	{"id":"bricks", "name":"Construction bricks", "kind":"processed", "model":"assets/models/real_city/industrial/factory_brick.glb", "producer":"industrial_brick"},
	{"id":"food", "name":"Packaged food", "kind":"finished", "model":"assets/models/real_city/industrial/plant_food.glb", "producer":"industrial_food"},
	{"id":"electronics", "name":"Electronics", "kind":"finished", "model":"assets/models/real_city/industrial/factory_modern.glb", "producer":"industrial_modern"},
	{"id":"vehicle_parts", "name":"Vehicle parts", "kind":"finished", "model":"assets/catalogue_verified/models/transport/semi-truck-grab3d.glb", "producer":"industrial_workshop"},
	{"id":"aircraft_parts", "name":"Aircraft parts", "kind":"finished", "model":"assets/aviation/factories/fac-004.glb", "producer":"industrial_advanced"}
]

const RECIPES := [
	{"id":"refine_fuel", "facility":"industrial_refinery", "inputs":{"crude_oil":2}, "outputs":{"fuel":3}, "work":20.0},
	{"id":"smelt_metal", "facility":"industrial_steel", "inputs":{"iron_ore":3,"coal":1}, "outputs":{"metal":3}, "work":30.0},
	{"id":"make_bricks", "facility":"industrial_brick", "inputs":{"stone":3,"coal":1}, "outputs":{"bricks":5}, "work":24.0},
	{"id":"process_food", "facility":"industrial_food", "inputs":{"grain":3,"water":1}, "outputs":{"food":6}, "work":18.0},
	{"id":"make_electronics", "facility":"industrial_modern", "inputs":{"metal":2,"silicon":2,"water":1}, "outputs":{"electronics":3}, "work":36.0},
	{"id":"make_vehicle_parts", "facility":"industrial_workshop", "inputs":{"metal":3,"electronics":1,"fuel":1}, "outputs":{"vehicle_parts":2}, "work":42.0},
	{"id":"make_aircraft_parts", "facility":"industrial_advanced", "inputs":{"metal":5,"electronics":3,"fuel":2}, "outputs":{"aircraft_parts":1}, "work":55.0}
]

static func resources() -> Array:
	return RESOURCES.duplicate(true)

static func recipes() -> Array:
	return RECIPES.duplicate(true)

static func resource(resource_id: String) -> Dictionary:
	for entry in RESOURCES:
		if str(entry.id) == resource_id:
			return entry.duplicate(true)
	return {}

static func recipe(recipe_id: String) -> Dictionary:
	for entry in RECIPES:
		if str(entry.id) == recipe_id:
			return entry.duplicate(true)
	return {}

static func recipes_for_facility(facility: String) -> Array:
	var result: Array = []
	for entry in RECIPES:
		if str(entry.facility) == facility:
			result.append(entry.duplicate(true))
	return result

static func model_paths_are_present() -> bool:
	for entry in RESOURCES:
		if not FileAccess.file_exists("res://" + str(entry.model)):
			return false
	for entry in RECIPES:
		var facility := str(entry.facility)
		var matches := recipes_for_facility(facility)
		if matches.is_empty():
			return false
	return true
