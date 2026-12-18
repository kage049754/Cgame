extends SceneTree

const Builds = preload("res://scripts/build_system.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_catalog()
	_test_choice_roll()
	_test_vitality()
	_test_fortified()
	_test_sharpened()
	_test_fortune()
	if failures == 0:
		print("BUILD SYSTEM TESTS: PASS (%d suites)" % suites)
	else:
		push_error("BUILD SYSTEM TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("BUILD SYSTEM CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _base_state() -> Dictionary:
	return {
		"max_health": 20,
		"player_health": 12,
		"shield": 0,
		"run_damage_bonus": 0,
		"next_damage_bonus": 0,
		"owned_builds": []
	}

func _test_catalog() -> void:
	_begin_suite()
	_check(Builds.upgrade_ids().size() == 4, "Four run upgrades are available.")
	for upgrade_id in ["vitality", "fortified", "sharpened", "fortune"]:
		_check(Builds.is_valid_upgrade(upgrade_id), "Upgrade validates: " + upgrade_id)
	_check(not Builds.is_valid_upgrade("unknown"), "Unknown upgrades are rejected.")

func _test_choice_roll() -> void:
	_begin_suite()
	var choices := Builds.roll_choices()
	_check(choices.size() == 3, "Each reward offers three choices.")
	_check(choices[0] != choices[1] and choices[0] != choices[2] and choices[1] != choices[2], "Reward choices must be unique.")

func _test_vitality() -> void:
	_begin_suite()
	var result := Builds.apply_upgrade("vitality", _base_state())
	_check(int(result.state.max_health) == 22 and int(result.state.player_health) == 14, "Vitality raises max health and heals two.")

func _test_fortified() -> void:
	_begin_suite()
	var result := Builds.apply_upgrade("fortified", _base_state())
	_check(int(result.state.shield) == 3, "Fortified grants three shield.")

func _test_sharpened() -> void:
	_begin_suite()
	var result := Builds.apply_upgrade("sharpened", _base_state())
	_check(int(result.state.run_damage_bonus) == 1, "Sharpened Edge adds one run-wide damage.")

func _test_fortune() -> void:
	_begin_suite()
	var result := Builds.apply_upgrade("fortune", _base_state())
	_check(int(result.state.next_damage_bonus) == 2, "Fortune primes two bonus damage for the next win.")
