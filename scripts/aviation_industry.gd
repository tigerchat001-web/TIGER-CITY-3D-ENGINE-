extends RefCounted
## Deterministic, saveable aircraft manufacturing queue.
## This is the first simulation layer; no aircraft model is claimed until its GLB exists.
const AviationCatalog = preload("res://scripts/aviation_catalog.gd")

var factory_type := ""
var factory_capacity := 1
var material_stock: Dictionary = {"metal": 0, "electronics": 0, "engines": 0}
var orders: Dictionary = {}
var aircraft_inventory: Dictionary = {}

func configure(factory_kind: String, capacity: int = 1) -> bool:
	if not ["passenger", "cargo", "military"].has(factory_kind) or capacity <= 0:
		return false
	factory_type = factory_kind
	factory_capacity = capacity
	return true

func add_materials(material: String, quantity: int) -> bool:
	if not material_stock.has(material) or quantity <= 0:
		return false
	material_stock[material] = int(material_stock[material]) + quantity
	return true

func start_order(order_id: String, aircraft_kind: String, quantity: int) -> bool:
	if factory_type.is_empty() or order_id.strip_edges().is_empty() or quantity <= 0 or orders.has(order_id):
		return false
	var entry := AviationCatalog.get_entry(aircraft_kind)
	if entry.is_empty() or str(entry.factory) != factory_type:
		return false
	var required := {
		"metal": int(entry.metal) * quantity,
		"electronics": int(entry.electronics) * quantity,
		"engines": int(entry.engines) * quantity
	}
	for material in required:
		if int(material_stock[material]) < int(required[material]):
			return false
	for material in required:
		material_stock[material] = int(material_stock[material]) - int(required[material])
	orders[order_id] = {
		"aircraft_kind": aircraft_kind,
		"quantity": quantity,
		"work_total": float(entry.work_units) * float(quantity),
		"work_done": 0.0,
		"status": "producing"
	}
	return true

func advance_production(work_units: float) -> void:
	if work_units <= 0.0:
		return
	for order_id in orders.keys():
		var order: Dictionary = orders[order_id]
		if str(order.status) != "producing":
			continue
		order.work_done = minf(float(order.work_total), float(order.work_done) + work_units * float(factory_capacity))
		if float(order.work_done) >= float(order.work_total):
			order.status = "complete"
			var kind := str(order.aircraft_kind)
			aircraft_inventory[kind] = int(aircraft_inventory.get(kind, 0)) + int(order.quantity)
		orders[order_id] = order

func save_state() -> Dictionary:
	return {
		"factory_type": factory_type,
		"factory_capacity": factory_capacity,
		"material_stock": material_stock.duplicate(true),
		"orders": orders.duplicate(true),
		"aircraft_inventory": aircraft_inventory.duplicate(true)
	}

func load_state(data: Dictionary) -> bool:
	if not data.has("factory_type") or not data.has("factory_capacity") or not data.has("material_stock") or not data.has("orders") or not data.has("aircraft_inventory"):
		return false
	if typeof(data.material_stock) != TYPE_DICTIONARY or typeof(data.orders) != TYPE_DICTIONARY or typeof(data.aircraft_inventory) != TYPE_DICTIONARY:
		return false
	var candidate_type := str(data.factory_type)
	var candidate_capacity := int(data.factory_capacity)
	if not candidate_type.is_empty() and not ["passenger", "cargo", "military"].has(candidate_type):
		return false
	if candidate_capacity <= 0:
		return false
	for material in ["metal", "electronics", "engines"]:
		if not data.material_stock.has(material) or int(data.material_stock[material]) < 0:
			return false
	for order_id in data.orders:
		var order: Dictionary = data.orders[order_id]
		if not order.has("aircraft_kind") or not order.has("quantity") or not order.has("work_total") or not order.has("work_done") or not order.has("status"):
			return false
		var order_entry := AviationCatalog.get_entry(str(order.aircraft_kind))
		if order_entry.is_empty() or str(order_entry.factory) != candidate_type or int(order.quantity) <= 0:
			return false
		if not ["producing", "complete"].has(str(order.status)):
			return false
		if float(order.work_done) < 0.0 or float(order.work_total) <= 0.0 or float(order.work_done) > float(order.work_total):
			return false
	for aircraft_kind in data.aircraft_inventory:
		if AviationCatalog.get_entry(str(aircraft_kind)).is_empty() or int(data.aircraft_inventory[aircraft_kind]) < 0:
			return false
	factory_type = candidate_type
	factory_capacity = candidate_capacity
	material_stock = data.material_stock.duplicate(true)
	orders = data.orders.duplicate(true)
	aircraft_inventory = data.aircraft_inventory.duplicate(true)
	return true
