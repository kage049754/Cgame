extends SceneTree

const Store = preload("res://scripts/active_run_store.gd")

var failures := 0
var suites := 0
const TEST_PATH := "user://test_active_run.json"

func _initialize() -> void:
	_test_valid_round_trip()
	_test_safe_replacement()
	_test_backup_recovery()
	_test_missing_save()
	_test_outdated_schema()
	_test_corrupt_json()
	_test_invalid_snapshot()
	_test_invalid_class()
	_test_oversized_deck_state()
	_test_invalid_route_state()
	if failures == 0:
		print("ACTIVE RUN SAVE TESTS: PASS (%d suites)" % suites)
	else:
		push_error("ACTIVE RUN SAVE TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("ACTIVE RUN SAVE CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _valid_snapshot() -> Dictionary:
	return {
		"mode": "survival",
		"encounter_index": 2,
		"player_health": 17,
		"max_player_health": 22,
		"enemy_health": 12,
		"enemy_max_health": 16,
		"deck": [{"rank": "10", "value": 10, "suit": "♠"}],
		"player_hand": [{"rank": "9", "value": 9, "suit": "♥"}, {"rank": "8", "value": 8, "suit": "♦"}],
		"dealer_hand": [{"rank": "7", "value": 7, "suit": "♣"}, {"rank": "6", "value": 6, "suit": "♠"}],
		"round_finished": false,
		"selected_class_id": "knight",
		"run_hands_won": 4,
		"run_hands_lost": 2,
		"run_hands_pushed": 1,
		"run_encounters_cleared": 2
	}

func _write_raw(contents: String) -> void:
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(contents)
	file.close()

func _test_valid_round_trip() -> void:
	_begin_suite()
	var snapshot := _valid_snapshot()
	_check(Store.save_run(snapshot, TEST_PATH) == OK, "A valid active run should save.")
	var loaded := Store.load_run(TEST_PATH)
	_check(bool(loaded.get("valid", false)), "A valid active run should load (reason: %s)." % str(loaded.get("reason", "unknown")))
	var restored: Dictionary = loaded.get("snapshot", {})
	_check(int(restored.get("player_health", 0)) == 17, "Player health should survive reload.")
	_check(int(restored.get("encounter_index", -1)) == 2, "Encounter progress should survive reload.")
	_check(int(restored.get("enemy_max_health", 0)) == 16, "Opponent starting health should survive reload for health UI and route verification.")
	_check((restored.get("deck", []) as Array).size() == 1, "Remaining deck cards should survive reload.")
	_check(int(restored.get("run_hands_won", 0)) == 4 and int(restored.get("run_encounters_cleared", 0)) == 2, "Run summary counters should survive reload.")

func _test_safe_replacement() -> void:
	_begin_suite()
	Store.delete_run(TEST_PATH)
	Store.delete_run(TEST_PATH + ".tmp")
	# Simulate a stale temporary file left by an interrupted previous write.
	var stale_file := FileAccess.open(TEST_PATH + ".tmp", FileAccess.WRITE)
	_check(stale_file != null, "A stale temporary-file fixture should be writable.")
	if stale_file != null:
		stale_file.store_string("{ interrupted write")
		stale_file.close()
	var initial := _valid_snapshot()
	_check(Store.save_run(initial, TEST_PATH) == OK, "A valid snapshot should replace a stale temporary file.")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "A successful save should not leave its temporary sibling behind.")
	var replacement := initial.duplicate(true)
	replacement["player_health"] = 13
	_check(Store.save_run(replacement, TEST_PATH) == OK, "A second valid snapshot should replace the existing save.")
	var replaced := Store.load_run(TEST_PATH)
	_check(bool(replaced.get("valid", false)), "The replacement save should remain readable.")
	_check(int(replaced.get("snapshot", {}).get("player_health", 0)) == 13, "The replacement snapshot should contain the newest health value.")
	_check(not FileAccess.file_exists(TEST_PATH + ".bak"), "A successful replacement should remove its obsolete backup.")
	var invalid := replacement.duplicate(true)
	invalid["player_health"] = 0
	_check(Store.save_run(invalid, TEST_PATH) == ERR_INVALID_DATA, "An invalid replacement should be rejected.")
	var retained := Store.load_run(TEST_PATH)
	_check(bool(retained.get("valid", false)), "Rejecting an invalid replacement must preserve the last valid save.")
	_check(int(retained.get("snapshot", {}).get("player_health", 0)) == 13, "The last valid save contents must remain unchanged after rejection.")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "No temporary sibling should remain after a rejected replacement.")
	Store.delete_run(TEST_PATH)
	Store.delete_run(TEST_PATH + ".tmp")

