class_name ClassSystem
extends RefCounted

const CLASS_DEFINITIONS := {
	"knight": {
		"name": "Knight",
		"passive_name": "Iron Resolve",
		"passive_description": "Reduce incoming hand damage by 1.",
		"ability_name": "Aegis Guard",
		"ability_description": "Gain 4 shield points for the current encounter."
	},
	"rogue": {
		"name": "Rogue",
		"passive_name": "Opportunist",
		"passive_description": "Your first winning hand each encounter deals 2 extra damage.",
		"ability_name": "Quick Cut",
		"ability_description": "Deal 2 direct damage to the opponent."
	},
	"dealer": {
		"name": "Dealer",
		"passive_name": "House Edge",
		"passive_description": "Natural blackjack deals 2 extra damage.",
		"ability_name": "Stacked Deck",
		"ability_description": "Draw the best safe card from the remaining deck."
	}
}

static func class_ids() -> Array[String]:
	var ids: Array[String] = []
	for class_id in CLASS_DEFINITIONS:
		ids.append(class_id)
	ids.sort()
	return ids

static func is_valid_class(class_id: String) -> bool:
	return CLASS_DEFINITIONS.has(class_id)

static func get_class_data(class_id: String) -> Dictionary:
	if not CLASS_DEFINITIONS.has(class_id):
		return {}
	return CLASS_DEFINITIONS[class_id].duplicate(true)

static func get_class_definition(class_id: String) -> Dictionary:
	return get_class_data(class_id)

static func incoming_damage(class_id: String, damage: int) -> int:
	if class_id == "knight":
		return maxi(0, damage - 1)
	return maxi(0, damage)

static func outgoing_damage(class_id: String, damage: int, hand: Array, was_split: bool, passive_used: bool) -> Dictionary:
	var result := {"damage": damage, "passive_used": passive_used}
	if class_id == "rogue" and not passive_used:
		result["damage"] = damage + 2
		result["passive_used"] = true
	elif class_id == "dealer" and not was_split and BlackjackEngine.is_blackjack(hand):
		result["damage"] = damage + 2
	return result

static func apply_trump_combo(class_id: String, card_id: String, source_state: Dictionary) -> Dictionary:
	var state := source_state.duplicate(true)
	var message := ""
	if class_id == "knight" and card_id == "iron_veil":
		state["shield"] = int(state.get("shield", 0)) + 2
		message = "AEGIS SYNERGY: IRON VEIL GRANTS +2 EXTRA SHIELD."
	elif class_id == "rogue" and card_id == "loaded_draw":
		state["next_damage_bonus"] = int(state.get("next_damage_bonus", 0)) + 2
		message = "AMBUSH SYNERGY: LOADED DRAW PRIMES +2 BONUS DAMAGE."
	elif class_id == "dealer" and card_id == "perfect_draw":
		state["next_damage_bonus"] = int(state.get("next_damage_bonus", 0)) + 2
		message = "HOUSE SYNERGY: PERFECT DRAW PRIMES +2 BONUS DAMAGE."
	return {"triggered": not message.is_empty(), "state": state, "message": message}

static func can_use_ability(class_id: String, state: Dictionary) -> bool:
	if not CLASS_DEFINITIONS.has(class_id) or bool(state.get("ability_used", false)):
		return false
	if class_id == "dealer":
		return _best_safe_draw_index(state.get("player_hand", []), state.get("deck", [])) >= 0
	return true

static func use_ability(class_id: String, source_state: Dictionary) -> Dictionary:
	if not can_use_ability(class_id, source_state):
		return {
			"success": false,
			"state": source_state.duplicate(true),
			"message": "Class ability is unavailable."
		}
	var state := source_state.duplicate(true)
	match class_id:
		"knight":
			state["shield"] = int(state.get("shield", 0)) + 4
		"rogue":
			state["enemy_health"] = maxi(0, int(state.get("enemy_health", 0)) - 2)
		"dealer":
			var hand: Array = state.get("player_hand", []).duplicate(true)
			var deck: Array = state.get("deck", []).duplicate(true)
			var draw_index := _best_safe_draw_index(hand, deck)
			hand.append(deck.pop_at(draw_index))
			state["player_hand"] = hand
			state["deck"] = deck
	state["ability_used"] = true
	return {
		"success": true,
		"state": state,
		"message": str(CLASS_DEFINITIONS[class_id].ability_name).to_upper() + " ACTIVATED."
	}

static func _best_safe_draw_index(hand: Array, deck: Array) -> int:
	var total := BlackjackEngine.hand_value(hand)
	if total > 21 or deck.is_empty():
		return -1
	var best_index := -1
	var best_total := total
	for index in range(deck.size()):
		var candidate := hand.duplicate()
		candidate.append(deck[index])
		var candidate_total := BlackjackEngine.hand_value(candidate)
		if candidate_total <= 21 and candidate_total > best_total:
			best_total = candidate_total
			best_index = index
	return best_index
