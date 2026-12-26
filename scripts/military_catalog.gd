extends RefCounted
## Military asset catalogue. Each entry has an explicit source model path and deployment role.
const ENTRIES := [
	{"kind":"military_post","name":"Military Post Base","role":"Military base • gate, perimeter, towers and internal yard","model":"assets/buildings/military_post/runtime/Military_Post.glb","level":8,"cost":85000},
	{"kind":"military_m1a2","name":"M1A2 Abrams","role":"Main battle tank","model":"assets/models/military/vehicles/type_m1a2.glb","level":5,"cost":18000},
	{"kind":"military_m109a6","name":"M109A6 Paladin","role":"Self-propelled artillery","model":"assets/models/military/vehicles/type_m109a6.glb","level":7,"cost":14500},
	{"kind":"military_m777","name":"M777","role":"Towed howitzer","model":"assets/models/military/vehicles/type_m777.glb","level":6,"cost":9500},
	{"kind":"military_pac3","name":"Patriot PAC-3","role":"Air-defence launcher","model":"assets/models/military/vehicles/type_pac3.glb","level":12,"cost":22000,"deployment":"city"},
	{"kind":"military_hq9","name":"HQ-9","role":"Long-range air-defence system","model":"assets/models/military/vehicles/type_hq9.glb","level":14,"cost":24000,"deployment":"city"},
	{"kind":"military_phl03","name":"PHL-03","role":"Multiple-launch rocket system","model":"assets/models/military/vehicles/type_phl03.glb","level":10,"cost":19000},
	{"kind":"military_plz05","name":"PLZ-05","role":"Tracked self-propelled howitzer","model":"assets/models/military/vehicles/type_plz05.glb","level":9,"cost":17500},
	{"kind":"military_infantry","name":"Modern Infantry Soldier","role":"Ground personnel • imported static GLB model","model":"assets/models/military/personnel/modern_infantry_soldier.glb","level":1,"cost":600,"deployment":"battlefield","unit_kind":"infantry"},
	{"kind":"military_special_forces","name":"Special Forces Soldier","role":"Special operations personnel • imported static GLB model","model":"assets/models/military/personnel/special_forces_soldier.glb","level":4,"cost":1400,"deployment":"battlefield","unit_kind":"special_forces"},
	{"kind":"military_apc","name":"Armored Personnel Carrier","role":"Armoured troop transport • battlefield unit","model":"assets/models/military/vehicles/armored_personnel_carrier.glb","level":5,"cost":8000,"deployment":"battlefield","unit_kind":"apc"},
	{"kind":"military_transport_truck","name":"Military Transport Truck","role":"Military logistics transport • battlefield support unit","model":"assets/models/military/vehicles/military_transport_truck.glb","level":2,"cost":4500,"deployment":"battlefield","unit_kind":"military_truck"},
	{"kind":"military_fighter_jet","name":"Military Fighter Jet","role":"Air force aircraft • requires an operational military airbase","model":"assets/aviation/aircraft/military/mil-002.glb","level":12,"cost":48000,"deployment":"airbase"},
	{"kind":"military_attack_helicopter","name":"Attack Helicopter","role":"Air force helicopter • requires an operational military airbase","model":"assets/models/military/aircraft/attack_helicopter.glb","level":10,"cost":32000,"deployment":"airbase"},
	{"kind":"military_frigate","name":"Type 054A Military Frigate","role":"Naval vessel • requires a naval base and navigable water","model":"assets/models/military/naval/military_frigate_type_054a.glb","level":15,"cost":85000,"deployment":"naval"},
	{"kind":"military_barracks","name":"Military Barracks","role":"Military personnel accommodation and recruitment facility","model":"assets/models/military/buildings/military_barracks.glb","level":6,"cost":42000,"deployment":"city","footprint":7.0},
	{"kind":"military_headquarters","name":"Military Headquarters","role":"Command and administration facility","model":"assets/models/military/buildings/military_headquarters.glb","level":10,"cost":78000,"deployment":"city","footprint":9.0}
]

static func entries() -> Array:
	return ENTRIES.duplicate(true)

static func get_entry(kind: String) -> Dictionary:
	for entry in ENTRIES:
		if str(entry.kind) == kind:
			return entry.duplicate(true)
	return {}
