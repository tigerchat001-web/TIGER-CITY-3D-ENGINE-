extends RefCounted
## Deterministic regional rival-city simulation. All conflict is fictional, turn-based game logic.
const CITY_TEMPLATES := [
	{"id":"northfield","name":"NORTHFIELD","role":"agriculture_and_education","seed":11},
	{"id":"eastport","name":"EASTPORT","role":"maritime_trade","seed":23},
	{"id":"southgate","name":"SOUTHGATE","role":"industry_and_logistics","seed":37},
	{"id":"westhaven","name":"WESTHAVEN","role":"finance_and_services","seed":49}
]

static func create_region(player_treasury: int = 25000) -> Dictionary:
	var cities: Array[Dictionary] = []
	for template in CITY_TEMPLATES:
		var id := str(template.id)
		cities.append({
			"id": id, "name": str(template.name), "role": str(template.role),
			"seed": int(template.seed), "population": 18000 + int(template.seed) * 210,
			"treasury": 90000 + int(template.seed) * 3500,
			"gdp": 42000 + int(template.seed) * 1700, "tax_rate": 10,
			"happiness": 68 + int(template.seed) % 18, "jobs": 8000 + int(template.seed) * 140,
			"food": 700, "fuel": 450, "materials": 500, "influence": 40,
			"military_strength": 65 + int(template.seed) % 35, "readiness": 75,
			"districts": [
				{"id": id + "_capital", "name": "Capital District", "kind": "capital", "owner": id, "population": 5200, "value": 18000, "fortified": true},
				{"id": id + "_north", "name": "Northern Ward", "kind": "residential", "owner": id, "population": 3600, "value": 8500, "fortified": false},
				{"id": id + "_south", "name": "Southern Ward", "kind": "industrial", "owner": id, "population": 4200, "value": 12000, "fortified": false},
				{"id": id + "_port", "name": "Trade Quarter", "kind": "trade", "owner": id, "population": 2800, "value": 15000, "fortified": false}
			],
			"infrastructure": {"roads": true, "highways": true, "rail": true, "rail_station": true, "port": id == "eastport" or id == "westhaven", "airport": true, "power": true, "water": true},
			"policy": "balanced", "war_exhaustion": 0, "at_war": false
		})
	var relations := {}
	for a in cities:
		for b in cities:
			if a.id != b.id:
				relations[str(a.id) + ":" + str(b.id)] = 45
	return {"version":1, "tick":0, "player":{"treasury":maxi(0, player_treasury),"population":12000,"influence":35,"military_strength":55,"readiness":70,"districts":[]}, "cities":cities, "relations":relations, "wars":[], "events":[], "next_war_id":1}

static func sanitize_region(source: Variant) -> Dictionary:
	if not source is Dictionary or int(source.get("version", 0)) != 1:
		return create_region()
	var result: Dictionary = source.duplicate(true)
	if not result.get("player", {}) is Dictionary or not result.get("cities", []) is Array:
		return create_region()
	result.player.treasury = maxi(0, int(result.player.get("treasury", 0)))
	result.tick = maxi(0, int(result.get("tick", 0)))
	result.wars = result.get("wars", []) if result.get("wars", []) is Array else []
	result.events = result.get("events", []) if result.get("events", []) is Array else []
	return result

static func get_city(region: Dictionary, city_id: String) -> Dictionary:
	for city in region.get("cities", []):
		if str(city.get("id", "")) == city_id:
			return city.duplicate(true)
	return {}

static func advance_ai(region_source: Dictionary, ticks: int = 1) -> Dictionary:
	var region := sanitize_region(region_source)
	for _step in range(clampi(ticks, 0, 1000)):
		region.tick = int(region.tick) + 1
		for index in region.cities.size():
			var city: Dictionary = region.cities[index]
			var growth := 1 + int(city.population / 18000)
			city.population = int(city.population) + growth
			city.gdp = int(city.gdp) + int(city.population / 900) + (12 if city.infrastructure.get("rail", false) else 0)
			city.treasury = int(city.treasury) + int(city.gdp / 1000)
			city.jobs = maxi(0, int(city.jobs) + int(city.gdp / 25000) - 1)
			city.happiness = clampi(int(city.happiness) + (1 if int(city.treasury) > 0 and int(city.jobs) > 0 else -2), 0, 100)
			city.food = maxi(0, int(city.food) + (8 if city.role == "agriculture_and_education" else -2))
			city.fuel = maxi(0, int(city.fuel) - (1 if city.infrastructure.get("port", false) else 0))
			if int(city.happiness) < 45:
				city.policy = "public_relief"
			elif int(city.gdp) > 90000:
				city.policy = "growth_and_trade"
			else:
				city.policy = "balanced"
			city.readiness = clampi(int(city.readiness) + (1 if city.treasury > 50000 else -1), 0, 100)
			region.cities[index] = city
	return region

