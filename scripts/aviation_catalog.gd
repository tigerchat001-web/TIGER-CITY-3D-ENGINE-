extends RefCounted
## Data-only aircraft catalogue. Model paths are reservations, not proof that assets exist.
## Every entry has a distinct model path; availability is checked at runtime.
const ENTRIES := [
	{"kind":"aircraft_passenger_turboprop","name":"Regional passenger turboprop","category":"passenger","factory":"passenger","model":"assets/aviation/aircraft/passenger/air-001.glb","capacity":70,"cargo_capacity":4,"range_km":1500,"speed_kmh":520,"work_units":90,"metal":80,"electronics":18,"engines":2},
	{"kind":"aircraft_passenger_regional_jet","name":"Regional passenger jet","category":"passenger","factory":"passenger","model":"assets/aviation/aircraft/passenger/air-002.glb","capacity":100,"cargo_capacity":6,"range_km":3000,"speed_kmh":780,"work_units":130,"metal":110,"electronics":28,"engines":2},
	{"kind":"aircraft_passenger_narrowbody","name":"Single-aisle passenger jet","category":"passenger","factory":"passenger","model":"assets/aviation/aircraft/passenger/air-003.glb","capacity":190,"cargo_capacity":12,"range_km":6100,"speed_kmh":840,"work_units":180,"metal":160,"electronics":36,"engines":2},
	{"kind":"aircraft_passenger_widebody","name":"Long-haul widebody airliner","category":"passenger","factory":"passenger","model":"assets/aviation/aircraft/passenger/air-004.glb","capacity":330,"cargo_capacity":24,"range_km":12000,"speed_kmh":900,"work_units":280,"metal":260,"electronics":62,"engines":2},
	{"kind":"aircraft_cargo_turboprop","name":"Regional cargo turboprop","category":"cargo","factory":"cargo","model":"assets/aviation/aircraft/cargo/car-001.glb","capacity":18,"cargo_capacity":18,"range_km":1800,"speed_kmh":480,"work_units":105,"metal":100,"electronics":20,"engines":2},
	{"kind":"aircraft_cargo_jet","name":"Heavy cargo jet","category":"cargo","factory":"cargo","model":"assets/aviation/aircraft/cargo/car-002.glb","capacity":110,"cargo_capacity":110,"range_km":7500,"speed_kmh":860,"work_units":230,"metal":230,"electronics":48,"engines":4},
	{"kind":"aircraft_military_transport","name":"Military transport aircraft","category":"military","factory":"military","model":"assets/aviation/aircraft/military/mil-001.glb","capacity":90,"cargo_capacity":0,"range_km":5000,"speed_kmh":780,"work_units":220,"metal":220,"electronics":52,"engines":4},
	{"kind":"aircraft_military_patrol","name":"Maritime patrol aircraft","category":"military","factory":"military","model":"assets/aviation/aircraft/military/mil-003.glb","capacity":12,"cargo_capacity":0,"range_km":6500,"speed_kmh":740,"work_units":210,"metal":190,"electronics":88,"engines":2},
	{"kind":"aircraft_military_trainer","name":"Pilot training aircraft","category":"military","factory":"military","model":"assets/aviation/aircraft/military/mil-004.glb","capacity":2,"cargo_capacity":0,"range_km":1200,"speed_kmh":420,"work_units":75,"metal":65,"electronics":24,"engines":1},
	{"kind":"aircraft_military_fighter_jet","name":"Military fighter jet","category":"military","factory":"military","model":"assets/aviation/aircraft/military/mil-002.glb","capacity":2,"cargo_capacity":0,"range_km":2200,"speed_kmh":1800,"work_units":260,"metal":220,"electronics":100,"engines":2},
	{"kind":"aircraft_military_attack_helicopter","name":"Military attack helicopter","category":"military","factory":"military","model":"assets/models/military/aircraft/attack_helicopter.glb","capacity":4,"range_km":450,"speed_kmh":280,"work_units":170,"metal":120,"electronics":70,"engines":2}
]

static func entries() -> Array:
	return ENTRIES.duplicate(true)

static func get_entry(kind: String) -> Dictionary:
	for entry in ENTRIES:
		if str(entry.kind) == kind:
			return entry.duplicate(true)
	return {}

static func entries_for_category(category: String) -> Array:
	var result: Array = []
	for entry in ENTRIES:
		if str(entry.category) == category:
			result.append(entry.duplicate(true))
	return result

static func model_is_available(kind: String) -> bool:
	var entry := get_entry(kind)
	if entry.is_empty():
		return false
	var resource_path := "res://" + str(entry.model)
	# CI regression scripts run before the editor import phase. Check the committed
	# source file here; runtime instantiation still uses ResourceLoader after import.
	return FileAccess.file_exists(resource_path) or ResourceLoader.exists(resource_path)
\n\nstatic func model_is_instantiable(kind: String) -> bool:\n\tvar entry := get_entry(kind)\n\tif entry.is_empty() or not model_is_available(kind):\n\t\treturn false\n\tvar resource_path := "res://" + str(entry.model)\n\tif not ResourceLoader.exists(resource_path):\n\t\treturn false\n\tvar packed := load(resource_path) as PackedScene\n\tif packed == null:\n\t\treturn false\n\tvar instance := packed.instantiate()\n\tif instance == null:\n\t\treturn false\n\tvar valid_root := instance is Node3D\n\tvar has_mesh := instance is MeshInstance3D or not instance.find_children("*", "MeshInstance3D", true, false).is_empty()\n\tinstance.free()\n\treturn valid_root and has_mesh\n