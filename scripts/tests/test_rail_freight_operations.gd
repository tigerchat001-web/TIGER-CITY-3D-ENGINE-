extends SceneTree

const RailFreight = preload("res://scripts/rail_freight_operations.gd")
var _failures := 0

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _initialize() -> void:
	var inventory := {"food": 100, "electronics": 20}
	var cargo: Dictionary = {}
	var loaded := RailFreight.load_from_inventory(inventory, cargo, "food", 70, 80)
	inventory = loaded.inventory
	cargo = loaded.cargo
	_expect(int(loaded.loaded) == 70, "freight train should load requested available goods")
	_expect(int(inventory.food) == 30, "loading must debit industry inventory")
	var second := RailFreight.load_from_inventory(inventory, cargo, "electronics", 30, 80)
	inventory = second.inventory
	cargo = second.cargo
	_expect(int(second.loaded) == 10, "loading must respect remaining train capacity")
	_expect(int(cargo.food) + int(cargo.electronics) == 80, "cargo must never exceed train capacity")
	var delivered := RailFreight.unload_to_market(cargo)
	_expect(int(delivered.units) == 80, "unload must count delivered units")
	_expect(int(delivered.revenue) == 800, "market settlement must use catalogue unit prices")
	_expect(delivered.cargo.is_empty(), "successful unload must clear onboard cargo")
	if _failures == 0:
		print("RAIL_FREIGHT_OPERATIONS_TESTS_PASSED")
		quit(0)
	else:
		push_error("RAIL_FREIGHT_OPERATIONS_TESTS_FAILED=" + str(_failures))
		quit(1)
