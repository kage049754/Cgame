class_name ProgressionStore
extends RefCounted

const DEFAULT_UNLOCKED_CLASSES := ["knight"]

static func default_state() -> Dictionary:
	return {
		"wins": 0,
		"dungeon_clears": 0,
		"unlocked_classes": DEFAULT_UNLOCKED_CLASSES.duplicate(),
		"selected_class": "knight",
		"runs_completed": 0,
		"survival_best_encounters": 0,
		"dungeon_best_encounters": 0,
		"hands_won": 0,
		"hands_lost": 0,
		"hands_pushed": 0
	}

static func is_class_unlocked(state: Dictionary, class_id: String) -> bool:
	var unlocked: Array = state.get("unlocked_classes", DEFAULT_UNLOCKED_CLASSES)
	return unlocked.has(class_id)

static func record_victory(source_state: Dictionary, dungeon_clear: bool = false) -> Dictionary:
	var state := source_state.duplicate(true)
	state["wins"] = int(state.get("wins", 0)) + 1
	if dungeon_clear:
		state["dungeon_clears"] = int(state.get("dungeon_clears", 0)) + 1
	var unlocked: Array = state.get("unlocked_classes", DEFAULT_UNLOCKED_CLASSES).duplicate()
	if int(state["wins"]) >= 3 and not unlocked.has("rogue"):
		unlocked.append("rogue")
	if int(state["dungeon_clears"]) >= 1 and not unlocked.has("dealer"):
		unlocked.append("dealer")
	state["unlocked_classes"] = unlocked
	return state

static func record_run_result(source_state: Dictionary, result: Dictionary) -> Dictionary:
	var state := source_state.duplicate(true)
	state["runs_completed"] = int(state.get("runs_completed", 0)) + 1
	state["hands_won"] = int(state.get("hands_won", 0)) + maxi(0, int(result.get("hands_won", 0)))
	state["hands_lost"] = int(state.get("hands_lost", 0)) + maxi(0, int(result.get("hands_lost", 0)))
	state["hands_pushed"] = int(state.get("hands_pushed", 0)) + maxi(0, int(result.get("hands_pushed", 0)))
	var encounters_cleared := maxi(0, int(result.get("encounters_cleared", 0)))
	if str(result.get("mode", "")) == "dungeon":
		state["dungeon_best_encounters"] = maxi(int(state.get("dungeon_best_encounters", 0)), encounters_cleared)
	else:
		state["survival_best_encounters"] = maxi(int(state.get("survival_best_encounters", 0)), encounters_cleared)
	return state

static func save_state(state: Dictionary, path: String = "user://progression.cfg") -> Error:
	var config := ConfigFile.new()
	config.set_value("progress", "wins", int(state.get("wins", 0)))
	config.set_value("progress", "dungeon_clears", int(state.get("dungeon_clears", 0)))
	config.set_value("progress", "unlocked_classes", state.get("unlocked_classes", DEFAULT_UNLOCKED_CLASSES))
	config.set_value("progress", "selected_class", str(state.get("selected_class", "knight")))
	for key in ["runs_completed", "survival_best_encounters", "dungeon_best_encounters", "hands_won", "hands_lost", "hands_pushed"]:
		config.set_value("records", key, int(state.get(key, 0)))
	return config.save(path)

static func load_state(path: String = "user://progression.cfg") -> Dictionary:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return default_state()
	return {
		"wins": int(config.get_value("progress", "wins", 0)),
		"dungeon_clears": int(config.get_value("progress", "dungeon_clears", 0)),
		"unlocked_classes": config.get_value("progress", "unlocked_classes", DEFAULT_UNLOCKED_CLASSES).duplicate(),
		"selected_class": str(config.get_value("progress", "selected_class", "knight")),
		"runs_completed": int(config.get_value("records", "runs_completed", 0)),
		"survival_best_encounters": int(config.get_value("records", "survival_best_encounters", 0)),
		"dungeon_best_encounters": int(config.get_value("records", "dungeon_best_encounters", 0)),
		"hands_won": int(config.get_value("records", "hands_won", 0)),
		"hands_lost": int(config.get_value("records", "hands_lost", 0)),
		"hands_pushed": int(config.get_value("records", "hands_pushed", 0))
	}
