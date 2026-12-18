class_name TrumpCardSystem
extends RefCounted

const CARD_DEFINITIONS := {
	"second_chance": {
		"name": "Second Chance",
		"rarity": "Common",
		"description": "After a bust, rewind your most recently drawn card."
	},
	"iron_veil": {
		"name": "Iron Veil",
		"rarity": "Rare",
		"description": "Absorb up to 3 incoming damage this run."
	},
	"loaded_draw": {
		"name": "Loaded Draw",
		"rarity": "Rare",
		"description": "Draw the highest-value card that does not bust your current hand."
	},
	"blood_pact": {
		"name": "Blood Pact",
		"rarity": "Epic",
		"description": "Lose 2 health to add 3 damage to your next winning hand."
	},
	"perfect_draw": {
		"name": "Perfect Draw",
		"rarity": "Epic",
		"description": "Find and draw a card that makes your hand exactly 21."
	},
	"reincarnation": {
		"name": "Reincarnation",
		"rarity": "Legendary",
		"description": "Restore up to 5 health, without exceeding your current maximum health."
	}
}

static func card_ids() -> Array[String]:
	var ids: Array[String] = []
	for card_id in CARD_DEFINITIONS:
		ids.append(card_id)
	ids.sort()
	return ids

static func get_card(card_id: String) -> Dictionary:
	if not CARD_DEFINITIONS.has(card_id):
		return {}
	return CARD_DEFINITIONS[card_id].duplicate(true)

static func is_valid_card(card_id: String) -> bool:
	return CARD_DEFINITIONS.has(card_id)

static func can_play(card_id: String, state: Dictionary) -> bool:
	if not CARD_DEFINITIONS.has(card_id):
		return false
	var used: Array = state.get("used_trump_cards", [])
	if used.has(card_id):
		return false
	var hand: Array = state.get("player_hand", [])
	var deck: Array = state.get("deck", [])
	match card_id:
		"second_chance":
			return hand.size() > 2 and BlackjackEngine.hand_value(hand) > 21
		"iron_veil":
			return int(state.get("shield", 0)) < 3
		"loaded_draw":
			return _best_safe_draw_index(hand, deck) >= 0
		"blood_pact":
			return int(state.get("player_health", 0)) > 2
		"perfect_draw":
			return _exact_21_draw_index(hand, deck) >= 0
		"reincarnation":
			return int(state.get("player_health", 0)) > 0 and int(state.get("player_health", 0)) < int(state.get("max_health", 20))
	return false

static func apply_effect(card_id: String, source_state: Dictionary) -> Dictionary:
	if not can_play(card_id, source_state):
		return {
			"success": false,
			"state": source_state.duplicate(true),
			"message": "That Trump Card cannot be played now."
		}
	var state := source_state.duplicate(true)
	var used: Array = state.get("used_trump_cards", []).duplicate()
	var hand: Array = state.get("player_hand", []).duplicate(true)
	var deck: Array = state.get("deck", []).duplicate(true)
	match card_id:
		"second_chance":
			hand.pop_back()
			state["player_hand"] = hand
			state["second_chance_used"] = true
		"iron_veil":
			state["shield"] = int(state.get("shield", 0)) + 3
		"loaded_draw":
			var draw_index := _best_safe_draw_index(hand, deck)
			var drawn_card: Dictionary = deck.pop_at(draw_index)
			hand.append(drawn_card)
			state["player_hand"] = hand
			state["deck"] = deck
		"blood_pact":
			state["player_health"] = int(state.get("player_health", 0)) - 2
			state["next_damage_bonus"] = int(state.get("next_damage_bonus", 0)) + 3
		"perfect_draw":
			var perfect_index := _exact_21_draw_index(hand, deck)
			var perfect_card: Dictionary = deck.pop_at(perfect_index)
			hand.append(perfect_card)
			state["player_hand"] = hand
			state["deck"] = deck
		"reincarnation":
			state["player_health"] = mini(int(state.get("max_health", 20)), int(state.get("player_health", 0)) + 5)
	used.append(card_id)
	state["used_trump_cards"] = used
	return {
		"success": true,
		"state": state,
		"message": str(CARD_DEFINITIONS[card_id].name).to_upper() + " ACTIVATED."
	}

static func _exact_21_draw_index(hand: Array, deck: Array) -> int:
	if BlackjackEngine.hand_value(hand) >= 21 or deck.is_empty():
		return -1
	for index in range(deck.size()):
		var candidate_hand := hand.duplicate()
		candidate_hand.append(deck[index])
		if BlackjackEngine.hand_value(candidate_hand) == 21:
			return index
	return -1

static func _best_safe_draw_index(hand: Array, deck: Array) -> int:
	var current_total := BlackjackEngine.hand_value(hand)
	if current_total > 21 or deck.is_empty():
		return -1
	var best_index := -1
	var best_total := current_total
	for index in range(deck.size()):
		var candidate_hand := hand.duplicate()
		candidate_hand.append(deck[index])
		var candidate_total := BlackjackEngine.hand_value(candidate_hand)
		if candidate_total <= 21 and candidate_total > best_total:
			best_total = candidate_total
			best_index = index
	return best_index
