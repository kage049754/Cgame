extends SceneTree

const TrumpCards = preload("res://scripts/trump_card_system.gd")
const Rules = preload("res://scripts/blackjack_engine.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_catalog()
	_test_iron_veil()
	_test_second_chance()
	_test_loaded_draw()
	_test_blood_pact()
	_test_perfect_draw()
	_test_reincarnation()
	if failures == 0:
		print("TRUMP CARD TESTS: PASS (%d suites)" % suites)
	else:
		push_error("TRUMP CARD TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("TRUMP CARD CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _base_state() -> Dictionary:
	return {
		"player_hand": [_card("10", 10), _card("5", 5)],
		"deck": [_card("2", 2), _card("5", 5, "♥"), _card("8", 8, "♦")],
		"player_health": 10,
		"shield": 0,
		"next_damage_bonus": 0,
		"used_trump_cards": []
	}

func _test_catalog() -> void:
	_begin_suite()
	_check(TrumpCards.card_ids().size() == 6, "Catalog contains six validated Trump Cards.")
	for card_id in ["second_chance", "iron_veil", "loaded_draw", "blood_pact", "perfect_draw", "reincarnation"]:
		_check(TrumpCards.is_valid_card(card_id), "Known card must validate: " + card_id)
		_check(not TrumpCards.get_card(card_id).is_empty(), "Known card metadata must exist: " + card_id)
	_check(not TrumpCards.is_valid_card("unknown_card"), "Unknown card IDs must be rejected.")

func _test_iron_veil() -> void:
	_begin_suite()
	var state := _base_state()
	var result := TrumpCards.apply_effect("iron_veil", state)
	_check(bool(result.success), "Iron Veil should activate when unused.")
	_check(int(result.state.shield) == 3, "Iron Veil grants three shield points.")
	_check(not TrumpCards.can_play("iron_veil", result.state), "Iron Veil cannot be used twice in a run.")
	_check(int(state.shield) == 0, "Applying a card must not mutate the source state.")

func _test_second_chance() -> void:
	_begin_suite()
	var state := _base_state()
	state.player_hand = [_card("K", 10), _card("Q", 10, "♥"), _card("2", 2, "♦")]
	var result := TrumpCards.apply_effect("second_chance", state)
	_check(bool(result.success), "Second Chance activates on a bust.")
	_check(result.state.player_hand.size() == 2, "Second Chance removes the final card.")
	_check(Rules.hand_value(result.state.player_hand) == 20, "Second Chance restores the total to 20.")
	_check(bool(result.state.second_chance_used), "Second Chance records its use.")
	_check(not TrumpCards.can_play("second_chance", result.state), "Second Chance cannot be repeated.")
	_check(not TrumpCards.apply_effect("second_chance", _base_state()).success, "Second Chance cannot be used before a bust.")

func _test_loaded_draw() -> void:
	_begin_suite()
	var state := _base_state()
	var result := TrumpCards.apply_effect("loaded_draw", state)
	_check(bool(result.success), "Loaded Draw should activate with a safe card available.")
	_check(Rules.hand_value(result.state.player_hand) == 20, "Loaded Draw selects the best safe card.")
	_check(result.state.deck.size() == 2, "Loaded Draw removes the selected card from the deck.")
	_check(not TrumpCards.can_play("loaded_draw", result.state), "Loaded Draw cannot be repeated.")

func _test_blood_pact() -> void:
	_begin_suite()
	var state := _base_state()
	var result := TrumpCards.apply_effect("blood_pact", state)
	_check(bool(result.success), "Blood Pact activates when health is sufficient.")
	_check(int(result.state.player_health) == 8, "Blood Pact costs two health.")
	_check(int(result.state.next_damage_bonus) == 3, "Blood Pact grants three bonus damage.")
	state.player_health = 2
	_check(not TrumpCards.can_play("blood_pact", state), "Blood Pact cannot reduce health to zero.")

func _test_perfect_draw() -> void:
	_begin_suite()
	var state := _base_state()
	state.deck = [_card("2", 2), _card("6", 6, "♥"), _card("8", 8, "♦")]
	var result := TrumpCards.apply_effect("perfect_draw", state)
	_check(bool(result.success), "Perfect Draw activates when an exact 21 card is available.")
	_check(Rules.hand_value(result.state.player_hand) == 21, "Perfect Draw selects a card that makes exactly 21.")
	_check(result.state.deck.size() == 2, "Perfect Draw removes its selected card from the deck.")
	var no_exact := _base_state()
	no_exact.deck = [_card("2", 2), _card("3", 3)]
	_check(not TrumpCards.can_play("perfect_draw", no_exact), "Perfect Draw is unavailable without an exact 21 card.")

func _test_reincarnation() -> void:
	_begin_suite()
	var state := _base_state()
	state.player_health = 10
	var result := TrumpCards.apply_effect("reincarnation", state)
	_check(bool(result.success), "Reincarnation activates below maximum health.")
	_check(int(result.state.player_health) == 15, "Reincarnation restores five health.")
	_check(not TrumpCards.can_play("reincarnation", result.state), "Reincarnation cannot be used twice.")
	state.player_health = 19
	state.used_trump_cards = []
	var capped := TrumpCards.apply_effect("reincarnation", state)
	_check(int(capped.state.player_health) == 20, "Reincarnation cannot heal above maximum health.")
	state.max_health = 22
	state.player_health = 20
	state.used_trump_cards = []
	_check(TrumpCards.can_play("reincarnation", state), "Reincarnation should be available below an upgraded health cap.")
	var expanded := TrumpCards.apply_effect("reincarnation", state)
	_check(int(expanded.state.player_health) == 22, "Reincarnation should heal up to the upgraded maximum health.")
