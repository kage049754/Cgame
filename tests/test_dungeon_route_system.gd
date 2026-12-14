extends SceneTree

const Routes = preload("res://scripts/dungeon_route_system.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_route_catalog()
	_test_route_definitions_are_complete()
	_test_unknown_route()
	if failures == 0:
		print("DUNGEON ROUTE TESTS: PASS (%d suites)" % suites)
	else:
		push_error("DUNGEON ROUTE TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("DUNGEON ROUTE CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_route_catalog() -> void:
	_begin_suite()
	_check(Routes.route_ids().size() == 3, "Dungeon should present three distinct route choices.")
	_check(Routes.is_valid_route("sanctuary") and Routes.is_valid_route("treasure") and Routes.is_valid_route("elite"), "All three authored routes should be selectable.")

func _test_route_definitions_are_complete() -> void:
	_begin_suite()
	for route_id in Routes.route_ids():
		var route := Routes.get_route(route_id)
		_check(not str(route.get("name", "")).is_empty(), "%s should have a display name." % route_id)
		_check(not str(route.get("description", "")).is_empty(), "%s should explain its consequence." % route_id)
		_check(not str(route.get("effect", "")).is_empty(), "%s should define an effect." % route_id)

func _test_unknown_route() -> void:
	_begin_suite()
	_check(not Routes.is_valid_route("secret_admin_route"), "Unknown route IDs must be rejected.")
	_check(Routes.get_route("secret_admin_route").is_empty(), "Unknown routes must not return a route definition.")
