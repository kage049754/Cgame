extends SceneTree

const Progression = preload("res://scripts/progression_store.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_default_unlocks()
	_test_win_unlocks_rogue()
	_test_dungeon_unlocks_dealer()
	_test_save_load()
	_test_run_records()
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
	state = Progression.record_run_result(state, {"mode": "dungeon", "encounters_cleared": 2, "hands_won": 4, "hands_lost": 2, "hands_pushed": 1})
	state.selected_class = "dealer"
	_check(Progression.save_state(state, path) == OK, "Progression saves to local config.")
	var loaded := Progression.load_state(path)
	_check(int(loaded.wins) == 1 and int(loaded.dungeon_clears) == 1, "Progress counters load.")
	_check(Progression.is_class_unlocked(loaded, "dealer"), "Unlocked class survives reload.")
	_check(str(loaded.selected_class) == "dealer", "Selected class survives reload.")
	_check(int(loaded.runs_completed) == 1 and int(loaded.dungeon_best_encounters) == 2, "Run records survive reload.")
	_check(int(loaded.hands_won) == 4 and int(loaded.hands_lost) == 2 and int(loaded.hands_pushed) == 1, "Hand outcome totals survive reload.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _test_run_records() -> void:
	_begin_suite()
	var state := Progression.default_state()
	state = Progression.record_run_result(state, {
		"mode": "dungeon",
		"encounters_cleared": 2,
		"hands_won": 5,
		"hands_lost": 3,
		"hands_pushed": 1
	})
	_check(int(state.runs_completed) == 1, "Completed run count increments.")
	_check(int(state.dungeon_best_encounters) == 2, "Dungeon best encounter record updates.")
	_check(int(state.hands_won) == 5 and int(state.hands_lost) == 3 and int(state.hands_pushed) == 1, "Hand outcome totals accumulate.")
	state = Progression.record_run_result(state, {"mode": "survival", "encounters_cleared": 4})
	_check(int(state.survival_best_encounters) == 4 and int(state.dungeon_best_encounters) == 2, "Survival and Dungeon records remain separate.")
