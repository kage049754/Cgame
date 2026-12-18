extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const FIXTURE_DIR := "user://qa017_preflight_fixture"
const BASE_PATH := FIXTURE_DIR + "/active_run.json"
const SENTINEL := PackedByteArray([0, 17, 34, 51, 68, 85, 102, 119, 136, 153, 170, 187, 204, 221, 238, 255])

var failures := 0
var suites := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE_DIR))
	_test_empty_paths_are_allowed()
	_test_primary_collision_is_preserved()
	_test_temporary_collision_is_preserved()
	_test_backup_collision_is_preserved()
	_cleanup_fixture()
	if failures == 0:
		print("QA-017 PREFLIGHT TESTS: PASS (%d cases)" % suites)
	else:
		push_error("QA-017 PREFLIGHT TESTS: FAIL (%d checks across %d cases)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("QA-017 PREFLIGHT CHECK FAILED: " + message)

func _begin_case() -> void:
	suites += 1
	_cleanup_fixture()

func _write_sentinel(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null, "Sentinel should be writable at %s." % path)
	if file != null:
		file.store_buffer(SENTINEL)
		file.close()

func _test_empty_paths_are_allowed() -> void:
	_begin_case()
	_check(MainScript._runtime_smoke_paths_are_clear(BASE_PATH), "An empty isolated save directory should pass preflight.")

func _test_collision_is_preserved(path: String, label: String) -> void:
	_begin_case()
	_write_sentinel(path)
	_check(not MainScript._runtime_smoke_paths_are_clear(BASE_PATH), "%s collision must refuse the runtime smoke." % label)
	var after := FileAccess.get_file_as_bytes(path)
	_check(after == SENTINEL, "%s sentinel bytes must remain unchanged after refusal." % label)
	_check(after.size() == SENTINEL.size(), "%s sentinel length must remain unchanged." % label)

func _test_primary_collision_is_preserved() -> void:
	_test_collision_is_preserved(BASE_PATH, "Primary save")

func _test_temporary_collision_is_preserved() -> void:
	_test_collision_is_preserved(BASE_PATH + ".tmp", "Temporary save")

func _test_backup_collision_is_preserved() -> void:
	_test_collision_is_preserved(BASE_PATH + ".bak", "Recovery backup")

func _cleanup_fixture() -> void:
	for suffix in ["", ".tmp", ".bak"]:
		var path := BASE_PATH + suffix
		var absolute_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute_path)