func _test_missing_save() -> void:
	_begin_suite()
	Store.delete_run(TEST_PATH)
	var loaded := Store.load_run(TEST_PATH)
	_check(not bool(loaded.get("valid", true)) and str(loaded.get("reason", "")) == "missing", "Missing save should be reported without crashing.")

func _test_outdated_schema() -> void:
	_begin_suite()
	_write_raw(JSON.stringify({"schema_version": 0, "snapshot": _valid_snapshot()}))
	var loaded := Store.load_run(TEST_PATH)
	_check(not bool(loaded.get("valid", true)) and str(loaded.get("reason", "")) == "outdated", "Older schema should be rejected safely.")

func _test_corrupt_json() -> void:
	_begin_suite()
	_write_raw("{ this is not valid JSON")
	var loaded := Store.load_run(TEST_PATH)
	_check(not bool(loaded.get("valid", true)) and str(loaded.get("reason", "")) == "corrupt", "Malformed JSON should be rejected safely.")

func _test_invalid_snapshot() -> void:
	_begin_suite()
	var invalid := _valid_snapshot()
	invalid["player_health"] = -5
	_write_raw(JSON.stringify({"schema_version": Store.SCHEMA_VERSION, "snapshot": invalid}))
	var loaded := Store.load_run(TEST_PATH)
	_check(not bool(loaded.get("valid", true)) and str(loaded.get("reason", "")) == "invalid_snapshot", "Invalid run data should be rejected.")
	Store.delete_run(TEST_PATH)

func _test_invalid_class() -> void:
	_begin_suite()
	var invalid := _valid_snapshot()
	invalid["selected_class_id"] = "admin"
	_check(not Store.validate_snapshot(invalid), "An unknown class identifier should be rejected.")

func _test_oversized_deck_state() -> void:
	_begin_suite()
	var invalid := _valid_snapshot()
	for index in range(48):
		invalid["deck"].append({"rank": "2", "value": 2, "suit": "♣"})
	_check(not Store.validate_snapshot(invalid), "A saved deck state exceeding 52 cards should be rejected.")

func _test_invalid_route_state() -> void:
	_begin_suite()
	var invalid := _valid_snapshot()
	invalid["route_pending"] = "yes"
	_check(not Store.validate_snapshot(invalid), "A non-boolean route-pending flag should be rejected.")
	invalid = _valid_snapshot()
	invalid["next_encounter_health_bonus"] = 1000
	_check(not Store.validate_snapshot(invalid), "An unreasonable next-encounter health modifier should be rejected.")
	invalid = _valid_snapshot()
	invalid["enemy_max_health"] = 8
	_check(not Store.validate_snapshot(invalid), "Opponent maximum health below current health should be rejected.")


func _test_backup_recovery() -> void:
	_begin_suite()
	Store.delete_run(TEST_PATH)
	var snapshot := _valid_snapshot()
	_check(Store.save_run(snapshot, TEST_PATH) == OK, "A valid save should exist before simulating an interrupted replacement.")
	var backup_path := TEST_PATH + ".bak"
	var backup_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(TEST_PATH),
		ProjectSettings.globalize_path(backup_path)
	)
	_check(backup_error == OK, "The interruption fixture should move the last good save into its backup slot.")
	var recovered := Store.load_run(TEST_PATH)
	_check(bool(recovered.get("valid", false)), "A missing primary should recover from the valid backup.")
	_check(int(recovered.get("snapshot", {}).get("player_health", 0)) == 17, "Backup recovery should preserve the original snapshot.")
	_check(FileAccess.file_exists(TEST_PATH), "Backup recovery should restore the primary save path.")
	_check(not FileAccess.file_exists(backup_path), "Successful backup recovery should consume the backup file.")

	# A corrupt primary must not shadow a valid last-known-good backup.
	_check(Store.save_run(snapshot, TEST_PATH) == OK, "The recovered save should remain writable.")
	backup_error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(TEST_PATH),
		ProjectSettings.globalize_path(backup_path)
	)
	_check(backup_error == OK, "The second interruption fixture should create a backup.")
	_write_raw("{ interrupted replacement")
	recovered = Store.load_run(TEST_PATH)
	_check(bool(recovered.get("valid", false)), "A corrupt primary should recover from the valid backup.")
	_check(int(recovered.get("snapshot", {}).get("player_health", 0)) == 17, "Corrupt-primary recovery should retain the last good health value.")
	_check(not FileAccess.file_exists(backup_path), "Corrupt-primary recovery should restore and consume the backup.")
	Store.delete_run(TEST_PATH)
