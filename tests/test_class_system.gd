extends SceneTree

const Classes = preload("res://scripts/class_system.gd")
const Rules = preload("res://scripts/blackjack_engine.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_catalog()
	_test_passives()
	_test_knight_ability()
	_test_rogue_ability()
	_test_dealer_ability()
	_test_trump_combos()
	if failures == 0:
		print("CLASS SYSTEM TESTS: PASS (%d suites)" % suites)
	else:
		push_error("CLASS SYSTEM TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("CLASS SYSTEM CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _base_state() -> Dictionary:
	return {
		"shield": 0,
		"enemy_health": 12,
		"player_hand": [_card("10", 10), _card("5", 5)],
		"deck": [_card("2", 2), _card("6", 6, "♥"), _card("8", 8, "♦")],
		"ability_used": false
	}

func _test_catalog() -> void:
	_begin_suite()
	_check(Classes.class_ids().size() == 3, "Knight, Rogue, and Dealer are defined.")
	for class_id in ["knight", "rogue", "dealer"]:
		_check(Classes.is_valid_class(class_id), "Class ID must validate: " + class_id)
		_check(not Classes.get_class_data(class_id).is_empty(), "Class metadata must exist: " + class_id)
	_check(not Classes.is_valid_class("necromancer"), "Unknown class IDs must be rejected.")

func _test_passives() -> void:
	_begin_suite()
	_check(Classes.incoming_damage("knight", 3) == 2, "Knight reduces incoming damage by one.")
	_check(Classes.incoming_damage("rogue", 3) == 3, "Rogue does not reduce incoming damage.")
	var rogue := Classes.outgoing_damage("rogue", 3, [_card("10", 10), _card("8", 8)], false, false)
	_check(int(rogue.damage) == 5 and bool(rogue.passive_used), "Rogue first win gets two bonus damage.")
	var rogue_again := Classes.outgoing_damage("rogue", 3, [_card("10", 10), _card("8", 8)], false, bool(rogue.passive_used))
	_check(int(rogue_again.damage) == 3, "Rogue passive triggers only once per encounter.")
	var dealer := Classes.outgoing_damage("dealer", 3, [_card("A", 11), _card("K", 10)], false, false)
	_check(int(dealer.damage) == 5, "Dealer natural blackjack gets two bonus damage.")
	var split_natural := Classes.outgoing_damage("dealer", 3, [_card("A", 11), _card("K", 10)], true, false)
	_check(int(split_natural.damage) == 3, "Split 21 does not trigger Dealer natural passive.")

func _test_knight_ability() -> void:
	_begin_suite()
	var state := _base_state()
	var result := Classes.use_ability("knight", state)
	_check(bool(result.success), "Knight Aegis Guard should activate.")
	_check(int(result.state.shield) == 4, "Knight gains four shield.")
	_check(not Classes.can_use_ability("knight", result.state), "Knight ability is once per encounter.")

func _test_rogue_ability() -> void:
	_begin_suite()
	var state := _base_state()
	var result := Classes.use_ability("rogue", state)
	_check(bool(result.success), "Rogue Quick Cut should activate.")
	_check(int(result.state.enemy_health) == 10, "Rogue deals two direct damage.")
	_check(not Classes.can_use_ability("rogue", result.state), "Rogue ability is once per encounter.")

func _test_dealer_ability() -> void:
	_begin_suite()
	var state := _base_state()
	var result := Classes.use_ability("dealer", state)
	_check(bool(result.success), "Dealer Stacked Deck should activate.")
	_check(Rules.hand_value(result.state.player_hand) == 21, "Dealer draws the best safe card.")
	_check(result.state.deck.size() == 2, "Dealer ability removes the chosen card from the deck.")

func _test_trump_combos() -> void:
	_begin_suite()
	var knight := Classes.apply_trump_combo("knight", "iron_veil", {"shield": 3, "next_damage_bonus": 0})
	_check(bool(knight.triggered) and int(knight.state.shield) == 5, "Knight Iron Veil combo adds two extra shield.")
	var rogue := Classes.apply_trump_combo("rogue", "loaded_draw", {"shield": 0, "next_damage_bonus": 0})
	_check(bool(rogue.triggered) and int(rogue.state.next_damage_bonus) == 2, "Rogue Loaded Draw combo primes two bonus damage.")
	var dealer := Classes.apply_trump_combo("dealer", "perfect_draw", {"shield": 0, "next_damage_bonus": 1})
	_check(bool(dealer.triggered) and int(dealer.state.next_damage_bonus) == 3, "Dealer Perfect Draw combo stacks two bonus damage.")
	var no_combo := Classes.apply_trump_combo("knight", "blood_pact", {"shield": 0, "next_damage_bonus": 0})
	_check(not bool(no_combo.triggered), "Non-matching class and Trump Card do not trigger a combo.")
