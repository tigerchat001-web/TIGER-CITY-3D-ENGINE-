extends RefCounted
## Data-driven 50-mission campaign. Objectives are evaluated only against live city metrics.
const CAMPAIGN := [
	{
		"id": 1, "chapter": "City Foundations", "title": "First homes",
		"dialogue": "Mayor, citizens need safe places to live. Build two homes to establish the first neighbourhood.", "requirements": [{"metric":"homes","op":">=","target":2,"label":"Homes"}],
		"reward": 500, "xp": 1000
	},
	{
		"id": 2, "chapter": "City Foundations", "title": "Connect the neighbourhood",
		"dialogue": "A neighbourhood needs connected streets. Lay four road sections.", "requirements": [{"metric":"roads","op":">=","target":4,"label":"Road sections"}],
		"reward": 575, "xp": 1025
	},
	{
		"id": 3, "chapter": "City Foundations", "title": "Welcome residents",
		"dialogue": "Your first homes are ready. Grow the population to at least twelve residents.", "requirements": [{"metric":"population","op":">=","target":12,"label":"Residents"}],
		"reward": 650, "xp": 1050
	},
	{
		"id": 4, "chapter": "City Foundations", "title": "Open local trade",
		"dialogue": "Residents need nearby shops. Build one commercial building.", "requirements": [{"metric":"shops","op":">=","target":1,"label":"Shops"}],
		"reward": 725, "xp": 1075
	},
	{
		"id": 5, "chapter": "City Foundations", "title": "A happy beginning",
		"dialogue": "A successful city begins with satisfied citizens. Reach 55% happiness.", "requirements": [{"metric":"happiness","op":">=","target":55,"label":"Happiness"}],
		"reward": 800, "xp": 1100
	},
	{
		"id": 6, "chapter": "Essential Services", "title": "Power the neighbourhood",
		"dialogue": "Provide dependable electricity. Reach 80% power coverage.", "requirements": [{"metric":"power_coverage","op":">=","target":80,"label":"Power coverage"}],
		"reward": 875, "xp": 1125
	},
	{
		"id": 7, "chapter": "Essential Services", "title": "Bring clean water",
		"dialogue": "Connect enough water capacity and pipes to reach 80% water coverage.", "requirements": [{"metric":"water_coverage","op":">=","target":80,"label":"Water coverage"}],
		"reward": 950, "xp": 1150
	},
	{
		"id": 8, "chapter": "Essential Services", "title": "Keep the city clean",
		"dialogue": "Build and connect sanitation infrastructure until sewer coverage reaches 80%.", "requirements": [{"metric":"sewer_coverage","op":">=","target":80,"label":"Sewer coverage"}],
		"reward": 1025, "xp": 1175
	},
	{
		"id": 9, "chapter": "Essential Services", "title": "Care for your people",
		"dialogue": "Build a clinic or hospital to provide healthcare.", "requirements": [{"metric":"clinics","op":">=","target":1,"label":"Healthcare facilities"}],
		"reward": 1100, "xp": 1200
	},
	{
		"id": 10, "chapter": "Essential Services", "title": "Educate the next generation",
		"dialogue": "Build a school to serve families in the city.", "requirements": [{"metric":"schools","op":">=","target":1,"label":"Schools"}],
		"reward": 1175, "xp": 1225
	},
	{
		"id": 11, "chapter": "City Economy", "title": "Start local production",
		"dialogue": "Build an industrial facility to create jobs and goods.", "requirements": [{"metric":"factories","op":">=","target":1,"label":"Industrial facilities"}],
		"reward": 1250, "xp": 1250
	},
	{
		"id": 12, "chapter": "City Economy", "title": "Create employment",
		"dialogue": "Provide at least 20 available jobs for residents.", "requirements": [{"metric":"jobs","op":">=","target":20,"label":"Available jobs"}],
		"reward": 1325, "xp": 1275
	},
	{
		"id": 13, "chapter": "City Economy", "title": "Connect workers to opportunity",
		"dialogue": "Ensure at least 60% employment coverage.", "requirements": [{"metric":"employment","op":">=","target":60,"label":"Employment coverage"}],
		"reward": 1400, "xp": 1300
	},
	{
		"id": 14, "chapter": "City Economy", "title": "Grow the city treasury",
		"dialogue": "Reach a positive operating income per minute.", "requirements": [{"metric":"income","op":">=","target":1,"label":"Net income per minute"}],
		"reward": 1475, "xp": 1325
	},
	{
		"id": 15, "chapter": "City Economy", "title": "Balance business and taxes",
		"dialogue": "Keep the tax rate at or below 12% while maintaining 55% happiness.", "requirements": [{"metric":"tax_rate","op":"<=","target":12,"label":"Tax rate"},{"metric":"happiness","op":">=","target":55,"label":"Happiness"}],
		"reward": 1550, "xp": 1350
	},
	{
		"id": 16, "chapter": "Health and Education", "title": "Expand medical care",
		"dialogue": "Increase healthcare provision with a second clinic or hospital.", "requirements": [{"metric":"clinics","op":">=","target":2,"label":"Healthcare facilities"}],
		"reward": 1625, "xp": 1375
	},
	{
		"id": 17, "chapter": "Health and Education", "title": "Build learning capacity",
		"dialogue": "Provide at least two schools for growing neighbourhoods.", "requirements": [{"metric":"schools","op":">=","target":2,"label":"Schools"}],
		"reward": 1700, "xp": 1400
	},
	{
		"id": 18, "chapter": "Health and Education", "title": "Support a growing population",
		"dialogue": "Reach at least 40 residents.", "requirements": [{"metric":"population","op":">=","target":40,"label":"Residents"}],
		"reward": 1775, "xp": 1425
	},
	{
		"id": 19, "chapter": "Health and Education", "title": "Improve living standards",
		"dialogue": "Raise city happiness to at least 65%.", "requirements": [{"metric":"happiness","op":">=","target":65,"label":"Happiness"}],
		"reward": 1850, "xp": 1450
	},
	{
		"id": 20, "chapter": "Health and Education", "title": "Connect homes to services",
		"dialogue": "Reach at least 70% transit coverage for residential areas.", "requirements": [{"metric":"transit_coverage","op":">=","target":70,"label":"Transit coverage"}],
		"reward": 1925, "xp": 1475
	},
	{
		"id": 21, "chapter": "Public Safety", "title": "Establish public safety",
		"dialogue": "Build a police station to protect residents.", "requirements": [{"metric":"police","op":">=","target":1,"label":"Police stations"}],
		"reward": 2000, "xp": 1500
	},
	{
		"id": 22, "chapter": "Public Safety", "title": "Prepare for emergencies",
		"dialogue": "Build a fire station for emergency response.", "requirements": [{"metric":"fire_stations","op":">=","target":1,"label":"Fire stations"}],
		"reward": 2075, "xp": 1525
	},
	{
		"id": 23, "chapter": "Public Safety", "title": "Expand emergency coverage",
		"dialogue": "Provide two fire/police facilities combined.", "requirements": [{"metric":"safety_facilities","op":">=","target":2,"label":"Safety facilities"}],
		"reward": 2150, "xp": 1550
	},
	{
		"id": 24, "chapter": "Public Safety", "title": "Protect a larger community",
		"dialogue": "Reach 75 residents while maintaining at least 60% happiness.", "requirements": [{"metric":"population","op":">=","target":75,"label":"Residents"}],
		"reward": 2225, "xp": 1575
	},
	{
		"id": 25, "chapter": "Public Safety", "title": "Maintain a safe city",
		"dialogue": "Reach at least 75% happiness.", "requirements": [{"metric":"happiness","op":">=","target":75,"label":"Happiness"}],
		"reward": 2300, "xp": 1600
	},
	{
		"id": 26, "chapter": "Transport and Logistics", "title": "Start public transport",
		"dialogue": "Build two bus stops to prepare a public transport route.", "requirements": [{"metric":"bus_stops","op":">=","target":2,"label":"Bus stops"}],
		"reward": 2375, "xp": 1625
	},
	{
		"id": 27, "chapter": "Transport and Logistics", "title": "Move goods by road",
		"dialogue": "Complete three cargo deliveries through the city.", "requirements": [{"metric":"freight_deliveries","op":">=","target":3,"label":"Cargo deliveries"}],
		"reward": 2450, "xp": 1650
	},
	{
		"id": 28, "chapter": "Transport and Logistics", "title": "Connect the railway",
		"dialogue": "Build at least four rail sections.", "requirements": [{"metric":"rail","op":">=","target":4,"label":"Rail sections"}],
		"reward": 2525, "xp": 1675
	},
	{
		"id": 29, "chapter": "Transport and Logistics", "title": "Open the seaport",
		"dialogue": "Build a cargo harbor for trade.", "requirements": [{"metric":"harbors","op":">=","target":1,"label":"Cargo harbors"}],
		"reward": 2600, "xp": 1700
	},
	{
		"id": 30, "chapter": "Transport and Logistics", "title": "Improve mobility",
		"dialogue": "Reach 80% transit coverage.", "requirements": [{"metric":"transit_coverage","op":">=","target":80,"label":"Transit coverage"}],
		"reward": 2675, "xp": 1725
	},
	{
		"id": 31, "chapter": "Community Development", "title": "Create green space",
		"dialogue": "Build two parks for recreation.", "requirements": [{"metric":"parks","op":">=","target":2,"label":"Parks"}],
		"reward": 2750, "xp": 1750
	},
	{
		"id": 32, "chapter": "Community Development", "title": "Plant an urban canopy",
		"dialogue": "Plant at least ten trees across the city.", "requirements": [{"metric":"trees","op":">=","target":10,"label":"Trees"}],
		"reward": 2825, "xp": 1775
	},
	{
		"id": 33, "chapter": "Community Development", "title": "Manage city waste",
		"dialogue": "Build waste-management infrastructure.", "requirements": [{"metric":"waste_facilities","op":">=","target":1,"label":"Waste facilities"}],
		"reward": 2900, "xp": 1800
	},
	{
		"id": 34, "chapter": "Community Development", "title": "Grow a thriving community",
		"dialogue": "Reach at least 100 residents.", "requirements": [{"metric":"population","op":">=","target":100,"label":"Residents"}],
		"reward": 2975, "xp": 1825
	},
	{
		"id": 35, "chapter": "Community Development", "title": "Keep quality of life high",
		"dialogue": "Maintain at least 80% happiness.", "requirements": [{"metric":"happiness","op":">=","target":80,"label":"Happiness"}],
		"reward": 3050, "xp": 1850
	},
	{
		"id": 36, "chapter": "Smart City and Clean Energy", "title": "Expand clean power",
		"dialogue": "Build at least two power generation facilities.", "requirements": [{"metric":"power_facilities","op":">=","target":2,"label":"Power facilities"}],
		"reward": 3125, "xp": 1875
	},
	{
		"id": 37, "chapter": "Smart City and Clean Energy", "title": "Modernise the economy",
		"dialogue": "Provide at least 100 jobs.", "requirements": [{"metric":"jobs","op":">=","target":100,"label":"Available jobs"}],
		"reward": 3200, "xp": 1900
	},
	{
		"id": 38, "chapter": "Smart City and Clean Energy", "title": "Connect the whole city",
		"dialogue": "Reach 90% transit coverage.", "requirements": [{"metric":"transit_coverage","op":">=","target":90,"label":"Transit coverage"}],
		"reward": 3275, "xp": 1925
	},
	{
		"id": 39, "chapter": "Smart City and Clean Energy", "title": "Strengthen essential networks",
		"dialogue": "Maintain at least 90% power and water coverage.", "requirements": [{"metric":"power_coverage","op":">=","target":90,"label":"Power coverage"},{"metric":"water_coverage","op":">=","target":90,"label":"Water coverage"}],
		"reward": 3350, "xp": 1950
	},
	{
		"id": 40, "chapter": "Smart City and Clean Energy", "title": "Lead with sustainability",
		"dialogue": "Maintain at least 85% happiness.", "requirements": [{"metric":"happiness","op":">=","target":85,"label":"Happiness"}],
		"reward": 3425, "xp": 1975
	},
	{
		"id": 41, "chapter": "International City", "title": "Welcome international travellers",
		"dialogue": "Build an airport.", "requirements": [{"metric":"airports","op":">=","target":1,"label":"Airports"}],
		"reward": 3500, "xp": 2000
	},
	{
		"id": 42, "chapter": "International City", "title": "Grow higher education",
		"dialogue": "Build a university campus.", "requirements": [{"metric":"universities","op":">=","target":1,"label":"Universities"}],
		"reward": 3575, "xp": 2025
	},
	{
		"id": 43, "chapter": "International City", "title": "Build a global business district",
		"dialogue": "Build a skyscraper.", "requirements": [{"metric":"skyscrapers","op":">=","target":1,"label":"Skyscrapers"}],
		"reward": 3650, "xp": 2050
	},
	{
		"id": 44, "chapter": "International City", "title": "Expand international trade",
		"dialogue": "Complete at least ten cargo deliveries.", "requirements": [{"metric":"freight_deliveries","op":">=","target":10,"label":"Cargo deliveries"}],
		"reward": 3725, "xp": 2075
	},
	{
		"id": 45, "chapter": "International City", "title": "Attract a larger population",
		"dialogue": "Reach at least 200 residents.", "requirements": [{"metric":"population","op":">=","target":200,"label":"Residents"}],
		"reward": 3800, "xp": 2100
	},
	{
		"id": 46, "chapter": "Metropolis", "title": "Build a metropolitan skyline",
		"dialogue": "Build three skyscrapers.", "requirements": [{"metric":"skyscrapers","op":">=","target":3,"label":"Skyscrapers"}],
		"reward": 3875, "xp": 2125
	},
	{
		"id": 47, "chapter": "Metropolis", "title": "Support metropolitan employment",
		"dialogue": "Provide at least 250 available jobs.", "requirements": [{"metric":"jobs","op":">=","target":250,"label":"Available jobs"}],
		"reward": 3950, "xp": 2150
	},
	{
		"id": 48, "chapter": "Metropolis", "title": "Deliver city-wide services",
		"dialogue": "Maintain at least 95% water and sewer coverage.", "requirements": [{"metric":"water_coverage","op":">=","target":95,"label":"Water coverage"},{"metric":"sewer_coverage","op":">=","target":95,"label":"Sewer coverage"}],
		"reward": 4025, "xp": 2175
	},
	{
		"id": 49, "chapter": "Metropolis", "title": "Create a resilient metropolis",
		"dialogue": "Maintain at least 90% happiness.", "requirements": [{"metric":"happiness","op":">=","target":90,"label":"Happiness"}],
		"reward": 4100, "xp": 2200
	},
	{
		"id": 50, "chapter": "Metropolis", "title": "Become a City Champion",
		"dialogue": "Reach 300 residents and maintain 85% happiness.", "requirements": [{"metric":"population","op":">=","target":300,"label":"Residents"},{"metric":"happiness","op":">=","target":85,"label":"Happiness"}],
		"reward": 4175, "xp": 2225
	}
]

