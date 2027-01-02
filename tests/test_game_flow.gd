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
	var test_viewport := SubViewport.new()
	test_viewport.size = Vector2i(1280, 1280)
	test_viewport.size_2d_override = Vector2i(1280, 1280)
	test_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(test_viewport)
	var game: Node3D = MainScene.instantiate()
	test_viewport.add_child(game)
	await process_frame

	var menu := game.get("menu_panel") as Control
	var panel := game.get("game_panel") as Control
	var class_selector := game.get("class_selector") as OptionButton
	var class_ability_button := game.get("class_ability_button") as Button
	var effects := game.get("effects_label") as Label
	var effects_panel := game.get("effects_panel") as PanelContainer
	var effects_chip_row := game.get("effects_chip_row") as HFlowContainer
	var effects_overflow_popup := game.get("effects_overflow_popup") as PanelContainer
	var effects_overflow_list := game.get("effects_overflow_list") as VBoxContainer
	var effects_overflow_close_button := game.get("effects_overflow_close_button") as Button
	var enemy_health_display := game.get("enemy_health_label") as Label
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
	_check(audio_settings_panel.visible and not menu.visible, "Audio settings should open as a dedicated menu panel.")
	var music_slider := game.get("music_volume_slider") as HSlider
	var effects_slider := game.get("sfx_volume_slider") as HSlider
	var ambience_slider := game.get("ambience_volume_slider") as HSlider
	_check(music_slider != null and effects_slider != null and ambience_slider != null, "Audio settings should expose independent music, effects, and ambience volume sliders.")
	game.call("_close_audio_settings")
	_check(not audio_settings_panel.visible and menu.visible, "Audio settings should return to the main menu.")
	var accessibility_button := game.get("accessibility_settings_button") as Button
	var accessibility_panel := game.get("accessibility_settings_panel") as PanelContainer
	_check(accessibility_button != null and accessibility_panel != null and not accessibility_panel.visible, "Main menu should expose a closed accessibility settings panel.")
	game.call("_show_accessibility_settings")
	_check(accessibility_panel.visible and not menu.visible, "Accessibility settings should open as a dedicated menu panel.")
	var reduced_motion_toggle := game.find_child("ReducedMotionToggle", true, false) as CheckButton
	var contrast_toggle := game.find_child("HighContrastToggle", true, false) as CheckButton
	var vibration_toggle := game.find_child("VibrationToggle", true, false) as CheckButton
	var text_scale_selector := game.find_child("TextScaleSelector", true, false) as OptionButton
	_check(reduced_motion_toggle != null and contrast_toggle != null and vibration_toggle != null and text_scale_selector != null, "Accessibility panel should expose reduced motion, contrast, haptics, and text size controls.")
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
	game.call("_set_accessibility_text_scale", 0)
	await process_frame
	game.call("_close_accessibility_settings")
	_check(not accessibility_panel.visible and menu.visible, "Accessibility settings should return to the main menu.")
	game.call("_set_accessibility_toggle", false, "reduced_motion")
	game.call("_set_accessibility_toggle", false, "high_contrast")
	game.call("_set_accessibility_toggle", true, "vibration_enabled")
	game.call("_set_accessibility_text_scale", 0)
	var persisted_text_scale := float((game.get("accessibility_state") as Dictionary).get("text_scale", 1.0))
	_check(is_equal_approx(persisted_text_scale, 1.0), "Returning text size to normal should persist a 100% scale.")
	game.queue_free()
	await process_frame
	game = MainScene.instantiate()
	test_viewport.add_child(game)
	await process_frame
	menu = game.get("menu_panel") as Control
	panel = game.get("game_panel") as Control
	class_selector = game.get("class_selector") as OptionButton
	class_ability_button = game.get("class_ability_button") as Button
	effects = game.get("effects_label") as Label
	effects_panel = game.get("effects_panel") as PanelContainer
	effects_chip_row = game.get("effects_chip_row") as HFlowContainer
	effects_overflow_popup = game.get("effects_overflow_popup") as PanelContainer
	effects_overflow_list = game.get("effects_overflow_list") as VBoxContainer
	effects_overflow_close_button = game.get("effects_overflow_close_button") as Button
	enemy_health_display = game.get("enemy_health_label") as Label
	player_health_display = game.get("player_health_label") as Label
	dealer_cards = game.get("dealer_cards_label") as Label
	player_cards = game.get("player_cards_label") as Label
	dealer_score = game.get("dealer_score_label") as Label
	player_score = game.get("player_score_label") as Label
	audio_settings_panel = game.get("audio_settings_panel") as PanelContainer
	accessibility_panel = game.get("accessibility_settings_panel") as PanelContainer
	_check(is_equal_approx(float((game.get("accessibility_state") as Dictionary).get("text_scale", 1.0)), 1.0), "A fresh scene should load the persisted 100% text scale before layout checks.")
	game.call("_apply_responsive_layout")
	await process_frame
	var menu_scroll := game.find_child("MenuScroll", true, false) as ScrollContainer
	_check(menu_scroll != null, "Main menu should expose its scroll container for overflow regression checks.")
	# Scroll behavior is asserted separately at the Android landscape target below.
	var survival_mode_button := menu.find_child("SurvivalModeButton", true, false) as Button
	var dungeon_mode_button := menu.find_child("DungeonRunModeButton", true, false) as Button
	var continue_mode_button := menu.find_child("ContinueRunButton", true, false) as Button
	_check(survival_mode_button != null and dungeon_mode_button != null and continue_mode_button != null, "Lobby should retain Survival, Dungeon Run, and Continue Run controls.")
	_check(survival_mode_button != null and survival_mode_button.visible and survival_mode_button.custom_minimum_size.y >= 48.0, "Survival must remain visible with a mobile-sized touch target.")
	_check(dungeon_mode_button != null and dungeon_mode_button.visible and dungeon_mode_button.custom_minimum_size.y >= 48.0, "Dungeon Run must remain visible with a mobile-sized touch target.")
	_check(continue_mode_button != null and continue_mode_button.custom_minimum_size.y >= 48.0, "Continue Run must retain a mobile-sized touch target when a run is available.")
	_check(game.get("audio_settings_button") != null and game.get("accessibility_settings_button") != null, "Lobby audio and accessibility settings must remain reachable after compaction.")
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
	var action_controls := game.find_child("ActionControls", true, false) as VBoxContainer
	var primary_action_controls := game.find_child("PrimaryActions", true, false) as HBoxContainer
	var secondary_action_controls := game.find_child("SecondaryActions", true, false) as HFlowContainer
	_check(action_controls != null, "Gameplay actions should use a structured primary/secondary action stack.")
	_check(primary_action_controls != null and primary_action_controls.get_child_count() == 3, "Hit, Stand and Double should remain grouped as the three primary actions.")
	_check((game.get("hit_button") as Button).custom_minimum_size.y >= 64.0 and (game.get("stand_button") as Button).custom_minimum_size.y >= 64.0 and (game.get("double_button") as Button).custom_minimum_size.y >= 64.0, "Primary Hit, Stand and Double controls should meet the 64dp-class touch target.")
	_check(secondary_action_controls != null and secondary_action_controls.get_child_count() == 6, "Split, Surrender, class ability, Trump, cycle and Next Hand should remain discoverable in the secondary action row.")
	_check(class_selector != null and class_selector.item_count == 3, "Class selector should list Knight, Rogue, and Dealer.")
	var compact_class_icons := 0
	if class_selector != null:
		for icon_index in range(class_selector.item_count):
			var class_icon := class_selector.get_item_icon(icon_index)
			_check(class_icon != null, "Every class should retain its portrait icon.")
			if class_icon != null:
				_check(class_icon.get_width() <= 44 and class_icon.get_height() <= 44, "Class selector portraits should be resized to a compact 44 px bound.")
				compact_class_icons += 1
	_check(compact_class_icons == 3, "Knight, Rogue, and Dealer should all have compact class portraits.")

	# The headless test starts with a square viewport for strict centering checks.
	# The no-scroll acceptance gate belongs to the actual Android landscape aspect.
	var original_window_size: Vector2i = test_viewport.size
	var original_continue_visibility := continue_mode_button.visible if continue_mode_button != null else false
	test_viewport.size = Vector2i(1600, 720)
	test_viewport.size_2d_override = Vector2i(1600, 720)
	await process_frame
	game.call("_apply_responsive_layout")
	if continue_mode_button != null:
		continue_mode_button.visible = true
	await process_frame
	var landscape_visible_rect := game.get_viewport().get_visible_rect()
	var landscape_menu_rect := menu.get_global_rect()
	if menu_scroll != null and menu_scroll.get_child_count() > 0:
		print("LANDSCAPE MENU METRICS viewport=", menu_scroll.size, " content_min=", (menu_scroll.get_child(0) as Control).get_combined_minimum_size(), " scroll_max=", menu_scroll.get_v_scroll_bar().max_value, " page=", menu_scroll.get_v_scroll_bar().page)
		var diagnostic_menu_content := menu_scroll.get_child(0) as Control
		for diagnostic_child in diagnostic_menu_content.get_children():
			if diagnostic_child is Control:
				var diagnostic_control := diagnostic_child as Control
				print("LANDSCAPE MENU CHILD name=", diagnostic_control.name, " visible=", diagnostic_control.visible, " min=", diagnostic_control.get_combined_minimum_size(), " rect=", diagnostic_control.size)
	_check(menu_scroll != null and not menu_scroll.get_v_scroll_bar().visible, "Android landscape lobby should fit without a vertical scrollbar when Continue Run is available.")
	_check(landscape_visible_rect.encloses(landscape_menu_rect), "Android landscape lobby should remain inside the viewport.")
	_check(landscape_menu_rect.position.x <= 20.0 and landscape_menu_rect.end.x <= landscape_visible_rect.size.x * 0.45, "Landscape lobby should remain left-aligned to expose the 3D table.")
	_check(survival_mode_button != null and landscape_menu_rect.encloses(survival_mode_button.get_global_rect()), "Survival control should remain inside the landscape menu.")
	_check(dungeon_mode_button != null and landscape_menu_rect.encloses(dungeon_mode_button.get_global_rect()), "Dungeon Run control should remain inside the landscape menu.")
	_check(continue_mode_button != null and continue_mode_button.visible and landscape_menu_rect.encloses(continue_mode_button.get_global_rect()), "Continue Run should remain visible and inside the landscape menu.")
	if continue_mode_button != null:
		continue_mode_button.visible = original_continue_visibility
	test_viewport.size = original_window_size
	test_viewport.size_2d_override = original_window_size
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	_check(class_ability_button != null, "Class ability button should exist.")
	_check(str(game.get("selected_class_id")) == "knight", "Knight should be the default unlocked class.")
	_check(effects != null, "Combat status label should be present.")
	_check(dealer_cards != null, "Opponent card label must be connected to the UI.")
	_check(player_cards != null, "Player card label must be connected to the UI.")
	_check(dealer_score != null, "Opponent score label must be connected to the UI.")
	_check(player_score != null, "Player score label must be connected to the UI.")

	# Verify the deterministic gameplay preview at the Android landscape target.
	test_viewport.size = Vector2i(1600, 720)
	test_viewport.size_2d_override = Vector2i(1600, 720)
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	# The preview exercises the production HUD without writing a resumable run.
	ActiveRunStore.delete_run()
	game.call("_show_gameplay_hud_preview")
	await process_frame
	var preview_player_cards := game.get("player_card_visuals") as HFlowContainer
	var preview_dealer_cards := game.get("dealer_card_visuals") as HFlowContainer
	var preview_hit_button := game.get("hit_button") as Button
	var preview_stand_button := game.get("stand_button") as Button
	var preview_status := game.get("status_label") as Label
	var preview_player_health := game.get("player_health_label") as Label
	var preview_enemy_health := game.get("enemy_health_label") as Label
	var gameplay_scroll := game.find_child("GameScroll", true, false) as ScrollContainer
	var preview_hands_container := game.get("hands_container") as BoxContainer
	var preview_hand_panels: Array[Node] = preview_hands_container.get_children() if preview_hands_container != null else []
	_check(bool(game.get("gameplay_preview_mode")), "Gameplay preview should explicitly enter its no-save mode.")
	_check(panel.visible and not menu.visible, "Gameplay preview should show the production gameplay panel, not the lobby.")
	if gameplay_scroll != null and gameplay_scroll.get_child_count() > 0:
		var diagnostic_game_content := gameplay_scroll.get_child(0) as Control
		print("GAMEPLAY HUD LANDSCAPE METRICS scroll=", gameplay_scroll.size, " content_min=", diagnostic_game_content.get_combined_minimum_size(), " vertical_max=", gameplay_scroll.get_v_scroll_bar().max_value, " page=", gameplay_scroll.get_v_scroll_bar().page)
		for diagnostic_child in diagnostic_game_content.get_children():
			if diagnostic_child is Control:
				var diagnostic_control := diagnostic_child as Control
				print("GAMEPLAY HUD CHILD name=", diagnostic_control.name, " class=", diagnostic_control.get_class(), " visible=", diagnostic_control.visible, " min=", diagnostic_control.get_combined_minimum_size(), " rect=", diagnostic_control.size)
	_check(gameplay_scroll != null and not gameplay_scroll.get_v_scroll_bar().visible, "Landscape gameplay HUD should fit without a vertical scrollbar.")
	_check(preview_hand_panels.size() == 2, "Gameplay HUD should expose distinct dealer and player hand panels.")
	if preview_hand_panels.size() == 2:
		var expected_hand_width: float = minf(1180.0, maxf(0.0, float(test_viewport.size.x) - 80.0))
		for hand_panel_node in preview_hand_panels:
			var hand_panel := hand_panel_node as Control
			var hand_rect := hand_panel.get_global_rect()
			_check(hand_rect.size.x <= expected_hand_width + 1.0, "Hand panels should respect the responsive 1180px/viewport width cap.")
			_check(absf(hand_rect.get_center().x - (float(test_viewport.size.x) * 0.5)) < 3.0, "Hand panels should remain horizontally centered.")
			var hand_style := hand_panel.get_theme_stylebox("panel") as StyleBoxFlat
			_check(hand_style != null and hand_style.bg_color.a <= 0.14 and hand_style.border_color.a <= 0.48, "Hand-panel scrims and borders should remain restrained.")
		var opponent_node := game.get("opponent_visuals") as Node3D
		var opponent_model_root := opponent_node.get("model_root") as Node3D if opponent_node != null else null
		var gameplay_camera_for_hud := game.get("gameplay_camera") as Camera3D
		_check(opponent_node != null and opponent_node.visible and opponent_model_root != null and opponent_model_root.visible, "The active opponent model should be present and visible in the gameplay scene.")
		var opponent_stage_spacer := game.find_child("OpponentStageSpacer", true, false) as Control
		_check(opponent_stage_spacer != null and opponent_stage_spacer.custom_minimum_size.y >= 64.0, "The gameplay layout should reserve a dedicated upper-body stage above the Dealer hand panel.")
		if opponent_model_root != null and gameplay_camera_for_hud != null:
			gameplay_camera_for_hud.force_update_transform()
			var dealer_face_screen := gameplay_camera_for_hud.unproject_position(opponent_model_root.to_global(Vector3(0.0, 2.02, 0.50)))
			var dealer_left_shoulder_screen := gameplay_camera_for_hud.unproject_position(opponent_model_root.to_global(Vector3(-0.48, 1.52, 0.12)))
			var dealer_right_shoulder_screen := gameplay_camera_for_hud.unproject_position(opponent_model_root.to_global(Vector3(0.48, 1.52, 0.12)))
			var dealer_upper_torso_screen := gameplay_camera_for_hud.unproject_position(opponent_model_root.to_global(Vector3(0.0, 1.42, 0.55)))
			var dealer_panel_rect := (preview_hand_panels[0] as Control).get_global_rect()
			_check(dealer_face_screen.y < dealer_panel_rect.position.y - 18.0, "Dealer face should project clearly above the dealer hand panel rather than be obscured by it.")
			_check(dealer_left_shoulder_screen.y < dealer_panel_rect.position.y - 18.0 and dealer_right_shoulder_screen.y < dealer_panel_rect.position.y - 18.0, "Both Dealer shoulders should project clearly above the Dealer hand panel.")
			_check(dealer_upper_torso_screen.y < dealer_panel_rect.position.y - 16.0, "The Dealer upper torso/medallion should remain visibly above the Dealer hand panel.")
			_check(opponent_model_root.scale.x >= 1.19, "The gameplay Dealer should use the enlarged silhouette scale without enlarging its table stage.")
			var dealer_shoulder_width := absf(dealer_right_shoulder_screen.x - dealer_left_shoulder_screen.x)
			print("UI005_DEALER_SHOULDER_WIDTH_LOGICAL=%s" % str(dealer_shoulder_width))
			_check(dealer_shoulder_width >= 28.0, "The projected Dealer shoulder silhouette should span at least 28 logical pixels (42px at the 2400×1080 capture scale).")
	var long_effect_fixture: Array[String] = [
		"SHIELD 3 FROM THE KNIGHT'S IRON VEIL",
		"GUARD -1 FROM THE HOUSE RULES",
		"NEXT WIN +2 DAMAGE AFTER THE NEXT HAND",
		"RUN DMG +1 FROM THE CURSED CONTRACT",
		"TRUMP SECOND CHANCE READY FOR THIS RUN",
		"CLASS ABILITY READY AFTER THREE WINS",
		"BOSS PRESSURE 2 EVERY THIRD HAND",
		"UPGRADES 4 ACTIVE IN THIS DESCENT",
		"POISON 2 FROM THE REAPER'S TOUCH",
		"HEAL +3 AFTER A PERFECT HAND",
		"VULNERABLE 1 UNTIL NEXT DEAL",
		"TRUMP USED 5 TIMES IN THIS RUN"
	]
	for effect_category in ["beneficial", "harmful", "neutral"]:
		var effect_palette: Dictionary = game.call("_effect_chip_palette", effect_category) as Dictionary
		var effect_text_color: Color = effect_palette["text"]
		var effect_marker_color: Color = effect_palette["marker"]
		var effect_fill_color: Color = effect_palette["fill"]
		_check(_contrast_ratio(effect_text_color, effect_fill_color) >= 7.0, "%s effect-chip text should meet a high-contrast readability threshold." % effect_category)
		_check(_contrast_ratio(effect_marker_color, effect_fill_color) >= 4.5, "%s effect-chip marker should remain distinguishable from its fill." % effect_category)
	var minimum_chip_widths: Array[float] = []
	for _index in range(12):
		minimum_chip_widths.append(72.0)
	var measured_maximum_visible := int(game.call("_calculate_visible_effect_chip_count", minimum_chip_widths, 434.0))
	_check(measured_maximum_visible == 8, "When measured widths permit, the rail should retain the full eight-chip ceiling while reserving N MORE within two rows.")
	var compact_rail_max := float(game.call("_effects_rail_max_width", 640.0))
	var transition_rail_before := float(game.call("_effects_rail_max_width", 959.0))
	var transition_rail_after := float(game.call("_effects_rail_max_width", 961.0))
	var wide_rail_max := float(game.call("_effects_rail_max_width", 1280.0))
	_check(absf(compact_rail_max - 280.0) < 0.1 and absf(wide_rail_max - 520.0) < 0.1, "The rail should use a 280px compact cap and reach the 520px wide cap.")
	_check(transition_rail_after >= transition_rail_before and transition_rail_after - transition_rail_before <= 2.0, "The responsive rail width should scale continuously without a breakpoint jump.")
	var preview_window_size := test_viewport.size
	game.call("_render_effect_chips", long_effect_fixture)
	await process_frame
	for target_viewport_size in [Vector2i(1280, 720), Vector2i(1920, 720)]:
		test_viewport.size = target_viewport_size
		test_viewport.size_2d_override = target_viewport_size
		await process_frame
		game.call("_apply_responsive_layout")
		await process_frame
		var resized_hands := (game.get("hands_container") as BoxContainer).get_children()
		var resized_expected_width: float = minf(1180.0, maxf(0.0, float(target_viewport_size.x) - 80.0))
		for resized_panel_node in resized_hands:
			var resized_panel := resized_panel_node as Control
			var resized_rect := resized_panel.get_global_rect()
			_check(resized_rect.size.x <= resized_expected_width + 1.0, "Responsive hand width should clamp at alternate landscape aspect ratios.")
			_check(absf(resized_rect.get_center().x - (float(target_viewport_size.x) * 0.5)) < 3.0, "Responsive hand panels should stay centered at alternate landscape aspect ratios.")
		var resized_scroll := game.find_child("GameScroll", true, false) as ScrollContainer
		_check(resized_scroll != null and not resized_scroll.get_v_scroll_bar().visible, "Dealer stage spacing should not introduce vertical scrolling at alternate landscape widths.")
		_check(_effect_chip_row_count(effects_chip_row) <= 2, "Long effect rails should stay within two rows at alternate landscape widths.")
		_check(gameplay_scroll != null and not gameplay_scroll.get_v_scroll_bar().visible, "Long effect rails should not force vertical scrolling at alternate landscape widths.")
	var original_accessibility_state: Dictionary = (game.get("accessibility_state") as Dictionary).duplicate(true)
	test_viewport.size = Vector2i(640, 360)
	test_viewport.size_2d_override = Vector2i(640, 360)
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	game.call("_render_effect_chips", long_effect_fixture)
	await process_frame
	var compact_effects_panel := game.get("effects_panel") as PanelContainer
	var compact_panel_rect := compact_effects_panel.get_global_rect() if compact_effects_panel != null else Rect2()
	var compact_rail_rect := effects_chip_row.get_global_rect() if effects_chip_row != null else Rect2()
	_check(compact_effects_panel != null and compact_panel_rect.size.x <= 280.0 + 1.0 and compact_panel_rect.position.x >= -1.0 and compact_panel_rect.end.x <= 301.0, "The compact effect rail should stay left-aligned within 280px and leave the Dealer center stage clear at 640×360.")
	_check(compact_panel_rect.position.x < 20.0 and compact_panel_rect.end.x < 320.0, "The compact effect rail should align to the left safe area without crossing the center-stage midpoint.")
	var compact_opponent_node := game.get("opponent_visuals") as Node3D
	var compact_opponent_model_root := compact_opponent_node.get("model_root") as Node3D if compact_opponent_node != null else null
	var compact_gameplay_camera := game.get("gameplay_camera") as Camera3D
	if compact_opponent_model_root != null and compact_gameplay_camera != null:
		compact_gameplay_camera.force_update_transform()
		var compact_left_shoulder_screen := compact_gameplay_camera.unproject_position(compact_opponent_model_root.to_global(Vector3(-0.48, 1.52, 0.12)))
		_check(compact_panel_rect.end.x <= compact_left_shoulder_screen.x - 4.0, "At 640×360 the effects rail must not overlap the Dealer left shoulder.")
	else:
		_check(false, "The Dealer model and gameplay camera must remain available for compact rail overlap testing.")
	var compact_overflow_button := game.get("effects_overflow_button") as Button
	_check(_effect_chip_row_count(effects_chip_row) <= 2 and compact_overflow_button != null and compact_overflow_button.visible, "The compact 640×360 effect rail should preserve its two-row limit and overflow access.")
	_check(compact_overflow_button != null and compact_panel_rect.encloses(compact_overflow_button.get_global_rect()), "The compact overflow control should remain inside the effects rail.")
	print("UI006_COMPACT_LAYOUT viewport=", game.get_viewport().get_visible_rect().size, " panel=", compact_panel_rect, " row=", compact_rail_rect, " button=", compact_overflow_button.get_global_rect() if compact_overflow_button != null else Rect2())
	for compact_child in effects_chip_row.get_children():
		var compact_child_rect := (compact_child as Control).get_global_rect()
		_check(compact_rail_rect.encloses(compact_child_rect), "Compact effect chips and overflow control should not clip outside the rail.")
		if compact_child is PanelContainer:
			_check((compact_child as Control).custom_minimum_size.x <= 144.0, "Compact effect chips should respect the 144px maximum width.")
	var scaled_accessibility_state := original_accessibility_state.duplicate(true)
	scaled_accessibility_state["text_scale"] = 1.3
	game.set("accessibility_state", scaled_accessibility_state)
	game.call("_apply_accessibility_settings")
	game.call("_render_effect_chips", long_effect_fixture)
	await process_frame
	var scaled_compact_rail_rect := effects_chip_row.get_global_rect()
	var scaled_compact_panel_rect := compact_effects_panel.get_global_rect()
	_check(_effect_chip_row_count(effects_chip_row) <= 2 and compact_overflow_button != null and compact_overflow_button.visible, "The 640×360 effect rail should remain readable and overflow-accessible at 130% text scaling.")
	for scaled_child in effects_chip_row.get_children():
		var scaled_child_rect := (scaled_child as Control).get_global_rect()
		_check(scaled_compact_rail_rect.encloses(scaled_child_rect), "130%-scaled effect chips should remain inside the compact rail.")
	if compact_overflow_button != null:
		_check(scaled_compact_panel_rect.encloses(compact_overflow_button.get_global_rect()), "The 130%-scaled overflow control should remain inside the compact panel.")
	if compact_overflow_button != null:
		compact_overflow_button.emit_signal("pressed")
		await process_frame
		var compact_viewport_rect := Rect2(Vector2.ZERO, game.get_viewport().get_visible_rect().size)
		_check(effects_overflow_popup != null and compact_viewport_rect.encloses(effects_overflow_popup.get_global_rect()), "The effects overlay should stay inside the 640×360 viewport at 130% text scaling.")
		var compact_overflow_row := effects_overflow_list.get_child(0) as HBoxContainer if effects_overflow_list != null and effects_overflow_list.get_child_count() > 0 else null
		var compact_overflow_label := compact_overflow_row.find_child("OverflowEffectLabel", true, false) as Label if compact_overflow_row != null else null
		var compact_overflow_marker := compact_overflow_row.find_child("OverflowEffectMarker", true, false) as Label if compact_overflow_row != null else null
		_check(compact_overflow_label != null and compact_overflow_label.get_theme_font_size("font_size") >= 17 and compact_overflow_label.custom_minimum_size.y >= 25.0, "Overflow labels should honor 130% text scaling and grow to a readable line height.")
		_check(compact_overflow_marker != null and compact_overflow_marker.get_theme_font_size("font_size") >= 17 and compact_overflow_marker.custom_minimum_size.y >= 25.0, "Overflow markers should honor 130% text scaling and retain readable line height.")
		if compact_overflow_row != null and compact_overflow_label != null and compact_overflow_marker != null:
			var compact_palette: Dictionary = game.call("_effect_chip_palette", game.call("_effect_chip_category", compact_overflow_label.text)) as Dictionary
			_check(compact_overflow_marker.get_theme_color("font_color").is_equal_approx(compact_palette["marker"]), "Overflow markers should retain their semantic category color.")
		if effects_overflow_close_button != null:
			effects_overflow_close_button.emit_signal("pressed")
			await process_frame
	game.set("accessibility_state", original_accessibility_state)
	game.call("_apply_accessibility_settings")
	test_viewport.size = preview_window_size
	test_viewport.size_2d_override = preview_window_size
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	game.call("_update_ui")
	await process_frame
	_check(bool((game.get("hands_container") as BoxContainer).vertical), "Landscape gameplay should stack dealer and player hands around the table center.")
	_check((game.get("player_hand") as Array).size() == 2 and Rules.hand_value(game.get("player_hand")) == 18, "Gameplay preview should use the deterministic A-spade/7-heart player hand.")
	_check((game.get("dealer_hand") as Array).size() == 2, "Gameplay preview should include a two-card dealer hand.")
	_check(preview_player_cards != null and preview_player_cards.get_child_count() == 2, "Gameplay preview should render both player cards.")
	if preview_player_cards != null and preview_player_cards.get_child_count() == 2:
		var first_card := preview_player_cards.get_child(0) as Control
		var second_card := preview_player_cards.get_child(1) as Control
		var card_left: float = first_card.global_position.x
		var card_right: float = second_card.global_position.x + second_card.size.x
		var card_center: float = (card_left + card_right) / 2.0
		var visual_rect: Rect2 = preview_player_cards.get_global_rect()
		_check(absf(card_center - (visual_rect.position.x + visual_rect.size.x / 2.0)) < 24.0, "Player cards should be centered within the table hand zone.")
		_check(first_card.custom_minimum_size.x >= 88.0 and first_card.custom_minimum_size.y >= 126.0, "Gameplay cards should meet the enlarged 88×126 logical size target.")
	_check(preview_dealer_cards != null and preview_dealer_cards.get_child_count() == 2, "Gameplay preview should render both dealer cards.")
	if preview_player_cards != null:
		var original_preview_hand: Array = (game.get("player_hand") as Array).duplicate(true)
		var five_card_fixture: Array[Dictionary] = [_card("A", 1, "♠"), _card("4", 4, "♥"), _card("6", 6, "♦"), _card("8", 8, "♣"), _card("K", 10, "♠")]
		game.call("_render_card_visuals", preview_player_cards, five_card_fixture, false)
		await process_frame
		_check(preview_player_cards.get_child_count() == 5, "Five-card player hands should render every card in the constrained panel.")
		var five_card_panel_rect := (preview_hand_panels[1] as Control).get_global_rect() if preview_hand_panels.size() > 1 else Rect2()
		for five_card_node in preview_player_cards.get_children():
			var five_card_rect := (five_card_node as Control).get_global_rect()
			_check(five_card_panel_rect.encloses(five_card_rect), "Five-card hand visuals should remain inside the player hand panel.")
		game.call("_render_card_visuals", preview_player_cards, original_preview_hand, false)
		await process_frame
		var original_split_active := bool(game.get("split_active"))
		var original_split_hands: Array = game.get("split_hands").duplicate(true)
		var original_split_index := int(game.get("split_hand_index"))
		var original_status_message := str(game.get("status_message"))
		var original_player_hand := (game.get("player_hand") as Array).duplicate(true)
		var split_fixture: Array[Dictionary] = [_card("8", 8, "♠"), _card("8", 8, "♥")]
		game.set("split_hands", [split_fixture.duplicate(true), split_fixture.duplicate(true)])
		game.set("split_active", true)
		game.set("split_hand_index", 0)
		game.set("player_hand", split_fixture.duplicate(true))
		game.set("status_message", "SPLIT — PLAY HAND 1 OF 2.")
		game.call("_update_ui")
		await process_frame
		_check((game.get("status_label") as Label).text.contains("HAND 1 OF 2"), "Split-hand status should remain visible in the compact HUD.")
		_check(preview_player_cards.get_child_count() == 2 and gameplay_scroll != null and not gameplay_scroll.get_v_scroll_bar().visible, "Split-hand cards should render without introducing vertical scrolling.")
		game.set("split_hands", original_split_hands)
		game.set("split_active", original_split_active)
		game.set("split_hand_index", original_split_index)
		game.set("player_hand", original_player_hand)
		game.set("status_message", original_status_message)
		game.call("_update_ui")
		await process_frame
	game.call("_render_effect_chips", long_effect_fixture)
	await process_frame
	var overflow_button := game.get("effects_overflow_button") as Button
	var visible_effect_count := _effect_chip_visible_count(effects_chip_row)
	var omitted_effect_count := long_effect_fixture.size() - visible_effect_count
	print("UI006_EFFECTS_LAYOUT panel=", effects_panel.get_global_rect(), " row=", effects_chip_row.get_global_rect(), " available=", game.call("_effect_chip_available_width"), " visible=", visible_effect_count, " omitted=", omitted_effect_count, " button=", overflow_button.get_global_rect() if overflow_button != null else Rect2(), " button_text=", overflow_button.text if overflow_button != null else "NULL")
	_check(effects_chip_row != null and visible_effect_count <= 8 and omitted_effect_count > 0 and overflow_button != null and overflow_button.text == ("%d MORE" % omitted_effect_count), "The effect rail should choose its visible count from measured width and reserve an accurate overflow control.")
	_check(overflow_button != null and overflow_button.custom_minimum_size.y >= 48.0, "The effect overflow control should retain a 48dp touch target.")
	for visible_index in range(visible_effect_count):
		var visible_chip := effects_chip_row.get_child(visible_index) as PanelContainer
		var visible_label := visible_chip.find_child("EffectChipLabel", true, false) as Label if visible_chip != null else null
		var visible_marker := visible_chip.find_child("EffectChipMarker", true, false) as Label if visible_chip != null else null
		var visible_category := str(game.call("_effect_chip_category", long_effect_fixture[visible_index]))
		var visible_palette: Dictionary = game.call("_effect_chip_palette", visible_category) as Dictionary
		_check(visible_marker != null and visible_marker.text == str(game.call("_effect_chip_marker", long_effect_fixture[visible_index])) and visible_marker.get_theme_color("font_color").is_equal_approx(visible_palette["marker"]), "Each effect marker should render with its semantic category color.")
		_check(visible_label != null and visible_label.get_theme_color("font_color").is_equal_approx(visible_palette["text"]), "Effect text should render with its high-contrast palette color.")
		_check(visible_label != null and visible_label.text.length() < long_effect_fixture[visible_index].length(), "Long visible effect labels should be width-truncated.")
		_check(visible_chip != null and visible_chip.custom_minimum_size.x >= 72.0 and visible_chip.custom_minimum_size.x <= 144.0, "Visible effect chips should remain inside the measured 72–144px width budget.")
		_check(visible_chip != null and visible_chip.tooltip_text == long_effect_fixture[visible_index], "Each truncated effect chip should preserve its complete text in the tooltip.")
	_check(_effect_chip_row_count(effects_chip_row) <= 2, "The effect rail should wrap to no more than two rows.")
	_check(gameplay_scroll != null and not gameplay_scroll.get_v_scroll_bar().visible, "Long effect lists should not force vertical scrolling in the main HUD.")
	if overflow_button != null:
		overflow_button.emit_signal("pressed")
		await process_frame
		_check(effects_overflow_popup != null and effects_overflow_popup.visible, "The MORE control should open the touch-friendly effects overlay.")
		var popup_viewport_rect := Rect2(Vector2.ZERO, game.get_viewport().get_visible_rect().size)
		_check(effects_overflow_popup != null and popup_viewport_rect.encloses(effects_overflow_popup.get_global_rect()), "The effects overlay should remain inside the viewport safe bounds.")
		_check(effects_overflow_list != null and effects_overflow_list.get_child_count() == omitted_effect_count, "The effects overlay should list every omitted effect.")
		var overflow_text := ""
		if effects_overflow_list != null:
			for overflow_index in range(effects_overflow_list.get_child_count()):
				var overflow_row := effects_overflow_list.get_child(overflow_index) as HBoxContainer
				var overflow_label := overflow_row.find_child("OverflowEffectLabel", true, false) as Label if overflow_row != null else null
				var overflow_marker := overflow_row.find_child("OverflowEffectMarker", true, false) as Label if overflow_row != null else null
				if overflow_label != null:
					overflow_text += overflow_label.text + "\n"
				var expected_effect := long_effect_fixture[visible_effect_count + overflow_index]
				var expected_palette: Dictionary = game.call("_effect_chip_palette", game.call("_effect_chip_category", expected_effect)) as Dictionary
				_check(overflow_label != null and overflow_label.text == expected_effect, "The overflow list should preserve each complete effect label.")
				_check(overflow_marker != null and overflow_marker.text == str(game.call("_effect_chip_marker", expected_effect)) and overflow_marker.get_theme_color("font_color").is_equal_approx(expected_palette["marker"]), "Each overflow marker should preserve its semantic category color.")
		for omitted_index in range(visible_effect_count, long_effect_fixture.size()):
			_check(overflow_text.contains(long_effect_fixture[omitted_index]), "The overlay should preserve each full effect label.")
		_check(effects_overflow_close_button != null and effects_overflow_close_button.custom_minimum_size.y >= 48.0, "The effects overlay close control should retain a 48dp touch target.")
		if effects_overflow_close_button != null:
			effects_overflow_close_button.emit_signal("pressed")
			await process_frame
			_check(not effects_overflow_popup.visible, "The effects overlay close control should dismiss the overlay.")
	var empty_effects: Array[String] = []
	game.call("_render_effect_chips", empty_effects)
	await process_frame
	print("UI006_EMPTY_EFFECTS children=", effects_chip_row.get_child_count() if effects_chip_row != null else -1, " clear_label=", _effect_chip_contains(effects_chip_row, "CLEAR"))
	_check(effects_chip_row != null and effects_chip_row.get_child_count() == 1 and _effect_chip_contains(effects_chip_row, "CLEAR"), "An empty effect state should display one compact CLEAR chip.")
	_check(str(game.call("_effect_chip_marker", "SHIELD 3")) == "+" and str(game.call("_effect_chip_marker", "GUARD -1")) == "!" and str(game.call("_effect_chip_marker", "THE DEALER")) == "•", "Effect categories should use explicit positive, harmful and neutral markers.")
	game.call("_update_ui")
	await process_frame
	_check(dealer_cards != null and dealer_cards.text.contains("[hidden card]"), "Gameplay preview should keep the dealer hole card concealed.")
	_check((game.get("deck") as Array).size() == 48, "Gameplay preview should remove its four visible cards from the remaining deck.")
	_check(effects != null and effects.text == "EFFECTS" and _effect_chip_contains(effects_chip_row, "SHIELD 3"), "Gameplay preview should show its active shield as a semantic chip under the fixed EFFECTS header.")
	_check(preview_hit_button != null and not preview_hit_button.disabled and preview_stand_button != null and not preview_stand_button.disabled, "Gameplay preview should expose enabled primary Hit and Stand actions.")
	_check(preview_status != null and preview_status.text.contains("YOUR MOVE"), "Gameplay preview should show the deterministic action prompt.")
	_check(preview_player_health != null and preview_player_health.text.contains("16/20"), "Gameplay preview should show player health.")
	_check(preview_enemy_health != null and preview_enemy_health.text.contains("14/18"), "Gameplay preview should show opponent health.")
	_check(effects_panel != null and effects_chip_row != null and effects_panel.get_global_rect().encloses(effects_chip_row.get_global_rect()), "Combat effects should remain in a compact, bounded chip rail.")
	var table_surface := game.find_child("TableSurface", true, false) as MeshInstance3D
	var felt_material := table_surface.material_override as StandardMaterial3D if table_surface != null else null
	_check(felt_material != null and felt_material.albedo_color.r < 0.2 and felt_material.albedo_color.g < 0.15 and felt_material.albedo_color.b < 0.2 and felt_material.albedo_color.b > felt_material.albedo_color.g, "Table felt should use a near-black plum/charcoal material rather than green.")
	_check(felt_material != null and felt_material.roughness >= 0.9 and felt_material.metallic <= 0.05, "Table felt should remain matte and non-metallic.")
	var table_rim := game.find_child("TableRim", true, false) as MeshInstance3D
	var rim_material := table_rim.material_override as StandardMaterial3D if table_rim != null else null
	_check(rim_material != null and rim_material.metallic >= 0.4 and rim_material.albedo_color.r > rim_material.albedo_color.g and rim_material.albedo_color.g > rim_material.albedo_color.b, "The existing warm metallic table rim should remain visible around the plum felt.")
	var preview_save := ActiveRunStore.load_run()
	_check(not bool(preview_save.get("valid", false)), "Gameplay preview must not persist an ActiveRunStore save.")
	game.set("gameplay_preview_mode", false)
	test_viewport.size = original_window_size
	test_viewport.size_2d_override = original_window_size
	await process_frame
	game.call("_apply_responsive_layout")
	await process_frame
	game.call("_show_menu")

	game.call("_start_game", "dungeon")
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
	_check(effects_panel != null and ability_feedback.has(effects_panel.get_instance_id()), "A shield-granting class ability should pulse the combat status rail.")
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
	_check(_effect_chip_contains(effects_chip_row, "SHIELD 5") and _effect_chip_contains(effects_chip_row, "GUARD -1"), "Iron Veil synergy should show the five-point shield and Knight guard effect as separate chips.")
	game.call("_stand")
	_check(int(game.get("player_health")) == 20 and int(game.get("shield")) == 3, "Knight reduces the incoming hit by one before the five-point Iron Veil shield absorbs the remainder.")
	var feedback_after_shield: Dictionary = game.get("combat_feedback_tweens")
	_check(effects_panel != null and feedback_after_shield.has(effects_panel.get_instance_id()), "Shield absorption should pulse the complete effects rail.")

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
	_check(_effect_chip_contains(effects_chip_row, "NEXT WIN +3"), "A primed next-win damage bonus should be visible as a beneficial chip.")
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
	var expected_start_ambience := "table" if not bool(game.get("round_finished")) else "survival"
	_check(ambience_director != null and str(ambience_director.get("ambience_state")) == expected_start_ambience, "A newly started Survival hand should use table ambience unless a natural blackjack immediately resolves it.")
	game.call("_set_encounter_ambience", true)
	_check(ambience_director != null and str(ambience_director.get("ambience_state")) == "table", "Active Survival blackjack hands should use the distinct table ambience loop.")
	game.call("_set_encounter_ambience", false)
	_check(ambience_director != null and str(ambience_director.get("ambience_state")) == "survival", "Resolved Survival hands should return to the Survival ambience loop.")
	game.set("mode", "dungeon")
	game.set("encounter_index", 0)
	game.call("_set_encounter_ambience", true)
	_check(str(ambience_director.get("ambience_state")) == "table", "Active Dungeon hands should use table ambience.")
	game.call("_set_encounter_ambience", false)
	_check(str(ambience_director.get("ambience_state")) == "dungeon", "Dungeon intermissions should restore Dungeon ambience.")
	game.set("encounter_index", EncounterDirectorScript.encounter_count() - 1)
	game.call("_set_encounter_ambience", true)
	_check(str(ambience_director.get("ambience_state")) == "boss", "Reaper active hands should retain boss ambience.")
	game.call("_set_encounter_ambience", false)
	_check(str(ambience_director.get("ambience_state")) == "boss", "Reaper intermissions should retain boss ambience.")
	game.set("mode", "survival")
	game.set("encounter_index", 0)
	game.call("_set_encounter_ambience", true)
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
	game.set("player_health", 3)
	game.set("enemy_health", 1)
	game.call("_continue_run")
	_check(bool(game.get("game_active")) and str(game.get("mode")) == "survival", "Continue Run should restore the active mode.")
	var resumed_audio := game.get("audio") as Node
	_check(resumed_audio != null and str(resumed_audio.get("music_state")) == "survival" and str(resumed_audio.get("ambience_state")) == "table", "Continue Run should restore Survival music and the active-hand table ambience state.")
	_check(int(game.get("player_health")) == 15 and int(game.get("max_player_health")) == 24, "Continue Run should restore player health and upgrades.")
	_check(int(game.get("enemy_health")) == 8 and int(game.get("encounter_index")) == 1, "Continue Run should restore encounter progress.")
	_check((game.get("deck") as Array).size() == 2 and (game.get("player_hand") as Array).size() == 2, "Continue Run should restore the exact remaining cards.")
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
	var next_dungeon_hand_finished_immediately := bool(game.get("round_finished"))
	var expected_dungeon_hand_ambience := "dungeon" if next_dungeon_hand_finished_immediately else "table"
	var actual_dungeon_hand_ambience := str(resumed_audio.get("ambience_state")) if resumed_audio != null else "missing"
	_check(resumed_audio != null and actual_dungeon_hand_ambience == expected_dungeon_hand_ambience, "Dungeon next-hand ambience should follow the actual hand state (round_finished=%s, expected=%s, actual=%s)." % [next_dungeon_hand_finished_immediately, expected_dungeon_hand_ambience, actual_dungeon_hand_ambience])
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


