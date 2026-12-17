extends RefCounted
## Runtime city industry: producers generate inputs, factories consume them and
## create traceable finished goods. It is deterministic and saveable.
const IndustryCatalog = preload("res://scripts/industry_catalog.gd")

var inventory: Dictionary = {}
var facility_counts: Dictionary = {}
var active_batches: Dictionary = {}
var produced_totals: Dictionary = {}
var blocked_facilities: Dictionary = {}

func _init() -> void:
	for resource in IndustryCatalog.resources():
		inventory[str(resource.id)] = 0
		produced_totals[str(resource.id)] = 0

func rebuild_from_buildings(placed_items: Array) -> void:
	facility_counts.clear()
	for item in placed_items:
		var kind := str(item.get("kind", ""))
		if not kind.is_empty():
			facility_counts[kind] = int(facility_counts.get(kind, 0)) + 1

func add_inventory(resource_id: String, quantity: int) -> bool:
	if IndustryCatalog.resource(resource_id).is_empty() or quantity <= 0:
		return false
	inventory[resource_id] = int(inventory.get(resource_id, 0)) + quantity
	return true

func tick(minutes: float) -> void:
	if minutes <= 0.0:
		return
	blocked_facilities.clear()
	_generate_raw_materials(minutes)
	for recipe in IndustryCatalog.recipes():
		var facility := str(recipe.facility)
		var count := int(facility_counts.get(facility, 0))
		if count <= 0:
			continue
		var batch_key := str(recipe.id)
		var batch: Dictionary = active_batches.get(batch_key, {"progress": 0.0, "running": false})
		if not bool(batch.get("running", false)):
			if _reserve_inputs(recipe):
				batch = {"progress": 0.0, "running": true, "facility": facility}
			else:
				blocked_facilities[facility] = {"recipe": batch_key, "missing": _missing_inputs(recipe)}
		if bool(batch.get("running", false)):
			batch.progress = float(batch.get("progress", 0.0)) + minutes * float(count)
			if float(batch.progress) >= float(recipe.work):
				_complete_outputs(recipe)
				batch = {"progress": 0.0, "running": false, "facility": facility}
		active_batches[batch_key] = batch

func _generate_raw_materials(minutes: float) -> void:
	# Industrial buildings double as visible source/processing sites. This keeps
	# the first city playable while still requiring factories to consume inputs.
	var rates := {
		"industrial_food": {"grain": 2.0},
		"industrial_depot": {"stone": 1.5, "coal": 1.0},
		"industrial_steel": {"iron_ore": 1.0},
		"industrial_refinery": {"crude_oil": 1.0},
		"industrial_research": {"silicon": 0.7},
		"water": {"water": 2.0},
		"water_tower": {"water": 1.0}
	}
	for facility in rates:
		var count := int(facility_counts.get(facility, 0))
		if count <= 0:
			continue
		for resource_id in rates[facility]:
			var amount := int(floor(float(rates[facility][resource_id]) * minutes * float(count)))
			if amount > 0:
				inventory[resource_id] = int(inventory.get(resource_id, 0)) + amount
				produced_totals[resource_id] = int(produced_totals.get(resource_id, 0)) + amount

func _reserve_inputs(recipe: Dictionary) -> bool:
	for resource_id in recipe.inputs:
		if int(inventory.get(str(resource_id), 0)) < int(recipe.inputs[resource_id]):
			return false
	for resource_id in recipe.inputs:
		inventory[str(resource_id)] -= int(recipe.inputs[resource_id])
	return true

func _missing_inputs(recipe: Dictionary) -> Dictionary:
	var missing := {}
	for resource_id in recipe.inputs:
		var need := int(recipe.inputs[resource_id])
		var have := int(inventory.get(str(resource_id), 0))
		if have < need:
			missing[str(resource_id)] = need - have
	return missing

func _complete_outputs(recipe: Dictionary) -> void:
	for resource_id in recipe.outputs:
		var amount := int(recipe.outputs[resource_id])
		inventory[str(resource_id)] = int(inventory.get(str(resource_id), 0)) + amount
		produced_totals[str(resource_id)] = int(produced_totals.get(str(resource_id), 0)) + amount

func status() -> Dictionary:
	return {"inventory": inventory.duplicate(true), "facilities": facility_counts.duplicate(true), "active_batches": active_batches.duplicate(true), "produced_totals": produced_totals.duplicate(true), "blocked_facilities": blocked_facilities.duplicate(true)}

func save_state() -> Dictionary:
	return status()

func load_state(data: Dictionary) -> bool:
	if not data.has("inventory") or not data.has("facilities") or not data.has("active_batches"):
		return false
	if typeof(data.inventory) != TYPE_DICTIONARY or typeof(data.facilities) != TYPE_DICTIONARY or typeof(data.active_batches) != TYPE_DICTIONARY:
		return false
	for resource in IndustryCatalog.resources():
		var resource_id := str(resource.id)
		if int(data.inventory.get(resource_id, -1)) < 0:
			return false
	inventory = data.inventory.duplicate(true)
	facility_counts = data.facilities.duplicate(true)
	active_batches = data.active_batches.duplicate(true)
	produced_totals = data.get("produced_totals", {}).duplicate(true)
	blocked_facilities = data.get("blocked_facilities", {}).duplicate(true)
	return true
