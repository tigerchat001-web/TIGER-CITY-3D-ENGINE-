extends RefCounted
## Deterministic fictional battlefield simulation. Damage and movement are game abstractions.
const WEAPONS := {
	"rifle":{"range":24.0,"damage":8,"ammo":30,"reload":1.2},
	"machine_gun":{"range":32.0,"damage":12,"ammo":80,"reload":1.5},
	"tank_cannon":{"range":90.0,"damage":48,"ammo":20,"reload":4.0},
	"anti_armor":{"range":55.0,"damage":36,"ammo":8,"reload":5.0},
	"unarmed":{"range":0.0,"damage":0,"ammo":0,"reload":999.0}
}
const UNIT_TYPES := {
	"infantry":{"health":100,"speed":3.6,"weapon":"rifle","personnel":4,"fuel":0,"cost":600},
	"support_squad":{"health":120,"speed":3.0,"weapon":"machine_gun","personnel":5,"fuel":0,"cost":950},
	"m1a2":{"health":650,"speed":7.0,"weapon":"tank_cannon","personnel":4,"fuel":90,"cost":18000},
	"anti_armor_team":{"health":90,"speed":3.2,"weapon":"anti_armor","personnel":3,"fuel":0,"cost":1200},
	"special_forces":{"health":125,"speed":4.3,"weapon":"machine_gun","personnel":4,"fuel":0,"cost":1600},
	"apc":{"health":360,"speed":8.2,"weapon":"machine_gun","personnel":8,"fuel":60,"cost":9000},
	"military_truck":{"health":180,"speed":9.0,"weapon":"unarmed","personnel":2,"fuel":45,"cost":4500}
}
const ORDERS := ["move","attack","defend","hold","retreat"]

static func create_state() -> Dictionary:
	return {"version":1,"next_unit_id":1,"elapsed":0.0,"units":[],"events":[]}

static func sanitize_state(source: Variant) -> Dictionary:
	var state := create_state()
	if not source is Dictionary or int(source.get("version",0)) != 1:
		return state
	state.next_unit_id = maxi(1,int(source.get("next_unit_id",1)))
	state.elapsed = maxf(0.0,float(source.get("elapsed",0.0)))
	state.units = source.get("units",[]).duplicate(true) if source.get("units",[]) is Array else []
	state.events = source.get("events",[]).duplicate(true) if source.get("events",[]) is Array else []
	for unit in state.units:
		if not unit is Dictionary:
			continue
		unit.health = clampi(int(unit.get("health",1)),0,int(unit.get("max_health",100)))
		unit.ammo = maxi(0,int(unit.get("ammo",0)))
		unit.order = str(unit.get("order","hold")) if str(unit.get("order","hold")) in ORDERS else "hold"
	return state

static func deploy_unit(source: Dictionary, owner: String, kind: String, position: Vector3, treasury: int, supplies: Dictionary = {}) -> Dictionary:
	var state := sanitize_state(source)
	if owner.strip_edges().is_empty() or not UNIT_TYPES.has(kind):
		return {"state":state,"ok":false,"reason":"invalid_unit"}
	var spec: Dictionary = UNIT_TYPES[kind]
	if treasury < int(spec.cost) or int(supplies.get("personnel",999999)) < int(spec.personnel) or int(supplies.get("fuel",999999)) < int(spec.fuel):
		return {"state":state,"ok":false,"reason":"insufficient_resources"}
	var weapon: Dictionary = WEAPONS[spec.weapon]
	var id := "BF-%04d" % int(state.next_unit_id)
	state.next_unit_id = int(state.next_unit_id) + 1
	state.units.append({"id":id,"owner":owner,"kind":kind,"position":[position.x,position.y,position.z],"health":int(spec.health),"max_health":int(spec.health),"speed":float(spec.speed),"weapon":str(spec.weapon),"ammo":int(weapon.ammo),"order":"hold","target_id":"","destination":[position.x,position.y,position.z],"reload":0.0,"active":true,"fuel":int(spec.fuel)})
	state.events.append({"type":"unit_deployed","unit_id":id,"owner":owner,"kind":kind})
	return {"state":state,"ok":true,"unit_id":id,"cost":int(spec.cost),"personnel":int(spec.personnel),"fuel":int(spec.fuel)}

static func issue_order(source: Dictionary, unit_id: String, order: String, destination: Vector3 = Vector3.ZERO, target_id: String = "") -> Dictionary:
	var state := sanitize_state(source)
	if not order in ORDERS:
		return state
	for i in state.units.size():
		var unit: Dictionary = state.units[i]
		if str(unit.id) == unit_id and bool(unit.active):
			unit.order = order
			unit.destination = [destination.x,destination.y,destination.z]
			unit.target_id = target_id
			state.units[i] = unit
			state.events.append({"type":"order_issued","unit_id":unit_id,"order":order})
			break
	return state

static func advance(source: Dictionary, delta: float) -> Dictionary:
	var state := sanitize_state(source)
	var dt := clampf(delta,0.0,0.5)
	state.elapsed = float(state.elapsed) + dt
	for i in state.units.size():
		var unit: Dictionary = state.units[i]
		if not bool(unit.active):
			continue
		var pos := Vector3(float(unit.position[0]),float(unit.position[1]),float(unit.position[2]))
		var destination := Vector3(float(unit.destination[0]),float(unit.destination[1]),float(unit.destination[2]))
		unit.reload = maxf(0.0,float(unit.reload)-dt)
		if str(unit.order) in ["move","retreat"] and pos.distance_to(destination) > 0.35:
			var step := minf(pos.distance_to(destination),float(unit.speed)*dt)
			pos = pos.move_toward(destination,step)
			unit.position = [pos.x,pos.y,pos.z]
			if pos.distance_to(destination) <= 0.35:
				unit.order = "hold" if str(unit.order) == "move" else "defend"
		state.units[i] = unit
	# Resolve each attacker once per simulation step; no real-world tactics are modeled.
	for i in state.units.size():
		var attacker: Dictionary = state.units[i]
		if not bool(attacker.active) or str(attacker.order) != "attack" or float(attacker.reload) > 0.0 or int(attacker.ammo) <= 0:
			continue
		var target_index := -1
		for j in state.units.size():
			if str(state.units[j].id) == str(attacker.target_id) and bool(state.units[j].active) and str(state.units[j].owner) != str(attacker.owner):
				target_index = j
				break
		if target_index < 0:
			continue
		var target: Dictionary = state.units[target_index]
		var a := Vector3(attacker.position[0],attacker.position[1],attacker.position[2])
		var b := Vector3(target.position[0],target.position[1],target.position[2])
		var weapon: Dictionary = WEAPONS[attacker.weapon]
		if a.distance_to(b) > float(weapon.range):
			continue
		target.health = maxi(0,int(target.health)-int(weapon.damage))
		target.active = int(target.health) > 0
		attacker.ammo = int(attacker.ammo)-1
		attacker.reload = float(weapon.reload)
		state.units[target_index] = target
		state.units[i] = attacker
		state.events.append({"type":"hit","attacker":attacker.id,"target":target.id,"damage":int(weapon.damage),"target_destroyed":not bool(target.active)})
	return state

static func get_unit(state: Dictionary, unit_id: String) -> Dictionary:
	for unit in state.get("units",[]):
		if str(unit.get("id","")) == unit_id:
			return unit.duplicate(true)
	return {}
