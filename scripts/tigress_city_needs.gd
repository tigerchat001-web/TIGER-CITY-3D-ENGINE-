extends RefCounted
## Deterministic city-needs analysis. Every alert is derived from live simulation metrics.
## Priority is 1..100; higher values must be shown first.
static func analyze(metrics: Dictionary) -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	var population := int(metrics.get("population", 0))
	var happiness := int(metrics.get("happiness", 100))
	var power := int(metrics.get("power_coverage", 100))
	var water := int(metrics.get("water_coverage", 100))
	var sewer := int(metrics.get("sewer_coverage", 100))
	var jobs := int(metrics.get("jobs", 0))
	var employment := int(metrics.get("employment", 100))
	var income := float(metrics.get("income", 0))
	var homes := int(metrics.get("homes", 0))
	var roads := int(metrics.get("roads", 0))
	var clinics := int(metrics.get("clinics", 0))
	var schools := int(metrics.get("schools", 0))
	var police := int(metrics.get("police", 0))
	var fire_stations := int(metrics.get("fire_stations", 0))
	var waste := int(metrics.get("waste_facilities", 0))
	var transit := int(metrics.get("transit_coverage", 100))

	_add_threshold(alerts, "power", "Electricity shortage", "Increase generation and connect the power network.", power, 80, 100, "Power coverage")
	_add_threshold(alerts, "water", "Water shortage", "Add water capacity and connect the water network.", water, 80, 98, "Water coverage")
	_add_threshold(alerts, "sewer", "Sanitation shortage", "Expand sewer infrastructure and network connections.", sewer, 80, 96, "Sewer coverage")
	_add_threshold(alerts, "happiness", "Citizen happiness is low", "Review taxes, services, pollution and neighbourhood quality.", happiness, 55, 94, "Happiness")
	if population >= 20 and clinics == 0:
		_add(alerts, "health", "Healthcare is missing", "Build a clinic or hospital for your residents.", 91, "Healthcare")
	if population >= 30 and schools == 0:
		_add(alerts, "education", "Education capacity is missing", "Build a school near residential districts.", 76, "Education")
	if population >= 20 and police == 0:
		_add(alerts, "police", "Police coverage is missing", "Build a police station to protect residents.", 88, "Public safety")
	if population >= 20 and fire_stations == 0:
		_add(alerts, "fire", "Fire response is missing", "Build a fire station for emergency response.", 86, "Fire response")
	if population >= 20 and waste == 0:
		_add(alerts, "waste", "Waste service is missing", "Build a waste-management facility.", 83, "Waste")
	if population >= 20 and employment < 50:
		_add(alerts, "employment", "Employment is insufficient", "Add commercial or industrial jobs and connect workers.", 82, "Employment")
	elif population >= 20 and jobs < int(ceil(float(population) * 0.25)):
		_add(alerts, "jobs", "Job capacity is low", "Develop workplaces to support the growing population.", 68, "Jobs")
	if population >= 30 and transit < 35:
		_add(alerts, "transit", "Public transport coverage is low", "Add bus stops and connect a public transport route.", 64, "Transit")
	if homes > 0 and roads < homes:
		_add(alerts, "roads", "Neighbourhood road access is limited", "Extend connected roads to serve residential buildings.", 73, "Road access")
	if income < 0:
		_add(alerts, "budget", "City finances are running a deficit", "Review tax policy and operating costs before expanding services.", 89, "Budget")
	alerts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.priority) == int(b.priority):
			return str(a.id) < str(b.id)
		return int(a.priority) > int(b.priority)
	)
	return alerts

static func _add_threshold(alerts: Array[Dictionary], id: String, title: String, action: String, actual: int, threshold: int, priority: int, metric: String) -> void:
	if actual < threshold:
		_add(alerts, id, title, action, priority, "%s: %d%% (target %d%%)" % [metric, actual, threshold])

static func _add(alerts: Array[Dictionary], id: String, title: String, action: String, priority: int, evidence: String) -> void:
	alerts.append({"id": id, "title": title, "action": action, "priority": priority, "evidence": evidence})
