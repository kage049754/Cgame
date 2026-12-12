extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const Rules = preload("res://scripts/blackjack_engine.gd")

func _initialize() -> void:
	var game: Node3D = MainScene.instantiate()
	root.add_child(game)

	var menu := game.get("menu_panel") as Control
	var panel := game.get("game_panel") as Control
	assert(menu != null and menu.visible, "Main menu should be visible on first launch.")
	assert(panel != null and not panel.visible, "Game panel should be hidden on first launch.")

	game.call("_start_game", "dungeon")
	assert(bool(game.get("game_active")), "Starting a mode should activate the game.")
	assert(str(game.get("mode")) == "dungeon", "Dungeon Run selection should be retained.")
	assert(panel.visible and not menu.visible, "Starting a run should show the game interface.")
	assert(int(game.get("player_health")) == 20, "A new run should start with full player health.")
	assert(int(game.get("encounter_index")) == 0, "A new run should begin at encounter zero.")

	game.set("player_hand", [_card("10", 10), _card("8", 8, "♥")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_stand")
	assert(bool(game.get("round_finished")), "Standing should resolve the hand.")
	assert(int(game.get("enemy_health")) == 9, "An 18 should beat a dealer 16 and deal three damage.")
	assert(int(game.get("player_health")) == 20, "A winning hand should not damage the player.")

	game.set("player_hand", [_card("K", 10), _card("Q", 10, "♥"), _card("2", 2, "♦")])
	game.set("second_chance_used", false)
	game.set("round_finished", false)
	game.call("_update_ui")
	game.call("_use_trump")
	var restored_hand: Array = game.get("player_hand")
	assert(restored_hand.size() == 2, "Second Chance should remove the final card.")
	assert(Rules.hand_value(restored_hand) == 20, "Second Chance should restore the hand below 22.")
	assert(bool(game.get("second_chance_used")), "Second Chance should be marked as used.")

	game.call("_start_game", "survival")
	assert(str(game.get("mode")) == "survival", "Survival selection should be retained.")
	assert(int(game.get("player_health")) == 20, "A fresh Survival run should reset player health.")
	game.call("_show_menu")
	assert(menu.visible and not panel.visible, "Returning to menu should restore the menu interface.")

	print("BLACKJACK REQUIEM GAME FLOW: PASS (menu, mode entry, hand resolution, Second Chance, return to menu)")
	quit()

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}
