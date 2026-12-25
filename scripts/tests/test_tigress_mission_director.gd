extends SceneTree
const MissionDirector = preload("res://scripts/tigress_mission_director.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("TIGRESS MISSION TEST FAILED: " + message)
		quit(1)

func _run() -> void:
	_check(MissionDirector.mission_count() == 50, "campaign must contain exactly 50 missions")
	var titles := {}
	for index in range(50):
		var mission := MissionDirector.get_mission(index)
		_check(not mission.is_empty(), "mission %d must exist" % (index + 1))
		_check(not str(mission.get("title", "")).is_empty(), "mission %d needs a title" % (index + 1))
		_check(not str(mission.get("chapter", "")).is_empty(), "mission %d needs a chapter" % (index + 1))
		_check(not (mission.get("requirements", []) as Array).is_empty(), "mission %d needs objectives" % (index + 1))
		_check(not titles.has(mission.title), "mission titles must be unique")
		titles[mission.title] = true
	_check(MissionDirector.get_mission(-1).is_empty(), "negative mission index must be rejected")
	_check(MissionDirector.get_mission(50).is_empty(), "out-of-range mission index must be rejected")
	var first_fail := MissionDirector.evaluate(0, {"homes": 1})
	_check(bool(first_fail.valid) and not bool(first_fail.complete), "first mission must reject insufficient homes")
	_check(int(first_fail.progress) == 0, "unsatisfied objective progress must be zero")
	var first_pass := MissionDirector.evaluate(0, {"homes": 2})
	_check(bool(first_pass.complete), "first mission must pass with two homes")
	var dual := MissionDirector.evaluate(14, {"tax_rate": 10, "happiness": 54})
	_check(not bool(dual.complete) and int(dual.progress) == 1 and int(dual.total) == 2, "multi-objective mission must require every condition")
	dual = MissionDirector.evaluate(14, {"tax_rate": 10, "happiness": 55})
	_check(bool(dual.complete), "multi-objective mission must pass when all conditions are met")
	_check(MissionDirector.uses_metric(26, "freight_deliveries"), "freight mission must expose its live metric")
	var last := MissionDirector.evaluate(49, {"population": 300, "happiness": 85})
	_check(bool(last.complete), "final mission must require and accept both final objectives")
	print("TIGRESS MISSION DIRECTOR TESTS PASSED: 50 unique missions, objective evaluation, bounds and progression gates")
	quit(0)
