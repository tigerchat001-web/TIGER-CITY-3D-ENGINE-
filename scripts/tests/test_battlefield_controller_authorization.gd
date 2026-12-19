extends SceneTree
const Controller = preload("res://scripts/battlefield_3d_controller.gd")
var controller: Variant
var failed := false
var authorization_calls := 0

func _initialize() -> void:
 call_deferred("_run")

func _expect(ok: bool, message: String) -> void:
 if not ok:
  failed = true
  push_error("BATTLEFIELD AUTH TEST FAILED: " + message)

func _deny(_cost: int, _people: int, _fuel: int) -> bool:
 authorization_calls += 1
 return false

func _approve(cost: int, people: int, fuel_cost: int) -> bool:
 authorization_calls += 1
 controller.set_resources(controller.treasury-cost,controller.personnel-people,controller.fuel-fuel_cost)
 return true

func _run() -> void:
 controller = Controller.new()
 root.add_child(controller)
 controller.set_resources(25000,80,500)
 controller.set_deployment_authorizer(Callable(self,"_deny"))
 var rejected: bool = bool(controller.deploy("infantry","player",Vector3.ZERO))
 _expect(not rejected,"treasury rejection should reject deployment")
 _expect(controller.state.units.is_empty(),"rejected deployment must not create a battlefield unit")
 _expect(authorization_calls == 1,"rejected deployment should authorize exactly once")
 controller.set_deployment_authorizer(Callable(self,"_approve"))
 var accepted: bool = bool(controller.deploy("infantry","player",Vector3.ZERO))
 _expect(accepted,"approved deployment should succeed")
 _expect(controller.state.units.size() == 1,"approved deployment should create exactly one unit")
 _expect(controller.treasury == 24400 and controller.personnel == 76 and controller.fuel == 500,"approved deployment should synchronize treasury and personnel/fuel")
 controller.queue_free()
 if failed:
  push_error("BATTLEFIELD_AUTH_TESTS: FAIL")
 else:
  print("BATTLEFIELD_AUTH_TESTS: PASS")
 quit(1 if failed else 0)
