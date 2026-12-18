extends SceneTree

const RegionalAI = preload("res://scripts/regional_city_ai.gd")
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error("REGIONAL CITY AI FAILED: " + message)

func _run() -> void:
	var region := RegionalAI.create_region(25000)
	_expect(region.cities.size() == 4, "four rival cities must be initialized")
	for city in region.cities:
		_expect(city.districts.size() >= 4, "each city must have capital, residential, industrial and trade districts")
		_expect(city.infrastructure.roads and city.infrastructure.rail and city.infrastructure.airport, "each city must have connected regional transport infrastructure")
		_expect(city.infrastructure.power and city.infrastructure.water, "each city must have essential utilities")
	var before := RegionalAI.get_city(region, "northfield")
	region = RegionalAI.advance_ai(region, 12)
	var after := RegionalAI.get_city(region, "northfield")
	_expect(region.tick == 12 and after.population > before.population, "AI must advance population and city development")
	_expect(after.gdp > before.gdp and after.treasury > before.treasury, "AI must grow GDP and treasury")
	_expect(after.policy != "", "city AI must select an economic/social policy")
	region = RegionalAI.set_relation(region, "northfield", "eastport", -80)
	_expect(int(region.relations["northfield:eastport"]) == -80, "diplomatic relations must be mutable and bounded")
	region = RegionalAI.declare_war(region, "player", "northfield")
	_expect(region.wars.size() == 1 and region.wars[0].active, "player must be able to declare a regional war")
	var capital_id := str(after.districts[0].id)
	region = RegionalAI.resolve_battle(region, 1, str(after.districts[1].id), true, 5000)
	_expect(RegionalAI.get_city(region, "northfield").districts[1].owner == "player", "player must be able to capture an outer district")
	_expect(region.player.treasury > 25000, "captured district loot must transfer to player treasury")
	region = RegionalAI.resolve_battle(region, 1, capital_id, true, 5000)
	_expect(not region.wars[0].active, "capturing a rival capital must end the war")
	_expect(RegionalAI.get_city(region, "northfield").districts[0].owner == "player", "capital ownership must transfer after conquest")
	region = RegionalAI.connect_city_infrastructure(region, "eastport", "rail", false)
	_expect(not RegionalAI.get_city(region, "eastport").infrastructure.rail, "infrastructure damage/disconnection must be represented")
	var report := RegionalAI.get_region_report(region)
	_expect(report.cities == 4 and report.active_wars == 0 and report.population > 0, "regional dashboard must summarize cities and wars")
	var restored := RegionalAI.sanitize_region(region)
	_expect(restored.cities.size() == 4 and restored.player.treasury == region.player.treasury, "regional AI state must survive save sanitization")
	if failed:
		push_error("REGIONAL_CITY_AI_TESTS: FAIL")
	else:
		print("REGIONAL_CITY_AI_TESTS: PASS")
	quit(1 if failed else 0)