static func mission_count() -> int:
	return CAMPAIGN.size()

static func get_mission(index: int) -> Dictionary:
	if index < 0 or index >= CAMPAIGN.size():
		return {}
	return CAMPAIGN[index].duplicate(true)

static func evaluate(index: int, metrics: Dictionary) -> Dictionary:
	var mission := get_mission(index)
	if mission.is_empty():
		return {"valid": false, "complete": false, "progress": 0, "total": 0, "details": []}
	var details: Array[String] = []
	var satisfied := 0
	var requirements: Array = mission.get("requirements", [])
	for requirement_value in requirements:
		var requirement: Dictionary = requirement_value
		var metric := str(requirement.get("metric", ""))
		var actual := float(metrics.get(metric, 0))
		var target := float(requirement.get("target", 0))
		var operator := str(requirement.get("op", ">="))
		var passed := false
		match operator:
			">=": passed = actual >= target
			"<=": passed = actual <= target
			"==": passed = is_equal_approx(actual, target)
		if passed:
			satisfied += 1
		var actual_text := str(int(actual)) if is_equal_approx(actual, round(actual)) else str(snappedf(actual, 0.1))
		details.append("%s: %s / %s %s" % [str(requirement.get("label", metric)), actual_text, operator, str(int(target))])
	return {
		"valid": true,
		"complete": not requirements.is_empty() and satisfied == requirements.size(),
		"progress": satisfied,
		"total": requirements.size(),
		"details": details,
		"mission": mission
	}

static func uses_metric(index: int, metric: String) -> bool:
	var mission := get_mission(index)
	for requirement_value in mission.get("requirements", []):
		if str(requirement_value.get("metric", "")) == metric:
			return true
	return false
