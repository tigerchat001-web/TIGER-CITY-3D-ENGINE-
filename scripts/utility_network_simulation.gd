extends RefCounted
## Capacity and outage accounting for city utility facilities.
## Connectivity remains authoritative in main.gd; this module limits the
## connected share by active generation/treatment capacity.

const DEFAULT_CAPACITY := {
	"power": 120,
	"water": 120,
	"waste": 120
}

static func create_state() -> Dictionary:
	return {"version": 1, "outages": {}}

static func sanitize_state(raw: Variant) -> Dictionary:
	var clean := create_state()
	if not (raw is Dictionary):
		return clean
	var outages: Variant = raw.get("outages", {})
	if outages is Dictionary:
		for facility_id in outages:
			var remaining := maxf(0.0, float(outages[facility_id]))
			if not str(facility_id).is_empty() and remaining > 0.0:
				clean.outages[str(facility_id)] = remaining
	return clean

static func set_outage(state: Dictionary, facility_id: String, duration_seconds: float) -> Dictionary:
	var next := sanitize_state(state)
	if facility_id.is_empty():
		return next
	if duration_seconds <= 0.0:
		next.outages.erase(facility_id)
	else:
		next.outages[facility_id] = duration_seconds
	return next

static func advance_outages(state: Dictionary, delta: float) -> Dictionary:
	var next := sanitize_state(state)
	var elapsed := maxf(0.0, delta)
	for facility_id in next.outages.keys():
		var remaining := maxf(0.0, float(next.outages[facility_id]) - elapsed)
		if remaining <= 0.0:
			next.outages.erase(facility_id)
		else:
			next.outages[facility_id] = remaining
	return next

static func active_capacity(facilities: Array, facility_kind: String, state: Dictionary) -> int:
	var outages: Dictionary = sanitize_state(state).outages
	var unit_capacity := int(DEFAULT_CAPACITY.get(facility_kind, 0))
	if unit_capacity <= 0:
		return 0
	var capacity := 0
	for facility in facilities:
		if not (facility is Dictionary) or str(facility.get("kind", "")) != facility_kind:
			continue
		var facility_id := str(facility.get("id", ""))
		if facility_id.is_empty():
			facility_id = str(roundi(float(facility.get("x", 0.0)) * 100.0)) + ":" + str(roundi(float(facility.get("z", 0.0)) * 100.0)) + ":" + facility_kind
		if not outages.has(facility_id):
			capacity += unit_capacity
	return capacity

static func coverage(capacity: int, demand: int, connected_homes: int, total_homes: int) -> int:
	if demand <= 0 or total_homes <= 0:
		return 100
	var network_score := mini(100, int(float(maxi(0, connected_homes)) / float(total_homes) * 100.0))
	var capacity_score := mini(100, int(float(maxi(0, capacity)) / float(demand) * 100.0))
	return mini(network_score, capacity_score)