func _effect_chip_contains(row: HFlowContainer, needle: String) -> bool:
	if row == null:
		return false
	for child in row.get_children():
		var chip_label := child.find_child("EffectChipLabel", true, false) as Label
		if chip_label != null and chip_label.text.contains(needle):
			return true
	return false

func _relative_luminance(color: Color) -> float:
	var linear_color := color.srgb_to_linear()
	return 0.2126 * linear_color.r + 0.7152 * linear_color.g + 0.0722 * linear_color.b

func _contrast_ratio(foreground: Color, background: Color) -> float:
	var foreground_luminance := _relative_luminance(foreground)
	var background_luminance := _relative_luminance(background)
	var lighter := maxf(foreground_luminance, background_luminance)
	var darker := minf(foreground_luminance, background_luminance)
	return (lighter + 0.05) / (darker + 0.05)

func _effect_chip_visible_count(row: HFlowContainer) -> int:
	if row == null:
		return 0
	var visible_count := 0
	for child in row.get_children():
		if child is PanelContainer:
			visible_count += 1
	return visible_count

func _effect_chip_row_count(row: HFlowContainer) -> int:
	if row == null:
		return 0
	var row_positions: Array[int] = []
	for child in row.get_children():
		var control := child as Control
		if control == null:
			continue
		var row_y := int(round(control.position.y))
		if not row_positions.has(row_y):
			row_positions.append(row_y)
	return row_positions.size()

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
