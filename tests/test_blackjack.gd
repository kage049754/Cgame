extends SceneTree

const Rules = preload("res://scripts/blackjack_engine.gd")

func _initialize() -> void:
	_test_deck()
	_test_ace_values()
	_test_soft_ace_detection()
	_test_blackjack()
	_test_natural_blackjack_precedence()
	_test_dealer_stands_on_seventeen()
	_test_draw_empty_deck()
	print("BLACKJACK REQUIEM TESTS: PASS (7 suites)")
	quit()

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}

func _test_deck() -> void:
	var deck := Rules.create_deck()
	assert(deck.size() == 52, "A standard deck must contain 52 cards.")
	var unique := {}
	for card in deck:
		var key := str(card.suit) + str(card.rank)
		assert(not unique.has(key), "Deck contains a duplicate card.")
		unique[key] = true
	assert(unique.size() == 52, "Deck must contain 52 unique cards.")

func _test_ace_values() -> void:
	assert(Rules.hand_value([_card("A", 11), _card("9", 9), _card("5", 5)]) == 15)
	assert(Rules.hand_value([_card("A", 11), _card("A", 11), _card("9", 9)]) == 21)
	assert(Rules.hand_value([_card("A", 11), _card("A", 11), _card("9", 9), _card("K", 10)]) == 21)

func _test_soft_ace_detection() -> void:
	assert(Rules.is_soft([_card("A", 11), _card("A", 11), _card("5", 5)]), "A,A,5 is soft 17.")
	assert(not Rules.is_soft([_card("A", 11), _card("9", 9), _card("5", 5)]), "A,9,5 is hard 15.")
	assert(Rules.is_soft([_card("A", 11), _card("6", 6)]), "A,6 is soft 17.")

func _test_blackjack() -> void:
	var hand := [_card("A", 11), _card("K", 10, "♥")]
	assert(Rules.hand_value(hand) == 21)
	assert(Rules.is_blackjack(hand))
	assert(not Rules.is_blackjack([_card("7", 7), _card("7", 7), _card("7", 7)]))

func _test_natural_blackjack_precedence() -> void:
	var natural := [_card("A", 11), _card("K", 10)]
	var ordinary_21 := [_card("7", 7), _card("7", 7), _card("7", 7)]
	assert(Rules.compare_hands(natural, ordinary_21) == 1, "Natural blackjack beats a three-card 21.")
	assert(Rules.compare_hands(natural, natural) == 0, "Two naturals push.")
	assert(Rules.compare_hands(ordinary_21, natural) == -1, "Ordinary 21 loses to natural.")

func _test_dealer_stands_on_seventeen() -> void:
	var hand := [_card("10", 10), _card("7", 7, "♥")]
	var deck := [_card("2", 2, "♦")]
	var result := Rules.dealer_play(deck, hand)
	assert(result.size() == 2, "Dealer must stand on hard 17.")
	var soft_seventeen := [_card("A", 11), _card("6", 6)]
	assert(Rules.dealer_play(deck, soft_seventeen).size() == 2, "Dealer stands on soft 17 under S17 rules.")

func _test_draw_empty_deck() -> void:
	assert(Rules.draw_card([]).is_empty(), "Drawing from an empty deck must be safe.")
