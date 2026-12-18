extends SceneTree
const Battle = preload("res://scripts/battlefield_simulation.gd")
var failed := false
func _initialize() -> void:
	call_deferred("_run")
func _expect(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error("BATTLEFIELD TEST FAILED: " + message)
func _run() -> void:
	var state := Battle.create_state()
	var player := Battle.deploy_unit(state,"player","infantry",Vector3.ZERO,5000,{"personnel":20,"fuel":100})
	_expect(player.ok,"infantry deployment should spend treasury and personnel")
	state = player.state
	var tank := Battle.deploy_unit(state,"player","m1a2",Vector3(-5,0,0),25000,{"personnel":10,"fuel":200})
	_expect(tank.ok and tank.fuel == 90,"armored vehicle deployment should reserve fuel")
	state = tank.state
	var enemy := Battle.deploy_unit(state,"northfield","support_squad",Vector3(10,0,0),5000)
	_expect(enemy.ok,"AI rival should deploy its own squad")
	state = enemy.state
	var player_id := str(player.unit_id)
	var enemy_id := str(enemy.unit_id)
	state = Battle.issue_order(state,player_id,"move",Vector3(8,0,0))
	state = Battle.advance(state,1.0)
	var moved := Battle.get_unit(state,player_id)
	_expect(float(moved.position[0]) > 0.0,"move order should advance unit position")
	state = Battle.issue_order(state,player_id,"attack",Vector3.ZERO,enemy_id)
	for _i in range(8):
		state = Battle.advance(state,0.5)
	var damaged := Battle.get_unit(state,enemy_id)
	_expect(int(damaged.health) < int(damaged.max_health),"attack order should resolve weapon damage inside range")
	_expect(int(Battle.get_unit(state,player_id).ammo) < 30,"weapons should consume ammunition")
	var special := Battle.deploy_unit(state,"player","special_forces",Vector3(-8,0,0),5000,{"personnel":8,"fuel":100})
	_expect(special.ok and special.personnel == 4,"special forces should deploy with personnel accounting")
	state = special.state
	var apc := Battle.deploy_unit(state,"player","apc",Vector3(-10,0,0),12000,{"personnel":12,"fuel":100})
	_expect(apc.ok and apc.fuel == 60,"APC should deploy with fuel and personnel accounting")
	state = apc.state
	var truck := Battle.deploy_unit(state,"player","military_truck",Vector3(-12,0,0),6000,{"personnel":4,"fuel":100})
	_expect(truck.ok and truck.fuel == 45,"military logistics truck should deploy with fuel accounting")
	state = truck.state
	var restored := Battle.sanitize_state(state)
	_expect(restored.units.size() == 6 and restored.events.size() > 0,"unit rosters and command history should survive save sanitization")
	var blocked := Battle.deploy_unit(state,"player","m1a2",Vector3.ZERO,10,{"personnel":1,"fuel":1})
	_expect(not blocked.ok,"deployment must reject insufficient budget and supplies")
	if failed:
		push_error("BATTLEFIELD_TESTS: FAIL")
	else:
		print("BATTLEFIELD_TESTS: PASS")
	quit(1 if failed else 0)
