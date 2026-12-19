extends SceneTree

const Store = preload("res://scripts/active_run_store.gd")

var failures := 0
var suites := 0
const TEST_PATH := "user://test_active_run.json"

func _initialize() -> void:
	_test_valid_round_trip()
	_test_missing_save()
	_test_outdated_schema()
	_test_corrupt_json()
	_test_invalid_snapshot()
	_test_invalid_class()
	_test_oversized_deck_state()
	_test_invalid_route_state()
	_test_card_integrity()
	_test_split_snapshot_validation()
	_test_atomic_save_replacement()
	_test_save_artifact_preflight()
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

func _test_card_integrity() -> void:
	_begin_suite()
	var invalid := _valid_snapshot()
	invalid["player_hand"][0]["value"] = 10
	_check(not Store.validate_snapshot(invalid), "A rank and card value mismatch should be rejected.")
	invalid = _valid_snapshot()
	invalid["dealer_hand"][0]["suit"] = "joker"
	_check(not Store.validate_snapshot(invalid), "An unsupported card suit should be rejected.")
	invalid = _valid_snapshot()
	invalid["deck"] = [{"rank": "9", "value": 9, "suit": "♥"}]
	_check(not Store.validate_snapshot(invalid), "A duplicate physical card across deck and hand should be rejected.")

func _test_split_snapshot_validation() -> void:
	_begin_suite()
	var snapshot := _valid_snapshot()
	snapshot["deck"] = [{"rank": "2", "value": 2, "suit": "♣"}]
	snapshot["player_hand"] = [{"rank": "8", "value": 8, "suit": "♠"}]
	snapshot["dealer_hand"] = [{"rank": "10", "value": 10, "suit": "♦"}, {"rank": "6", "value": 6, "suit": "♥"}]
	snapshot["split_active"] = true
	snapshot["split_hands"] = [
		[{"rank": "8", "value": 8, "suit": "♠"}],
		[{"rank": "9", "value": 9, "suit": "♣"}]
	]
	snapshot["split_double_flags"] = [false, true]
	snapshot["split_hand_index"] = 0
	snapshot["split_count"] = 1
	_check(Store.validate_snapshot(snapshot), "A valid mid-split snapshot should be accepted.")
	snapshot["split_hands"] = []
	_check(not Store.validate_snapshot(snapshot), "An active split with no hands should be rejected before restore.")
	snapshot["split_hands"] = [[{"rank": "8", "value": 8, "suit": "♠"}], [{"rank": "9", "value": 9, "suit": "♣"}]]
	snapshot["split_double_flags"] = [false]
	_check(not Store.validate_snapshot(snapshot), "An active split with incomplete double flags should be rejected.")

func _test_atomic_save_replacement() -> void:
	_begin_suite()
	var snapshot := _valid_snapshot()
	_check(Store.save_run(snapshot, TEST_PATH) == OK, "Initial active run should save.")
	var temp_file := FileAccess.open(TEST_PATH + ".tmp", FileAccess.WRITE)
	_check(temp_file != null, "A stale temporary save fixture should be writable.")
	if temp_file != null:
		temp_file.store_string("{ incomplete temporary save")
		temp_file.close()
	var before_replace := Store.load_run(TEST_PATH)
	_check(bool(before_replace.get("valid", false)) and int(before_replace.get("snapshot", {}).get("player_health", 0)) == 17, "An interrupted temporary write should leave the previous save readable.")
	snapshot["player_health"] = 16
	_check(Store.save_run(snapshot, TEST_PATH) == OK, "A replacement snapshot should save over an existing snapshot.")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "A successful replacement should remove its temporary sibling.")
	var loaded := Store.load_run(TEST_PATH)
	_check(bool(loaded.get("valid", false)) and int(loaded.get("snapshot", {}).get("player_health", 0)) == 16, "Replacement should leave a complete new snapshot readable.")
	var invalid := snapshot.duplicate(true)
	invalid["player_health"] = -1
	_check(Store.save_run(invalid, TEST_PATH) == ERR_INVALID_DATA, "Invalid data should not replace an existing save.")
	_check(not FileAccess.file_exists(TEST_PATH + ".tmp"), "An invalid replacement should not leave a temporary sibling.")
	loaded = Store.load_run(TEST_PATH)
	_check(bool(loaded.get("valid", false)) and int(loaded.get("snapshot", {}).get("player_health", 0)) == 16, "The previous valid save should survive a rejected write.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH + ".tmp"))
	Store.delete_run(TEST_PATH)

func _test_save_artifact_preflight() -> void:
	_begin_suite()
	Store.delete_run(TEST_PATH)
	_check(not Store.has_run_artifacts(TEST_PATH), "An empty save slot should pass the non-destructive smoke preflight.")
	_write_raw("preserve existing save")
	_check(Store.has_run_artifacts(TEST_PATH), "An existing primary save should block the runtime smoke preflight.")
	var primary := FileAccess.open(TEST_PATH, FileAccess.READ)
	_check(primary != null and primary.get_as_text() == "preserve existing save", "Preflight must not alter the existing primary save.")
	if primary != null:
		primary.close()
	Store.delete_run(TEST_PATH)
	var staged := FileAccess.open(TEST_PATH + ".tmp", FileAccess.WRITE)
	_check(staged != null, "A staged-save fixture should be writable.")
	if staged != null:
		staged.store_string("preserve staged data")
		staged.close()
	_check(Store.has_run_artifacts(TEST_PATH), "An interrupted staged save should block the runtime smoke preflight.")
	var staged_read := FileAccess.open(TEST_PATH + ".tmp", FileAccess.READ)
	_check(staged_read != null and staged_read.get_as_text() == "preserve staged data", "Preflight must not alter an existing staged file.")
	if staged_read != null:
		staged_read.close()
	Store.delete_run(TEST_PATH)
