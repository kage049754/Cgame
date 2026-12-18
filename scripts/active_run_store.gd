class_name ActiveRunStore
extends RefCounted

const SCHEMA_VERSION := 1
const DEFAULT_PATH := "user://active_run.json"

static func save_run(snapshot: Dictionary, path: String = DEFAULT_PATH) -> Error:
	if not validate_snapshot(snapshot):
		return ERR_INVALID_DATA
	var payload := {"schema_version": SCHEMA_VERSION, "snapshot": snapshot}
	# Stage beside the destination so the write and replacement stay on the
	# same filesystem. The old save is not opened with WRITE or truncated.
	var temporary_path := path + ".tmp"
	var backup_path := path + ".bak"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_file_if_exists(temporary_path)
		return write_error
	var staged := _load_run_file(temporary_path)
	if not bool(staged.get("valid", false)):
		_remove_file_if_exists(temporary_path)
		return ERR_INVALID_DATA

	# Recover a previous interrupted replacement before rotating the current
	# valid save. load_run prefers a valid primary and restores a valid .bak
	# when the primary is missing or corrupt.
	load_run(path)
	# If backup recovery could not restore a valid backup, do not delete or
	# overwrite it. Preserve the only known-good copy and report the failure.
	if FileAccess.file_exists(backup_path) and not bool(_load_run_file(path).get("valid", false)) and bool(_load_run_file(backup_path).get("valid", false)):
		_remove_file_if_exists(temporary_path)
		return ERR_FILE_CANT_WRITE
	_remove_file_if_exists(backup_path)
	if FileAccess.file_exists(path):
		var backup_error := DirAccess.rename_absolute(
			ProjectSettings.globalize_path(path),
			ProjectSettings.globalize_path(backup_path)
		)
		if backup_error != OK:
			_remove_file_if_exists(temporary_path)
			return backup_error

	# The destination is now absent. This avoids Godot's Windows rename path
	# deleting an existing destination before moving the staged file.
	var replace_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary_path),
		ProjectSettings.globalize_path(path)
	)
	if replace_error != OK:
		# Keep the backup if restoration itself fails; load_run can recover it
		# on the next launch rather than silently discarding the last good save.
		if FileAccess.file_exists(backup_path):
			var restore_error := DirAccess.rename_absolute(
				ProjectSettings.globalize_path(backup_path),
				ProjectSettings.globalize_path(path)
			)
			if restore_error != OK:
				push_error("Active run save replacement failed and backup restoration is pending: %s" % error_string(restore_error))
		_remove_file_if_exists(temporary_path)
		return replace_error
	_remove_file_if_exists(backup_path)
	return OK

static func _remove_file_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

static func load_run(path: String = DEFAULT_PATH) -> Dictionary:
	var primary := _load_run_file(path)
	if bool(primary.get("valid", false)):
		return primary
	var backup_path := path + ".bak"
	if not FileAccess.file_exists(backup_path):
		return primary
	var backup := _load_run_file(backup_path)
	if not bool(backup.get("valid", false)):
		return primary
	# A valid backup is the last known-good snapshot after an interrupted
	# replacement. Restore it when the primary is missing or invalid.
	_remove_file_if_exists(path)
	var restore_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(backup_path),
		ProjectSettings.globalize_path(path)
	)
	if restore_error == OK:
		return _load_run_file(path)
	push_warning("Active run backup is readable but could not be restored: " + error_string(restore_error))
	return backup

static func _load_run_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"valid": false, "reason": "missing", "snapshot": {}}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"valid": false, "reason": "unreadable", "snapshot": {}}
	var raw_contents := file.get_as_text()
	file.close()
	var parser := JSON.new()
	var parse_error := parser.parse(raw_contents)
	if parse_error != OK:
		return {"valid": false, "reason": "corrupt", "snapshot": {}}
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		return {"valid": false, "reason": "corrupt", "snapshot": {}}
	if int(parsed.get("schema_version", -1)) != SCHEMA_VERSION:
		return {"valid": false, "reason": "outdated", "snapshot": {}}
	var snapshot: Variant = parsed.get("snapshot", null)
	if not snapshot is Dictionary or not validate_snapshot(snapshot):
		return {"valid": false, "reason": "invalid_snapshot", "snapshot": {}}
	return {"valid": true, "reason": "", "snapshot": snapshot}

