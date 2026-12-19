class_name ActiveRunStore
extends RefCounted

const SCHEMA_VERSION := 1
const DEFAULT_PATH := "user://active_run.json"

static func save_run(snapshot: Dictionary, path: String = DEFAULT_PATH) -> Error:
	if not validate_snapshot(snapshot):
		return ERR_INVALID_DATA
	var payload := {"schema_version": SCHEMA_VERSION, "snapshot": snapshot}
	var temporary_path := path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_temporary_save(temporary_path)
		return write_error
	# Re-open the staged file and run the normal schema/content validator before
	# allowing it to replace the last known-good save.
	var staged_result := load_run(temporary_path)
	if not bool(staged_result.get("valid", false)):
		_remove_temporary_save(temporary_path)
		return ERR_INVALID_DATA
	# Keep the replacement in the destination directory. This avoids writing
	# directly over the previous snapshot, but does not claim power-loss durability.
	var rename_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary_path),
		ProjectSettings.globalize_path(path)
	)
	if rename_error != OK:
		_remove_temporary_save(temporary_path)
		return rename_error
	return OK

static func _remove_temporary_save(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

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
			return _reject_snapshot("missing required field")
	if typeof(snapshot.get("mode")) != TYPE_STRING or not ["survival", "dungeon"].has(snapshot.mode):
		return _reject_snapshot("invalid mode")
	if not _is_integer_number(snapshot.encounter_index) or int(snapshot.encounter_index) < 0:
		return _reject_snapshot("invalid encounter index")
	if snapshot.mode == "dungeon" and int(snapshot.encounter_index) > 3:
		return _reject_snapshot("Dungeon encounter index out of range")
	if not _is_integer_number(snapshot.player_health) or int(snapshot.player_health) <= 0:
		return _reject_snapshot("invalid player health")
	if not _is_integer_number(snapshot.max_player_health) or int(snapshot.max_player_health) < int(snapshot.player_health) or int(snapshot.max_player_health) > 1000:
		return _reject_snapshot("invalid maximum health")
	if not _is_integer_number(snapshot.enemy_health) or int(snapshot.enemy_health) < 0:
		return _reject_snapshot("invalid enemy health")
	if typeof(snapshot.get("selected_class_id")) != TYPE_STRING or not ["knight", "rogue", "dealer"].has(snapshot.selected_class_id):
		return _reject_snapshot("invalid class identifier")
	if typeof(snapshot.get("round_finished")) != TYPE_BOOL:
		return _reject_snapshot("invalid round-finished flag")
	for key in ["deck", "player_hand", "dealer_hand"]:
		if typeof(snapshot.get(key)) != TYPE_ARRAY:
			return _reject_snapshot("card collections are not arrays")
	if snapshot.player_hand.is_empty() or snapshot.dealer_hand.is_empty():
		return _reject_snapshot("empty hand")

	var split_active_value: Variant = snapshot.get("split_active", false)
	if typeof(split_active_value) != TYPE_BOOL:
		return _reject_snapshot("invalid split-active flag")
	var split_active := bool(split_active_value)
	var split_hands: Variant = snapshot.get("split_hands", [])
	var split_double_flags: Variant = snapshot.get("split_double_flags", [])
	if typeof(split_hands) != TYPE_ARRAY or typeof(split_double_flags) != TYPE_ARRAY:
		return _reject_snapshot("invalid split collections")
	if split_active:
		if split_hands.size() != 2 or split_double_flags.size() != 2:
			return _reject_snapshot("active split must contain two hands and double flags")
		if not _is_integer_number(snapshot.get("split_hand_index", -1)) or int(snapshot.get("split_hand_index", -1)) < 0 or int(snapshot.get("split_hand_index", -1)) > 1:
			return _reject_snapshot("invalid active split hand index")
		if not _is_integer_number(snapshot.get("split_count", 0)) or int(snapshot.get("split_count", 0)) != 1:
			return _reject_snapshot("invalid active split count")
		for split_hand in split_hands:
			if typeof(split_hand) != TYPE_ARRAY or split_hand.is_empty():
				return _reject_snapshot("active split contains an invalid hand")
		for double_flag in split_double_flags:
			if typeof(double_flag) != TYPE_BOOL:
				return _reject_snapshot("invalid split double flag")
	elif snapshot.has("split_hand_index") and (not _is_integer_number(snapshot.split_hand_index) or int(snapshot.split_hand_index) < 0 or int(snapshot.split_hand_index) > 1):
		return _reject_snapshot("invalid split hand index")
	if snapshot.has("split_count") and (not _is_integer_number(snapshot.split_count) or int(snapshot.split_count) < 0 or int(snapshot.split_count) > 1):
		return _reject_snapshot("invalid split count")
	if not split_active and not split_double_flags.is_empty():
		return _reject_snapshot("inactive split has stale double flags")

	# During a split, player_hand duplicates the currently active entry in
	# split_hands. Validate the canonical split list once to avoid false duplicates.
	var live_cards: Array = []
	live_cards.append_array(snapshot.deck)
	live_cards.append_array(snapshot.dealer_hand)
	if split_active:
		live_cards.append_array(split_hands[0])
		live_cards.append_array(split_hands[1])
	else:
		live_cards.append_array(snapshot.player_hand)
	if live_cards.size() > 52:
		return _reject_snapshot("more than 52 cards")
	var seen_cards := {}
	for card in live_cards:
		if not _validate_card(card):
			return _reject_snapshot("invalid card structure or rank/value")
		var card_id := str(card.suit) + ":" + str(card.rank)
		if seen_cards.has(card_id):
			return _reject_snapshot("duplicate card")
		seen_cards[card_id] = true

	var valid_trumps := ["second_chance", "iron_veil", "loaded_draw", "blood_pact", "perfect_draw", "reincarnation"]
	if snapshot.has("used_trump_cards"):
		if typeof(snapshot.used_trump_cards) != TYPE_ARRAY:
			return _reject_snapshot("invalid used Trump Card list")
		var seen_trumps := {}
		for trump_id in snapshot.used_trump_cards:
			if typeof(trump_id) != TYPE_STRING or not valid_trumps.has(trump_id) or seen_trumps.has(trump_id):
				return _reject_snapshot("unknown or duplicated Trump Card identifier")
			seen_trumps[trump_id] = true
	if snapshot.has("owned_builds"):
		if typeof(snapshot.owned_builds) != TYPE_ARRAY:
			return _reject_snapshot("invalid owned upgrade list")
		for upgrade_id in snapshot.owned_builds:
			if typeof(upgrade_id) != TYPE_STRING or not ["vitality", "fortified", "sharpened", "fortune"].has(upgrade_id):
				return _reject_snapshot("unknown upgrade identifier")
	if snapshot.has("reward_choices"):
		if typeof(snapshot.reward_choices) != TYPE_ARRAY:
			return _reject_snapshot("invalid reward choices")
		var seen_rewards := {}
		for reward_id in snapshot.reward_choices:
			if typeof(reward_id) != TYPE_STRING or not ["vitality", "fortified", "sharpened", "fortune"].has(reward_id) or seen_rewards.has(reward_id):
				return _reject_snapshot("unknown or duplicated reward choice")
			seen_rewards[reward_id] = true
	if snapshot.has("reward_pending") and typeof(snapshot.reward_pending) != TYPE_BOOL:
		return _reject_snapshot("invalid reward pending flag")
	if bool(snapshot.get("reward_pending", false)) and snapshot.get("reward_choices", []).is_empty():
		return _reject_snapshot("pending reward has no choices")
	if snapshot.has("route_pending"):
		if typeof(snapshot.route_pending) != TYPE_BOOL:
			return _reject_snapshot("invalid route pending flag")
		if snapshot.route_pending and snapshot.mode != "dungeon":
			return _reject_snapshot("route choices are only valid in Dungeon mode")
		if snapshot.route_pending and bool(snapshot.get("reward_pending", false)):
			return _reject_snapshot("route and reward cannot both be pending")
	for key in ["second_chance_used", "double_active", "class_ability_used", "rogue_passive_used", "insurance_offer", "insurance_taken", "insurance_decided"]:
		if snapshot.has(key) and typeof(snapshot[key]) != TYPE_BOOL:
			return _reject_snapshot("invalid boolean run-state field")
	for key in ["shield", "next_damage_bonus", "selected_trump_index", "player_actions_taken", "run_damage_bonus", "split_hand_index", "split_count", "next_encounter_health_bonus"]:
		if snapshot.has(key) and not _is_integer_number(snapshot[key]):
			return _reject_snapshot("invalid integer run-state field")
	if snapshot.has("shield") and (int(snapshot.shield) < 0 or int(snapshot.shield) > 1000):
		return _reject_snapshot("invalid shield value")
	for key in ["next_damage_bonus", "run_damage_bonus"]:
		if snapshot.has(key) and (int(snapshot[key]) < 0 or int(snapshot[key]) > 1000):
			return _reject_snapshot("invalid damage bonus")
	if snapshot.has("selected_trump_index") and (int(snapshot.selected_trump_index) < 0 or int(snapshot.selected_trump_index) >= 6):
		return _reject_snapshot("invalid selected Trump Card index")
	if snapshot.has("player_actions_taken") and (int(snapshot.player_actions_taken) < 0 or int(snapshot.player_actions_taken) > 52):
		return _reject_snapshot("invalid player action count")
	if snapshot.has("enemy_max_health"):
		if not _is_integer_number(snapshot.enemy_max_health) or int(snapshot.enemy_max_health) < maxi(1, int(snapshot.enemy_health)) or int(snapshot.enemy_max_health) > 1000:
			return _reject_snapshot("invalid opponent maximum health")
	if snapshot.has("next_encounter_health_bonus") and (int(snapshot.next_encounter_health_bonus) < 0 or int(snapshot.next_encounter_health_bonus) > 100):
		return _reject_snapshot("invalid next-encounter health bonus")
	for key in ["run_hands_won", "run_hands_lost", "run_hands_pushed", "run_encounters_cleared"]:
		if snapshot.has(key) and (not _is_integer_number(snapshot[key]) or int(snapshot[key]) < 0 or int(snapshot[key]) > 100000):
			return _reject_snapshot("invalid run record counter")
	if snapshot.has("status_message") and typeof(snapshot.status_message) != TYPE_STRING:
		return _reject_snapshot("invalid status message")
	return true

static func _validate_card(card: Variant) -> bool:
	if typeof(card) != TYPE_DICTIONARY:
		return false
	if typeof(card.get("rank")) != TYPE_STRING or typeof(card.get("suit")) != TYPE_STRING:
		return false
	if not _is_integer_number(card.get("value")):
		return false
	if not ["♠", "♥", "♦", "♣"].has(card.suit):
		return false
	var expected_value := 0
	match card.rank:
		"A":
			expected_value = 11
		"2", "3", "4", "5", "6", "7", "8", "9":
			expected_value = int(card.rank)
		"10", "J", "Q", "K":
			expected_value = 10
		_:
			return false
	return int(card.value) == expected_value

static func delete_run(path: String = DEFAULT_PATH) -> void:
	for candidate_path in [path, path + ".tmp"]:
		if FileAccess.file_exists(candidate_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(candidate_path))

static func has_run_artifacts(path: String = DEFAULT_PATH) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".tmp")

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
