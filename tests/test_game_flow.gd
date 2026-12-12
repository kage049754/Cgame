extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const Rules = preload("res://scripts/blackjack_engine.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game: Node3D = MainScene.instantiate()
	root.add_child(game)
	await process_frame

	var menu := game.get("menu_panel") as Control
	var panel := game.get("game_panel") as Control
	var effects := game.get("effects_label") as Label
	var dealer_cards := game.get("dealer_cards_label") as Label
	var player_cards := game.get("player_cards_label") as Label
	var dealer_score := game.get("dealer_score_label") as Label
	var player_score := game.get("player_score_label") as Label
	_check(menu != null and menu.visible, "Main menu should be visible on first launch.")
	_check(panel != null and not panel.visible, "Game panel should be hidden on first launch.")
	_check(effects != null, "Combat status label should be present.")
	_check(dealer_cards != null, "Opponent card label must be connected to the UI.")
	_check(player_cards != null, "Player card label must be connected to the UI.")
	_check(dealer_score != null, "Opponent score label must be connected to the UI.")
	_check(player_score != null, "Player score label must be connected to the UI.")

	game.call("_start_game", "dungeon")
	_check(bool(game.get("game_active")), "Starting a mode should activate the game.")
	_check(str(game.get("mode")) == "dungeon", "Dungeon Run selection should be retained.")
	_check(panel.visible and not menu.visible, "Starting a run should show the game interface.")
	_check(int(game.get("player_health")) == 20, "A new run should start with full player health.")
	_check(int(game.get("encounter_index")) == 0, "A new run should begin at encounter zero.")

	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("8", 8, "♥")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_stand")
	_check(bool(game.get("round_finished")), "Standing should resolve the hand.")
	_check(int(game.get("enemy_health")) == 9, "An 18 should beat a dealer 16 and deal three damage.")
	_check(int(game.get("player_health")) == 20, "A winning hand should not damage the player.")

	game.set("player_hand", [_card("K", 10), _card("Q", 10, "♥"), _card("2", 2, "♦")])
	game.set("second_chance_used", false)
	game.set("round_finished", false)
	game.call("_update_ui")
	game.call("_use_trump")
	var restored_hand: Array = game.get("player_hand")
	_check(restored_hand.size() == 2, "Second Chance should remove the final card.")
	_check(Rules.hand_value(restored_hand) == 20, "Second Chance should restore the hand below 22.")
	_check(bool(game.get("second_chance_used")), "Second Chance should be marked as used.")

	game.call("_start_game", "survival")
	_check(str(game.get("mode")) == "survival", "Survival selection should be retained.")
	_check(int(game.get("player_health")) == 20, "A fresh Survival run should reset player health.")
	game.set("used_trump_cards", [])
	game.set("second_chance_used", false)
	game.set("shield", 0)
	game.set("next_damage_bonus", 0)
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("selected_trump_index", 1)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("7", 7, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_use_trump")
	_check(int(game.get("shield")) == 3, "Iron Veil should add three shield points in the live game.")
	_check(effects.text.contains("IRON VEIL SHIELD 3"), "Iron Veil status should be visible in the HUD.")
	game.call("_stand")
	_check(int(game.get("player_health")) == 20 and int(game.get("shield")) == 0, "Iron Veil should fully absorb a normal three-point loss.")

	game.set("used_trump_cards", [])
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("selected_trump_index", 3)
	game.set("player_hand", [_card("10", 10), _card("8", 8)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_use_trump")
	_check(int(game.get("player_health")) == 18 and int(game.get("next_damage_bonus")) == 3, "Blood Pact should cost two health and prime bonus damage.")
	_check(effects.text.contains("BLOOD PACT +3 NEXT WIN"), "Blood Pact status should be visible in the HUD.")
	game.call("_stand")
	_check(int(game.get("enemy_health")) == 6, "Blood Pact should add three damage to the next winning hand.")

	game.set("used_trump_cards", [])
	game.set("selected_trump_index", 2)
	game.set("player_hand", [_card("10", 10), _card("5", 5)])
	game.set("deck", [_card("2", 2), _card("5", 5, "♥"), _card("8", 8, "♦")])
	game.set("round_finished", false)
	game.call("_use_trump")
	_check(Rules.hand_value(game.get("player_hand")) == 20, "Loaded Draw should select the best safe draw in the live game.")
	_check((game.get("deck") as Array).size() == 2, "Loaded Draw should remove its selected card from the live deck.")

	game.set("insurance_offer", true)
	game.set("insurance_decided", false)
	game.set("insurance_taken", false)
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("A", 11, "♦"), _card("K", 10, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_take_insurance")
	_check(bool(game.get("insurance_taken")) and bool(game.get("round_finished")) and int(game.get("player_health")) == 18, "Insurance should pay 2:1 against dealer blackjack and offset part of the hand loss.")

	game.set("insurance_offer", true)
	game.set("insurance_decided", false)
	game.set("insurance_taken", false)
	game.set("player_health", 20)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("A", 11, "♦"), _card("6", 6, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_take_insurance")
	_check(int(game.get("player_health")) == 19 and not bool(game.get("round_finished")), "Insurance should cost one health when dealer has no natural blackjack.")

	game.set("insurance_offer", true)
	game.set("insurance_decided", false)
	game.set("player_health", 20)
	game.set("round_finished", false)
	game.call("_decline_insurance")
	_check(int(game.get("player_health")) == 20 and not bool(game.get("insurance_offer")), "Declining insurance should cost no health and resume the hand.")

	game.set("used_trump_cards", [])
	game.set("player_health", 10)
	game.set("selected_trump_index", 5)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("round_finished", false)
	game.call("_use_trump")
	_check(int(game.get("player_health")) == 15, "Reincarnation should restore five health in the live game.")

	game.set("used_trump_cards", [])
	game.set("selected_trump_index", 4)
	game.set("player_hand", [_card("10", 10), _card("5", 5)])
	game.set("deck", [_card("2", 2), _card("6", 6, "♥"), _card("8", 8, "♦")])
	game.set("round_finished", false)
	game.call("_use_trump")
	_check(Rules.hand_value(game.get("player_hand")) == 21, "Perfect Draw should produce exactly 21 in the live game.")

	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("insurance_offer", false)
	game.set("player_hand", [_card("8", 8), _card("8", 8, "♥")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("7", 7, "♣")])
	game.set("deck", [_card("2", 2), _card("3", 3), _card("4", 4), _card("5", 5)])
	game.set("split_count", 0)
	game.set("split_active", false)
	game.set("split_hands", [])
	game.set("player_actions_taken", 0)
	game.set("round_finished", false)
	game.call("_split_hand")
	_check(bool(game.get("split_active")) and (game.get("split_hands") as Array).size() == 2, "Split should create two active hands.")
	game.call("_stand")
	_check(int(game.get("split_hand_index")) == 1 and not bool(game.get("round_finished")), "Standing should advance to the second split hand.")
	game.call("_stand")
	_check(bool(game.get("round_finished")) and int(game.get("player_health")) == 14, "Both split hands should resolve against the dealer.")

	game.set("player_health", 20)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("7", 7, "♣")])
	game.set("deck", [])
	game.set("split_active", false)
	game.set("split_hands", [])
	game.set("player_actions_taken", 0)
	game.set("round_finished", false)
	game.set("shield", 0)
	game.call("_surrender")
	_check(bool(game.get("round_finished")) and int(game.get("player_health")) == 18, "Late surrender should forfeit half the normal hand damage.")

	game.call("_show_menu")
	_check(menu.visible and not panel.visible, "Returning to menu should restore the menu interface.")

	if failures == 0:
		print("BLACKJACK REQUIEM GAME FLOW: PASS (menu, modes, blackjack, insurance, split, surrender, Trump Cards, return to menu)")
	else:
		push_error("BLACKJACK REQUIEM GAME FLOW: FAIL (%d checks)" % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("GAME FLOW CHECK FAILED: " + message)

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}
