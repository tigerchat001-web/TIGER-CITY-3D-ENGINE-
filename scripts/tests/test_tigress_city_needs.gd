extends SceneTree
const Analyzer = preload("res://scripts/tigress_city_needs.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("TIGRESS CITY NEEDS TEST FAILED: " + message)
		quit(1)

func _run() -> void:
	var healthy := Analyzer.analyze({
		"population": 40, "happiness": 90, "power_coverage": 100, "water_coverage": 100,
		"sewer_coverage": 100, "jobs": 30, "employment": 80, "income": 12,
		"homes": 5, "roads": 8, "clinics": 1, "schools": 1, "police": 1,
		"fire_stations": 1, "waste_facilities": 1, "transit_coverage": 80
	})
	_check(healthy.is_empty(), "healthy city must not receive false alerts")

	var struggling := Analyzer.analyze({
		"population": 60, "happiness": 30, "power_coverage": 20, "water_coverage": 40,
		"sewer_coverage": 25, "jobs": 2, "employment": 10, "income": -5,
		"homes": 5, "roads": 1, "clinics": 0, "schools": 0, "police": 0,
		"fire_stations": 0, "waste_facilities": 0, "health_coverage": 0, "education_coverage": 0,
		"police_coverage": 0, "fire_coverage": 0, "waste_coverage": 0, "transit_coverage": 10
	})
	_check(struggling.size() >= 10, "multiple real city deficiencies must produce alerts")
	_check(str(struggling[0].id) == "power", "highest-priority utility deficiency must be first")
	_check(ids.is_empty(), "alert ID collection starts empty")
	for index in range(1, struggling.size()):
		_check(int(struggling[index - 1].priority) >= int(struggling[index].priority), "alerts must be sorted by descending priority")
	var ids := {}
	for alert in struggling:
		_check(not ids.has(alert.id), "alert IDs must be unique")
		ids[alert.id] = true
		_check(not str(alert.action).is_empty(), "every alert must offer an actionable recommendation")

	var small_city := Analyzer.analyze({"population": 0, "happiness": 100})
	_check(small_city.is_empty(), "an empty starting city must not receive population-dependent warnings")
	print("TIGRESS CITY NEEDS TESTS PASSED: healthy/deficient states, priority ordering, unique alerts and empty-city behavior")
	quit(0)
