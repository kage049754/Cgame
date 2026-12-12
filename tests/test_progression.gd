extends SceneTree

const Progression = preload("res://scripts/progression_store.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_default_unlocks()
	_test_win_unlocks_rogue()
	_test_dungeon_unlocks_dealer()
	_test_save_load()
	if failures == 0:
		print("PROGRESSION TESTS: PASS (%d suites)" % suites)
	else:
		push_error("PROGRESSION TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("PROGRESSION CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_default_unlocks() -> void:
	_begin_suite()
	var state := Progression.default_state()
	_check(Progression.is_class_unlocked(state, "knight"), "Knight starts unlocked.")
	_check(not Progression.is_class_unlocked(state, "rogue"), "Rogue starts locked.")
	_check(not Progression.is_class_unlocked(state, "dealer"), "Dealer starts locked.")

func _test_win_unlocks_rogue() -> void:
	_begin_suite()
	var state := Progression.default_state()
	state = Progression.record_victory(state)
	state = Progression.record_victory(state)
	_check(not Progression.is_class_unlocked(state, "rogue"), "Rogue remains locked before three wins.")
	state = Progression.record_victory(state)
	_check(Progression.is_class_unlocked(state, "rogue"), "Three victories unlock Rogue.")

func _test_dungeon_unlocks_dealer() -> void:
	_begin_suite()
	var state := Progression.record_victory(Progression.default_state(), true)
	_check(Progression.is_class_unlocked(state, "dealer"), "Clearing a dungeon unlocks Dealer.")
	_check(int(state.dungeon_clears) == 1, "Dungeon clear counter increments.")

func _test_save_load() -> void:
	_begin_suite()
	var path := "user://test_progression.cfg"
	var state := Progression.record_victory(Progression.default_state(), true)
	state.selected_class = "dealer"
	_check(Progression.save_state(state, path) == OK, "Progression saves to local config.")
	var loaded := Progression.load_state(path)
	_check(int(loaded.wins) == 1 and int(loaded.dungeon_clears) == 1, "Progress counters load.")
	_check(Progression.is_class_unlocked(loaded, "dealer"), "Unlocked class survives reload.")
	_check(str(loaded.selected_class) == "dealer", "Selected class survives reload.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