static func set_relation(region_source: Dictionary, city_a: String, city_b: String, value: int) -> Dictionary:
	var region := sanitize_region(region_source)
	if get_city(region, city_a).is_empty() or get_city(region, city_b).is_empty() or city_a == city_b:
		return region
	region.relations[city_a + ":" + city_b] = clampi(value, -100, 100)
	region.relations[city_b + ":" + city_a] = clampi(value, -100, 100)
	return region

static func declare_war(region_source: Dictionary, attacker: String, defender: String) -> Dictionary:
	var region := sanitize_region(region_source)
	if attacker == defender or (attacker != "player" and get_city(region, attacker).is_empty()) or (defender != "player" and get_city(region, defender).is_empty()):
		return region
	for war in region.wars:
		if bool(war.get("active", false)) and ((war.attacker == attacker and war.defender == defender) or (war.attacker == defender and war.defender == attacker)):
			return region
	var war_id := int(region.next_war_id)
	region.next_war_id = war_id + 1
	region.wars.append({"id":war_id,"attacker":attacker,"defender":defender,"active":true,"battles":0,"loot":0})
	region.events.append({"tick":region.tick,"type":"war_declared","attacker":attacker,"defender":defender})
	return region

static func resolve_battle(region_source: Dictionary, war_id: int, district_id: String, attacker_wins: bool, loot_requested: int = 0) -> Dictionary:
	var region := sanitize_region(region_source)
	for war_index in region.wars.size():
		var war: Dictionary = region.wars[war_index]
		if int(war.id) != war_id or not bool(war.active):
			continue
		var defender_id := str(war.defender)
		var attacker_id := str(war.attacker)
		var district_found := false
		for city_index in region.cities.size():
			var city: Dictionary = region.cities[city_index]
			for district_index in city.districts.size():
				var district: Dictionary = city.districts[district_index]
				if str(district.id) != district_id or str(district.owner) != defender_id:
					continue
				district_found = true
				if attacker_wins:
					district.owner = attacker_id
					var loot := mini(maxi(0, loot_requested), int(city.treasury))
					city.treasury = int(city.treasury) - loot
					war.loot = int(war.loot) + loot
					if attacker_id == "player":
						region.player.treasury = int(region.player.treasury) + loot
					else:
						for attacker_index in region.cities.size():
							if str(region.cities[attacker_index].id) == attacker_id:
								region.cities[attacker_index].treasury = int(region.cities[attacker_index].treasury) + loot
					if str(district.kind) == "capital":
						war.active = false
						region.events.append({"tick":region.tick,"type":"capital_captured","city":defender_id,"by":attacker_id})
					else:
						region.events.append({"tick":region.tick,"type":"district_captured","district":district_id,"by":attacker_id})
				war.battles = int(war.battles) + 1
				city.districts[district_index] = district
				region.cities[city_index] = city
				break
			if district_found:
				break
		if not district_found:
			return region
		region.wars[war_index] = war
		return region
	return region

static func connect_city_infrastructure(region_source: Dictionary, city_id: String, mode: String, connected: bool) -> Dictionary:
	var region := sanitize_region(region_source)
	for index in region.cities.size():
		var city: Dictionary = region.cities[index]
		if str(city.id) == city_id and city.infrastructure.has(mode):
			city.infrastructure[mode] = connected
			region.cities[index] = city
	return region

static func get_region_report(region: Dictionary) -> Dictionary:
	var total_population := 0
	var total_gdp := 0
	var active_wars := 0
	for city in region.cities:
		total_population += int(city.population)
		total_gdp += int(city.gdp)
	for war in region.wars:
		if bool(war.active):
			active_wars += 1
	return {"cities":region.cities.size(),"population":total_population,"gdp":total_gdp,"active_wars":active_wars,"tick":region.tick}
