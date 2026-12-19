extends SceneTree
const Defence = preload("res://scripts/city_defense_simulation.gd")
var failed := false
func _initialize() -> void:
 call_deferred("_run")
func _expect(ok: bool, message: String) -> void:
 if not ok:
  failed = true
  push_error("CITY DEFENCE TEST FAILED: " + message)
func _run() -> void:
 var state := Defence.create_state()
 var air_items: Array = [{"kind":"military_headquarters","x":0.0,"z":0.0},{"kind":"military_pac3","x":12.0,"z":0.0}]
 var report := Defence.coverage_report(state,air_items)
 _expect(int(report.air.sensors) == 2,"headquarters and launcher should provide air detection")
 _expect(int(report.air.defense) >= 90,"air-defence installation should provide interception strength")
 state = Defence.trigger_incident(state,"air",80,Vector3(5,0,0))
 for _i in range(8):
  state = Defence.advance(state,0.5,air_items)
 _expect(str(state.incidents[0].status) == "intercepted","detected air threat should be intercepted when strength meets severity")
 _expect(state.events.any(func(event): return str(event.get("type","")) == "alert_raised"),"radar detection should create an alert")
 _expect(state.events.any(func(event): return str(event.get("type","")) == "threat_intercepted"),"successful response should create an interception event")
 var ground_items: Array = [{"kind":"military_post","x":0.0,"z":0.0},{"kind":"police","x":8.0,"z":0.0}]
 var ground := Defence.trigger_incident(Defence.create_state(),"ground",60,Vector3(4,0,0))
 for _i in range(8):
  ground = Defence.advance(ground,0.5,ground_items)
 _expect(str(ground.incidents[0].status) == "intercepted","post and police should resolve a ground incident")
 var sea_items: Array = [{"kind":"harbor","x":0.0,"z":0.0}]
 var sea := Defence.trigger_incident(Defence.create_state(),"sea",50,Vector3(2,0,0))
 for _i in range(8):
  sea = Defence.advance(sea,0.5,sea_items)
 _expect(str(sea.incidents[0].status) == "intercepted","harbor coastal protection should intercept a moderate sea incident")
 var frigate_items: Array = [{"kind":"ship_military_frigate","x":0.0,"z":350.0}]
 var frigate_installations := Defence.rebuild_installations(frigate_items)
 _expect(frigate_installations.size() == 1,"catalogue ship_military_frigate must register as a defence installation")
 if not frigate_installations.is_empty():
  _expect(str(frigate_installations[0].kind) == "ship_military_frigate","frigate installation must preserve the catalogue kind")
 var frigate_report := Defence.coverage_report(Defence.create_state(),frigate_items,Vector3(0.0,0.0,270.0))
 _expect(int(frigate_report.sea.sensors) == 1,"frigate should detect sea threats from the coastal alert zone")
 _expect(int(frigate_report.sea.defense) >= 88,"frigate should contribute naval response strength")
 var frigate_incident := Defence.trigger_incident(Defence.create_state(),"sea",85,Vector3(0,0,270))
 for _i in range(8):
  frigate_incident = Defence.advance(frigate_incident,0.5,frigate_items)
 _expect(str(frigate_incident.incidents[0].status) == "intercepted","catalogue frigate should intercept a severe coastal incident within response range")
 var severe_sea := Defence.trigger_incident(Defence.create_state(),"sea",80,Vector3(2,0,0))
 for _i in range(8):
  severe_sea = Defence.advance(severe_sea,0.5,sea_items)
 _expect(str(severe_sea.incidents[0].status) == "impact","high-severity sea incidents should exceed harbor-only protection")
 var uncovered := Defence.trigger_incident(Defence.create_state(),"air",30,Vector3(500,0,500))
 for _i in range(40):
  uncovered = Defence.advance(uncovered,0.5,[])
 _expect(str(uncovered.incidents[0].status) == "untracked","uncovered threats should be marked untracked")
 var restored := Defence.sanitize_state(state.duplicate(true))
 _expect(restored.incidents.size() == state.incidents.size(),"incident state should survive save sanitization")
 _expect(Defence.sanitize_state({"version":99}).incidents.is_empty(),"unknown versions should reset safely")
 if failed:
  push_error("CITY_DEFENCE_TESTS: FAIL")
 else:
  print("CITY_DEFENCE_TESTS: PASS")
 quit(1 if failed else 0)
