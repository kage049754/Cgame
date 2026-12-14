class_name ActiveRunStore
extends RefCounted

const SCHEMA_VERSION := 1
const DEFAULT_PATH := "user://active_run.json"

static func save_run(snapshot: Dictionary, path: String = DEFAULT_PATH) -> Error:
	if not validate_snapshot(snapshot):
		return ERR_INVALID_DATA
	var payload := {"schema_version": SCHEMA_VERSION, "snapshot": snapshot}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		return write_error
	return OK

static func load_run(path: String = DEFAULT_PATH) -> Dictionary:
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
			return false
	if not ["survival", "dungeon"].has(str(snapshot.mode)):
		return false
	if not snapshot.encounter_index is int or int(snapshot.encounter_index) < 0:
		return false
	if not snapshot.player_health is int or int(snapshot.player_health) <= 0:
		return false
	if not snapshot.max_player_health is int or int(snapshot.max_player_health) < int(snapshot.player_health):
		return false
	if not snapshot.enemy_health is int or int(snapshot.enemy_health) < 0:
		return false
	if snapshot.mode == "dungeon" and int(snapshot.encounter_index) > 3:
		return false
	if int(snapshot.max_player_health) > 1000 or int(snapshot.player_health) > int(snapshot.max_player_health):
		return false
	if not ["knight", "rogue", "dealer"].has(str(snapshot.selected_class_id)):
		return false
	if not snapshot.deck is Array or not snapshot.player_hand is Array or not snapshot.dealer_hand is Array:
		return false
	if snapshot.player_hand.is_empty() or snapshot.dealer_hand.is_empty():
		return false
	if snapshot.deck.size() + snapshot.player_hand.size() + snapshot.dealer_hand.size() > 52:
		return false
	if not snapshot.round_finished is bool or not snapshot.selected_class_id is String:
		return false
	var valid_ranks := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
	var valid_suits := ["♠", "♥", "♦", "♣"]
	for card in snapshot.deck + snapshot.player_hand + snapshot.dealer_hand:
		if not card is Dictionary or not card.has("rank") or not card.has("value") or not card.has("suit"):
			return false
		var rank := str(card.get("rank", ""))
		var suit := str(card.get("suit", ""))
		if not valid_ranks.has(rank) or not valid_suits.has(suit):
			return false
		if not card.value is int:
			return false
		var expected_value := 11 if rank == "A" else 10 if ["J", "Q", "K"].has(rank) else int(rank)
		if int(card.value) != expected_value:
			return false
	if snapshot.has("used_trump_cards"):
		if not snapshot.used_trump_cards is Array:
			return false
		var valid_trumps := ["second_chance", "iron_veil", "loaded_draw", "blood_pact", "perfect_draw", "reincarnation"]
		for trump_id in snapshot.used_trump_cards:
			if not valid_trumps.has(str(trump_id)):
				return false
	if snapshot.has("owned_builds"):
		if not snapshot.owned_builds is Array:
			return false
		for upgrade_id in snapshot.owned_builds:
			if not ["vitality", "fortified", "sharpened", "fortune"].has(str(upgrade_id)):
				return false
	if snapshot.has("route_pending") and not snapshot.route_pending is bool:
		return false
	if snapshot.has("next_encounter_health_bonus"):
		if not snapshot.next_encounter_health_bonus is int or int(snapshot.next_encounter_health_bonus) < 0 or int(snapshot.next_encounter_health_bonus) > 100:
			return false
	return true

static func delete_run(path: String = DEFAULT_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

static func has_valid_run(path: String = DEFAULT_PATH) -> bool:
	return bool(load_run(path).get("valid", false))
