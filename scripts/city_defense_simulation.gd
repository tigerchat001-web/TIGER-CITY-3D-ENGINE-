extends RefCounted
## Abstract city-wide protection simulation for fictional gameplay incidents.
const DOMAINS := ["air", "ground", "sea"]
const FACILITY_RULES := {
 "military_headquarters":{"sensor_domains":["air","ground","sea"],"sensor_range":145.0,"response_range":70.0,"defense":{"air":12,"ground":24,"sea":8}},
 "military_post":{"sensor_domains":["air","ground","sea"],"sensor_range":85.0,"response_range":65.0,"defense":{"air":8,"ground":42,"sea":8}},
 "military_barracks":{"sensor_domains":["ground"],"sensor_range":42.0,"response_range":35.0,"defense":{"ground":18}},
 "military_pac3":{"sensor_domains":["air"],"sensor_range":110.0,"response_range":105.0,"defense":{"air":92}},
 "military_hq9":{"sensor_domains":["air"],"sensor_range":145.0,"response_range":140.0,"defense":{"air":100}},
 "military_frigate":{"sensor_domains":["sea"],"sensor_range":120.0,"response_range":110.0,"defense":{"sea":88}},
 "ship_military_frigate":{"sensor_domains":["sea"],"sensor_range":120.0,"response_range":110.0,"defense":{"sea":88}},
 "police":{"sensor_domains":["ground"],"sensor_range":55.0,"response_range":45.0,"defense":{"ground":32}},
 "harbor":{"sensor_domains":["sea"],"sensor_range":75.0,"response_range":75.0,"defense":{"sea":65}}
}
static func create_state() -> Dictionary:
 return {"version":1,"next_incident_id":1,"installations":[],"incidents":[],"events":[],"elapsed":0.0}
static func sanitize_state(source: Variant) -> Dictionary:
 var state := create_state()
 if not source is Dictionary or int(source.get("version",0)) != 1:
  return state
 state.next_incident_id = maxi(1,int(source.get("next_incident_id",1)))
 state.elapsed = maxf(0.0,float(source.get("elapsed",0.0)))
 for key in ["installations","incidents","events"]:
  if source.get(key,[]) is Array:
   state[key] = source[key].duplicate(true)
 for incident in state.incidents:
  if not incident is Dictionary:
   continue
  incident.domain = str(incident.get("domain","air")) if str(incident.get("domain","air")) in DOMAINS else "air"
  incident.severity = clampi(int(incident.get("severity",50)),1,100)
  if str(incident.get("status","")) not in ["approaching","detected","intercepted","impact","untracked"]:
   incident.status = "untracked"
 return state
static func rebuild_installations(placed_items: Array) -> Array:
 var result: Array = []
 for entry in placed_items:
  if not entry is Dictionary:
   continue
  var kind := str(entry.get("kind",""))
  if not FACILITY_RULES.has(kind):
   continue
  var x := float(entry.get("x",0.0))
  var z := float(entry.get("z",0.0))
  var rules: Dictionary = FACILITY_RULES[kind]
  result.append({"id":"%s@%.1f:%.1f" % [kind,x,z],"kind":kind,"x":x,"z":z,"sensor_domains":rules.sensor_domains.duplicate(),"sensor_range":float(rules.sensor_range),"response_range":float(rules.response_range),"defense":rules.defense.duplicate(true)})
 return result
static func trigger_incident(source: Dictionary, domain: String, severity: int, position: Vector3 = Vector3.ZERO) -> Dictionary:
 var state := sanitize_state(source)
 if domain not in DOMAINS:
  return state
 var id := "THREAT-%04d" % int(state.next_incident_id)
 state.next_incident_id = int(state.next_incident_id) + 1
 state.incidents.append({"id":id,"domain":domain,"severity":clampi(severity,1,100),"position":[position.x,position.z],"elapsed":0.0,"status":"approaching","detected_by":[],"defense_score":0})
 state.events.append({"type":"incident_created","incident_id":id,"domain":domain,"severity":clampi(severity,1,100)})
 _trim_history(state)
 return state
