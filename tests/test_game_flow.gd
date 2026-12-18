extends SceneTree

const SFX_EFFECTS_FOR_TEST: Array[String] = ["card_draw", "select", "win", "lose", "reward", "route", "boss_intro", "victory", "defeat", "attack", "shield", "heal"]

const MainScene = preload("res://scenes/main.tscn")
const Rules = preload("res://scripts/blackjack_engine.gd")
const ActiveRunStore = preload("res://scripts/active_run_store.gd")
const EncounterDirectorScript = preload("res://scripts/encounter_director.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game: Node3D = MainScene.instantiate()
	var ui_test_viewport := SubViewport.new()
	ui_test_viewport.size = Vector2i(1280, 720)
	ui_test_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(ui_test_viewport)
	ui_test_viewport.add_child(game)
	await process_frame

	var menu := game.get("menu_panel") as Control
	var panel := game.get("game_panel") as Control
	var class_selector := game.get("class_selector") as OptionButton
	var class_ability_button := game.get("class_ability_button") as Button
	var effects := game.get("effects_label") as Label
	var enemy_health_display := game.get("enemy_health_label") as Label
	var enemy_health_heading := game.get("enemy_health_heading_label") as Label
	var player_health_display := game.get("player_health_label") as Label
	var dealer_cards := game.get("dealer_cards_label") as Label
	var player_cards := game.get("player_cards_label") as Label
	var dealer_score := game.get("dealer_score_label") as Label
	var player_score := game.get("player_score_label") as Label
	_check(menu != null and menu.visible, "Main menu should be visible on first launch.")
	_check(panel != null and not panel.visible, "Game panel should be hidden on first launch.")
	var initial_opponent_scene := game.get("opponent_visuals") as Node3D
	_check(initial_opponent_scene != null and str(initial_opponent_scene.get("current_opponent_name")) == "THE DEALER", "Main scene should instantiate the dedicated Dealer opponent scene on first launch.")
	var opponent_home_transform_for_test := initial_opponent_scene.transform if initial_opponent_scene != null else Transform3D.IDENTITY
	game.call("_set_opponent_scene", "THE SHARK")
	await process_frame
	var shark_scene_for_transition := game.get("opponent_visuals") as Node3D
	_check(shark_scene_for_transition != null and str(shark_scene_for_transition.get("current_opponent_name")) == "THE SHARK", "Encounter scene swap should instantiate the Shark scene.")
	if shark_scene_for_transition != null:
		shark_scene_for_transition.call("play_attack")
	var outgoing_attack_tween := shark_scene_for_transition.get("attack_tween") as Tween if shark_scene_for_transition != null else null
	game.call("_play_boss_intro")
	game.call("_play_opponent_hit_reaction")
	var outgoing_intro_tween := game.get("boss_intro_tween") as Tween
	var outgoing_hit_tween := game.get("opponent_feedback_tween") as Tween
	game.call("_set_opponent_scene", "THE REAPER")
	_check(outgoing_attack_tween == null or not outgoing_attack_tween.is_running(), "Scene swap should stop the outgoing opponent attack tween.")
	_check(outgoing_intro_tween == null or not outgoing_intro_tween.is_running(), "Scene swap should stop the outgoing boss intro tween.")
	_check(outgoing_hit_tween == null or not outgoing_hit_tween.is_running(), "Scene swap should stop the outgoing hit-reaction tween.")
	await process_frame
	_check(game.find_child("TemporaryBossIntroLight", true, false) == null, "Scene swap should clean up the temporary boss intro light.")
	var reaper_scene_after_swap := game.get("opponent_visuals") as Node3D
	_check(reaper_scene_after_swap != null and reaper_scene_after_swap.transform.is_equal_approx(opponent_home_transform_for_test), "Scene swap should restore the boss's neutral table transform.")
	var camera_after_scene_swap := game.get("gameplay_camera") as Camera3D
	_check(camera_after_scene_swap != null and is_equal_approx(camera_after_scene_swap.fov, 43.0), "Scene swap should restore the camera field of view after cancelling the boss intro.")
	game.call("_set_opponent_scene", "THE DEALER")
	await process_frame
	var table_dressing := game.find_child("TableDressing", true, false) as Node3D
	_check(table_dressing != null, "The 3D table should include its integrated dressing scene.")
	if table_dressing != null:
		_check(table_dressing.get_child_count() >= 28, "The table dressing should contain inlays, house seal, chips, candle props, and lighting.")
		_check(table_dressing.find_child("OuterGoldInlay", true, false) != null, "The table should render its outer gold inlay.")
		_check(table_dressing.find_child("CentralHouseSeal", true, false) != null, "The table should render its central house seal.")
		_check(table_dressing.find_child("CandleLight0", true, false) is OmniLight3D and table_dressing.find_child("CandleLight1", true, false) is OmniLight3D, "Both table candles should contribute local light.")
	var audio_settings_button := game.get("audio_settings_button") as Button
	var audio_settings_panel := game.get("audio_settings_panel") as PanelContainer
	_check(audio_settings_button != null and audio_settings_panel != null and not audio_settings_panel.visible, "Main menu should expose a closed audio settings panel.")
	game.call("_show_audio_settings")
	await process_frame
	_check(audio_settings_panel.visible and not menu.visible, "Audio settings should open as a dedicated menu panel.")
	_check(game.get_viewport().gui_get_focus_owner() == (game.get("music_enabled_toggle") as CheckButton), "Opening audio settings should focus the first interactive audio control.")
	var music_slider := game.get("music_volume_slider") as HSlider
	var effects_slider := game.get("sfx_volume_slider") as HSlider
	var ambience_slider := game.get("ambience_volume_slider") as HSlider
	_check(music_slider != null and effects_slider != null and ambience_slider != null, "Audio settings should expose independent music, effects, and ambience volume sliders.")
	game.call("_close_audio_settings")
	await process_frame
	_check(not audio_settings_panel.visible and menu.visible, "Audio settings should return to the main menu.")
	_check(game.get_viewport().gui_get_focus_owner() == audio_settings_button, "Closing audio settings should restore focus to its menu opener.")
	var accessibility_button := game.get("accessibility_settings_button") as Button
	var accessibility_panel := game.get("accessibility_settings_panel") as PanelContainer
	_check(accessibility_button != null and accessibility_panel != null and not accessibility_panel.visible, "Main menu should expose a closed accessibility settings panel.")
	game.call("_show_accessibility_settings")
	await process_frame
	_check(accessibility_panel.visible and not menu.visible, "Accessibility settings should open as a dedicated menu panel.")
	var reduced_motion_toggle := game.find_child("ReducedMotionToggle", true, false) as CheckButton
	var contrast_toggle := game.find_child("HighContrastToggle", true, false) as CheckButton
	var vibration_toggle := game.find_child("VibrationToggle", true, false) as CheckButton
	var text_scale_selector := game.find_child("TextScaleSelector", true, false) as OptionButton
	_check(reduced_motion_toggle != null and contrast_toggle != null and vibration_toggle != null and text_scale_selector != null, "Accessibility panel should expose reduced motion, contrast, haptics, and text size controls.")
	_check(game.get_viewport().gui_get_focus_owner() == reduced_motion_toggle, "Opening accessibility settings should focus the Reduced Motion control first.")
	game.call("_set_accessibility_toggle", true, "reduced_motion")
	_check(bool((game.get("accessibility_state") as Dictionary).get("reduced_motion", false)), "Reduced motion setting should apply immediately.")
	var original_menu_style := menu.get_theme_stylebox("panel") as StyleBoxFlat
	var original_menu_border := original_menu_style.border_color if original_menu_style != null else Color.TRANSPARENT
	var original_menu_border_width := original_menu_style.get_border_width(SIDE_LEFT) if original_menu_style != null else 0
	game.call("_set_accessibility_toggle", true, "high_contrast")
	_check(bool((game.get("accessibility_state") as Dictionary).get("high_contrast", false)), "High contrast setting should apply immediately.")
	var high_contrast_menu_style := menu.get_theme_stylebox("panel") as StyleBoxFlat
	_check(high_contrast_menu_style != null and high_contrast_menu_style.get_border_width(SIDE_LEFT) == 2, "High contrast should strengthen panel borders.")
	game.call("_set_accessibility_toggle", false, "high_contrast")
	var restored_menu_style := menu.get_theme_stylebox("panel") as StyleBoxFlat
	_check(restored_menu_style != null and restored_menu_style.get_border_width(SIDE_LEFT) == original_menu_border_width and restored_menu_style.border_color.is_equal_approx(original_menu_border), "Disabling high contrast should restore the original panel border.")
	game.call("_set_accessibility_toggle", true, "high_contrast")
	game.call("_set_accessibility_toggle", false, "vibration_enabled")
	_check(not bool((game.get("accessibility_state") as Dictionary).get("vibration_enabled", true)), "Haptic feedback setting should apply immediately.")
	game.call("_set_accessibility_text_scale", 1)
	_check(is_equal_approx(float((game.get("accessibility_state") as Dictionary).get("text_scale", 1.0)), 1.15), "Text size selection should apply the large text preset.")
	game.call("_close_accessibility_settings")
	await process_frame
	_check(not accessibility_panel.visible and menu.visible, "Accessibility settings should return to the main menu.")
	_check(game.get_viewport().gui_get_focus_owner() == accessibility_button, "Closing accessibility settings should restore focus to its menu opener.")
	game.call("_set_accessibility_toggle", false, "reduced_motion")
	game.call("_set_accessibility_toggle", false, "high_contrast")
	game.call("_set_accessibility_toggle", true, "vibration_enabled")
	game.call("_set_accessibility_text_scale", 0)
	game.call("_apply_responsive_layout")
	var viewport_size := game.get_viewport().get_visible_rect().size
	_check(menu.size.x <= viewport_size.x and menu.size.y <= viewport_size.y, "Main menu should fit inside the current viewport (menu %.0fx%.0f, viewport %.0fx%.0f)." % [menu.size.x, menu.size.y, viewport_size.x, viewport_size.y])
	var menu_rect := menu.get_global_rect()
	var visible_rect := game.get_viewport().get_visible_rect()
	_check(visible_rect.encloses(menu_rect), "Main menu panel must remain fully inside the visible viewport (menu %s, viewport %s)." % [menu_rect, visible_rect])
	_check(menu_rect.get_center().distance_to(visible_rect.get_center()) <= 2.0, "Main menu panel should be centered in the visible viewport (menu center %s, viewport center %s)." % [menu_rect.get_center(), visible_rect.get_center()])
	var audio_panel_for_layout := game.get("audio_settings_panel") as Control
	var accessibility_panel_for_layout := game.get("accessibility_settings_panel") as Control
	_check(audio_panel_for_layout != null and visible_rect.encloses(audio_panel_for_layout.get_global_rect()), "Audio settings panel must remain inside the visible viewport.")
	_check(accessibility_panel_for_layout != null and visible_rect.encloses(accessibility_panel_for_layout.get_global_rect()), "Accessibility settings panel must remain inside the visible viewport.")
	if audio_panel_for_layout != null:
		_check(audio_panel_for_layout.get_global_rect().get_center().distance_to(visible_rect.get_center()) <= 2.0, "Audio settings panel should be centered in the visible viewport.")
	if accessibility_panel_for_layout != null:
		_check(accessibility_panel_for_layout.get_global_rect().get_center().distance_to(visible_rect.get_center()) <= 2.0, "Accessibility settings panel should be centered in the visible viewport.")
	var ui_viewport := game.get_viewport()
	var original_viewport_size: Vector2i = ui_viewport.size
	ui_viewport.size = Vector2i(640, 360)
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	var compact_visible_rect := ui_viewport.get_visible_rect()
	_check(compact_visible_rect.size == Vector2(640, 360), "Compact layout test should resize the root viewport to 640x360 (actual=%s)." % compact_visible_rect.size)
	var menu_brand_column := game.get("menu_brand_column") as Control
	_check(compact_visible_rect.encloses(menu.get_global_rect()), "Compact 640x360 menu should remain fully inside its viewport.")
	_check(menu_brand_column != null and not menu_brand_column.visible, "The decorative brand column should collapse on compact widths while actions stay available (visible=%s, viewport=%s)." % [str(menu_brand_column.visible if menu_brand_column != null else false), compact_visible_rect])
	for panel_name in ["audio_settings_panel", "accessibility_settings_panel", "game_panel", "upgrade_panel", "route_panel", "run_summary_panel"]:
		var compact_panel := game.get(panel_name) as Control
		_check(compact_panel != null and compact_visible_rect.encloses(compact_panel.get_global_rect()), "%s should remain within the compact viewport (panel=%s, viewport=%s)." % [panel_name, compact_panel.get_global_rect() if compact_panel != null else "missing", compact_visible_rect])
	ui_viewport.size = Vector2i(1600, 900)
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	var wide_visible_rect := ui_viewport.get_visible_rect()
	_check(wide_visible_rect.size == Vector2(1600, 900), "Wide layout test should resize the root viewport to 1600x900 (actual=%s)." % wide_visible_rect.size)
	_check(wide_visible_rect.encloses(menu.get_global_rect()), "Wide 1600x900 menu should remain fully inside its viewport.")
	_check(menu_brand_column != null and menu_brand_column.visible, "The full brand composition should return on wide layouts.")
	for panel_name in ["audio_settings_panel", "accessibility_settings_panel", "game_panel", "upgrade_panel", "route_panel", "run_summary_panel"]:
		var wide_panel := game.get(panel_name) as Control
		_check(wide_panel != null and wide_visible_rect.encloses(wide_panel.get_global_rect()), "%s should remain within the wide viewport (panel=%s, viewport=%s)." % [panel_name, wide_panel.get_global_rect() if wide_panel != null else "missing", wide_visible_rect])
	for panel_name in ["audio_settings_panel", "accessibility_settings_panel", "upgrade_panel", "route_panel", "run_summary_panel"]:
		var wide_overlay := game.get(panel_name) as Control
		_check(wide_overlay != null and wide_overlay.get_global_rect().get_center().distance_to(wide_visible_rect.get_center()) <= 2.0, "%s should remain centered in the wide viewport (panel=%s, viewport_center=%s)." % [panel_name, wide_overlay.get_global_rect() if wide_overlay != null else "missing", wide_visible_rect.get_center()])
	ui_viewport.size = original_viewport_size
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	var menu_emblem := game.find_child("MenuEmblem", true, false) as TextureRect
	_check(menu_emblem != null and menu_emblem.texture != null, "The redesigned title surface should display the original BLACKJACK REQUIEM emblem.")
	var action_controls := game.find_child("ActionControls", true, false) as HFlowContainer
	_check(action_controls != null, "Contextual gameplay actions should wrap on narrow screens.")
	var primary_action_row := game.find_child("PrimaryActionRow", true, false) as HBoxContainer
	_check(primary_action_row != null and primary_action_row.get_child_count() == 3, "Hit, Stand, and Double should occupy a distinct primary action row.")
	if primary_action_row != null:
		_check(primary_action_row.get_child(0) == game.get("hit_button") and primary_action_row.get_child(1) == game.get("stand_button") and primary_action_row.get_child(2) == game.get("double_button"), "The three primary blackjack decisions should appear in stable, predictable order.")
	if action_controls != null:
		_check(not action_controls.get_children().has(game.get("hit_button")) and not action_controls.get_children().has(game.get("stand_button")) and not action_controls.get_children().has(game.get("double_button")), "Primary hand decisions must not be mixed into the contextual-action flow.")
	var root_ui := game.get("root_ui") as Control
	if root_ui != null:
		_check_touch_targets(root_ui)
	var hit_style := (game.get("hit_button") as Button).get_theme_stylebox("normal") as StyleBoxFlat
	var stand_style := (game.get("stand_button") as Button).get_theme_stylebox("normal") as StyleBoxFlat
	_check(hit_style != null and stand_style != null and _contrast_ratio(Color("#100d13"), hit_style.bg_color) >= 4.5, "Primary action label should meet normal-text contrast against its surface.")
	_check(stand_style != null and _contrast_ratio(Color("#f2eadb"), stand_style.bg_color) >= 4.5, "Secondary action label should meet normal-text contrast against its surface.")
	var enemy_health_color := enemy_health_display.get_theme_color("font_color") if enemy_health_display != null else Color.BLACK
	_check(enemy_health_display != null and _contrast_ratio(enemy_health_color, Color("#27212b")) >= 4.5, "Enemy health text should remain distinguishable from the raised health-chip surface.")
	_check(class_selector != null and class_selector.item_count == 3, "Class selector should list Knight, Rogue, and Dealer.")
	_check(class_ability_button != null, "Class ability button should exist.")
	_check(str(game.get("selected_class_id")) == "knight", "Knight should be the default unlocked class.")
	_check(effects != null, "Combat status label should be present.")
	_check(dealer_cards != null, "Opponent card label must be connected to the UI.")
	_check(player_cards != null, "Player card label must be connected to the UI.")
	_check(dealer_score != null, "Opponent score label must be connected to the UI.")
	_check(player_score != null, "Player score label must be connected to the UI.")

	game.call("_start_game", "dungeon")
	var first_dungeon_encounter := EncounterDirectorScript.get_encounter("dungeon", int(game.get("encounter_index")))
	_check(enemy_health_heading != null and enemy_health_heading.text == str(first_dungeon_encounter.get("name", "")).to_upper(), "The redesigned vitality chip should retain the active encounter's opponent name.")
	_check(bool(game.get("game_active")), "Starting a mode should activate the game.")
	_check(str(game.get("mode")) == "dungeon", "Dungeon Run selection should be retained.")
	_check(panel.visible and not menu.visible, "Starting a run should show the game interface.")
	# Replace the shuffled opening hand with a stable fixture before asserting card visuals.
	game.set("round_finished", false)
	game.set("insurance_offer", false)
	game.set("reward_pending", false)
	game.set("route_pending", false)
	game.set("encounter_index", 0)
	game.set("player_health", 20)
	game.set("max_player_health", 20)
	game.set("enemy_health", 12)
	game.set("shield", 0)
	game.set("class_ability_used", false)
	game.set("player_hand", [_card("8", 8), _card("7", 7, "♥")])
	game.set("dealer_hand", [_card("9", 9, "♦"), _card("6", 6, "♣")])
	game.set("deck", [_card("2", 2), _card("3", 3), _card("4", 4)])
	game.call("_update_ui")
	await process_frame
	var dealer_visuals := game.get("dealer_card_visuals") as HFlowContainer
	var player_visuals := game.get("player_card_visuals") as HFlowContainer
	_check(dealer_visuals != null and dealer_visuals.get_child_count() == 2, "Dealer opening hand should render two card faces.")
	_check(player_visuals != null and player_visuals.get_child_count() == 2, "Player opening hand should render two card faces.")
	game.call("_set_accessibility_toggle", true, "reduced_motion")
	var opponent_visuals_node := game.get("opponent_visuals") as Node3D
	var prior_attack_tween := opponent_visuals_node.get("attack_tween") as Tween if opponent_visuals_node != null else null
	var attack_audio_director := game.get("audio") as Node
	var attack_audio_player := attack_audio_director.get("player") as AudioStreamPlayer if attack_audio_director != null else null
	game.call("_play_opponent_attack")
	var reduced_motion_attack_tween := opponent_visuals_node.get("attack_tween") as Tween if opponent_visuals_node != null else null
	var reduced_motion_attack_stream := attack_audio_player.stream as AudioStreamWAV if attack_audio_player != null else null
	_check(reduced_motion_attack_tween == prior_attack_tween, "Reduced motion should not create or replace an opponent attack animation tween.")
	_check(reduced_motion_attack_stream != null and reduced_motion_attack_stream.get_length() > 0.08, "Reduced motion should preserve the imported opponent attack sound cue.")
	var reduced_motion_visuals := HFlowContainer.new()
	game.add_child(reduced_motion_visuals)
	game.call("_render_card_visuals", reduced_motion_visuals, [_card("5", 5, "♠")], false)
	await process_frame
	var reduced_motion_card := reduced_motion_visuals.get_child(0) as Control if reduced_motion_visuals.get_child_count() > 0 else null
	_check(reduced_motion_card != null and reduced_motion_card.scale.is_equal_approx(Vector2.ONE) and reduced_motion_card.modulate.is_equal_approx(Color.WHITE), "Reduced motion should render newly dealt cards without entrance animation.")
	reduced_motion_visuals.queue_free()
	game.call("_set_accessibility_toggle", false, "reduced_motion")
	if dealer_visuals != null and dealer_visuals.get_child_count() == 2:
		var face_card := dealer_visuals.get_child(0) as PanelContainer
		var face_layout := face_card.get_child(0) as VBoxContainer if face_card != null and face_card.get_child_count() > 0 else null
		_check(face_layout != null and face_layout.get_child_count() == 3, "Face-up cards should render corner indices and a central suit glyph.")
		var face_style := face_card.get_theme_stylebox("panel") as StyleBoxTexture if face_card != null else null
		_check(face_style != null and face_style.texture != null, "Face-up cards should use the original parchment artwork texture.")
		game.call("_render_card_visuals", dealer_visuals, [_card("J", 10), _card("Q", 10, "♥"), _card("K", 10, "♦")], false)
		var court_portraits_loaded := dealer_visuals.get_child_count() == 3
		for court_index in range(dealer_visuals.get_child_count()):
			var court_card := dealer_visuals.get_child(court_index) as PanelContainer
			var court_layout := court_card.get_child(0) as VBoxContainer if court_card != null and court_card.get_child_count() > 0 else null
			var court_center := court_layout.get_child(1) as CenterContainer if court_layout != null and court_layout.get_child_count() > 1 else null
			var court_stack := court_center.get_child(0) as VBoxContainer if court_center != null and court_center.get_child_count() > 0 else null
			var court_portrait := court_stack.get_child(0) as TextureRect if court_stack != null and court_stack.get_child_count() > 0 else null
			if court_portrait == null or court_portrait.texture == null:
				court_portraits_loaded = false
		_check(court_portraits_loaded, "Jack, Queen, and King cards should each render their original vector court portrait.")
		game.call("_update_ui")
		var numeric_pip_visuals := HFlowContainer.new()
		game.add_child(numeric_pip_visuals)
		for numeric_rank in range(2, 11):
			game.call("_render_card_visuals", numeric_pip_visuals, [_card(str(numeric_rank), numeric_rank, "♣")], false)
			var numeric_card := numeric_pip_visuals.get_child(0) as PanelContainer if numeric_pip_visuals.get_child_count() > 0 else null
			var numeric_layout := numeric_card.get_child(0) as VBoxContainer if numeric_card != null and numeric_card.get_child_count() > 0 else null
			var numeric_center := numeric_layout.get_child(1) as CenterContainer if numeric_layout != null and numeric_layout.get_child_count() > 1 else null
			var numeric_grid := numeric_center.get_child(0) as GridContainer if numeric_center != null and numeric_center.get_child_count() > 0 else null
			var rendered_pips := 0
			if numeric_grid != null:
				for pip_child in numeric_grid.get_children():
					var pip_icon := pip_child as TextureRect
					if pip_icon != null and pip_icon.texture != null:
						rendered_pips += 1
			_check(rendered_pips == numeric_rank, "Numeric card %d should render exactly %d suit pips (rendered %d)." % [numeric_rank, numeric_rank, rendered_pips])
		game.call("_release_card_visuals", numeric_pip_visuals)
		numeric_pip_visuals.queue_free()
		var hole_card_back := dealer_visuals.get_child(1).get_child(0) as TextureRect
		_check(hole_card_back != null and hole_card_back.texture != null, "Dealer hole card should use the original hidden-card artwork before reveal.")
		_check(hole_card_back.texture.get_width() == 512 and hole_card_back.texture.get_height() == 768, "Hidden card should use the full-resolution 512x768 custom House sigil back.")
		game.call("_render_card_visuals", dealer_visuals, game.get("dealer_hand"), false)
		var revealed_hole_card := dealer_visuals.get_child(1) as Control
		_check(revealed_hole_card != null and revealed_hole_card.scale.x <= 0.1 and is_equal_approx(revealed_hole_card.scale.y, 1.0), "Revealing the dealer hole card should begin a horizontal flip before opening to the full face.")
		var hole_reveal_tween := revealed_hole_card.get_meta("deal_tween", null) as Tween if revealed_hole_card != null else null
		_check(hole_reveal_tween != null and hole_reveal_tween.is_running(), "The dealer hole-card reveal should own an active horizontal reveal tween.")
		await create_timer(0.24).timeout
		_check(revealed_hole_card != null and revealed_hole_card.scale.is_equal_approx(Vector2.ONE) and revealed_hole_card.tooltip_text != "Hidden card", "The dealer hole-card reveal should settle fully face-up after its horizontal flip.")
		var reduced_motion_reveal_cards := HFlowContainer.new()
		game.add_child(reduced_motion_reveal_cards)
		game.call("_render_card_visuals", reduced_motion_reveal_cards, game.get("dealer_hand"), true)
		game.call("_set_accessibility_toggle", true, "reduced_motion")
		game.call("_render_card_visuals", reduced_motion_reveal_cards, game.get("dealer_hand"), false)
		var reduced_motion_revealed_card := reduced_motion_reveal_cards.get_child(1) as Control if reduced_motion_reveal_cards.get_child_count() > 1 else null
		_check(reduced_motion_revealed_card != null and reduced_motion_revealed_card.scale.is_equal_approx(Vector2.ONE) and reduced_motion_revealed_card.tooltip_text != "Hidden card", "Reduced motion should reveal the dealer hole card immediately without a horizontal flip transition.")
		_check(reduced_motion_revealed_card == null or not reduced_motion_revealed_card.has_meta("deal_tween"), "Reduced-motion dealer reveal should not create an animation tween.")
		game.call("_set_accessibility_toggle", false, "reduced_motion")
		game.call("_release_card_visuals", reduced_motion_reveal_cards)
		reduced_motion_reveal_cards.queue_free()
	if player_visuals != null:
		var opening_hand: Array = (game.get("player_hand") as Array).duplicate(true)
		var idle_card_before := player_visuals.get_child(0) as Control
		var idle_tween_before: Tween = idle_card_before.get_meta("deal_tween", null) as Tween if idle_card_before != null else null
		game.call("_render_card_visuals", player_visuals, opening_hand, false)
		var idle_card := player_visuals.get_child(0) as Control
		var idle_tween_after: Tween = idle_card.get_meta("deal_tween", null) as Tween if idle_card != null else null
		_check(idle_card != null and idle_card_before.get_instance_id() == idle_card.get_instance_id(), "Refreshing an unchanged hand should preserve the existing card control instead of rebuilding it.")
		_check(idle_tween_before == idle_tween_after, "Refreshing an unchanged hand should not replace or restart its deal tween.")
		var extended_hand: Array = opening_hand.duplicate(true)
		extended_hand.append(_card("2", 2, "♦"))
		game.call("_render_card_visuals", player_visuals, extended_hand, false)
		var newly_dealt_card := player_visuals.get_child(player_visuals.get_child_count() - 1) as Control
		_check(newly_dealt_card != null and newly_dealt_card.scale.x < 1.0, "A newly added card should begin its deal animation.")
		_check(newly_dealt_card != null and absf(newly_dealt_card.rotation_degrees) >= 5.9, "A newly dealt card should begin with a restrained alternating tilt.")
		var new_card_tween := newly_dealt_card.get_meta("deal_tween", null) as Tween if newly_dealt_card != null else null
		_check(new_card_tween != null and new_card_tween.is_running(), "A newly dealt card should own an active entrance tween.")
		game.set("player_hand", opening_hand)
		game.call("_update_ui")
		_check(new_card_tween == null or not new_card_tween.is_running(), "Removing a card should cancel its pending entrance tween before freeing its control.")
		game.call("_render_card_visuals", player_visuals, extended_hand, false)
		var settling_card := player_visuals.get_child(player_visuals.get_child_count() - 1) as Control
		await create_timer(0.32).timeout
		_check(settling_card != null and is_equal_approx(settling_card.scale.x, 1.0) and is_zero_approx(settling_card.rotation_degrees) and is_equal_approx(settling_card.modulate.a, 1.0), "A dealt card should settle to neutral scale, rotation, and full opacity.")
		game.set("player_hand", opening_hand)
		game.call("_update_ui")
		var reduced_motion_cards := HFlowContainer.new()
		game.add_child(reduced_motion_cards)
		game.call("_set_accessibility_toggle", true, "reduced_motion")
		game.call("_render_card_visuals", reduced_motion_cards, [_card("A", 11, "♥")], false)
		var reduced_motion_entrance_card := reduced_motion_cards.get_child(0) as Control
		_check(reduced_motion_entrance_card != null and reduced_motion_entrance_card.scale.is_equal_approx(Vector2.ONE) and is_zero_approx(reduced_motion_entrance_card.rotation_degrees) and is_equal_approx(reduced_motion_entrance_card.modulate.a, 1.0), "Reduced motion should render newly dealt cards directly in their settled pose.")
		_check(reduced_motion_entrance_card == null or not reduced_motion_entrance_card.has_meta("deal_tween"), "Reduced motion should not create a card entrance tween.")
		game.call("_set_accessibility_toggle", false, "reduced_motion")
		game.call("_release_card_visuals", reduced_motion_cards)
		reduced_motion_cards.queue_free()
	_check_fresh_run_health(game, "A new run should reset to full health before opening-hand resolution.")
	var dungeon_reaper: Dictionary = game.call("_get_encounter_for_index", "dungeon", 2)
	_check(int(dungeon_reaper.get("health", 0)) == 22, "Dungeon Run should preserve the authored Reaper boss health.")
	var survival_cycle_two: Dictionary = game.call("_get_encounter_for_index", "survival", 3)
	_check(int(survival_cycle_two.get("health", 0)) == 16 and str(survival_cycle_two.get("name", "")) == "THE DEALER", "Survival should rotate to the Dealer with scaled health after its first three opponents.")
	_check(int(game.get("encounter_index")) == 0, "A new run should begin at encounter zero.")
	var selector := game.get("class_selector") as OptionButton
	_check(selector != null and selector.item_count == 3, "Class selector should list Knight, Rogue, and Dealer.")
	var class_portraits_loaded := selector != null
	if selector != null:
		for class_index in range(selector.item_count):
			if selector.get_item_icon(class_index) == null:
				class_portraits_loaded = false
	_check(class_portraits_loaded, "Knight, Rogue, and Dealer class options should each display original portrait icons.")
	_check(str(game.get("selected_class_id")) == "knight", "Knight should be the initial selected class.")
	game.call("_use_class_ability")
	_check(int(game.get("shield")) == 4 and bool(game.get("class_ability_used")), "Knight Aegis Guard should work in a live run.")
	var ability_feedback: Dictionary = game.get("combat_feedback_tweens")
	_check(ability_feedback.has(effects.get_instance_id()), "A shield-granting class ability should pulse the combat status display.")
	var sound_director := game.get("audio") as Node
	var sound_player := sound_director.get_node_or_null("SFXPlayer") as AudioStreamPlayer if sound_director != null else null
	var music_player := sound_director.get("music_player") as AudioStreamPlayer if sound_director != null else null
	var ambience_player := sound_director.get_node_or_null("AmbiencePlayer") as AudioStreamPlayer if sound_director != null else null
	var sfx_bus_index := AudioServer.get_bus_index("SFX")
	var music_bus_index := AudioServer.get_bus_index("Music")
	var ambience_bus_index := AudioServer.get_bus_index("Ambience")
	_check(sfx_bus_index >= 0 and music_bus_index >= 0 and ambience_bus_index >= 0 and sfx_bus_index != music_bus_index and music_bus_index != ambience_bus_index and sfx_bus_index != ambience_bus_index, "SFX, music, and ambience should each have a dedicated audio bus.")
	_check(sound_player.bus == "SFX" and music_player != null and music_player.bus == "Music" and ambience_player != null and ambience_player.bus == "Ambience", "Each audio stream player should route to its dedicated bus.")
	_check(AudioServer.get_bus_send(sfx_bus_index) == "Master" and AudioServer.get_bus_send(music_bus_index) == "Master" and AudioServer.get_bus_send(ambience_bus_index) == "Master", "All dedicated audio buses should route to Master.")
	var original_audio_settings: Dictionary = sound_director.call("get_settings")
	sound_director.call("set_sfx_volume", 0.42)
	_check(is_equal_approx(AudioServer.get_bus_volume_linear(sfx_bus_index), 0.42), "The SFX slider should control the SFX bus gain.")
	sound_director.call("set_music_volume", 0.37)
	_check(is_equal_approx(AudioServer.get_bus_volume_linear(music_bus_index), 0.37), "The music slider should control the Music bus gain independently.")
	sound_director.call("set_sfx_enabled", false)
	_check(AudioServer.is_bus_mute(sfx_bus_index), "Disabling effects should mute only the SFX bus.")
	sound_director.call("set_ambience_volume", 0.31)
	_check(is_equal_approx(AudioServer.get_bus_volume_linear(ambience_bus_index), 0.31), "The ambience slider should control the ambience bus gain.")
	sound_director.call("set_ambience_enabled", false)
	_check(AudioServer.is_bus_mute(ambience_bus_index), "Disabling ambience should mute only the ambience bus.")
	sound_director.call("set_music_enabled", false)
	_check(AudioServer.is_bus_mute(music_bus_index), "Disabling music should mute only the music bus.")
	sound_director.call("set_music_enabled", true)
	await create_timer(0.32).timeout
	_check(not AudioServer.is_bus_mute(music_bus_index) and music_player != null and music_player.playing and music_player.volume_db > -1.0, "Re-enabling music should unmute its bus and restore playback gain after any active fade.")
	sound_director.call("set_sfx_volume", float(original_audio_settings.get("sfx_volume", 0.78)))
	sound_director.call("set_sfx_enabled", bool(original_audio_settings.get("sfx_enabled", true)))
	sound_director.call("set_ambience_volume", float(original_audio_settings.get("ambience_volume", 0.28)))
	sound_director.call("set_ambience_enabled", bool(original_audio_settings.get("ambience_enabled", true)))
	sound_director.call("set_music_volume", float(original_audio_settings.get("music_volume", 0.48)))
	sound_director.call("set_music_enabled", bool(original_audio_settings.get("music_enabled", true)))
	var previous_music_data := (music_player.stream as AudioStreamWAV).data.duplicate() if music_player != null and music_player.stream is AudioStreamWAV else PackedByteArray()
	sound_director.call("set_music_state", "boss")
	await create_timer(0.55).timeout
	music_player = sound_director.get("music_player") as AudioStreamPlayer
	_check(str(sound_director.get("music_state")) == "boss" and music_player != null and music_player.stream is AudioStreamWAV and (music_player.stream as AudioStreamWAV).data != previous_music_data, "Boss state should transition to its distinct authored music arrangement.")
	var sfx_cache: Dictionary = sound_director.get("sfx_stream_cache") if sound_director != null else {}
	_check(sfx_cache.size() == 12, "The audio director should build and cache all twelve designed SFX streams once at startup.")
	var shield_stream := sound_player.stream as AudioStreamWAV if sound_player != null else null
	_check(shield_stream != null and shield_stream.data.size() > 0 and shield_stream == sfx_cache.get("shield"), "A shield ability should play its prebuilt cached layered sound effect.")
	if sound_director != null:
		var cue_waveforms: Array[PackedByteArray] = []
		for cue in SFX_EFFECTS_FOR_TEST:
			var cached_stream := sfx_cache.get(cue) as AudioStreamWAV
			sound_director.call(cue)
			var cue_stream := sound_player.stream as AudioStreamWAV if sound_player != null else null
			var cue_is_unique := true
			if cue_stream != null:
				for previous_waveform in cue_waveforms:
					if cue_stream.data == previous_waveform:
						cue_is_unique = false
						break
				cue_waveforms.append(cue_stream.data.duplicate())
			_check(cue_stream != null and cue_stream.get_length() > 0.08, "%s cue should play its imported original WAV resource." % cue)
			_check(cue_stream == cached_stream, "%s cue should reuse its prebuilt AudioStreamWAV instead of allocating on playback." % cue)
			_check(cue_is_unique, "%s cue should use a distinct waveform profile rather than reuse another event sound." % cue)
	game.call("_play_opponent_hit_reaction")
	game.call("_play_opponent_hit_reaction")
	var impact_flash := game.get_node_or_null("TemporaryHitFlash") as OmniLight3D
	game.call("_start_encounter")
	_check(not bool(game.get("class_ability_used")), "Class ability should reset for each encounter.")
	_check(impact_flash != null and is_instance_valid(impact_flash) and impact_flash.is_inside_tree(), "The fading impact flash should survive an opponent model swap.")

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
	var feedback_after_win: Dictionary = game.get("combat_feedback_tweens")
	_check(enemy_health_display != null and feedback_after_win.has(enemy_health_display.get_instance_id()), "Opponent health should pulse when the player deals damage.")
	var opponent_reaction := game.get("opponent_feedback_tween") as Tween
	_check(opponent_reaction != null and opponent_reaction.is_running(), "The 3D opponent should react when it takes damage.")
	var active_hit_flashes := game.find_children("TemporaryHitFlash", "OmniLight3D", true, false)
	_check(not active_hit_flashes.is_empty() and (active_hit_flashes.back() as OmniLight3D).light_energy > 0.0, "An opponent hit should create a brief visible impact flash.")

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
	_check_fresh_run_health(game, "A fresh Survival run should reset to full health before opening-hand resolution.")
	_check(str(game.get("mode")) == "survival", "Survival selection should be retained.")
	game.set("shield", 0)
	game.set("round_finished", false)
	game.set("insurance_offer", false)
	game.set("class_ability_used", false)
	game.call("_use_class_ability")
	_check(int(game.get("shield")) == 4 and bool(game.get("class_ability_used")), "Knight Aegis Guard should add four shield in the live game.")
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
	_check(int(game.get("shield")) == 5, "Knight Iron Veil synergy should add five shield points in the live game.")
	_check(effects.text.contains("IRON VEIL SHIELD 5"), "Iron Veil synergy status should be visible in the HUD.")
	game.call("_stand")
	_check(int(game.get("player_health")) == 20 and int(game.get("shield")) == 3, "Knight reduces the incoming hit by one before the five-point Iron Veil shield absorbs the remainder.")
	var feedback_after_shield: Dictionary = game.get("combat_feedback_tweens")
	_check(feedback_after_shield.has(effects.get_instance_id()), "Shield absorption should pulse the combat status indicator.")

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
	_check(effects.text.contains("NEXT WIN +3 DAMAGE"), "A primed next-win damage bonus should be visible in the HUD.")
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
	game.set("shield", 0)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("A", 11, "♦"), _card("K", 10, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.call("_take_insurance")
	_check(bool(game.get("insurance_taken")) and bool(game.get("round_finished")) and int(game.get("player_health")) == 19, "Insurance pays 2:1, then Knight reduces the dealer-blackjack damage by one.")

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
	_check(bool(game.get("round_finished")) and int(game.get("player_health")) == 16, "Knight reduces each of the two split-hand losses by one.")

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
	_check(bool(game.get("round_finished")) and int(game.get("player_health")) == 19, "Knight reduces the half-damage surrender penalty by one.")

	game.call("_show_menu")
	_check(menu.visible and not panel.visible, "Returning to menu should restore the menu interface.")
	game.set("selected_class_id", "rogue")
	game.set("game_active", true)
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("8", 8, "♥")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.set("rogue_passive_used", false)
	game.call("_stand")
	_check(int(game.get("enemy_health")) == 7 and bool(game.get("rogue_passive_used")), "Rogue first winning hand should deal two bonus damage.")
	game.set("selected_class_id", "knight")
	game.set("game_active", true)
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("6", 6)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("8", 8, "♣")])
	game.set("deck", [])
	game.set("round_finished", false)
	game.set("shield", 0)
	game.call("_stand")
	_check(int(game.get("player_health")) == 18, "Knight Iron Resolve should reduce incoming damage by one.")

	game.call("_start_game", "survival")
	var ambience_director := game.get("audio") as Node
	var expected_opening_survival_ambience := "survival" if bool(game.get("round_finished")) else "table"
	_check(ambience_director != null and str(ambience_director.get("ambience_state")) == expected_opening_survival_ambience, "An active Survival hand should use table ambience; an opening blackjack that resolves immediately should return to Survival ambience.")
	game.set("enemy_health", 0)
	game.set("player_health", 14)
	game.call("_record_encounter_victory")
	var reward_panel := game.get("upgrade_panel") as Control
	_check(reward_panel != null and reward_panel.visible, "Defeating an opponent should open the run-upgrade reward panel.")
	var forced_reward_choices: Array[String] = ["vitality", "fortified", "sharpened"]
	game.set("reward_choices", forced_reward_choices)
	_check(bool(game.get("reward_pending")), "Victory should keep the reward selection pending until a choice is made.")
	var available_rewards: Array = game.get("reward_choices")
	_check(available_rewards.size() == 3, "Each victory should offer three run-upgrade choices.")
	game.call("_on_upgrade_selected", "vitality")
	var owned_rewards: Array = game.get("owned_builds")
	_check(not reward_panel.visible and not bool(game.get("reward_pending")), "Selecting a reward should close the reward panel.")
	_check(owned_rewards.has("vitality"), "The selected run upgrade should be added to the active build.")
	_check(int(game.get("max_player_health")) == 22 and int(game.get("player_health")) == 16, "Vitality should raise the health cap and restore two health.")

	game.set("mode", "survival")
	game.set("encounter_index", 1)
	game.set("selected_class_id", "knight")
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("5", 5)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("8", 8, "♣")])
	game.set("deck", [])
	game.set("double_active", true)
	game.set("split_active", false)
	game.set("round_finished", false)
	game.set("shield", 0)
	game.call("_resolve_round")
	_check(ambience_director != null and str(ambience_director.get("ambience_state")) == "survival", "After a hand resolves, Survival run ambience should return between hands.")
	_check(int(game.get("player_health")) == 13, "Shark should add two damage to a doubled loss before Knight mitigation.")
	var feedback_after_damage: Dictionary = game.get("combat_feedback_tweens")
	_check(player_health_display != null and feedback_after_damage.has(player_health_display.get_instance_id()), "Player health should pulse when the player takes damage.")
	var player_reaction := game.get("player_feedback_tween") as Tween
	_check(player_reaction != null and player_reaction.is_running(), "The table camera should briefly shake when the player takes damage.")

	game.set("mode", "survival")
	game.set("encounter_index", 2)
	game.set("player_health", 20)
	game.set("enemy_health", 12)
	game.set("player_hand", [_card("10", 10), _card("8", 8)])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("8", 8, "♣")])
	game.set("deck", [])
	game.set("double_active", false)
	game.set("split_active", false)
	game.set("round_finished", false)
	game.call("_resolve_round")
	_check(int(game.get("player_health")) == 19, "Reaper should drain one health on a push.")

	# Verify autosave, menu discovery, and exact Continue Run restoration.
	game.set("mode", "survival")
	game.set("encounter_index", 1)
	game.set("player_health", 15)
	game.set("max_player_health", 24)
	game.set("enemy_health", 8)
	game.set("player_hand", [_card("9", 9), _card("7", 7, "♥")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♣")])
	game.set("deck", [_card("2", 2), _card("3", 3)])
	game.set("round_finished", false)
	game.set("reward_pending", false)
	game.set("insurance_offer", false)
	game.set("game_active", true)
	game.call("_update_ui")
	game.call("_show_menu")
	var continue_button := game.get("continue_button") as Button
	_check(continue_button != null and continue_button.visible, "A valid autosaved run should expose Continue Run on the menu.")
	_check(class_selector != null and continue_button.get_parent() == class_selector.get_parent() and continue_button.get_index() == class_selector.get_index() + 1, "Continue Run should immediately follow class selection so saved progress is prioritized above new-run mode actions.")
	game.set("player_health", 3)
	game.set("enemy_health", 1)
	game.call("_continue_run")
	_check(bool(game.get("game_active")) and str(game.get("mode")) == "survival", "Continue Run should restore the active mode.")
	var resumed_audio := game.get("audio") as Node
	_check(resumed_audio != null and str(resumed_audio.get("music_state")) == "survival" and str(resumed_audio.get("ambience_state")) == "table", "Continue Run should restore Survival music and the active-hand table ambience state.")
	_check(int(game.get("player_health")) == 15 and int(game.get("max_player_health")) == 24, "Continue Run should restore player health and upgrades.")
	_check(int(game.get("enemy_health")) == 8 and int(game.get("encounter_index")) == 1, "Continue Run should restore encounter progress.")
	_check((game.get("deck") as Array).size() == 2 and (game.get("player_hand") as Array).size() == 2, "Continue Run should restore the exact remaining cards.")

	# A split hand is a separate restore shape: player_hand mirrors the active
	# entry in split_hands, while both entries and their double flags are saved.
	game.set("deck", [_card("2", 2, "♣")])
	game.set("player_hand", [_card("8", 8, "♠")])
	game.set("dealer_hand", [_card("10", 10, "♦"), _card("6", 6, "♥")])
	game.set("split_hands", [[_card("8", 8, "♠")], [_card("9", 9, "♣")]])
	game.set("split_double_flags", [false, true])
	game.set("split_hand_index", 0)
	game.set("split_count", 1)
	game.set("split_active", true)
	game.set("round_finished", false)
	game.set("game_active", true)
	game.call("_update_ui")
	game.call("_show_menu")
	game.call("_continue_run")
	_check(bool(game.get("split_active")) and int(game.get("split_hand_index")) == 0, "Continue Run should restore the active split hand and index.")
	_check((game.get("split_hands") as Array).size() == 2 and (game.get("split_double_flags") as Array).size() == 2, "Continue Run should restore both split hands and double flags.")
	game.call("_stand")
	_check(bool(game.get("split_active")) and int(game.get("split_hand_index")) == 1 and str((game.get("player_hand") as Array)[0].get("rank", "")) == "9", "A restored split should advance safely to its second hand.")
	ActiveRunStore.delete_run()

	# Verify a Dungeon victory opens a route map and the elite branch modifies the next room.
	game.call("_start_game", "dungeon")
	var opponent_model := game.get("opponent_visuals") as Node3D
	var opponent_model_root := opponent_model.get_node_or_null("OpponentModel") as Node3D if opponent_model != null else null
	_check(opponent_model_root != null and _has_imported_core(opponent_model, "DealerImportedCore") and opponent_model.find_child("DealerMaskPlate", true, false) != null and opponent_model.find_child("DealerHeldCard", true, false) != null and opponent_model.find_child("DealerHouseMedallion", true, false) != null, "Dealer encounter should integrate its imported core, mask, held card, and House medallion.")
	if opponent_model != null:
		opponent_model.call("show_opponent", "THE SHARK")
		opponent_model_root = opponent_model.get_node_or_null("OpponentModel") as Node3D
		_check(opponent_model_root != null and _has_imported_core(opponent_model, "SharkImportedCore") and opponent_model.find_child("SharkLowerJaw", true, false) != null and opponent_model.find_child("SharkTailFin", true, false) != null and opponent_model.find_child("SharkDebtMedallion", true, false) != null, "Shark encounter should integrate its imported core, articulated jaw, tail fin, and debt medallion.")
		opponent_model.call("show_opponent", "THE REAPER")
		opponent_model_root = opponent_model.get_node_or_null("OpponentModel") as Node3D
		_check(opponent_model_root != null and _has_imported_core(opponent_model, "ReaperImportedCore") and opponent_model.find_child("ReaperBoneCrownCenter", true, false) != null and opponent_model.find_child("ReaperChestSigil", true, false) != null and opponent_model.find_child("ReaperScytheBlade", true, false) != null, "Reaper encounter should integrate its imported core, bone crown, chest sigil, and scythe.")
		game.call("_play_boss_intro")
		var boss_intro := game.get("boss_intro_tween") as Tween
		var boss_intro_light := game.get_node_or_null("TemporaryBossIntroLight") as OmniLight3D
		_check(boss_intro != null and boss_intro.is_running(), "Reaper boss entrance should trigger the camera and model intro animation.")
		_check(boss_intro_light != null and boss_intro_light.is_inside_tree() and boss_intro_light.omni_range > 0.0, "Reaper boss entrance should create a temporary red stage light.")
		var saved_ambience_encounter_index := int(game.get("encounter_index"))
		var final_dungeon_encounter := EncounterDirectorScript.get_encounter("dungeon", EncounterDirectorScript.encounter_count() - 1)
		_check(str(final_dungeon_encounter.get("name", "")) == "THE REAPER", "The final Dungeon encounter should resolve to Reaper before selecting boss ambience.")
		game.set("encounter_index", EncounterDirectorScript.encounter_count() - 1)
		game.call("_set_encounter_ambience", true)
		_check(ambience_director != null and str(ambience_director.get("ambience_state")) == "boss", "Reaper encounters should retain the dedicated boss ambience during active hands.")
		game.set("encounter_index", saved_ambience_encounter_index)
		game.call("_set_encounter_ambience", true)
		opponent_model.call("show_opponent", "THE DEALER")
	game.set("player_health", 10)
	game.set("max_player_health", 20)
	game.set("enemy_health", 0)
	game.call("_record_encounter_victory")
	var route_rewards: Array[String] = ["vitality", "fortified", "sharpened"]
	game.set("reward_choices", route_rewards)
	_check(bool(game.get("reward_pending")) and (game.get("reward_choices") as Array).has("vitality"), "Dungeon victory should retain the forced Vitality reward choice.")
	game.call("_on_upgrade_selected", "vitality")
	var route_overlay := game.get("route_panel") as Control
	_check(route_overlay != null and route_overlay.visible, "Dungeon upgrade selection should lead to a visible route map.")
	var route_box := route_overlay.get_child(0) as VBoxContainer if route_overlay != null and route_overlay.get_child_count() > 0 else null
	var route_guidance := route_box.get_child(1) as Label if route_box != null and route_box.get_child_count() > 1 else null
	_check(route_guidance != null and route_guidance.text == "Choose a reward or challenge the Elite.", "Dungeon route guidance should distinguish the reward choices from the Elite challenge.")
	_check(route_guidance != null and route_guidance.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "Dungeon route guidance should wrap at word boundaries when space is constrained.")
	_check(route_guidance != null and (route_guidance.size_flags_horizontal & Control.SIZE_EXPAND_FILL) == Control.SIZE_EXPAND_FILL, "Dungeon route guidance should expand with its route-panel parent.")
	var original_route_guidance_size := route_guidance.get_theme_font_size("font_size") if route_guidance != null else 0
	_check(original_route_guidance_size == 15, "Dungeon route guidance should retain its 15-pixel baseline font size.")
	game.call("_set_accessibility_text_scale", 2)
	_check(route_guidance != null and route_guidance.get_theme_font_size("font_size") == 20, "Dungeon route guidance should scale to 130 percent for accessible reading.")
	game.call("_set_accessibility_text_scale", 0)
	_check(route_guidance != null and route_guidance.get_theme_font_size("font_size") == original_route_guidance_size, "Dungeon route guidance should return to its baseline font size after text scaling is reset.")
	_check(bool(game.get("route_pending")), "A Dungeon route choice should remain pending until selected.")
	game.call("_show_menu")
	game.call("_continue_run")
	_check(bool(game.get("game_active")), "Continue Run should reactivate the saved Dungeon run.")
	_check(resumed_audio != null and str(resumed_audio.get("music_state")) == "dungeon" and str(resumed_audio.get("ambience_state")) == "dungeon", "Continue Run should restore the saved Dungeon music and ambience state.")
	_check(route_overlay.visible and bool(game.get("route_pending")), "Continue Run should restore the pending Dungeon route selection.")
	game.call("_on_route_selected", "elite")
	_check(not bool(game.get("route_pending")) and int(game.get("next_encounter_health_bonus")) == 4, "Elite route should apply its next-encounter health modifier.")
	_check(int(game.get("run_damage_bonus")) == 2, "Elite route should grant +2 run damage.")
	game.call("_next_hand")
	var expected_next_hand_ambience := "dungeon" if bool(game.get("round_finished")) else "table"
	_check(resumed_audio != null and str(resumed_audio.get("ambience_state")) == expected_next_hand_ambience, "Entering the next Dungeon hand should use table ambience while active and return to Dungeon ambience if the opening dealer peek immediately resolves it.")
	var resumed_enemy_health := int(game.get("enemy_health"))
	var resumed_enemy_max_health := int(game.get("enemy_max_health"))
	var resumed_encounter_index := int(game.get("encounter_index"))
	_check(resumed_encounter_index == 1 and resumed_enemy_max_health == 20 and resumed_enemy_health <= resumed_enemy_max_health and int(game.get("next_encounter_health_bonus")) == 0, "Entering the next Dungeon room should set the Elite opponent's starting health to 20 even if an opening blackjack immediately deals damage (index %d, current %d, max %d, bonus %d)." % [resumed_encounter_index, resumed_enemy_health, resumed_enemy_max_health, int(game.get("next_encounter_health_bonus"))])

	# Verify the run-end summary and persistent records.
	game.call("_start_game", "survival")
	game.set("run_encounters_cleared", 3)
	game.set("run_hands_won", 6)
	game.set("run_hands_lost", 4)
	game.set("run_hands_pushed", 2)
	game.call("_finish_run", false)
	var summary_panel := game.get("run_summary_panel") as Control
	var summary_body := game.get("run_summary_body") as Label
	_check(summary_panel != null and summary_panel.visible, "Ending a run should display the run summary.")
	var result_tween := game.get("result_cinematic_tween") as Tween
	_check(result_tween != null and result_tween.is_running(), "Victory and defeat should animate the run summary reveal.")
	_check(summary_body != null and summary_body.text.contains("HANDS WON: 6"), "Run summary should show hand outcome totals.")
	var records: Dictionary = game.get("progression_state")
	_check(int(records.get("runs_completed", 0)) >= 1 and int(records.get("survival_best_encounters", 0)) >= 3, "Run completion should persist personal records.")
	game.call("_show_menu")
	_check(not summary_panel.visible and menu.visible, "Returning from the run summary should restore the main menu.")

	# Verify every generated audio stream is explicitly released during shutdown.
	var audio_director := game.get("audio") as Node
	var shutdown_sfx_player := audio_director.get("player") as AudioStreamPlayer if audio_director != null else null
	var shutdown_music_player := audio_director.get("music_player") as AudioStreamPlayer if audio_director != null else null
	var shutdown_transition_player := audio_director.get("music_transition_player") as AudioStreamPlayer if audio_director != null else null
	var shutdown_ambience_player := audio_director.get("ambience_player") as AudioStreamPlayer if audio_director != null else null
	var shutdown_sfx_cache: Dictionary = audio_director.get("sfx_stream_cache") if audio_director != null else {}
	_check(shutdown_sfx_cache.size() == 12, "All twelve cached SFX streams should remain available until graceful shutdown.")
	_check(shutdown_sfx_player != null and shutdown_music_player != null and shutdown_transition_player != null and shutdown_ambience_player != null, "Audio director should expose its SFX, active/transition music, and ambience players.")
	if shutdown_sfx_player != null and shutdown_music_player != null and shutdown_transition_player != null and shutdown_ambience_player != null:
		shutdown_sfx_player.stream = AudioStreamWAV.new()
		shutdown_sfx_player.play()
		var current_music_state := str(audio_director.get("music_state"))
		var shutdown_next_state := "boss" if current_music_state != "boss" else "dungeon"
		audio_director.call("set_music_state", shutdown_next_state)
		var shutdown_transition := audio_director.get("music_transition_tween") as Tween
		_check(shutdown_sfx_player.stream != null and shutdown_music_player.stream != null and shutdown_transition_player.stream != null and shutdown_ambience_player.stream != null, "All audio players should hold their generated streams before shutdown cleanup.")
		_check(shutdown_transition != null and shutdown_transition.is_running(), "Audio state changes should retain a cancellable transition tween.")
		var shutdown_playbacks_released: bool = await audio_director.call("shutdown_audio")
		_check(shutdown_playbacks_released, "Audio shutdown should wait until AudioServer releases every active playback reference.")
		_check(not is_instance_valid(shutdown_sfx_player) and not is_instance_valid(shutdown_music_player) and not is_instance_valid(shutdown_transition_player) and not is_instance_valid(shutdown_ambience_player), "Graceful audio shutdown should stop, release, and free every player after the audio server processes stopped voices.")
		_check(audio_director.get("player") == null and audio_director.get("music_player") == null and audio_director.get("music_transition_player") == null and audio_director.get("ambience_player") == null, "Audio shutdown should clear all player references.")
		_check(audio_director.get("music_transition_tween") == null, "Audio shutdown should release the active transition tween.")
		_check(shutdown_sfx_cache.is_empty(), "Audio shutdown should clear cached SFX streams after playback references are released.")
		_check(AudioServer.get_bus_index("SFX") == -1 and AudioServer.get_bus_index("Music") == -1 and AudioServer.get_bus_index("Ambience") == -1, "Audio shutdown should remove only the runtime-created SFX, Music, and Ambience buses.")

	# Tear down the instantiated main scene so node-owned tweens, lights, and UI
	# controls are released before SceneTree exits.
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	await process_frame

	if failures == 0:
		print("BLACKJACK REQUIEM GAME FLOW: PASS (menu, modes, blackjack, insurance, split, surrender, Trump Cards, run-upgrade rewards)")
	else:
		push_error("BLACKJACK REQUIEM GAME FLOW: FAIL (%d checks)" % failures)
	quit(1 if failures > 0 else 0)

func _linear_luminance(color: Color) -> float:
	var red := color.r / 12.92 if color.r <= 0.04045 else pow((color.r + 0.055) / 1.055, 2.4)
	var green := color.g / 12.92 if color.g <= 0.04045 else pow((color.g + 0.055) / 1.055, 2.4)
	var blue := color.b / 12.92 if color.b <= 0.04045 else pow((color.b + 0.055) / 1.055, 2.4)
	return 0.2126 * red + 0.7152 * green + 0.0722 * blue

func _contrast_ratio(first_color: Color, second_color: Color) -> float:
	var first := _linear_luminance(first_color)
	var second := _linear_luminance(second_color)
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)

func _check_touch_targets(control: Control) -> void:
	if control is Button or control is HSlider:
		_check(control.custom_minimum_size.y >= 56.0, "%s should expose at least 56 Godot design units of touch height." % control.name)
	if control is Button:
		_check(control.get_theme_stylebox("focus") != null, "%s should have a visible keyboard/controller focus style." % control.name)
	for child in control.get_children():
		if child is Control:
			_check_touch_targets(child)

func _has_imported_core(parent: Node, node_name: String) -> bool:
	if parent == null:
		return false
	var instance := parent.find_child(node_name, true, false) as Node3D
	if instance == null:
		return false
	var meshes: Array[MeshInstance3D] = []
	if instance is MeshInstance3D:
		meshes.append(instance as MeshInstance3D)
	else:
		for child in instance.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := child as MeshInstance3D
			if mesh_instance != null:
				meshes.append(mesh_instance)
	var surface_count := 0
	var largest_extent := 0.0
	for mesh_instance in meshes:
		if mesh_instance.mesh == null:
			continue
		surface_count += mesh_instance.mesh.get_surface_count()
		largest_extent = maxf(largest_extent, mesh_instance.mesh.get_aabb().size.length())
	return surface_count >= 3 and largest_extent > 2.0


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("GAME FLOW CHECK FAILED: " + message)

func _card(rank: String, value: int, suit: String = "♠") -> Dictionary:
	return {"rank": rank, "value": value, "suit": suit}

func _check_fresh_run_health(game: Node, message: String) -> void:
	var health := int(game.get("player_health"))
	var player_hand: Array = game.get("player_hand")
	var dealer_hand: Array = game.get("dealer_hand")
	var player_has_natural := Rules.is_blackjack(player_hand)
	var dealer_has_natural := Rules.is_blackjack(dealer_hand)
	var insurance_pending := bool(game.get("insurance_offer"))
	var round_resolved := bool(game.get("round_finished"))
	var expected_health := 18 if dealer_has_natural and not player_has_natural and not insurance_pending and round_resolved else 20
	_check(health == expected_health, "%s (actual %d, expected %d; player natural=%s, dealer natural=%s, insurance pending=%s, round resolved=%s)" % [message, health, expected_health, str(player_has_natural), str(dealer_has_natural), str(insurance_pending), str(round_resolved)])
