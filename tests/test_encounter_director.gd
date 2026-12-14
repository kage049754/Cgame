extends SceneTree

const Encounters = preload("res://scripts/encounter_director.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_base_rotation()
	_test_survival_scaling()
	_test_dungeon_is_finite()
	_test_invalid_indices()
	if failures == 0:
		print("ENCOUNTER DIRECTOR TESTS: PASS (%d suites)" % suites)
	else:
		push_error("ENCOUNTER DIRECTOR TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("ENCOUNTER DIRECTOR CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_base_rotation() -> void:
	_begin_suite()
	var first := Encounters.get_encounter("survival", 0)
	var second := Encounters.get_encounter("survival", 1)
	var third := Encounters.get_encounter("survival", 2)
	_check(str(first.name) == "THE DEALER" and int(first.health) == 12, "Survival begins with the Dealer at 12 health.")
	_check(str(second.name) == "THE SHARK" and int(second.health) == 16, "The second opponent is the Shark at 16 health.")
	_check(str(third.name) == "THE REAPER" and int(third.health) == 22, "The third opponent is the Reaper at 22 health.")

func _test_survival_scaling() -> void:
	_begin_suite()
	var next_cycle_dealer := Encounters.get_encounter("survival", 3)
	var next_cycle_shark := Encounters.get_encounter("survival", 4)
	var next_cycle_reaper := Encounters.get_encounter("survival", 5)
	_check(str(next_cycle_dealer.name) == "THE DEALER" and int(next_cycle_dealer.health) == 16, "The opponent rotation repeats with four additional health after one full cycle.")
	_check(str(next_cycle_shark.name) == "THE SHARK" and int(next_cycle_shark.health) == 20, "Survival scaling applies consistently to the Shark.")
	_check(str(next_cycle_reaper.name) == "THE REAPER" and int(next_cycle_reaper.health) == 26, "Survival scaling applies consistently to the Reaper.")

func _test_dungeon_is_finite() -> void:
	_begin_suite()
	var final_encounter := Encounters.get_encounter("dungeon", Encounters.encounter_count() - 1)
	_check(str(final_encounter.name) == "THE REAPER" and int(final_encounter.health) == 22, "Dungeon keeps its authored final encounter health.")
	_check(Encounters.get_encounter("dungeon", Encounters.encounter_count()).is_empty(), "Dungeon returns no encounter beyond its final boss.")

func _test_invalid_indices() -> void:
	_begin_suite()
	_check(Encounters.get_encounter("survival", -1).is_empty(), "Negative encounter indices are rejected.")
	_check(Encounters.get_encounter("dungeon", -1).is_empty(), "Negative dungeon indices are rejected.")
