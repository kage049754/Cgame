extends SceneTree

const Opponents = preload("res://scripts/opponent_system.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_dealer_baseline()
	_test_shark_debt_collector()
	_test_reaper_soul_toll()
	if failures == 0:
		print("OPPONENT SYSTEM TESTS: PASS (%d suites)" % suites)
	else:
		push_error("OPPONENT SYSTEM TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("OPPONENT SYSTEM CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_dealer_baseline() -> void:
	_begin_suite()
	var definition := Opponents.get_definition("THE DEALER")
	var loss := Opponents.resolve_loss("THE DEALER", 3, true)
	var push := Opponents.resolve_push("THE DEALER")
	_check(str(definition.get("ability_name", "")) == "HOUSE RULES", "Dealer should retain the standard rules identity.")
	_check(int(loss.get("damage", 0)) == 3 and str(loss.get("message", "")) == "", "Dealer should not add opponent-specific damage.")
	_check(int(push.get("health_loss", -1)) == 0, "Dealer pushes should remain neutral.")

func _test_shark_debt_collector() -> void:
	_begin_suite()
	var normal_loss := Opponents.resolve_loss("THE SHARK", 3, false)
	var doubled_loss := Opponents.resolve_loss("THE SHARK", 6, true)
	_check(int(normal_loss.get("damage", 0)) == 3, "Shark should not punish a normal losing hand.")
	_check(int(doubled_loss.get("damage", 0)) == 8, "Shark should add two damage to a doubled losing hand.")
	_check(str(Opponents.get_definition("THE SHARK").get("ability_name", "")) == "DEBT COLLECTOR", "Shark should expose its ability identity.")

func _test_reaper_soul_toll() -> void:
	_begin_suite()
	var loss := Opponents.resolve_loss("THE REAPER", 3, false)
	var doubled_loss := Opponents.resolve_loss("THE REAPER", 6, true)
	var push := Opponents.resolve_push("THE REAPER")
	_check(int(loss.get("damage", 0)) == 4, "Reaper should add one damage to every losing hand.")
	_check(int(doubled_loss.get("damage", 0)) == 7, "Reaper should add one damage even when a hand was doubled.")
	_check(int(push.get("health_loss", 0)) == 1, "Reaper should drain one health when a hand pushes.")
	_check(str(Opponents.get_definition("THE REAPER").get("ability_name", "")) == "SOUL TOLL", "Reaper should expose its boss ability identity.")
