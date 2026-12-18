extends SceneTree

const Rules = preload("res://scripts/blackjack_engine.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_deck()
	_test_ace_values()
	_test_soft_ace_detection()
	_test_blackjack()
	_test_natural_blackjack_precedence()
	_test_split_twenty_one_is_not_natural()
	_test_bust_comparison()
	_test_split_rules()
	_test_surrender_rules()
	_test_insurance_rules()
	_test_payout_rules()
	_test_dealer_stands_on_seventeen()
	_test_draw_empty_deck()
	if failures == 0:
		print("BLACKJACK REQUIEM TESTS: PASS (%d suites)" % suites)
	else:
		push_error("BLACKJACK REQUIEM TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("BLACKJACK RULE CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_deck() -> void:
	_begin_suite()
	var deck := Rules.create_deck()
	_check(deck.size() == 52, "A standard deck must contain 52 cards.")
	var unique := {}
	for card in deck:
		var key := str(card.suit) + str(card.rank)
		_check(not unique.has(key), "Deck contains a duplicate card.")
		unique[key] = true
	_check(unique.size() == 52, "Deck must contain 52 unique cards.")

func _test_ace_values() -> void:
	_begin_suite()
	_check(Rules.hand_value([_card("A", 11), _card("9", 9), _card("5", 5)]) == 15, "A,9,5 should total 15.")
	_check(Rules.hand_value([_card("A", 11), _card("A", 11), _card("9", 9)]) == 21, "A,A,9 should total 21.")
	_check(Rules.hand_value([_card("A", 11), _card("A", 11), _card("9", 9), _card("K", 10)]) == 21, "Multiple aces should downgrade safely.")

func _test_soft_ace_detection() -> void:
	_begin_suite()
	_check(Rules.is_soft([_card("A", 11), _card("A", 11), _card("5", 5)]), "A,A,5 is soft 17.")
	_check(not Rules.is_soft([_card("A", 11), _card("9", 9), _card("5", 5)]), "A,9,5 is hard 15.")
	_check(Rules.is_soft([_card("A", 11), _card("6", 6)]), "A,6 is soft 17.")

func _test_blackjack() -> void:
	_begin_suite()
	var hand := [_card("A", 11), _card("K", 10, "♥")]
	_check(Rules.hand_value(hand) == 21, "Natural blackjack should total 21.")
	_check(Rules.is_blackjack(hand), "Ace plus ten-value card is natural blackjack.")
	_check(not Rules.is_blackjack([_card("7", 7), _card("7", 7), _card("7", 7)]), "Three-card 21 is not natural.")

func _test_natural_blackjack_precedence() -> void:
	_begin_suite()
	var natural := [_card("A", 11), _card("K", 10)]
	var ordinary_21 := [_card("7", 7), _card("7", 7), _card("7", 7)]
	_check(Rules.compare_hands(natural, ordinary_21) == 1, "Natural blackjack beats a three-card 21.")
	_check(Rules.compare_hands(natural, natural) == 0, "Two naturals push.")
	_check(Rules.compare_hands(ordinary_21, natural) == -1, "Ordinary 21 loses to natural.")

func _test_split_twenty_one_is_not_natural() -> void:
	_begin_suite()
	var split_twenty_one := [_card("A", 11), _card("10", 10)]
	var dealer_natural := [_card("A", 11), _card("K", 10, "♥")]
	_check(Rules.compare_hands(split_twenty_one, dealer_natural, true) == -1, "A split 21 loses to dealer natural blackjack.")

func _test_bust_comparison() -> void:
	_begin_suite()
	var player_bust := [_card("K", 10), _card("Q", 10), _card("5", 5)]
	var dealer_bust := [_card("K", 10), _card("Q", 10), _card("5", 5)]
	var twenty := [_card("K", 10), _card("Q", 10)]
	_check(Rules.compare_hands(player_bust, twenty) == -1, "Player bust always loses.")
	_check(Rules.compare_hands(twenty, dealer_bust) == 1, "Dealer bust loses to a live player hand.")

func _test_split_rules() -> void:
	_begin_suite()
	var tens := [_card("10", 10), _card("K", 10, "♥")]
	_check(Rules.can_split(tens), "Equal-value ten cards may split.")
	_check(not Rules.can_split([_card("8", 8), _card("9", 9)]), "Unequal values cannot split.")
	_check(not Rules.can_split(tens, 3, 3), "Maximum split count must be enforced.")
	var hands := Rules.split_hand(tens)
	_check(hands.size() == 2 and hands[0].size() == 1 and hands[1].size() == 1, "Split returns two one-card hands.")
	_check(Rules.split_hand([_card("8", 8), _card("9", 9)]).is_empty(), "Invalid split returns an empty result.")

func _test_surrender_rules() -> void:
	_begin_suite()
	var initial_hand := [_card("10", 10), _card("6", 6)]
	var dealer_normal := [_card("9", 9), _card("7", 7)]
	var dealer_natural := [_card("A", 11), _card("K", 10)]
	_check(Rules.can_surrender(initial_hand, dealer_normal, 0, true), "Late surrender is allowed before the first action after dealer peek.")
	_check(not Rules.can_surrender(initial_hand, dealer_normal, 1, true), "Surrender is unavailable after taking an action.")
	_check(not Rules.can_surrender(initial_hand, dealer_normal, 0, false), "Surrender requires dealer blackjack check.")
	_check(not Rules.can_surrender(initial_hand, dealer_natural, 0, true), "Surrender is unavailable after dealer natural blackjack.")

func _test_insurance_rules() -> void:
	_begin_suite()
	var player := [_card("10", 10), _card("6", 6)]
	_check(Rules.can_insure(player, _card("A", 11)), "Insurance is offered against an ace upcard.")
	_check(not Rules.can_insure(player, _card("10", 10)), "Insurance is not offered against a ten upcard.")
	_check(not Rules.can_insure([_card("10", 10)], _card("A", 11)), "Insurance requires the initial two-card hand.")
	_check(not Rules.can_insure(player, _card("A", 11), true), "Insurance cannot be purchased twice.")

func _test_payout_rules() -> void:
	_begin_suite()
	var dealer_natural := [_card("A", 11), _card("K", 10)]
	var dealer_normal := [_card("10", 10), _card("7", 7)]
	_check(is_equal_approx(Rules.insurance_profit(dealer_natural, 5.0), 10.0), "Insurance pays 2:1 profit on dealer blackjack.")
	_check(is_equal_approx(Rules.insurance_profit(dealer_normal, 5.0), -5.0), "Insurance loses its stake when dealer has no blackjack.")
	_check(is_equal_approx(Rules.blackjack_profit(10.0), 15.0), "Natural blackjack pays 3:2 profit.")

func _test_dealer_stands_on_seventeen() -> void:
	_begin_suite()
	var hard_seventeen := [_card("10", 10), _card("7", 7, "♥")]
	var deck := [_card("2", 2, "♦")]
	_check(Rules.dealer_play(deck, hard_seventeen).size() == 2, "Dealer must stand on hard 17.")
	var soft_seventeen := [_card("A", 11), _card("6", 6)]
	_check(Rules.dealer_play(deck, soft_seventeen).size() == 2, "Dealer stands on soft 17 under S17 rules.")

func _test_draw_empty_deck() -> void:
	_begin_suite()
	_check(Rules.draw_card([]).is_empty(), "Drawing from an empty deck must be safe.")
