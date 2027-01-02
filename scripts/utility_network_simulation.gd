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


static func network_coverage(items: Array, pipe_kind: String, facility_kinds: Array, population: int, total_homes: int, state: Dictionary) -> Dictionary:
	# Calculate supply independently for each connected utility component.
	# Capacity at a disconnected plant can no longer subsidize another district.
	if population <= 0 or total_homes <= 0:
		return {"coverage": 100, "connected_homes": total_homes, "capacity": 0, "served_population": population}
	var pipe_cells: Dictionary = {}
	var facilities_by_cell: Dictionary = {}
	var homes: Array[Vector2i] = []
	for item in items:
		if not (item is Dictionary):
			continue
		var kind := str(item.get("kind", ""))
		var cell := Vector2i(roundi(float(item.get("x", 0.0)) / 4.0), roundi(float(item.get("z", 0.0)) / 4.0))
		if kind == pipe_kind:
			pipe_cells[cell] = true
		elif facility_kinds.has(kind):
			if not facilities_by_cell.has(cell):
				facilities_by_cell[cell] = []
			facilities_by_cell[cell].append(item)
		elif kind == "residential":
			homes.append(cell)
	var outages: Dictionary = sanitize_state(state).outages
	var visited: Dictionary = {}
	var served_home_cells: Dictionary = {}
	var total_capacity := 0
	var served_population := 0.0
	var connected_homes := 0
	for facility_cell in facilities_by_cell.keys():
		if visited.has(facility_cell):
			continue
		var queue: Array[Vector2i] = [facility_cell]
		var component_cells: Dictionary = {facility_cell: true}
		var component_facilities: Array = []
		visited[facility_cell] = true
		var head := 0
		while head < queue.size():
			var current: Vector2i = queue[head]
			head += 1
			if facilities_by_cell.has(current):
				component_facilities.append_array(facilities_by_cell[current])
			for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var next_cell: Vector2i = current + offset
				if visited.has(next_cell):
					continue
				if pipe_cells.has(next_cell) or facilities_by_cell.has(next_cell):
					visited[next_cell] = true
					component_cells[next_cell] = true
					queue.append(next_cell)
		var component_homes := 0
		for home in homes:
			if served_home_cells.has(home):
				continue
			for offset in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if component_cells.has(home + offset):
					component_homes += 1
					served_home_cells[home] = true
					break
		connected_homes += component_homes
		var component_capacity := 0
		for facility in component_facilities:
			var original_kind := str(facility.get("kind", ""))
			var capacity_kind := original_kind
			if original_kind in ["solar_plant", "wind_turbine"]:
				capacity_kind = "power"
			elif original_kind == "water_tower":
				capacity_kind = "water"
			elif original_kind == "sewage_plant":
				capacity_kind = "waste"
			var unit_capacity := int(DEFAULT_CAPACITY.get(capacity_kind, 0))
			var facility_id := str(facility.get("id", ""))
			if facility_id.is_empty():
				facility_id = str(roundi(float(facility.get("x", 0.0)) * 100.0)) + ":" + str(roundi(float(facility.get("z", 0.0)) * 100.0)) + ":" + original_kind
			if unit_capacity > 0 and not outages.has(facility_id):
				component_capacity += unit_capacity
		total_capacity += component_capacity
		var component_demand := float(population) * float(component_homes) / float(total_homes)
		served_population += minf(component_demand, float(component_capacity))
	var coverage_score := mini(100, int(served_population / float(population) * 100.0))
	return {
		"coverage": coverage_score,
		"connected_homes": connected_homes,
		"capacity": total_capacity,
		"served_population": int(served_population)
	}
