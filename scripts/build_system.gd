class_name BuildSystem
extends RefCounted

const UPGRADE_DEFINITIONS := {
	"vitality": {
		"name": "VITALITY",
		"description": "+2 maximum health and restore 2 health."
	},
	"fortified": {
		"name": "FORTIFIED",
		"description": "Gain 3 shield points."
	},
	"sharpened": {
		"name": "SHARPENED EDGE",
		"description": "All winning hands deal 1 extra damage for this run."
	},
	"fortune": {
		"name": "FORTUNE",
		"description": "Your next winning hand deals 2 extra damage."
	}
}

static func upgrade_ids() -> Array[String]:
	var ids: Array[String] = []
	for upgrade_id in UPGRADE_DEFINITIONS:
		ids.append(upgrade_id)
	ids.sort()
	return ids

static func is_valid_upgrade(upgrade_id: String) -> bool:
	return UPGRADE_DEFINITIONS.has(upgrade_id)

static func get_upgrade(upgrade_id: String) -> Dictionary:
	if not UPGRADE_DEFINITIONS.has(upgrade_id):
		return {}
	return UPGRADE_DEFINITIONS[upgrade_id].duplicate(true)

static func roll_choices() -> Array[String]:
	var choices := upgrade_ids()
	choices.shuffle()
	return choices.slice(0, 3)

static func apply_upgrade(upgrade_id: String, source_state: Dictionary) -> Dictionary:
	if not UPGRADE_DEFINITIONS.has(upgrade_id):
		return {"success": false, "state": source_state.duplicate(true), "message": "Unknown upgrade."}
	var state := source_state.duplicate(true)
	var owned: Array = state.get("owned_builds", []).duplicate()
	match upgrade_id:
		"vitality":
			state["max_health"] = int(state.get("max_health", 20)) + 2
			state["player_health"] = int(state.get("player_health", 20)) + 2
		"fortified":
			state["shield"] = int(state.get("shield", 0)) + 3
		"sharpened":
			state["run_damage_bonus"] = int(state.get("run_damage_bonus", 0)) + 1
		"fortune":
			state["next_damage_bonus"] = int(state.get("next_damage_bonus", 0)) + 2
	owned.append(upgrade_id)
	state["owned_builds"] = owned
	return {
		"success": true,
		"state": state,
		"message": str(UPGRADE_DEFINITIONS[upgrade_id].name) + " ADDED TO YOUR RUN."
	}
