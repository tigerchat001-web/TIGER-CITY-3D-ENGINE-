extends RefCounted
## Freight handling rules shared by the live rail simulation and regression tests.

const CARGO_CAPACITY := 80
const UNIT_PRICES := {
	"food": 8,
	"electronics": 24,
	"vehicle_parts": 32,
	"aircraft_parts": 55,
	"metal": 14,
	"bricks": 5,
	"fuel": 10
}

static func load_from_inventory(inventory: Dictionary, cargo: Dictionary, resource_id: String, requested: int, capacity: int = CARGO_CAPACITY) -> Dictionary:
	var next_inventory := inventory.duplicate(true)
	var next_cargo := cargo.duplicate(true)
	if not UNIT_PRICES.has(resource_id):
		return {"inventory": next_inventory, "cargo": next_cargo, "loaded": 0}
	var current_total := _total_units(next_cargo)
	var available := maxi(0, int(next_inventory.get(resource_id, 0)))
	var amount := mini(mini(available, maxi(0, requested)), maxi(0, capacity - current_total))
	if amount > 0:
		next_inventory[resource_id] = available - amount
		next_cargo[resource_id] = int(next_cargo.get(resource_id, 0)) + amount
	return {"inventory": next_inventory, "cargo": next_cargo, "loaded": amount}

static func unload_to_market(cargo: Dictionary) -> Dictionary:
	var revenue := 0
	var units := 0
	for resource_id in cargo:
		var amount := maxi(0, int(cargo[resource_id]))
		revenue += amount * int(UNIT_PRICES.get(str(resource_id), 0))
		if UNIT_PRICES.has(str(resource_id)):
			units += amount
	return {"revenue": revenue, "units": units, "cargo": {}}

static func _total_units(cargo: Dictionary) -> int:
	var total := 0
	for resource_id in cargo:
		total += maxi(0, int(cargo[resource_id]))
	return total