static func advance(source: Dictionary, delta: float, placed_items: Array) -> Dictionary:
 var state := sanitize_state(source)
 var dt := clampf(delta,0.0,1.0)
 state.elapsed = float(state.elapsed) + dt
 state.installations = rebuild_installations(placed_items)
 for i in range(state.incidents.size()):
  var incident: Dictionary = state.incidents[i]
  if str(incident.status) in ["intercepted","impact","untracked"]:
   continue
  incident.elapsed = float(incident.elapsed) + dt
  var p := Vector2(float(incident.position[0]),float(incident.position[1]))
  var detected_by: Array[String] = []
  var defense_score := 0
  for installation in state.installations:
   var facility_position := Vector2(float(installation.x),float(installation.z))
   var distance := p.distance_to(facility_position)
   if str(incident.domain) in installation.sensor_domains and distance <= float(installation.sensor_range):
    detected_by.append(str(installation.kind))
   if distance <= float(installation.response_range):
    defense_score += int(installation.defense.get(str(incident.domain),0))
  incident.detected_by = detected_by
  incident.defense_score = mini(100,defense_score)
  if not detected_by.is_empty() and str(incident.status) == "approaching":
   incident.status = "detected"
   state.events.append({"type":"alert_raised","incident_id":incident.id,"domain":incident.domain,"detected_by":detected_by.duplicate()})
  if str(incident.status) == "detected" and float(incident.elapsed) >= 2.0:
   if defense_score >= int(incident.severity):
    incident.status = "intercepted"
    state.events.append({"type":"threat_intercepted","incident_id":incident.id,"domain":incident.domain,"defense_score":mini(100,defense_score)})
   else:
    incident.status = "impact"
    state.events.append({"type":"threat_impact","incident_id":incident.id,"domain":incident.domain,"defense_score":mini(100,defense_score)})
  elif str(incident.status) == "approaching" and float(incident.elapsed) >= 18.0:
   incident.status = "untracked"
   state.events.append({"type":"threat_untracked","incident_id":incident.id,"domain":incident.domain})
  state.incidents[i] = incident
 _trim_history(state)
 return state
static func coverage_report(source: Dictionary, placed_items: Array, origin: Vector3 = Vector3.ZERO) -> Dictionary:
 var state := sanitize_state(source)
 var installations := rebuild_installations(placed_items)
 var report := {}
 for domain in DOMAINS:
  var sensors := 0
  var defense := 0
  for installation in installations:
   var distance := Vector2(origin.x,origin.z).distance_to(Vector2(float(installation.x),float(installation.z)))
   if domain in installation.sensor_domains and distance <= float(installation.sensor_range):
    sensors += 1
   if distance <= float(installation.response_range):
    defense += int(installation.defense.get(domain,0))
  report[domain] = {"sensors":sensors,"defense":mini(100,defense),"coverage":100 if sensors > 0 else 0}
 var active := 0
 for incident in state.incidents:
  if str(incident.status) in ["approaching","detected"]:
   active += 1
 report["active_alerts"] = active
 return report
static func status_text(source: Dictionary, placed_items: Array) -> String:
 var report := coverage_report(source,placed_items,Vector3.ZERO)
 var coastal_report := coverage_report(source,placed_items,Vector3(0.0,0.0,270.0))
 return "DEFENCE • AIR %d%% | GROUND %d%% | SEA %d%% | ALERTS %d" % [int(report.air.defense),int(report.ground.defense),int(coastal_report.sea.defense),int(report.active_alerts)]
static func _trim_history(state: Dictionary) -> void:
 if state.events.size() > 100:
  state.events = state.events.slice(state.events.size()-100)
 if state.incidents.size() > 40:
  state.incidents = state.incidents.slice(state.incidents.size()-40)
