class_name BlackjackEngine
extends RefCounted

const SUITS := ["♠", "♥", "♦", "♣"]
const RANKS := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]

static func create_deck() -> Array:
	var deck: Array = []
	for suit in SUITS:
		for rank_index in range(RANKS.size()):
			var rank: String = RANKS[rank_index]
			var value := 11 if rank == "A" else mini(rank_index + 1, 10)
			deck.append({"suit": suit, "rank": rank, "value": value})
	deck.shuffle()
	return deck

static func hand_value(hand: Array) -> int:
	var total := 0
	var aces := 0
	for card in hand:
		total += int(card.get("value", 0))
		if card.get("rank", "") == "A":
			aces += 1
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total

static func is_soft(hand: Array) -> bool:
	var total := 0
	var aces := 0
	for card in hand:
		total += int(card.get("value", 0))
		if card.get("rank", "") == "A":
			aces += 1
	return aces > 0 and total <= 21

static func is_blackjack(hand: Array) -> bool:
	return hand.size() == 2 and hand_value(hand) == 21

static func draw_card(deck: Array) -> Dictionary:
	if deck.is_empty():
		return {}
	return deck.pop_back()

static func dealer_play(deck: Array, hand: Array) -> Array:
	var result := hand.duplicate()
	while hand_value(result) < 17:
		var card := draw_card(deck)
		if card.is_empty():
			break
		result.append(card)
	return result

static func format_hand(hand: Array, hide_second: bool = false) -> String:
	var labels: Array[String] = []
	for index in range(hand.size()):
		if hide_second and index == 1:
			labels.append("[hidden card]")
			continue
		var card: Dictionary = hand[index]
		labels.append("%s%s" % [str(card.get("rank", "?")), str(card.get("suit", ""))])
	return "   ".join(labels)
