extends SceneTree

const Rules = preload("res://scripts/blackjack_engine.gd")

func _initialize() -> void:
	_test_deck()
	_test_ace_values()
	_test_blackjack()
	_test_dealer_stands_on_seventeen()
	print("BLACKJACK REQUIEM TESTS: PASS")
	quit()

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
	var hand := [
		{"rank": "A", "value": 11, "suit": "♠"},
		{"rank": "9", "value": 9, "suit": "♥"},
		{"rank": "5", "value": 5, "suit": "♦"}
	]
	assert(Rules.hand_value(hand) == 15, "Ace must downgrade from 11 to 1 when needed.")
	assert(not Rules.is_soft(hand), "Downgraded ace hand must not be soft.")

func _test_blackjack() -> void:
	var hand := [
		{"rank": "A", "value": 11, "suit": "♠"},
		{"rank": "K", "value": 10, "suit": "♥"}
	]
	assert(Rules.hand_value(hand) == 21)
	assert(Rules.is_blackjack(hand))

func _test_dealer_stands_on_seventeen() -> void:
	var hand := [
		{"rank": "10", "value": 10, "suit": "♠"},
		{"rank": "7", "value": 7, "suit": "♥"}
	]
	var deck := [{"rank": "2", "value": 2, "suit": "♦"}]
	var result := Rules.dealer_play(deck, hand)
	assert(result.size() == 2, "Dealer must stand on hard 17.")