static func validate_snapshot(snapshot: Dictionary) -> bool:
	var required := ["mode", "encounter_index", "player_health", "max_player_health", "enemy_health", "deck", "player_hand", "dealer_hand", "round_finished", "selected_class_id"]
	for key in required:
		if not snapshot.has(key):
			return _reject_snapshot("missing required field")
	if not ["survival", "dungeon"].has(str(snapshot.mode)):
		return _reject_snapshot("invalid mode")
	if not _is_integer_number(snapshot.encounter_index) or int(snapshot.encounter_index) < 0:
		return _reject_snapshot("invalid encounter index")
	if not _is_integer_number(snapshot.player_health) or int(snapshot.player_health) <= 0:
		return _reject_snapshot("invalid player health")
	if not _is_integer_number(snapshot.max_player_health) or int(snapshot.max_player_health) < int(snapshot.player_health):
		return _reject_snapshot("invalid maximum health")
	if not _is_integer_number(snapshot.enemy_health) or int(snapshot.enemy_health) < 0:
		return _reject_snapshot("invalid enemy health")
	if snapshot.mode == "dungeon" and int(snapshot.encounter_index) > 3:
		return _reject_snapshot("Dungeon encounter index out of range")
	if int(snapshot.max_player_health) > 1000 or int(snapshot.player_health) > int(snapshot.max_player_health):
		return _reject_snapshot("health values out of range")
	if not ["knight", "rogue", "dealer"].has(str(snapshot.selected_class_id)):
		return _reject_snapshot("invalid class identifier")
	if not snapshot.deck is Array or not snapshot.player_hand is Array or not snapshot.dealer_hand is Array:
		return _reject_snapshot("card collections are not arrays")
	if snapshot.player_hand.is_empty() or snapshot.dealer_hand.is_empty():
		return _reject_snapshot("empty hand")
	if snapshot.deck.size() + snapshot.player_hand.size() + snapshot.dealer_hand.size() > 52:
		return _reject_snapshot("more than 52 cards")
	if not snapshot.round_finished is bool or not snapshot.selected_class_id is String:
		return _reject_snapshot("invalid round/class field types")
	for card in snapshot.deck + snapshot.player_hand + snapshot.dealer_hand:
		if not card is Dictionary or not card.has("rank") or not card.has("value") or not card.has("suit"):
			return _reject_snapshot("invalid card structure")
		if not _is_integer_number(card.value) or int(card.value) < 1 or int(card.value) > 11:
			return _reject_snapshot("invalid card value")
	if snapshot.has("used_trump_cards"):
		if not snapshot.used_trump_cards is Array:
			return _reject_snapshot("invalid used Trump Card list")
		var valid_trumps := ["second_chance", "iron_veil", "loaded_draw", "blood_pact", "perfect_draw", "reincarnation"]
		for trump_id in snapshot.used_trump_cards:
			if not valid_trumps.has(str(trump_id)):
				return _reject_snapshot("unknown Trump Card identifier")
	if snapshot.has("owned_builds"):
		if not snapshot.owned_builds is Array:
			return _reject_snapshot("invalid owned upgrade list")
		for upgrade_id in snapshot.owned_builds:
			if not ["vitality", "fortified", "sharpened", "fortune"].has(str(upgrade_id)):
				return _reject_snapshot("unknown upgrade identifier")
	if snapshot.has("route_pending") and not snapshot.route_pending is bool:
		return _reject_snapshot("invalid route pending flag")
	if snapshot.has("enemy_max_health"):
		if not _is_integer_number(snapshot.enemy_max_health) or int(snapshot.enemy_max_health) < maxi(1, int(snapshot.enemy_health)) or int(snapshot.enemy_max_health) > 1000:
			return _reject_snapshot("invalid opponent maximum health")
	if snapshot.has("next_encounter_health_bonus"):
		if not _is_integer_number(snapshot.next_encounter_health_bonus) or int(snapshot.next_encounter_health_bonus) < 0 or int(snapshot.next_encounter_health_bonus) > 100:
			return _reject_snapshot("invalid next encounter health bonus")
	for key in ["run_hands_won", "run_hands_lost", "run_hands_pushed", "run_encounters_cleared"]:
		if snapshot.has(key) and (not _is_integer_number(snapshot[key]) or int(snapshot[key]) < 0 or int(snapshot[key]) > 100000):
			return _reject_snapshot("invalid run record counter")
	return true

static func delete_run(path: String = DEFAULT_PATH) -> void:
	_remove_file_if_exists(path)
	_remove_file_if_exists(path + ".tmp")
	_remove_file_if_exists(path + ".bak")

static func has_valid_run(path: String = DEFAULT_PATH) -> bool:
	return bool(load_run(path).get("valid", false))

static func _is_integer_number(value: Variant) -> bool:
	var value_type := typeof(value)
	if value_type == TYPE_INT:
		return true
	if value_type == TYPE_FLOAT:
		return float(value) == float(int(value))
	return false

static func _reject_snapshot(reason: String) -> bool:
	push_warning("Active run snapshot rejected: " + reason)
	return false
