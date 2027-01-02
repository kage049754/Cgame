extends Node3D

const EngineRules = preload("res://scripts/blackjack_engine.gd")
const AudioDirector = preload("res://scripts/audio_director.gd")
const TrumpCards = preload("res://scripts/trump_card_system.gd")
const ClassSystem = preload("res://scripts/class_system.gd")
const ProgressionStore = preload("res://scripts/progression_store.gd")
const BuildSystem = preload("res://scripts/build_system.gd")
const EncounterDirectorScript = preload("res://scripts/encounter_director.gd")
const OpponentRules = preload("res://scripts/opponent_system.gd")
const ActiveRunStore = preload("res://scripts/active_run_store.gd")
const DungeonRouteSystem = preload("res://scripts/dungeon_route_system.gd")
const SafeAreaLayout = preload("res://scripts/safe_area_layout.gd")
const AccessibilityStore = preload("res://scripts/accessibility_settings.gd")
const DealerOpponentScene = preload("res://scenes/opponents/dealer.tscn")
const SharkOpponentScene = preload("res://scenes/opponents/shark.tscn")
const ReaperOpponentScene = preload("res://scenes/opponents/reaper.tscn")

const EFFECTS_RAIL_MAX_WIDTH := 520.0
const EFFECTS_RAIL_COMPACT_MAX_WIDTH := 280.0
const EFFECTS_RAIL_HEADER_WIDTH := 62.0
const EFFECTS_RAIL_HEADER_GAP := 8.0
const EFFECTS_RAIL_HORIZONTAL_PADDING := 16.0
const EFFECT_CHIP_MIN_WIDTH := 72.0
const EFFECT_CHIP_MAX_WIDTH := 144.0
const EFFECT_CHIP_GAP := 8
const EFFECT_CHIP_MAX_ROWS := 2
const EFFECT_CHIP_MAX_VISIBLE := 8
const EFFECT_MORE_BUTTON_WIDTH := 92.0

var deck: Array = []
var player_hand: Array = []
var dealer_hand: Array = []
var mode := "survival"
var encounter_index := 0
var player_health := 20
var enemy_health := 12
var enemy_max_health := 12
var second_chance_used := false
var used_trump_cards: Array = []
var shield := 0
var next_damage_bonus := 0
var trump_card_ids := ["second_chance", "iron_veil", "loaded_draw", "blood_pact", "perfect_draw", "reincarnation"]
var selected_trump_index := 0
var double_active := false
var split_hands: Array = []
var split_double_flags: Array = []
var split_hand_index := 0
var split_count := 0
var split_active := false
var player_actions_taken := 0
var round_finished := false
var game_active := false
var status_message := "Choose your table."
var audio: Node
var opponent_visuals: Node3D
var opponent_home_transform := Transform3D.IDENTITY
var default_gameplay_camera_fov := 43.0
var gameplay_camera: Camera3D
var player_feedback_tween: Tween
var card_visual_signatures: Dictionary = {}
var combat_feedback_tweens: Dictionary = {}
var opponent_feedback_tween: Tween
var boss_intro_tween: Tween
var boss_intro_light: OmniLight3D
var result_cinematic_tween: Tween
var progression_state: Dictionary = {}
var selected_class_id := "knight"
var class_ability_used := false
var rogue_passive_used := false
var class_selector: OptionButton
var class_ability_button: Button
var max_player_health := 20
var run_damage_bonus := 0
var owned_builds: Array[String] = []
var reward_choices: Array[String] = []
var reward_pending := false
var route_pending := false
var next_encounter_health_bonus := 0
var route_panel: PanelContainer
var route_buttons: Array[Button] = []
var run_summary_panel: PanelContainer
var run_summary_title: Label
var run_summary_body: Label
var run_hands_won := 0
var run_hands_lost := 0
var run_hands_pushed := 0
var run_encounters_cleared := 0
var upgrade_panel: PanelContainer
var upgrade_buttons: Array[Button] = []
var shutdown_in_progress := false
var gameplay_preview_mode := false
var runtime_smoke_active := false

var root_ui: Control
var menu_panel: PanelContainer
var menu_title_label: Label
var menu_subtitle_label: Label
var menu_tagline_label: Label
var menu_divider: HSeparator
var menu_class_heading_label: Label
var menu_descent_heading_label: Label
var menu_survival_hint_label: Label
var menu_dungeon_hint_label: Label
var menu_settings_heading_label: Label
var menu_footer_label: Label
var tactical_options_label: Label
var audio_settings_panel: PanelContainer
var audio_settings_button: Button
var accessibility_settings_panel: PanelContainer
var accessibility_settings_button: Button
var accessibility_state: Dictionary = {}
var music_volume_slider: HSlider
var sfx_volume_slider: HSlider
var ambience_volume_slider: HSlider
var music_enabled_toggle: CheckButton
var sfx_enabled_toggle: CheckButton
var ambience_enabled_toggle: CheckButton
var continue_button: Button
var game_panel: PanelContainer
var hands_container: BoxContainer
var title_label: Label
var subtitle_label: Label
var dealer_cards_label: Label
var player_cards_label: Label
var dealer_card_visuals: HFlowContainer
var player_card_visuals: HFlowContainer
var dealer_score_label: Label
var player_score_label: Label
var player_health_label: Label
var enemy_health_label: Label
var status_label: Label
var effects_label: Label
var effects_panel: PanelContainer
var effects_chip_row: HFlowContainer
var effects_overflow_button: Button
var effects_overflow_popup: PanelContainer
var effects_overflow_list: VBoxContainer
var effects_overflow_close_button: Button
var effects_overflow_items: Array[String] = []
var active_effects_cache: Array[String] = []
var hit_button: Button
var stand_button: Button
var double_button: Button
var split_button: Button
var surrender_button: Button
var insurance_controls: HBoxContainer
var insurance_button: Button
var decline_insurance_button: Button
var insurance_offer := false
var insurance_taken := false
var insurance_decided := false
var trump_button: Button
var trump_cycle_button: Button
var next_button: Button
var mode_label: Label

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		call_deferred("_shutdown_before_exit")

func _ready() -> void:
	accessibility_state = AccessibilityStore.load_settings()
	progression_state = ProgressionStore.load_state()
	selected_class_id = str(progression_state.get("selected_class", "knight"))
	if not ProgressionStore.is_class_unlocked(progression_state, selected_class_id):
		selected_class_id = "knight"
	_build_3d_table()
	audio = AudioDirector.new()
	add_child(audio)
	_build_interface()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	_apply_responsive_layout()
	_show_menu()
	print("BLACKJACK_REQUIEM_SCENE_READY")
	var user_args := OS.get_cmdline_user_args()
	if user_args.has("--blackjack-card-art-preview"):
		call_deferred("_show_card_art_gallery")
	elif user_args.has("--dealer-rig-preview"):
		call_deferred("_show_dealer_rig_preview")
	elif user_args.has("--shark-rig-preview"):
		call_deferred("_show_shark_rig_preview")
	elif user_args.has("--reaper-rig-preview"):
		call_deferred("_show_reaper_rig_preview")
	elif user_args.has("--gameplay-hud-preview"):
		call_deferred("_show_gameplay_hud_preview")
	elif user_args.has("--blackjack-runtime-smoke"):
		runtime_smoke_active = true
		call_deferred("_run_headless_runtime_smoke")



func _show_gameplay_hud_preview() -> void:
	# Deterministic visual QA only; never create or replace a player's saved run.
	# Build the production HUD state directly so random opening cards cannot
	# trigger a blackjack, reward, or defeat cinematic before the screenshot.
	gameplay_preview_mode = true
	effects_panel.visible = true
	mode = "survival"
	encounter_index = 0
	selected_class_id = "knight"
	game_active = true
	menu_panel.visible = false
	game_panel.visible = true
	upgrade_panel.visible = false
	route_panel.visible = false
	run_summary_panel.visible = false
	mode_label.text = "SURVIVAL"
	audio.call("set_music_state", mode)
	_set_opponent_scene("THE DEALER")
	var encounter := _get_encounter_for_index(mode, encounter_index)
	var opponent_definition := OpponentRules.get_definition("THE DEALER")
	subtitle_label.text = str(encounter.get("title", "THE HOUSE ALWAYS WATCHES")) + "  •  " + str(opponent_definition.get("ability_name", "HOUSE RULES"))

	max_player_health = 20
	player_health = 16
	enemy_health = 14
	enemy_max_health = 18
	second_chance_used = false
	used_trump_cards.clear()
	shield = 3
	next_damage_bonus = 2
	run_damage_bonus = 1
	owned_builds.clear()
	owned_builds.append("fortified")
	reward_choices.clear()
	reward_pending = false
	route_pending = false
	next_encounter_health_bonus = 0
	run_hands_won = 0
	run_hands_lost = 0
	run_hands_pushed = 0
	run_encounters_cleared = 0
	selected_trump_index = 0
	double_active = false
	split_hands.clear()
	split_double_flags.clear()
	split_hand_index = 0
	split_count = 0
	split_active = false
	player_actions_taken = 0
	round_finished = false
	insurance_offer = false
	insurance_taken = false
	insurance_decided = true
	class_ability_used = false
	rogue_passive_used = false
	player_hand = [
		{"rank": "A", "suit": "♠", "value": 11},
		{"rank": "7", "suit": "♥", "value": 7}
	]
	dealer_hand = [
		{"rank": "K", "suit": "♣", "value": 10},
		{"rank": "6", "suit": "♦", "value": 6}
	]
	deck = EngineRules.create_deck()
	for fixed_card in player_hand + dealer_hand:
		for deck_index in range(deck.size()):
			var deck_card: Dictionary = deck[deck_index]
			if deck_card.get("rank") == fixed_card.get("rank") and deck_card.get("suit") == fixed_card.get("suit"):
				deck.remove_at(deck_index)
				break
	status_message = "YOUR MOVE. THE HOUSE IS WATCHING."
	_set_encounter_ambience(true)
	_update_ui()
	_set_action_buttons(true)
	print("BLACKJACK_REQUIEM_GAMEPLAY_HUD_PREVIEW_READY")


func _show_card_art_gallery() -> void:
	root_ui.visible = false
	var gallery_layer := CanvasLayer.new()
	gallery_layer.layer = 100
	add_child(gallery_layer)
	var gallery_root := Control.new()
	gallery_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gallery_layer.add_child(gallery_root)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.018, 0.014, 0.018, 0.97)
	gallery_root.add_child(backdrop)
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.add_theme_constant_override("margin_left", 24)
	margins.add_theme_constant_override("margin_right", 24)
	margins.add_theme_constant_override("margin_top", 18)
	margins.add_theme_constant_override("margin_bottom", 18)
	gallery_root.add_child(margins)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	margins.add_child(column)
	column.add_child(_label("BLACKJACK REQUIEM — CARD ART REVIEW", 27, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER))
	column.add_child(_label("ALL 52 FACE VARIANTS  •  12 SUIT-SPECIFIC COURT PORTRAITS  •  NUMERIC PIPS  •  HOUSE BACK", 13, Color(0.72, 0.66, 0.59), HORIZONTAL_ALIGNMENT_CENTER))
	var suit_rows := [
		{"glyph":"♠", "name":"SPADES"},
		{"glyph":"♥", "name":"HEARTS"},
		{"glyph":"♦", "name":"DIAMONDS"},
		{"glyph":"♣", "name":"CLUBS"}
	]
	var ranks := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
	for suit_data in suit_rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.custom_minimum_size.y = 94
		column.add_child(row)
		var label := _label(str(suit_data["name"]), 15, Color(0.88, 0.73, 0.49), HORIZONTAL_ALIGNMENT_LEFT)
		label.custom_minimum_size = Vector2(94, 0)
		label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
		var cards := HFlowContainer.new()
		cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards.add_theme_constant_override("h_separation", 7)
		cards.add_theme_constant_override("v_separation", 0)
		row.add_child(cards)
		var hand: Array = []
		for rank in ranks:
			hand.append({"rank":rank, "suit":str(suit_data["glyph"])})
		_render_card_visuals(cards, hand, false)
		await get_tree().process_frame
		for card in cards.get_children():
			var card_control := card as Control
			card_control.custom_minimum_size = Vector2(60, 88)
			card_control.pivot_offset = Vector2(30, 44)
	var back_row := HBoxContainer.new()
	back_row.add_theme_constant_override("separation", 8)
	back_row.custom_minimum_size.y = 94
	column.add_child(back_row)
	var back_label := _label("HOUSE BACK", 15, Color(0.88, 0.73, 0.49), HORIZONTAL_ALIGNMENT_LEFT)
	back_label.custom_minimum_size = Vector2(94, 0)
	back_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	back_row.add_child(back_label)
	var back_cards := HFlowContainer.new()
	back_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_cards.add_theme_constant_override("h_separation", 7)
	back_row.add_child(back_cards)
	_render_card_visuals(back_cards, [{"rank":"9","suit":"♣"},{"rank":"K","suit":"♠"}], true)
	await get_tree().process_frame
	for card in back_cards.get_children():
		var card_control := card as Control
		card_control.custom_minimum_size = Vector2(60, 88)
		card_control.pivot_offset = Vector2(30, 44)
	await get_tree().create_timer(0.65).timeout
	print("BLACKJACK_REQUIEM_CARD_ART_PREVIEW_READY")

func _show_dealer_rig_preview() -> void:
	root_ui.visible = false

	var preview_layer := CanvasLayer.new()
	preview_layer.layer = 120
	add_child(preview_layer)

	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_layer.add_child(viewport_container)

	var preview_viewport := SubViewport.new()
	preview_viewport.size = Vector2i(1600, 900)
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_viewport.transparent_bg = false
	preview_viewport.world_3d = World3D.new()
	viewport_container.add_child(preview_viewport)

	var preview_world := Node3D.new()
	preview_world.name = "DealerRigPreviewWorld"
	preview_viewport.add_child(preview_world)

	var environment_node := WorldEnvironment.new()
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = Color("#090711")
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color("#766b8d")
	preview_environment.ambient_light_energy = 0.72
	environment_node.environment = preview_environment
	preview_world.add_child(environment_node)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-34.0, -28.0, 0.0)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(2.2, 2.6, 3.0)
	fill_light.light_energy = 1.15
	fill_light.omni_range = 8.0
	preview_world.add_child(fill_light)

	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0.0, 2.15, 7.2)
	preview_camera.fov = 40.0
	preview_camera.look_at_from_position(preview_camera.position, Vector3(0.0, 1.28, 0.0), Vector3.UP)
	preview_camera.current = true
	preview_world.add_child(preview_camera)

	var dealer_visual := DealerOpponentScene.instantiate() as Node3D
	dealer_visual.name = "DealerRigPreviewModel"
	dealer_visual.set("initial_opponent_name", "THE DEALER")
	dealer_visual.scale = Vector3(0.92, 0.92, 0.92)
	preview_world.add_child(dealer_visual)

	var title := Label.new()
	title.text = "THE DEALER  •  ANIMATED RIG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 18.0
	title.offset_bottom = 62.0
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#f1d7a8"))
	preview_layer.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "IDLE  •  ATTACK  •  HIT REACTION  •  DEFEAT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	subtitle.offset_top = 64.0
	subtitle.offset_bottom = 96.0
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#b9a8c8"))
	preview_layer.add_child(subtitle)

	await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout
	var animation_player := dealer_visual.find_child("DealerAnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_error("Dealer rig preview could not find DealerAnimationPlayer.")
		return
	dealer_visual.call("play_attack")
	await get_tree().create_timer(0.18).timeout
	animation_player.pause()
	print("DEALER_RIG_PREVIEW_ATTACK_POSE: PASS")
	print("BLACKJACK_REQUIEM_DEALER_RIG_PREVIEW_READY")


func _show_shark_rig_preview() -> void:
	root_ui.visible = false

	var preview_layer := CanvasLayer.new()
	preview_layer.layer = 120
	add_child(preview_layer)

	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_layer.add_child(viewport_container)

	var preview_viewport := SubViewport.new()
	preview_viewport.size = Vector2i(1600, 900)
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_viewport.transparent_bg = false
	preview_viewport.world_3d = World3D.new()
	viewport_container.add_child(preview_viewport)

	var preview_world := Node3D.new()
	preview_world.name = "SharkRigPreviewWorld"
	preview_viewport.add_child(preview_world)

	var environment_node := WorldEnvironment.new()
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = Color("#090711")
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color("#766b8d")
	preview_environment.ambient_light_energy = 0.72
	environment_node.environment = preview_environment
	preview_world.add_child(environment_node)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-34.0, -28.0, 0.0)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(2.2, 2.6, 3.0)
	fill_light.light_energy = 1.15
	fill_light.omni_range = 8.0
	preview_world.add_child(fill_light)

	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0.0, 2.15, 7.2)
	preview_camera.fov = 40.0
	preview_camera.look_at_from_position(preview_camera.position, Vector3(0.0, 1.28, 0.0), Vector3.UP)
	preview_camera.current = true
	preview_world.add_child(preview_camera)

	var shark_visual := SharkOpponentScene.instantiate() as Node3D
	shark_visual.name = "SharkRigPreviewModel"
	shark_visual.set("initial_opponent_name", "THE SHARK")
	shark_visual.scale = Vector3(0.92, 0.92, 0.92)
	preview_world.add_child(shark_visual)

	var title := Label.new()
	title.text = "THE SHARK  •  ANIMATED RIG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 18.0
	title.offset_bottom = 62.0
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#f1d7a8"))
	preview_layer.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "IDLE  •  BITE  •  HIT REACTION  •  DEFEAT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	subtitle.offset_top = 64.0
	subtitle.offset_bottom = 96.0
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#b9a8c8"))
	preview_layer.add_child(subtitle)

	await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout
	var animation_player := shark_visual.find_child("SharkAnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_error("Shark rig preview could not find SharkAnimationPlayer.")
		return
	shark_visual.call("play_attack")
	await get_tree().create_timer(0.18).timeout
	animation_player.pause()
	print("SHARK_RIG_PREVIEW_ATTACK_POSE: PASS")
	print("BLACKJACK_REQUIEM_SHARK_RIG_PREVIEW_READY")


func _show_reaper_rig_preview() -> void:
	root_ui.visible = false

	var preview_layer := CanvasLayer.new()
	preview_layer.layer = 120
	add_child(preview_layer)

	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_layer.add_child(viewport_container)

	var preview_viewport := SubViewport.new()
	preview_viewport.size = Vector2i(1600, 900)
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_viewport.transparent_bg = false
	preview_viewport.world_3d = World3D.new()
	viewport_container.add_child(preview_viewport)

	var preview_world := Node3D.new()
	preview_world.name = "ReaperRigPreviewWorld"
	preview_viewport.add_child(preview_world)

	var environment_node := WorldEnvironment.new()
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = Color("#090711")
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color("#766b8d")
	preview_environment.ambient_light_energy = 0.72
	environment_node.environment = preview_environment
	preview_world.add_child(environment_node)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-34.0, -28.0, 0.0)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(2.2, 2.6, 3.0)
	fill_light.light_energy = 1.15
	fill_light.omni_range = 8.0
	preview_world.add_child(fill_light)

	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0.0, 2.15, 7.2)
	preview_camera.fov = 40.0
	preview_camera.look_at_from_position(preview_camera.position, Vector3(0.0, 1.28, 0.0), Vector3.UP)
	preview_camera.current = true
	preview_world.add_child(preview_camera)

	var reaper_visual := ReaperOpponentScene.instantiate() as Node3D
	reaper_visual.name = "ReaperRigPreviewModel"
	reaper_visual.set("initial_opponent_name", "THE REAPER")
	reaper_visual.scale = Vector3(0.92, 0.92, 0.92)
	preview_world.add_child(reaper_visual)

	var title := Label.new()
	title.text = "THE REAPER  •  ANIMATED RIG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 18.0
	title.offset_bottom = 62.0
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#f1d7a8"))
	preview_layer.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "IDLE  •  SCYTHE ATTACK  •  HIT REACTION  •  DEFEAT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	subtitle.offset_top = 64.0
	subtitle.offset_bottom = 96.0
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#b9a8c8"))
	preview_layer.add_child(subtitle)

	await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout
	var animation_player := reaper_visual.find_child("ReaperAnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_error("Reaper rig preview could not find ReaperAnimationPlayer.")
		return
	reaper_visual.call("play_attack")
	if animation_player.current_animation != "attack":
		push_error("Reaper rig preview did not enter its attack animation.")
		return
	# Seek to the authored strike key so runtime capture is deterministic even
	# when the Android emulator is rendering slowly or dropping frames.
	animation_player.seek(0.34, true)
	await get_tree().process_frame
	var body_pivot := reaper_visual.find_child("ReaperBodyPivot", true, false) as Node3D
	var scythe_pivot := reaper_visual.find_child("ReaperScythePivot", true, false) as Node3D
	if body_pivot == null or scythe_pivot == null:
		push_error("Reaper rig preview is missing its articulated body or scythe pivot.")
		return
	print("REAPER_RIG_PREVIEW_POSE body_z=%.3f scythe_z=%.2f" % [body_pivot.position.z, scythe_pivot.rotation_degrees.z])
	if body_pivot.position.z <= 0.10 or abs(scythe_pivot.rotation_degrees.z) < 10.0:
		push_error("Reaper rig preview did not reach the authored scythe attack pose.")
		return
	animation_player.pause()
	print("REAPER_RIG_PREVIEW_ATTACK_POSE: PASS")
	print("BLACKJACK_REQUIEM_REAPER_RIG_PREVIEW_READY")


func _run_headless_runtime_smoke() -> void:
	# Exercise the production default-path save and Continue Run flow in the
	# exported Android app. Store-level tests use an isolated path; this smoke
	# validates app integration and Android user:// filesystem behavior.
	# Never let a manual invocation overwrite a player's save or recovery files.
	# CI clears app data only on its disposable emulator; non-empty user:// is refused.
	if not _runtime_smoke_check(
		_runtime_smoke_paths_are_clear(ActiveRunStore.DEFAULT_PATH),
		"Refusing runtime smoke because the default save, temporary file, or recovery backup already exists."
	):
		await _shutdown_before_exit(1)
		return

	_start_game("survival")
	player_health = 18
	_save_active_run()
	var first_save := ActiveRunStore.load_run()
	if not _runtime_smoke_check(
		bool(first_save.get("valid", false))
		and int(first_save.get("snapshot", {}).get("player_health", 0)) == 18,
		"Initial default-path save should be readable with the expected health."
	):
		await _shutdown_before_exit(1)
		return

	_show_menu()
	if not _runtime_smoke_check(
		continue_button != null and continue_button.visible,
		"Continue Run should be visible for a valid default-path save."
	):
		await _shutdown_before_exit(1)
		return

	player_health = 4
	_continue_run()
	if not _runtime_smoke_check(
		player_health == 18 and game_active and mode == "survival"
		and game_panel.visible and not menu_panel.visible,
		"Continue Run should restore the first Survival snapshot."
	):
		await _shutdown_before_exit(1)
		return

	player_health = 17
	_save_active_run()
	var replacement := ActiveRunStore.load_run()
	if not _runtime_smoke_check(
		bool(replacement.get("valid", false))
		and int(replacement.get("snapshot", {}).get("player_health", 0)) == 17,
		"Replacing an existing save should publish the new snapshot."
	):
		await _shutdown_before_exit(1)
		return
	if not _runtime_smoke_check(
		not FileAccess.file_exists(ActiveRunStore.DEFAULT_PATH + ".tmp")
		and not FileAccess.file_exists(ActiveRunStore.DEFAULT_PATH + ".bak"),
		"Successful replacement should leave no temporary or backup sibling."
	):
		await _shutdown_before_exit(1)
		return

	_show_menu()
	if not _runtime_smoke_check(
		continue_button != null and continue_button.visible,
		"Continue Run should remain visible for the replacement snapshot."
	):
		await _shutdown_before_exit(1)
		return

	player_health = 3
	_continue_run()
	if not _runtime_smoke_check(
		player_health == 17 and game_active and mode == "survival"
		and game_panel.visible and not menu_panel.visible,
		"Continue Run should restore the replacement Survival snapshot."
	):
		await _shutdown_before_exit(1)
		return

	ActiveRunStore.delete_run()
	_show_menu()
	if not _runtime_smoke_check(
		continue_button != null and not continue_button.visible
		and not FileAccess.file_exists(ActiveRunStore.DEFAULT_PATH)
		and not FileAccess.file_exists(ActiveRunStore.DEFAULT_PATH + ".tmp")
		and not FileAccess.file_exists(ActiveRunStore.DEFAULT_PATH + ".bak"),
		"Successful smoke cleanup should remove the default save and sibling files."
	):
		await _shutdown_before_exit(1)
		return

	print("ACTIVE_RUN_RUNTIME_SMOKE: PASS (default-path save, replace-existing, menu discovery, and Continue Run restore)")
	print("ACTIVE_RUN_RUNTIME_SMOKE_CLEANUP: PASS (default save, .tmp, and .bak absent)")
	await get_tree().create_timer(1.5).timeout
	await _shutdown_before_exit()

static func _runtime_smoke_paths_are_clear(base_path: String) -> bool:
	return (
		not FileAccess.file_exists(base_path)
		and not FileAccess.file_exists(base_path + ".tmp")
		and not FileAccess.file_exists(base_path + ".bak")
	)


func _runtime_smoke_check(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("ACTIVE RUN RUNTIME SMOKE FAILED: " + message)
	return false

func _shutdown_before_exit(exit_code: int = 0) -> void:
	if shutdown_in_progress:
		return
	shutdown_in_progress = true
	if audio != null and audio.has_method("shutdown_audio"):
		await audio.call("shutdown_audio")
	await get_tree().process_frame
	if runtime_smoke_active:
		print("ACTIVE_RUN_RUNTIME_SMOKE_SHUTDOWN: PASS (AudioDirector teardown completed before app quit)")
	get_tree().quit(exit_code)

func _set_centered_panel_layout(panel: Control, panel_size: Vector2, center_offset: Vector2) -> void:
	if panel == null:
		return
	panel.set_anchors_preset(Control.PRESET_CENTER)
	# Child controls can impose a minimum width larger than the requested layout
	# width. Center against the effective width so the panel does not drift right.
	var effective_size := Vector2(maxf(panel_size.x, panel.get_combined_minimum_size().x), panel_size.y)
	panel.offset_left = center_offset.x - effective_size.x * 0.5
	panel.offset_top = center_offset.y - effective_size.y * 0.5
	panel.offset_right = center_offset.x + effective_size.x * 0.5
	panel.offset_bottom = center_offset.y + effective_size.y * 0.5

func _set_left_panel_layout(panel: Control, panel_size: Vector2, left: float, top: float) -> void:
	if panel == null:
		return
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = left
	panel.offset_top = top
	panel.offset_right = left + panel_size.x
	panel.offset_bottom = top + panel_size.y

func _apply_responsive_layout() -> void:
	if menu_panel == null or game_panel == null or upgrade_panel == null or route_panel == null or run_summary_panel == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var physical_screen_size := DisplayServer.screen_get_size()
	var display_safe_rect := DisplayServer.get_display_safe_area()
	var safe_insets := SafeAreaLayout.calculate_insets(viewport_size, physical_screen_size, display_safe_rect)
	print("BLACKJACK_REQUIEM_LAYOUT viewport=%s physical_screen=%s safe_rect=%s insets=%s" % [viewport_size, physical_screen_size, display_safe_rect, safe_insets])
	print("BLACKJACK_REQUIEM_VIEWPORT root=%s visible=%s menu=%s menu_anchor_left=%.3f menu_offset_left=%.2f" % [root_ui.get_global_rect(), get_viewport().get_visible_rect(), menu_panel.get_global_rect(), menu_panel.get_anchor(SIDE_LEFT), menu_panel.get_offset(SIDE_LEFT)])
	var safe_left := safe_insets.x
	var safe_top := safe_insets.y
	var safe_right := safe_insets.z
	var safe_bottom := safe_insets.w
	var usable_width := maxf(200.0, viewport_size.x - safe_left - safe_right)
	var usable_height := maxf(280.0, viewport_size.y - safe_top - safe_bottom)
	var safe_center_offset := Vector2((safe_left - safe_right) * 0.5, (safe_top - safe_bottom) * 0.5)
	var is_landscape := viewport_size.x > viewport_size.y
	if effects_panel != null:
		var effects_rail_max_width := _effects_rail_max_width(viewport_size.x)
		var effects_rail_width := minf(effects_rail_max_width, maxf(200.0, usable_width - 32.0))
		var effects_panel_height := maxf(48.0, effects_panel.get_combined_minimum_size().y)
		effects_panel.custom_minimum_size = Vector2(effects_rail_width, effects_panel_height)
		effects_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_set_left_panel_layout(effects_panel, Vector2(effects_rail_width, effects_panel_height), safe_left + 12.0, safe_top + (82.0 if is_landscape else 96.0))
		if effects_chip_row != null and not active_effects_cache.is_empty():
			_render_effect_chips(active_effects_cache)
	# Keep the landscape lobby compact without hiding controls or disabling
	# scrolling for genuinely narrow/short displays.
	var menu_content := menu_panel.find_child("MenuContent", true, false) as VBoxContainer
	if menu_content != null:
		menu_content.add_theme_constant_override("separation", 4 if is_landscape else 8)
	var menu_style := menu_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if menu_style != null:
		menu_style.content_margin_top = 14.0 if is_landscape else 24.0
		menu_style.content_margin_bottom = 14.0 if is_landscape else 24.0
	for button_name in ["SurvivalModeButton", "DungeonRunModeButton", "ContinueRunButton"]:
		var menu_button := menu_panel.find_child(button_name, true, false) as Button
		if menu_button != null:
			menu_button.custom_minimum_size.y = 48.0 if is_landscape else 54.0
	var menu_width := minf(560.0, maxf(280.0, usable_width - 28.0))
	var menu_height := minf(680.0, maxf(360.0, usable_height - 28.0))
	if is_landscape:
		menu_width = minf(480.0, maxf(280.0, usable_width * 0.42))
		menu_height = minf(620.0, maxf(300.0, usable_height - 24.0))
		_set_left_panel_layout(menu_panel, Vector2(menu_width, menu_height), safe_left + 16.0, safe_top + 12.0)
	else:
		_set_centered_panel_layout(menu_panel, Vector2(menu_width, menu_height), safe_center_offset)
	if menu_title_label != null:
		menu_title_label.text = "BLACKJACK REQUIEM" if is_landscape else "BLACKJACK\nREQUIEM"
		_set_accessibility_font_size(menu_title_label, 21 if is_landscape else (29 if viewport_size.x < 520.0 else 36))
	if menu_subtitle_label != null:
		_set_accessibility_font_size(menu_subtitle_label, 12 if viewport_size.x < 520.0 else 14)
	# Landscape uses a condensed hierarchy while keeping every actionable control visible.
	for decorative_label in [menu_tagline_label, menu_subtitle_label, menu_divider, menu_survival_hint_label, menu_dungeon_hint_label, menu_settings_heading_label, menu_footer_label]:
		if decorative_label != null:
			decorative_label.visible = not is_landscape
	if menu_class_heading_label != null:
		menu_class_heading_label.visible = true
	if menu_descent_heading_label != null:
		menu_descent_heading_label.visible = true
	if audio_settings_panel != null:
		var settings_size := Vector2(minf(520.0, maxf(240.0, usable_width - 24.0)), minf(560.0, maxf(300.0, usable_height - 24.0)))
		_set_centered_panel_layout(audio_settings_panel, settings_size, safe_center_offset)
	if accessibility_settings_panel != null:
		var accessibility_size := Vector2(minf(520.0, maxf(240.0, usable_width - 24.0)), minf(560.0, maxf(300.0, usable_height - 24.0)))
		_set_centered_panel_layout(accessibility_settings_panel, accessibility_size, safe_center_offset)
	if class_selector != null:
		class_selector.custom_minimum_size = Vector2(maxf(200.0, menu_width - 48.0), 44.0 if is_landscape else 46.0)
	var horizontal_margin := minf(20.0, viewport_size.x * 0.02)
	var vertical_margin := 0.0 if viewport_size.x > viewport_size.y else minf(22.0, viewport_size.y * 0.025)
	game_panel.offset_left = safe_left + horizontal_margin
	game_panel.offset_right = -(safe_right + horizontal_margin)
	if hands_container != null:
		var hand_content_width: float = maxf(0.0, usable_width - (horizontal_margin * 2.0) - 24.0)
		var hand_panel_width: float = minf(1180.0, hand_content_width)
		for hand_panel in hands_container.get_children():
			var hand_control := hand_panel as Control
			if hand_control != null:
				hand_control.custom_minimum_size.x = hand_panel_width
				hand_control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	game_panel.offset_top = safe_top + vertical_margin
	game_panel.offset_bottom = -(safe_bottom + vertical_margin)
	var gameplay_panel_style := game_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if gameplay_panel_style != null:
		gameplay_panel_style.content_margin_left = 4
		gameplay_panel_style.content_margin_right = 4
		gameplay_panel_style.content_margin_top = 4
		gameplay_panel_style.content_margin_bottom = 4
	var game_scroll := game_panel.find_child("GameScroll", true, false) as ScrollContainer
	if game_scroll != null and game_scroll.get_child_count() > 0:
		var game_content := game_scroll.get_child(0) as Control
		if game_content != null:
			game_content.custom_minimum_size.x = maxf(0.0, viewport_size.x - safe_left - safe_right - horizontal_margin * 2.0 - 8.0)
	if effects_overflow_popup != null:
		var overflow_width: float = minf(520.0, maxf(240.0, usable_width - 32.0))
		var overflow_height: float = minf(360.0, maxf(220.0, usable_height - 32.0))
		_set_centered_panel_layout(effects_overflow_popup, Vector2(overflow_width, overflow_height), safe_center_offset)
	var reward_width := minf(620.0, maxf(240.0, viewport_size.x - 24.0))
	var reward_height := minf(440.0, maxf(280.0, viewport_size.y - 24.0))
	var reward_size := Vector2(minf(reward_width, usable_width - 16.0), minf(reward_height, usable_height - 16.0))
	_set_centered_panel_layout(upgrade_panel, reward_size, safe_center_offset)
	_set_centered_panel_layout(route_panel, reward_size, safe_center_offset)
	_set_centered_panel_layout(run_summary_panel, reward_size, safe_center_offset)
	print("BLACKJACK_REQUIEM_UI_BOUNDS menu=%s audio=%s accessibility=%s game=%s upgrade=%s route=%s summary=%s" % [menu_panel.get_global_rect(), audio_settings_panel.get_global_rect() if audio_settings_panel != null else Rect2(), accessibility_settings_panel.get_global_rect() if accessibility_settings_panel != null else Rect2(), game_panel.get_global_rect(), upgrade_panel.get_global_rect(), route_panel.get_global_rect(), run_summary_panel.get_global_rect()])
	for button in route_buttons:
		button.custom_minimum_size = Vector2(maxf(200.0, reward_width - 60.0), 76.0)
	for button in upgrade_buttons:
		button.custom_minimum_size = Vector2(maxf(200.0, reward_width - 60.0), 76.0)
	var compact := viewport_size.x < 520.0
	if hands_container != null:
		hands_container.vertical = true
		hands_container.add_theme_constant_override("separation", 0)
	if subtitle_label != null:
		subtitle_label.visible = not is_landscape
	if tactical_options_label != null:
		tactical_options_label.visible = not is_landscape
	if title_label != null:
		_set_accessibility_font_size(title_label, 20 if compact else 25)
	if subtitle_label != null:
		_set_accessibility_font_size(subtitle_label, 14 if compact else 16)
	if player_health_label != null:
		_set_accessibility_font_size(player_health_label, 14 if compact else 17)
	if enemy_health_label != null:
		_set_accessibility_font_size(enemy_health_label, 14 if compact else 17)
	if status_label != null:
		_set_accessibility_font_size(status_label, 13 if is_landscape else (14 if compact else 17))
	_apply_accessibility_settings()

func _build_3d_table() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.018, 0.025)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.42, 0.40)
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)

	var table := MeshInstance3D.new()
	table.name = "TableSurface"
	var table_mesh := CylinderMesh.new()
	table_mesh.top_radius = 5.8
	table_mesh.bottom_radius = 5.8
	table_mesh.height = 0.45
	table.mesh = table_mesh
	table.position = Vector3(0, -1.0, 0)
	var table_material := StandardMaterial3D.new()
	table_material.albedo_color = Color("#1B151F")
	table_material.roughness = 0.92
	table_material.metallic = 0.02
	table.material_override = table_material
	add_child(table)

	var rim := MeshInstance3D.new()
	rim.name = "TableRim"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 6.0
	rim_mesh.bottom_radius = 6.0
	rim_mesh.height = 0.12
	rim.mesh = rim_mesh
	rim.position = Vector3(0, -1.27, 0)
	var rim_material := StandardMaterial3D.new()
	rim_material.albedo_color = Color(0.42, 0.23, 0.10)
	rim_material.metallic = 0.55
	rim_material.roughness = 0.34
	rim.material_override = rim_material
	add_child(rim)
	_build_table_dressing()

	gameplay_camera = Camera3D.new()
	gameplay_camera.position = Vector3(0, 7.2, 10.8)
	gameplay_camera.rotation_degrees = Vector3(-39, 0, 0)
	gameplay_camera.current = true
	gameplay_camera.fov = default_gameplay_camera_fov
	add_child(gameplay_camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -28, 0)
	key_light.light_energy = 1.25
	key_light.shadow_enabled = true
	add_child(key_light)

	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 3.5, -2.0)
	fill.light_color = Color(0.75, 0.18, 0.12)
	fill.light_energy = 1.1
	fill.omni_range = 9.0
	add_child(fill)

	opponent_visuals = DealerOpponentScene.instantiate() as Node3D
	opponent_visuals.position = Vector3(0, -0.82, -3.85)
	opponent_visuals.scale = Vector3(0.66, 0.66, 0.66)
	opponent_home_transform = opponent_visuals.transform
	add_child(opponent_visuals)
	var initial_dealer_model_root := opponent_visuals.get("model_root") as Node3D
	if initial_dealer_model_root != null:
		# Scale the character alone; the stage rings remain grounded at their original size.
		initial_dealer_model_root.scale = Vector3.ONE * 1.20

func _add_dressing_mesh(parent: Node3D, node_name: String, mesh: Mesh, position: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = position
	instance.rotation_degrees = rotation_degrees
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_table_dressing() -> void:
	var dressing_root := Node3D.new()
	dressing_root.name = "TableDressing"
	add_child(dressing_root)

	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.56, 0.31, 0.12)
	brass.metallic = 0.78
	brass.roughness = 0.28
	var bright_gold := StandardMaterial3D.new()
	bright_gold.albedo_color = Color(0.82, 0.62, 0.29)
	bright_gold.metallic = 0.82
	bright_gold.roughness = 0.24
	var crimson := StandardMaterial3D.new()
	crimson.albedo_color = Color(0.42, 0.035, 0.07)
	crimson.metallic = 0.22
	crimson.roughness = 0.38
	var ivory := StandardMaterial3D.new()
	ivory.albedo_color = Color(0.79, 0.70, 0.53)
	ivory.roughness = 0.56

	var outer_inlay := TorusMesh.new()
	outer_inlay.inner_radius = 5.40
	outer_inlay.outer_radius = 5.47
	outer_inlay.rings = 48
	outer_inlay.ring_segments = 8
	_add_dressing_mesh(dressing_root, "OuterGoldInlay", outer_inlay, Vector3(0.0, -0.735, 0.0), bright_gold)

	var inner_inlay := TorusMesh.new()
	inner_inlay.inner_radius = 3.68
	inner_inlay.outer_radius = 3.72
	inner_inlay.rings = 48
	inner_inlay.ring_segments = 8
	_add_dressing_mesh(dressing_root, "InnerGoldInlay", inner_inlay, Vector3(0.0, -0.735, 0.0), brass)

	var central_seal := TorusMesh.new()
	central_seal.inner_radius = 0.78
	central_seal.outer_radius = 0.84
	central_seal.rings = 40
	central_seal.ring_segments = 8
	_add_dressing_mesh(dressing_root, "CentralHouseSeal", central_seal, Vector3(0.0, -0.735, 0.18), bright_gold)

	var seal_plate := CylinderMesh.new()
	seal_plate.top_radius = 0.57
	seal_plate.bottom_radius = 0.57
	seal_plate.height = 0.035
	seal_plate.radial_segments = 40
	_add_dressing_mesh(dressing_root, "SealPlate", seal_plate, Vector3(0.0, -0.748, 0.18), brass)

	var stud_mesh := SphereMesh.new()
	stud_mesh.radius = 0.065
	stud_mesh.height = 0.13
	stud_mesh.radial_segments = 12
	stud_mesh.rings = 6
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var stud_position := Vector3(cos(angle) * 5.20, -0.735, sin(angle) * 5.20)
		_add_dressing_mesh(dressing_root, "RimStud%02d" % index, stud_mesh, stud_position, bright_gold)

	var chip_materials: Array[Material] = [crimson, ivory, bright_gold]
	for stack_index in range(2):
		var stack_x := -3.25 if stack_index == 0 else 3.25
		for chip_index in range(5):
			var chip_mesh := CylinderMesh.new()
			chip_mesh.top_radius = 0.145
			chip_mesh.bottom_radius = 0.145
			chip_mesh.height = 0.045
			chip_mesh.radial_segments = 24
			var chip_position := Vector3(stack_x, -0.748 + float(chip_index) * 0.049, 1.42)
			var chip_material: Material = chip_materials[(chip_index + stack_index) % chip_materials.size()]
			_add_dressing_mesh(dressing_root, "ChipStack%d_%d" % [stack_index, chip_index], chip_mesh, chip_position, chip_material, Vector3(0.0, float(chip_index % 2) * 7.0, 0.0))

	var wax := StandardMaterial3D.new()
	wax.albedo_color = Color(0.72, 0.62, 0.47)
	wax.roughness = 0.86
	var flame := StandardMaterial3D.new()
	flame.albedo_color = Color(1.0, 0.37, 0.08)
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.18, 0.035)
	flame.emission_energy_multiplier = 1.35

	for candle_index in range(2):
		var side := -1.0 if candle_index == 0 else 1.0
		var candle_x := side * 4.22
		var candle_z := -2.35
		var base_mesh := CylinderMesh.new()
		base_mesh.top_radius = 0.18
		base_mesh.bottom_radius = 0.21
		base_mesh.height = 0.11
		base_mesh.radial_segments = 20
		_add_dressing_mesh(dressing_root, "CandleBase%d" % candle_index, base_mesh, Vector3(candle_x, -0.70, candle_z), brass)
		var wax_mesh := CylinderMesh.new()
		wax_mesh.top_radius = 0.095
		wax_mesh.bottom_radius = 0.11
		wax_mesh.height = 0.42
		wax_mesh.radial_segments = 16
		_add_dressing_mesh(dressing_root, "CandleWax%d" % candle_index, wax_mesh, Vector3(candle_x, -0.435, candle_z), wax)
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.075
		flame_mesh.height = 0.17
		flame_mesh.radial_segments = 12
		flame_mesh.rings = 6
		_add_dressing_mesh(dressing_root, "CandleFlame%d" % candle_index, flame_mesh, Vector3(candle_x, -0.14, candle_z), flame, Vector3(0.0, 0.0, side * 9.0))
		var candle_light := OmniLight3D.new()
		candle_light.name = "CandleLight%d" % candle_index
		candle_light.position = Vector3(candle_x, -0.08, candle_z)
		candle_light.light_color = Color(1.0, 0.38, 0.14)
		candle_light.light_energy = 0.48
		candle_light.omni_range = 3.4
		candle_light.shadow_enabled = false
		dressing_root.add_child(candle_light)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	root_ui = Control.new()
	root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root_ui)

	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	menu_panel.add_theme_stylebox_override("panel", _menu_panel_style())
	root_ui.add_child(menu_panel)

	var menu_scroll := ScrollContainer.new()
	menu_scroll.name = "MenuScroll"
	menu_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu_panel.add_child(menu_scroll)
	var menu_box := VBoxContainer.new()
	menu_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_box.name = "MenuContent"
	menu_box.add_theme_constant_override("separation", 5)
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_scroll.add_child(menu_box)

	menu_tagline_label = _label("A GAME OF CHANCE. A FIGHT FOR SURVIVAL.", 11, Color("#c5a46b"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_tagline_label.name = "MenuTagline"
	menu_box.add_child(menu_tagline_label)
	menu_title_label = _label("BLACKJACK\nREQUIEM", 36, Color("#f1e2c7"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	menu_title_label.add_theme_constant_override("shadow_offset_x", 0)
	menu_title_label.add_theme_constant_override("shadow_offset_y", 2)
	menu_box.add_child(menu_title_label)
	menu_subtitle_label = _label("EVERY HAND HAS A PRICE", 14, Color("#b99a72"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_box.add_child(menu_subtitle_label)
	menu_divider = HSeparator.new()
	menu_divider.name = "MenuDivider"
	menu_divider.add_theme_color_override("separator", Color("#60452f"))
	menu_box.add_child(menu_divider)
	menu_class_heading_label = _label("CHOOSE YOUR CLASS", 12, Color("#d0b88f"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_class_heading_label.name = "MenuClassHeading"
	menu_box.add_child(menu_class_heading_label)
	class_selector = OptionButton.new()
	class_selector.custom_minimum_size = Vector2(360, 44)
	class_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	class_selector.item_selected.connect(_on_class_selected)
	menu_box.add_child(class_selector)
	_refresh_class_selector()

	menu_descent_heading_label = _label("CHOOSE YOUR DESCENT", 12, Color("#d0b88f"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_descent_heading_label.name = "MenuDescentHeading"
	menu_box.add_child(menu_descent_heading_label)
	var survival := _button("SURVIVAL", 21)
	survival.name = "SurvivalModeButton"
	survival.custom_minimum_size = Vector2(130, 48)
	survival.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	survival.add_theme_color_override("font_color", Color("#f5e7ce"))
	survival.pressed.connect(func(): _start_game("survival"))
	_set_button_vertical_padding(survival, 4.0)
	menu_box.add_child(survival)
	menu_survival_hint_label = _label("Endure the table. Build your deck. Outlast the house.", 12, Color("#a99b8b"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_survival_hint_label.name = "SurvivalHint"
	menu_survival_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_box.add_child(menu_survival_hint_label)
	var dungeon := _button("DUNGEON RUN", 21)
	dungeon.name = "DungeonRunModeButton"
	dungeon.custom_minimum_size = Vector2(130, 48)
	dungeon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dungeon.add_theme_color_override("font_color", Color("#f0d8d0"))
	dungeon.add_theme_stylebox_override("normal", _panel_style(Color("#281b20"), Color("#8c5147")))
	dungeon.add_theme_stylebox_override("hover", _panel_style(Color("#3b242b"), Color("#bd7563")))
	dungeon.add_theme_stylebox_override("pressed", _panel_style(Color("#1a1216"), Color("#bd7563")))
	dungeon.pressed.connect(func(): _start_game("dungeon"))
	_set_button_vertical_padding(dungeon, 4.0)
	menu_box.add_child(dungeon)
	menu_dungeon_hint_label = _label("Descend through hostile encounters and claim your way out.", 12, Color("#a99b8b"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_dungeon_hint_label.name = "DungeonHint"
	menu_dungeon_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_box.add_child(menu_dungeon_hint_label)

	continue_button = _button("CONTINUE RUN", 17)
	continue_button.name = "ContinueRunButton"
	continue_button.custom_minimum_size = Vector2(130, 48)
	continue_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	continue_button.pressed.connect(_continue_run)
	_set_button_vertical_padding(continue_button, 4.0)
	menu_box.add_child(continue_button)
	menu_settings_heading_label = _label("SETTINGS", 11, Color("#8e7c68"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_settings_heading_label.name = "MenuSettingsHeading"
	menu_box.add_child(menu_settings_heading_label)
	var menu_utility_row := HBoxContainer.new()
	menu_utility_row.add_theme_constant_override("separation", 10)
	menu_box.add_child(menu_utility_row)
	audio_settings_button = _button("AUDIO", 14)
	audio_settings_button.custom_minimum_size = Vector2(110, 44)
	audio_settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_settings_button.pressed.connect(_show_audio_settings)
	_set_button_vertical_padding(audio_settings_button, 4.0)
	menu_utility_row.add_child(audio_settings_button)
	accessibility_settings_button = _button("ACCESSIBILITY", 14)
	accessibility_settings_button.custom_minimum_size = Vector2(110, 44)
	accessibility_settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	accessibility_settings_button.pressed.connect(_show_accessibility_settings)
	_set_button_vertical_padding(accessibility_settings_button, 4.0)
	menu_utility_row.add_child(accessibility_settings_button)
	menu_footer_label = _label("A DARK-FANTASY BLACKJACK ROGUELIKE", 10, Color("#786b5e"), HORIZONTAL_ALIGNMENT_CENTER)
	menu_footer_label.name = "MenuFooter"
	menu_box.add_child(menu_footer_label)
	audio_settings_panel = PanelContainer.new()
	audio_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	audio_settings_panel.size = Vector2(520, 560)
	audio_settings_panel.position = Vector2(-260, -280)
	audio_settings_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.025, 0.03, 0.98), Color(0.55, 0.34, 0.16)))
	audio_settings_panel.visible = false
	root_ui.add_child(audio_settings_panel)
	var audio_scroll := ScrollContainer.new()
	audio_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	audio_settings_panel.add_child(audio_scroll)
	var audio_box := VBoxContainer.new()
	audio_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_box.add_theme_constant_override("separation", 12)
	audio_scroll.add_child(audio_box)
	audio_box.add_child(_label("AUDIO SETTINGS", 26, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER))
	audio_box.add_child(_label("Adjust the sound mix. Changes are saved automatically.", 13, Color(0.72, 0.66, 0.59), HORIZONTAL_ALIGNMENT_CENTER))
	var audio_state: Dictionary = audio.call("get_settings")
	music_enabled_toggle = _audio_toggle(audio_box, "BACKGROUND MUSIC", bool(audio_state.get("music_enabled", true)), Callable(audio, "set_music_enabled"))
	music_volume_slider = _audio_slider(audio_box, "MUSIC VOLUME", float(audio_state.get("music_volume", 0.48)), Callable(audio, "set_music_volume"))
	sfx_enabled_toggle = _audio_toggle(audio_box, "SOUND EFFECTS", bool(audio_state.get("sfx_enabled", true)), Callable(audio, "set_sfx_enabled"))
	sfx_volume_slider = _audio_slider(audio_box, "EFFECTS VOLUME", float(audio_state.get("sfx_volume", 0.78)), Callable(audio, "set_sfx_volume"))
	ambience_enabled_toggle = _audio_toggle(audio_box, "AMBIENCE", bool(audio_state.get("ambience_enabled", true)), Callable(audio, "set_ambience_enabled"))
	ambience_volume_slider = _audio_slider(audio_box, "AMBIENCE VOLUME", float(audio_state.get("ambience_volume", 0.28)), Callable(audio, "set_ambience_volume"))
	var close_audio := _button("BACK TO MENU", 16)
	close_audio.pressed.connect(_close_audio_settings)
	audio_box.add_child(close_audio)

	accessibility_settings_panel = PanelContainer.new()
	accessibility_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	accessibility_settings_panel.size = Vector2(520, 560)
	accessibility_settings_panel.position = Vector2(-260, -280)
	accessibility_settings_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.025, 0.03, 0.98), Color(0.55, 0.34, 0.16)))
	accessibility_settings_panel.visible = false
	root_ui.add_child(accessibility_settings_panel)
	var accessibility_scroll := ScrollContainer.new()
	accessibility_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	accessibility_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	accessibility_settings_panel.add_child(accessibility_scroll)
	var accessibility_box := VBoxContainer.new()
	accessibility_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	accessibility_box.add_theme_constant_override("separation", 14)
	accessibility_scroll.add_child(accessibility_box)
	accessibility_box.add_child(_label("ACCESSIBILITY", 26, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER))
	accessibility_box.add_child(_label("Changes save automatically and apply immediately.", 13, Color(0.72, 0.66, 0.59), HORIZONTAL_ALIGNMENT_CENTER))
	var reduced_motion_toggle := _audio_toggle(accessibility_box, "REDUCED MOTION", bool(accessibility_state.get("reduced_motion", false)), Callable(self, "_set_accessibility_toggle").bind("reduced_motion"))
	reduced_motion_toggle.name = "ReducedMotionToggle"
	var high_contrast_toggle := _audio_toggle(accessibility_box, "HIGH CONTRAST", bool(accessibility_state.get("high_contrast", false)), Callable(self, "_set_accessibility_toggle").bind("high_contrast"))
	high_contrast_toggle.name = "HighContrastToggle"
	var vibration_toggle := _audio_toggle(accessibility_box, "HAPTIC FEEDBACK", bool(accessibility_state.get("vibration_enabled", true)), Callable(self, "_set_accessibility_toggle").bind("vibration_enabled"))
	vibration_toggle.name = "VibrationToggle"
	var scale_label := _label("TEXT SIZE", 13, Color(0.78, 0.72, 0.64))
	accessibility_box.add_child(scale_label)
	var text_scale_selector := OptionButton.new()
	text_scale_selector.name = "TextScaleSelector"
	text_scale_selector.add_item("100% — Standard", 100)
	text_scale_selector.add_item("115% — Large", 115)
	text_scale_selector.add_item("130% — Extra Large", 130)
	var current_scale := float(accessibility_state.get("text_scale", 1.0))
	text_scale_selector.select(2 if current_scale >= 1.22 else (1 if current_scale >= 1.07 else 0))
	text_scale_selector.item_selected.connect(_set_accessibility_text_scale)
	accessibility_box.add_child(text_scale_selector)
	var close_accessibility := _button("BACK TO MENU", 16)
	close_accessibility.pressed.connect(_close_accessibility_settings)
	accessibility_box.add_child(close_accessibility)

	game_panel = PanelContainer.new()
	game_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_panel.offset_left = 28
	game_panel.offset_top = 22
	game_panel.offset_right = -28
	game_panel.offset_bottom = -22
	var gameplay_panel_style := _panel_style(Color(0.025, 0.022, 0.025, 0.08), Color(0.34, 0.25, 0.17))
	gameplay_panel_style.content_margin_left = 4
	gameplay_panel_style.content_margin_right = 4
	gameplay_panel_style.content_margin_top = 4
	gameplay_panel_style.content_margin_bottom = 4
	game_panel.add_theme_stylebox_override("panel", gameplay_panel_style)
	root_ui.add_child(game_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 1)
	var game_scroll := ScrollContainer.new()
	game_scroll.name = "GameScroll"
	game_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	game_panel.add_child(game_scroll)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_scroll.add_child(content)
	var top := HBoxContainer.new()
	content.add_child(top)
	title_label = _label("BLACKJACK REQUIEM", 25, Color(0.91, 0.76, 0.52))
	top.add_child(title_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	mode_label = _label("SURVIVAL", 15, Color(0.72, 0.66, 0.59))
	top.add_child(mode_label)
	var exit_button := _button("MENU", 14)
	exit_button.pressed.connect(_show_menu)
	_set_button_vertical_padding(exit_button, 4.0)
	top.add_child(exit_button)

	subtitle_label = _label("THE HOUSE ALWAYS WATCHES", 16, Color(0.78, 0.42, 0.31), HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(subtitle_label)
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_BEGIN
	stats.add_theme_constant_override("separation", 0)
	content.add_child(stats)
	player_health_label = _label("YOU  ♥ 20", 17, Color(0.80, 0.85, 0.75))
	stats.add_child(player_health_label)
	enemy_health_label = _label("OPPONENT  ♥ 12", 17, Color(0.88, 0.55, 0.48))
	enemy_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stats.add_child(enemy_health_label)
	effects_panel = PanelContainer.new()
	effects_panel.name = "EffectsPanel"
	effects_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	effects_panel.custom_minimum_size.x = EFFECTS_RAIL_MAX_WIDTH
	effects_panel.custom_minimum_size.y = 34
	var effects_panel_style := StyleBoxFlat.new()
	effects_panel_style.bg_color = Color(0.035, 0.028, 0.045, 0.44)
	effects_panel_style.border_color = Color(0.42, 0.31, 0.18, 0.34)
	effects_panel_style.set_border_width_all(1)
	effects_panel_style.set_corner_radius_all(7)
	effects_panel_style.content_margin_left = 8
	effects_panel_style.content_margin_right = 8
	effects_panel_style.content_margin_top = 4
	effects_panel_style.content_margin_bottom = 4
	effects_panel.add_theme_stylebox_override("panel", effects_panel_style)
	var effects_layout := HBoxContainer.new()
	effects_layout.add_theme_constant_override("separation", 8)
	effects_panel.add_child(effects_layout)
	effects_label = _label("EFFECTS", 11, Color("#C8A050"))
	effects_label.name = "EffectsLabel"
	effects_label.custom_minimum_size.x = 62
	effects_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	effects_layout.add_child(effects_label)
	effects_chip_row = HFlowContainer.new()
	effects_chip_row.name = "EffectsChipRow"
	effects_chip_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effects_chip_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	effects_chip_row.custom_minimum_size.y = 24
	effects_chip_row.add_theme_constant_override("h_separation", EFFECT_CHIP_GAP)
	effects_chip_row.add_theme_constant_override("v_separation", 3)
	effects_layout.add_child(effects_chip_row)
	effects_overflow_button = _button("MORE", 11)
	effects_overflow_button.name = "EffectsOverflowButton"
	effects_overflow_button.custom_minimum_size = Vector2(EFFECT_MORE_BUTTON_WIDTH, 48)
	effects_overflow_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	effects_overflow_button.add_theme_stylebox_override("normal", _effect_button_style(Color("#211A26"), Color("#8B6A3D")))
	effects_overflow_button.add_theme_stylebox_override("hover", _effect_button_style(Color("#332438"), Color("#C8A050")))
	effects_overflow_button.add_theme_stylebox_override("pressed", _effect_button_style(Color("#151014"), Color("#C8A050")))
	effects_overflow_button.tooltip_text = "View all active effects"
	effects_overflow_button.visible = false
	effects_overflow_button.pressed.connect(_show_effect_overflow)
	_set_button_vertical_padding(effects_overflow_button, 4.0)
	effects_layout.add_child(effects_overflow_button)
	# Bounded HUD overlay: long effect lists must not increase hand/action flow height.
	root_ui.add_child(effects_panel)

	effects_overflow_popup = PanelContainer.new()
	effects_overflow_popup.name = "EffectsOverflowPopup"
	effects_overflow_popup.set_anchors_preset(Control.PRESET_CENTER)
	effects_overflow_popup.size = Vector2(460, 320)
	effects_overflow_popup.position = Vector2(-230, -160)
	effects_overflow_popup.visible = false
	effects_overflow_popup.z_index = 100
	effects_overflow_popup.mouse_filter = Control.MOUSE_FILTER_STOP
	var overflow_style := StyleBoxFlat.new()
	overflow_style.bg_color = Color(0.035, 0.025, 0.04, 0.98)
	overflow_style.border_color = Color("#87633C")
	overflow_style.set_border_width_all(2)
	overflow_style.set_corner_radius_all(12)
	overflow_style.content_margin_left = 12
	overflow_style.content_margin_right = 12
	overflow_style.content_margin_top = 10
	overflow_style.content_margin_bottom = 10
	effects_overflow_popup.add_theme_stylebox_override("panel", overflow_style)
	var overflow_content := VBoxContainer.new()
	overflow_content.add_theme_constant_override("separation", 8)
	effects_overflow_popup.add_child(overflow_content)
	var overflow_header := HBoxContainer.new()
	overflow_header.add_theme_constant_override("separation", 8)
	overflow_content.add_child(overflow_header)
	var overflow_title := _label("ACTIVE EFFECTS", 14, Color("#C8A050"))
	overflow_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overflow_header.add_child(overflow_title)
	effects_overflow_close_button = _button("CLOSE", 12)
	effects_overflow_close_button.name = "EffectsOverflowCloseButton"
	effects_overflow_close_button.custom_minimum_size = Vector2(92, 48)
	effects_overflow_close_button.add_theme_stylebox_override("normal", _effect_button_style(Color("#211A26"), Color("#8B6A3D")))
	effects_overflow_close_button.add_theme_stylebox_override("hover", _effect_button_style(Color("#332438"), Color("#C8A050")))
	effects_overflow_close_button.add_theme_stylebox_override("pressed", _effect_button_style(Color("#151014"), Color("#C8A050")))
	effects_overflow_close_button.pressed.connect(_hide_effect_overflow)
	overflow_header.add_child(effects_overflow_close_button)
	var overflow_scroll := ScrollContainer.new()
	overflow_scroll.name = "EffectsOverflowScroll"
	overflow_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overflow_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	overflow_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	overflow_content.add_child(overflow_scroll)
	effects_overflow_list = VBoxContainer.new()
	effects_overflow_list.name = "EffectsOverflowList"
	effects_overflow_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effects_overflow_list.add_theme_constant_override("separation", 6)
	overflow_scroll.add_child(effects_overflow_list)
	root_ui.add_child(effects_overflow_popup)


	var opponent_stage_spacer := Control.new()
	opponent_stage_spacer.name = "OpponentStageSpacer"
	opponent_stage_spacer.custom_minimum_size.y = 64.0
	opponent_stage_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(opponent_stage_spacer)

	hands_container = BoxContainer.new()
	var viewport_size := get_viewport().get_visible_rect().size
	hands_container.vertical = true
	hands_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hands_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hands_container.add_theme_constant_override("separation", 8)
	content.add_child(hands_container)
	var dealer_box := _hand_box("OPPONENT")
	hands_container.add_child(dealer_box)
	dealer_cards_label = dealer_box.get_node("Content/Identity/Cards") as Label
	dealer_card_visuals = dealer_box.get_node("Content/Visuals") as HFlowContainer
	dealer_score_label = dealer_box.get_node("Content/Score") as Label
	var player_box := _hand_box("YOUR HAND")
	hands_container.add_child(player_box)
	player_cards_label = player_box.get_node("Content/Identity/Cards") as Label
	player_card_visuals = player_box.get_node("Content/Visuals") as HFlowContainer
	player_score_label = player_box.get_node("Content/Score") as Label

	status_label = _label("Choose your action.", 17, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(status_label)
	insurance_controls = HBoxContainer.new()
	insurance_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	insurance_controls.add_theme_constant_override("separation", 12)
	insurance_button = _button("TAKE INSURANCE (1 HP)", 14)
	insurance_button.pressed.connect(_take_insurance)
	insurance_controls.add_child(insurance_button)
	decline_insurance_button = _button("DECLINE", 14)
	decline_insurance_button.pressed.connect(_decline_insurance)
	insurance_controls.add_child(decline_insurance_button)
	insurance_controls.visible = false
	content.add_child(insurance_controls)
	var controls := VBoxContainer.new()
	controls.name = "ActionControls"
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 4)
	content.add_child(controls)

	var primary_controls := HBoxContainer.new()
	primary_controls.name = "PrimaryActions"
	primary_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	primary_controls.add_theme_constant_override("separation", 12)
	controls.add_child(primary_controls)
	hit_button = _button("HIT", 18)
	hit_button.custom_minimum_size = Vector2(170, 64)
	_set_button_palette(hit_button, "#173c31", "#245744", "#67977b")
	hit_button.pressed.connect(_hit)
	_set_button_vertical_padding(hit_button, 4.0)
	primary_controls.add_child(hit_button)
	stand_button = _button("STAND", 18)
	stand_button.custom_minimum_size = Vector2(170, 64)
	_set_button_palette(stand_button, "#59451f", "#80652e", "#b3914c")
	stand_button.pressed.connect(_stand)
	_set_button_vertical_padding(stand_button, 4.0)
	primary_controls.add_child(stand_button)
	double_button = _button("DOUBLE", 18)
	double_button.custom_minimum_size = Vector2(170, 64)
	_set_button_palette(double_button, "#4b3024", "#70452f", "#a97850")
	double_button.pressed.connect(_double_down)
	_set_button_vertical_padding(double_button, 4.0)
	primary_controls.add_child(double_button)

	tactical_options_label = _label("TACTICAL OPTIONS", 11, Color(0.66, 0.58, 0.45), HORIZONTAL_ALIGNMENT_CENTER)
	tactical_options_label.name = "TacticalOptionsHeading"
	controls.add_child(tactical_options_label)
	var secondary_controls := HFlowContainer.new()
	secondary_controls.name = "SecondaryActions"
	secondary_controls.alignment = FlowContainer.ALIGNMENT_CENTER
	secondary_controls.add_theme_constant_override("h_separation", 8)
	secondary_controls.add_theme_constant_override("v_separation", 6)
	secondary_controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(secondary_controls)
	split_button = _button("SPLIT", 14)
	split_button.custom_minimum_size = Vector2(110, 48)
	split_button.pressed.connect(_split_hand)
	_set_button_vertical_padding(split_button, 4.0)
	secondary_controls.add_child(split_button)
	surrender_button = _button("SURRENDER", 14)
	surrender_button.custom_minimum_size = Vector2(130, 48)
	_set_button_palette(surrender_button, "#431f29", "#652d3b", "#995263")
	surrender_button.pressed.connect(_surrender)
	_set_button_vertical_padding(surrender_button, 4.0)
	secondary_controls.add_child(surrender_button)
	class_ability_button = _button("CLASS ABILITY", 13)
	class_ability_button.custom_minimum_size = Vector2(155, 48)
	class_ability_button.pressed.connect(_use_class_ability)
	_set_button_vertical_padding(class_ability_button, 4.0)
	secondary_controls.add_child(class_ability_button)
	trump_button = _button("TRUMP: SECOND CHANCE", 13)
	trump_button.custom_minimum_size = Vector2(185, 48)
	trump_button.pressed.connect(_use_trump)
	_set_button_vertical_padding(trump_button, 4.0)
	secondary_controls.add_child(trump_button)
	trump_cycle_button = _button("NEXT TRUMP", 13)
	trump_cycle_button.custom_minimum_size = Vector2(120, 48)
	trump_cycle_button.pressed.connect(_cycle_trump_card)
	_set_button_vertical_padding(trump_cycle_button, 4.0)
	secondary_controls.add_child(trump_cycle_button)
	next_button = _button("NEXT HAND", 14)
	next_button.custom_minimum_size = Vector2(140, 48)
	next_button.pressed.connect(_next_hand)
	_set_button_vertical_padding(next_button, 4.0)
	secondary_controls.add_child(next_button)

	upgrade_panel = PanelContainer.new()
	upgrade_panel.set_anchors_preset(Control.PRESET_CENTER)
	upgrade_panel.position = Vector2(-310, -220)
	upgrade_panel.size = Vector2(620, 440)
	upgrade_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.025, 0.03, 0.98), Color(0.78, 0.55, 0.25)))
	var reward_box := VBoxContainer.new()
	reward_box.add_theme_constant_override("separation", 12)
	reward_box.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_box.add_child(_label("CLAIM YOUR SPOILS", 27, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER))
	reward_box.add_child(_label("Choose one upgrade. Its effect lasts for this run.", 15, Color(0.78, 0.72, 0.64), HORIZONTAL_ALIGNMENT_CENTER))
	for index in range(3):
		var choice_button := _button("RUN UPGRADE", 15)
		choice_button.custom_minimum_size = Vector2(560, 76)
		choice_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice_button.pressed.connect(_on_upgrade_reward_button_pressed.bind(index))
		reward_box.add_child(choice_button)
		upgrade_buttons.append(choice_button)
	upgrade_panel.add_child(reward_box)
	upgrade_panel.visible = false
	root_ui.add_child(upgrade_panel)

	route_panel = PanelContainer.new()
	route_panel.set_anchors_preset(Control.PRESET_CENTER)
	route_panel.position = Vector2(-310, -220)
	route_panel.size = Vector2(620, 440)
	route_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.025, 0.03, 0.98), Color(0.58, 0.28, 0.24)))
	var route_box := VBoxContainer.new()
	route_box.add_theme_constant_override("separation", 12)
	route_box.alignment = BoxContainer.ALIGNMENT_CENTER
	route_box.add_child(_label("CHOOSE YOUR DESCENT", 27, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER))
	route_box.add_child(_label("Every path changes the next encounter.", 15, Color(0.78, 0.72, 0.64), HORIZONTAL_ALIGNMENT_CENTER))
	for route_id in DungeonRouteSystem.route_ids():
		var route := DungeonRouteSystem.get_route(route_id)
		var route_button := _button(str(route.get("name", route_id)), 15)
		route_button.custom_minimum_size = Vector2(560, 76)
		route_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		route_button.text = "%s\n%s" % [str(route.get("name", route_id)), str(route.get("description", ""))]
		route_button.pressed.connect(_on_route_selected.bind(route_id))
		route_box.add_child(route_button)
		route_buttons.append(route_button)
	route_panel.add_child(route_box)
	route_panel.visible = false
	root_ui.add_child(route_panel)

	run_summary_panel = PanelContainer.new()
	run_summary_panel.set_anchors_preset(Control.PRESET_CENTER)
	run_summary_panel.position = Vector2(-310, -220)
	run_summary_panel.size = Vector2(620, 440)
	run_summary_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.025, 0.03, 0.99), Color(0.78, 0.55, 0.25)))
	var summary_box := VBoxContainer.new()
	summary_box.add_theme_constant_override("separation", 18)
	summary_box.alignment = BoxContainer.ALIGNMENT_CENTER
	run_summary_title = _label("RUN COMPLETE", 29, Color(0.91, 0.76, 0.52), HORIZONTAL_ALIGNMENT_CENTER)
	summary_box.add_child(run_summary_title)
	run_summary_body = _label("", 17, Color(0.86, 0.83, 0.78), HORIZONTAL_ALIGNMENT_CENTER)
	run_summary_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	run_summary_body.custom_minimum_size = Vector2(0, 190)
	summary_box.add_child(run_summary_body)
	var summary_return := _button("RETURN TO MENU", 17)
	summary_return.pressed.connect(_show_menu)
	summary_box.add_child(summary_return)
	run_summary_panel.add_child(summary_box)
	run_summary_panel.visible = false
	root_ui.add_child(run_summary_panel)

func _hand_box(heading: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.custom_minimum_size = Vector2(1180, 126)
	panel.add_theme_stylebox_override("panel", _hand_panel_style())
	var row := HBoxContainer.new()
	row.name = "Content"
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	var identity := VBoxContainer.new()
	identity.name = "Identity"
	identity.custom_minimum_size.x = 130
	identity.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	identity.add_theme_constant_override("separation", 2)
	identity.add_child(_label(heading, 12, Color("#c7a66f"), HORIZONTAL_ALIGNMENT_LEFT))
	var cards := _label("—", 11, Color(0.78, 0.74, 0.66), HORIZONTAL_ALIGNMENT_LEFT)
	cards.name = "Cards"
	cards.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	identity.add_child(cards)
	row.add_child(identity)
	var visuals := HFlowContainer.new()
	visuals.name = "Visuals"
	visuals.alignment = FlowContainer.ALIGNMENT_CENTER
	visuals.add_theme_constant_override("h_separation", 8)
	visuals.add_theme_constant_override("v_separation", 5)
	visuals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(visuals)
	var score := _label("TOTAL  —", 18, Color("#f0e2c9"), HORIZONTAL_ALIGNMENT_RIGHT)
	score.name = "Score"
	score.custom_minimum_size.x = 130
	score.size_flags_horizontal = Control.SIZE_SHRINK_END
	row.add_child(score)
	return panel


func _label(value: String, font_size: int, color: Color, alignment: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _button(value: String, font_size: int) -> Button:
	var button := Button.new()
	button.pressed.connect(_trigger_haptic_feedback)
	button.text = value
	button.custom_minimum_size = Vector2(130, 48)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.94, 0.87, 0.74))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.16, 0.095, 0.07), Color(0.52, 0.33, 0.16)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.27, 0.14, 0.09), Color(0.78, 0.55, 0.25)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.08, 0.06, 0.05), Color(0.78, 0.55, 0.25)))
	return button

func _hand_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.075, 0.060, 0.12)
	style.border_color = Color(0.46, 0.36, 0.22, 0.46)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	return style

func _set_button_palette(button: Button, normal_color: String, hover_color: String, border_color: String) -> void:
	button.add_theme_stylebox_override("normal", _panel_style(Color(normal_color), Color(border_color)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(hover_color), Color(border_color)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#151014"), Color(border_color)))
	_set_button_vertical_padding(button, 4.0)

func _set_button_vertical_padding(button: Button, padding: float) -> void:
	if button == null:
		return
	for state in ["normal", "hover", "pressed"]:
		var base_style := button.get_theme_stylebox(state) as StyleBoxFlat
		if base_style == null:
			continue
		var compact_style := base_style.duplicate() as StyleBoxFlat
		compact_style.content_margin_top = padding
		compact_style.content_margin_bottom = padding
		button.add_theme_stylebox_override(state, compact_style)

func _menu_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.027, 0.035, 0.97)
	style.border_color = Color("#87633c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
	style.shadow_size = 18
	style.shadow_offset = Vector2(0, 7)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	return style

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _show_audio_settings() -> void:
	menu_panel.visible = false
	audio_settings_panel.visible = true

func _close_audio_settings() -> void:
	audio_settings_panel.visible = false
	menu_panel.visible = true

func _show_accessibility_settings() -> void:
	menu_panel.visible = false
	accessibility_settings_panel.visible = true

func _close_accessibility_settings() -> void:
	accessibility_settings_panel.visible = false
	menu_panel.visible = true

func _set_accessibility_toggle(enabled: bool, setting: String) -> void:
	accessibility_state[setting] = enabled
	accessibility_state = AccessibilityStore.normalize(accessibility_state)
	AccessibilityStore.save_settings(accessibility_state)
	_apply_accessibility_settings()

func _set_accessibility_text_scale(index: int) -> void:
	var scales := [1.0, 1.15, 1.3]
	if index < 0 or index >= scales.size():
		return
	accessibility_state["text_scale"] = scales[index]
	accessibility_state = AccessibilityStore.normalize(accessibility_state)
	AccessibilityStore.save_settings(accessibility_state)
	_apply_accessibility_settings()

func _reduced_motion_enabled() -> bool:
	return bool(accessibility_state.get("reduced_motion", false))

func _apply_accessibility_settings() -> void:
	if root_ui == null:
		return
	_apply_accessibility_control(root_ui)

func _set_accessibility_font_size(control: Control, base_size: int) -> void:
	if control == null:
		return
	control.set_meta("accessibility_base_font_size", base_size)
	var scale := float(accessibility_state.get("text_scale", 1.0))
	control.add_theme_font_size_override("font_size", maxi(8, roundi(float(base_size) * scale)))

func _apply_accessibility_control(control: Control) -> void:
	if control.has_theme_font_size_override("font_size"):
		if not control.has_meta("accessibility_base_font_size"):
			control.set_meta("accessibility_base_font_size", control.get_theme_font_size("font_size"))
		var base_size := int(control.get_meta("accessibility_base_font_size"))
		var scale := float(accessibility_state.get("text_scale", 1.0))
		control.add_theme_font_size_override("font_size", maxi(8, roundi(float(base_size) * scale)))

	var high_contrast := bool(accessibility_state.get("high_contrast", false))
	if control is Label or control is Button:
		if not control.has_meta("accessibility_original_font_color"):
			control.set_meta("accessibility_original_font_color", control.get_theme_color("font_color"))
		var original_font_color: Color = control.get_meta("accessibility_original_font_color")
		control.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88) if high_contrast else original_font_color)

	if control is PanelContainer:
		if not control.has_meta("accessibility_original_panel_style"):
			control.set_meta("accessibility_original_panel_style", control.get_theme_stylebox("panel"))
		var original_panel_style := control.get_meta("accessibility_original_panel_style") as StyleBox
		if high_contrast and original_panel_style is StyleBoxFlat:
			var contrast_style := (original_panel_style as StyleBoxFlat).duplicate() as StyleBoxFlat
			contrast_style.set_border_width_all(2)
			contrast_style.border_color = Color(0.95, 0.78, 0.42)
			control.add_theme_stylebox_override("panel", contrast_style)
		else:
			control.add_theme_stylebox_override("panel", original_panel_style)

	for child in control.get_children():
		if child is Control:
			_apply_accessibility_control(child)

func _trigger_haptic_feedback() -> void:
	if not bool(accessibility_state.get("vibration_enabled", true)) or not OS.has_feature("mobile"):
		return
	Input.vibrate_handheld(24)

func _audio_toggle(parent: VBoxContainer, title: String, enabled: bool, callback: Callable) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.text = title
	toggle.button_pressed = enabled
	toggle.add_theme_color_override("font_color", Color(0.86, 0.83, 0.78))
	toggle.toggled.connect(callback)
	parent.add_child(toggle)
	return toggle

func _audio_slider(parent: VBoxContainer, title: String, value: float, callback: Callable) -> HSlider:
	var label := _label(title, 13, Color(0.78, 0.72, 0.64))
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = value
	slider.custom_minimum_size = Vector2(180, 30)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(callback)
	parent.add_child(slider)
	return slider

func _show_menu() -> void:
	_hide_effect_overflow()
	if audio_settings_panel != null:
		audio_settings_panel.visible = false
	if accessibility_settings_panel != null:
		accessibility_settings_panel.visible = false
	audio.call("set_music_state", "menu")
	game_active = false
	progression_state = ProgressionStore.load_state()
	_refresh_class_selector()
	menu_panel.visible = true
	game_panel.visible = false
	if effects_panel != null:
		effects_panel.visible = false
	upgrade_panel.visible = false
	run_summary_panel.visible = false
	route_panel.visible = false
	if continue_button != null:
		continue_button.visible = ActiveRunStore.has_valid_run()

func _active_run_snapshot() -> Dictionary:
	return {
		"mode": mode, "encounter_index": encounter_index,
		"player_health": player_health, "max_player_health": max_player_health, "enemy_health": enemy_health, "enemy_max_health": enemy_max_health,
		"deck": deck.duplicate(true), "player_hand": player_hand.duplicate(true), "dealer_hand": dealer_hand.duplicate(true),
		"round_finished": round_finished, "selected_class_id": selected_class_id,
		"second_chance_used": second_chance_used, "used_trump_cards": used_trump_cards.duplicate(),
		"shield": shield, "next_damage_bonus": next_damage_bonus, "selected_trump_index": selected_trump_index,
		"double_active": double_active, "split_hands": split_hands.duplicate(true), "split_double_flags": split_double_flags.duplicate(),
		"split_hand_index": split_hand_index, "split_count": split_count, "split_active": split_active,
		"player_actions_taken": player_actions_taken, "class_ability_used": class_ability_used, "rogue_passive_used": rogue_passive_used,
		"run_damage_bonus": run_damage_bonus, "owned_builds": owned_builds.duplicate(),
		"reward_choices": reward_choices.duplicate(), "reward_pending": reward_pending,
		"insurance_offer": insurance_offer, "insurance_taken": insurance_taken, "insurance_decided": insurance_decided,
		"status_message": status_message,
		"route_pending": route_pending,
		"next_encounter_health_bonus": next_encounter_health_bonus,
		"run_hands_won": run_hands_won,
		"run_hands_lost": run_hands_lost,
		"run_hands_pushed": run_hands_pushed,
		"run_encounters_cleared": run_encounters_cleared
	}

func _save_active_run() -> void:
	if not game_active or player_health <= 0:
		ActiveRunStore.delete_run()
		return
	var snapshot := _active_run_snapshot()
	if ActiveRunStore.validate_snapshot(snapshot):
		ActiveRunStore.save_run(snapshot)

func _continue_run() -> void:
	var result := ActiveRunStore.load_run()
	if not bool(result.get("valid", false)):
		ActiveRunStore.delete_run()
		continue_button.visible = false
		status_message = "The saved run could not be restored. Start a new run."
		return
	var snapshot: Dictionary = result.snapshot
	mode = str(snapshot.mode)
	encounter_index = int(snapshot.encounter_index)
	player_health = int(snapshot.player_health)
	max_player_health = int(snapshot.max_player_health)
	enemy_health = int(snapshot.enemy_health)
	enemy_max_health = int(snapshot.get("enemy_max_health", maxi(1, enemy_health)))
	var restored_encounter := _get_encounter_for_index(mode, encounter_index)
	var restored_music_state := "boss" if str(restored_encounter.get("name", "")) == "THE REAPER" and enemy_health > 0 else mode
	audio.call("set_music_state", restored_music_state)
	deck = snapshot.deck.duplicate(true)
	player_hand = snapshot.player_hand.duplicate(true)
	dealer_hand = snapshot.dealer_hand.duplicate(true)
	round_finished = bool(snapshot.get("round_finished", false))
	selected_class_id = str(snapshot.selected_class_id)
	second_chance_used = bool(snapshot.get("second_chance_used", false))
	used_trump_cards = snapshot.get("used_trump_cards", []).duplicate()
	shield = int(snapshot.get("shield", 0))
	next_damage_bonus = int(snapshot.get("next_damage_bonus", 0))
	selected_trump_index = clampi(int(snapshot.get("selected_trump_index", 0)), 0, trump_card_ids.size() - 1)
	double_active = bool(snapshot.get("double_active", false))
	split_hands = snapshot.get("split_hands", []).duplicate(true)
	split_double_flags = snapshot.get("split_double_flags", []).duplicate()
	split_hand_index = int(snapshot.get("split_hand_index", 0))
	split_count = int(snapshot.get("split_count", 0))
	split_active = bool(snapshot.get("split_active", false))
	player_actions_taken = int(snapshot.get("player_actions_taken", 0))
	class_ability_used = bool(snapshot.get("class_ability_used", false))
	rogue_passive_used = bool(snapshot.get("rogue_passive_used", false))
	run_damage_bonus = int(snapshot.get("run_damage_bonus", 0))
	owned_builds.clear()
	for build_id in snapshot.get("owned_builds", []):
		owned_builds.append(str(build_id))
	reward_choices.clear()
	for reward_id in snapshot.get("reward_choices", []):
		reward_choices.append(str(reward_id))
	reward_pending = bool(snapshot.get("reward_pending", false))
	route_pending = bool(snapshot.get("route_pending", false))
	next_encounter_health_bonus = int(snapshot.get("next_encounter_health_bonus", 0))
	_set_encounter_ambience(not round_finished and not reward_pending and not route_pending)
	run_hands_won = int(snapshot.get("run_hands_won", 0))
	run_hands_lost = int(snapshot.get("run_hands_lost", 0))
	run_hands_pushed = int(snapshot.get("run_hands_pushed", 0))
	run_encounters_cleared = int(snapshot.get("run_encounters_cleared", 0))
	insurance_offer = bool(snapshot.get("insurance_offer", false))
	insurance_taken = bool(snapshot.get("insurance_taken", false))
	insurance_decided = bool(snapshot.get("insurance_decided", false))
	status_message = str(snapshot.get("status_message", "RUN RESTORED."))
	game_active = true
	menu_panel.visible = false
	game_panel.visible = true
	if effects_panel != null:
		effects_panel.visible = true
	mode_label.text = "SURVIVAL" if mode == "survival" else "DUNGEON RUN"
	_update_ui()
	if reward_pending:
		_show_saved_upgrade_reward()
	elif route_pending:
		_show_route_choices()
	elif round_finished:
		_set_action_buttons(false)
		next_button.text = "NEXT ENCOUNTER" if enemy_health <= 0 else "NEXT HAND"
		next_button.visible = player_health > 0
	else:
		_set_action_buttons(true)

func _show_saved_upgrade_reward() -> void:
	for index in range(upgrade_buttons.size()):
		if index >= reward_choices.size():
			upgrade_buttons[index].visible = false
			continue
		var upgrade_id := reward_choices[index]
		var definition := BuildSystem.get_upgrade(upgrade_id)
		upgrade_buttons[index].text = "%s\\n%s" % [str(definition.get("name", upgrade_id)), str(definition.get("description", ""))]
		upgrade_buttons[index].visible = true
	upgrade_panel.visible = true
	_set_action_buttons(false)
	next_button.visible = false

func _show_route_choices() -> void:
	if route_panel == null:
		return
	upgrade_panel.visible = false
	route_panel.visible = true
	_set_action_buttons(false)
	next_button.visible = false

func _on_route_selected(route_id: String) -> void:
	if not route_pending or not DungeonRouteSystem.is_valid_route(route_id):
		return
	route_pending = false
	route_panel.visible = false
	audio.route()
	match route_id:
		"sanctuary":
			var healed := mini(4, max_player_health - player_health)
			player_health += healed
			status_message = "SANCTUARY: RESTORED %d HEALTH." % healed
			if healed > 0:
				_pulse_combat_label(player_health_label, Color(0.35, 1.0, 0.58))
				audio.heal()
		"treasure":
			shield += 4
			status_message = "TREASURE VAULT: GAINED 4 SHIELD."
			_pulse_combat_label(effects_panel, Color(0.38, 0.72, 1.0))
			audio.shield()
		"elite":
			next_encounter_health_bonus = 4
			run_damage_bonus += 2
			status_message = "ELITE TABLE: NEXT OPPONENT GAINS 4 HEALTH. YOUR WINS DEAL +2 DAMAGE THIS RUN."
	_update_ui()
	_set_action_buttons(false)
	next_button.text = "ENTER NEXT ROOM"
	next_button.visible = true
	_save_active_run()

func _compact_class_icon(source: Texture2D) -> Texture2D:
	if source == null:
		return null
	if source.get_width() <= 44 and source.get_height() <= 44:
		return source
	var icon_image := source.get_image()
	if icon_image == null or icon_image.is_empty():
		return source
	icon_image.resize(44, 44, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(icon_image)

func _refresh_class_selector() -> void:
	if class_selector == null:
		return
	class_selector.clear()
	var selected_index := 0
	for class_id in ClassSystem.class_ids():
		var definition := ClassSystem.get_class_definition(class_id)
		var unlocked := ProgressionStore.is_class_unlocked(progression_state, class_id)
		var label := str(definition.get("name", class_id))
		if not unlocked:
			label += " — LOCKED"
		var class_icon := load("res://assets/art/class_%s.svg" % class_id) as Texture2D
		if class_icon != null:
			class_selector.add_icon_item(_compact_class_icon(class_icon), label)
		else:
			class_selector.add_item(label)
		class_selector.set_item_metadata(class_selector.item_count - 1, class_id)
		if class_id == selected_class_id:
			selected_index = class_selector.item_count - 1
	class_selector.select(selected_index)

func _on_class_selected(index: int) -> void:
	if index < 0 or index >= class_selector.item_count:
		return
	var class_id := str(class_selector.get_item_metadata(index))
	if not ProgressionStore.is_class_unlocked(progression_state, class_id):
		_refresh_class_selector()
		return
	selected_class_id = class_id
	progression_state["selected_class"] = selected_class_id
	ProgressionStore.save_state(progression_state)
	var definition := ClassSystem.get_class_definition(selected_class_id)
	status_message = "%s — %s: %s" % [definition.name, definition.passive_name, definition.passive_description]

func _start_game(selected_mode: String) -> void:
	_hide_effect_overflow()
	mode = selected_mode
	audio.call("set_music_state", mode)
	encounter_index = 0
	max_player_health = 20
	player_health = max_player_health
	run_damage_bonus = 0
	owned_builds.clear()
	reward_choices.clear()
	reward_pending = false
	route_pending = false
	next_encounter_health_bonus = 0
	run_hands_won = 0
	run_hands_lost = 0
	run_hands_pushed = 0
	run_encounters_cleared = 0
	upgrade_panel.visible = false
	run_summary_panel.visible = false
	second_chance_used = false
	used_trump_cards.clear()
	shield = 0
	next_damage_bonus = 0
	selected_trump_index = 0
	class_ability_used = false
	rogue_passive_used = false
	game_active = true
	menu_panel.visible = false
	game_panel.visible = true
	if effects_panel != null:
		effects_panel.visible = true
	mode_label.text = "SURVIVAL" if mode == "survival" else "DUNGEON RUN"
	_start_encounter()

func _get_encounter_for_index(selected_mode: String, index: int) -> Dictionary:
	return EncounterDirectorScript.get_encounter(selected_mode, index)

func _set_opponent_scene(opponent_name: String) -> void:
	if opponent_visuals != null and str(opponent_visuals.get("current_opponent_name")) == opponent_name:
		return
	var selected_scene: PackedScene = DealerOpponentScene
	match opponent_name:
		"THE SHARK":
			selected_scene = SharkOpponentScene
		"THE REAPER":
			selected_scene = ReaperOpponentScene
	var previous := opponent_visuals
	var previous_transform := opponent_home_transform
	var parent := previous.get_parent() if previous != null else self
	# Stop every tween that owns a reference to the outgoing scene before it is freed.
	if boss_intro_tween != null and boss_intro_tween.is_running():
		boss_intro_tween.kill()
	boss_intro_tween = null
	if opponent_feedback_tween != null and opponent_feedback_tween.is_running():
		opponent_feedback_tween.kill()
	opponent_feedback_tween = null
	if previous != null and is_instance_valid(previous) and previous.has_method("stop_animations"):
		previous.call("stop_animations")
	if boss_intro_light != null and is_instance_valid(boss_intro_light):
		boss_intro_light.queue_free()
	boss_intro_light = null
	if gameplay_camera != null and is_instance_valid(gameplay_camera):
		gameplay_camera.fov = default_gameplay_camera_fov
	var replacement := selected_scene.instantiate() as Node3D
	replacement.transform = previous_transform
	parent.add_child(replacement)
	if opponent_name == "THE DEALER":
		var replacement_model_root := replacement.get("model_root") as Node3D
		if replacement_model_root != null:
			replacement_model_root.scale = Vector3.ONE * 1.20
	if previous != null:
		previous.queue_free()
	opponent_visuals = replacement

func _start_encounter() -> void:
	class_ability_used = false
	rogue_passive_used = false
	var encounter := _get_encounter_for_index(mode, encounter_index)
	if encounter.is_empty():
		status_message = "DUNGEON CLEARED. ALL TABLES CONQUERED."
		next_button.visible = false
		_update_ui()
		return
	enemy_health = int(encounter.get("health", 1)) + next_encounter_health_bonus
	enemy_max_health = enemy_health
	next_encounter_health_bonus = 0
	var opponent_name := str(encounter.get("name", "THE DEALER"))
	_set_opponent_scene(opponent_name)
	if opponent_name == "THE REAPER":
		audio.call("set_music_state", "boss")
		audio.boss_intro()
		_play_boss_intro()
	else:
		audio.call("set_music_state", mode)
	var opponent_definition := OpponentRules.get_definition(opponent_name)
	subtitle_label.text = str(encounter.get("title", "THE HOUSE ALWAYS WATCHES")) + "  •  " + str(opponent_definition.get("ability_name", "HOUSE RULES"))
	status_message = "The next hand decides who pays."
	_start_hand()

func _set_encounter_ambience(hand_active: bool) -> void:
	var encounter := _get_encounter_for_index(mode, encounter_index)
	var opponent_name := str(encounter.get("name", ""))
	var state := "boss" if opponent_name == "THE REAPER" else ("table" if hand_active else mode)
	audio.call("set_ambience_state", state)

func _start_hand() -> void:
	deck = EngineRules.create_deck()
	player_hand = [EngineRules.draw_card(deck), EngineRules.draw_card(deck)]
	dealer_hand = [EngineRules.draw_card(deck), EngineRules.draw_card(deck)]
	double_active = false
	insurance_taken = false
	insurance_decided = false
	insurance_offer = EngineRules.can_insure(player_hand, dealer_hand[0])
	split_hands.clear()
	split_double_flags.clear()
	split_hand_index = 0
	split_count = 0
	split_active = false
	player_actions_taken = 0
	round_finished = false
	_set_encounter_ambience(true)
	status_message = "DEALER SHOWS AN ACE. TAKE INSURANCE OR DECLINE." if insurance_offer else "Your move. Hit, stand, or double."
	_update_ui()
	audio.card_draw()
	if not insurance_offer:
		_resolve_dealer_peek()

func _resolve_dealer_peek() -> void:
	insurance_offer = false
	insurance_decided = true
	if EngineRules.is_blackjack(dealer_hand):
		status_message = "DEALER BLACKJACK. The house reveals its hand."
		_resolve_round()
	elif EngineRules.is_blackjack(player_hand):
		_stand()
	else:
		status_message = "Your move. Hit, stand, or double."
		_update_ui()

func _take_insurance() -> void:
	if not insurance_offer or insurance_decided or player_health <= 1:
		return
	if not EngineRules.can_insure(player_hand, dealer_hand[0], insurance_taken):
		return
	insurance_taken = true
	insurance_decided = true
	insurance_offer = false
	player_health -= 1
	if EngineRules.is_blackjack(dealer_hand):
		player_health += int(EngineRules.insurance_profit(dealer_hand, 1.0))
		status_message = "INSURANCE PAYS 2:1. +2 HEALTH."
		_resolve_round()
	else:
		status_message = "INSURANCE LOST. 1 HEALTH SPENT."
		_resolve_dealer_peek()

func _decline_insurance() -> void:
	if not insurance_offer or insurance_decided:
		return
	insurance_decided = true
	insurance_offer = false
	_resolve_dealer_peek()

func _hit() -> void:
	if round_finished or not game_active:
		return
	player_actions_taken += 1
	player_hand.append(EngineRules.draw_card(deck))
	if split_active:
		split_hands[split_hand_index] = player_hand.duplicate(true)
	audio.card_draw()
	if EngineRules.hand_value(player_hand) > 21:
		status_message = "BUST. Play Second Chance or accept the bust."
		if second_chance_used or not TrumpCards.can_play("second_chance", _trump_state()):
			_finish_current_split_hand()
	_update_ui()

func _stand() -> void:
	if round_finished or not game_active:
		return
	player_actions_taken += 1
	if split_active:
		_finish_current_split_hand()
		return
	dealer_hand = EngineRules.dealer_play(deck, dealer_hand)
	_resolve_round()

func _double_down() -> void:
	if round_finished or not game_active or player_hand.size() != 2:
		return
	player_actions_taken += 1
	if split_active:
		split_double_flags[split_hand_index] = true
	else:
		double_active = true
	player_hand.append(EngineRules.draw_card(deck))
	if split_active:
		split_hands[split_hand_index] = player_hand.duplicate(true)
	audio.card_draw()
	if split_active:
		_finish_current_split_hand()
	elif EngineRules.hand_value(player_hand) > 21:
		_resolve_round()
	else:
		_stand()

func _split_hand() -> void:
	if round_finished or not game_active or split_active or player_actions_taken > 0 or split_count >= 1:
		return
	if deck.size() < 2 or not EngineRules.can_split(player_hand, split_count, 1):
		return
	split_hands = EngineRules.split_hand(player_hand)
	for hand in split_hands:
		hand.append(EngineRules.draw_card(deck))
	split_double_flags = [false, false]
	split_active = true
	split_count += 1
	split_hand_index = 0
	player_hand = split_hands[0].duplicate(true)
	player_actions_taken = 0
	double_active = false
	status_message = "SPLIT — PLAY HAND 1 OF 2."
	_update_ui()

func _finish_current_split_hand() -> void:
	if not split_active:
		dealer_hand = EngineRules.dealer_play(deck, dealer_hand)
		_resolve_round()
		return
	split_hands[split_hand_index] = player_hand.duplicate(true)
	if split_hand_index + 1 < split_hands.size():
		split_hand_index += 1
		player_hand = split_hands[split_hand_index].duplicate(true)
		player_actions_taken = 0
		double_active = false
		status_message = "SPLIT — PLAY HAND %d OF %d." % [split_hand_index + 1, split_hands.size()]
		_update_ui()
		return
	dealer_hand = EngineRules.dealer_play(deck, dealer_hand)
	_resolve_round()

func _surrender() -> void:
	if round_finished or not game_active or split_active:
		return
	if not EngineRules.can_surrender(player_hand, dealer_hand, player_actions_taken, true):
		return
	var base_damage := 3 if not double_active else 6
	var surrender_damage := ClassSystem.incoming_damage(selected_class_id, int(ceil(float(base_damage) / 2.0)))
	var absorbed := mini(shield, surrender_damage)
	shield -= absorbed
	var taken := surrender_damage - absorbed
	player_health -= taken
	round_finished = true
	status_message = "SURRENDER — half damage. Iron Veil absorbs %d; you lose %d health." % [absorbed, taken]
	audio.lose()
	_update_ui()
	if taken > 0:
		_play_opponent_attack()
		_play_player_hit_reaction()
	next_button.text = "NEXT HAND"
	next_button.visible = player_health > 0

func _class_state() -> Dictionary:
	return {"player_hand": player_hand, "deck": deck, "player_health": player_health, "enemy_health": enemy_health, "shield": shield, "ability_used": class_ability_used}

func _use_class_ability() -> void:
	if not game_active or round_finished or insurance_offer:
		return
	var result := ClassSystem.use_ability(selected_class_id, _class_state())
	if not bool(result.get("success", false)):
		return
	var state: Dictionary = result.state
	audio.select()
	player_hand = state.get("player_hand", player_hand)
	deck = state.get("deck", deck)
	var health_before_ability := player_health
	var enemy_health_before_ability := enemy_health
	var shield_before_ability := shield
	player_health = int(state.get("player_health", player_health))
	enemy_health = int(state.get("enemy_health", enemy_health))
	shield = int(state.get("shield", shield))
	class_ability_used = bool(state.get("ability_used", true))
	if player_health > health_before_ability:
		_pulse_combat_label(player_health_label, Color(0.35, 1.0, 0.58))
		audio.heal()
	if shield > shield_before_ability:
		_pulse_combat_label(effects_panel, Color(0.38, 0.72, 1.0))
		audio.shield()
	if enemy_health < enemy_health_before_ability:
		_pulse_combat_label(enemy_health_label, Color(1.0, 0.72, 0.34))
		_play_opponent_hit_reaction()
	player_actions_taken += 1
	status_message = str(result.message)
	if enemy_health <= 0:
		round_finished = true
		_update_ui()
		_record_encounter_victory()
		_set_action_buttons(false)
		next_button.visible = false
		return
	_update_ui()

func _record_encounter_victory() -> void:
	if not _reduced_motion_enabled() and opponent_visuals != null and is_instance_valid(opponent_visuals) and opponent_visuals.has_method("play_defeat"):
		opponent_visuals.call("play_defeat")
	run_encounters_cleared += 1
	var dungeon_clear := mode == "dungeon" and encounter_index == EncounterDirectorScript.encounter_count() - 1
	audio.reward()
	if dungeon_clear:
		audio.call("set_music_state", "victory")
		audio.victory()
	progression_state = ProgressionStore.record_victory(progression_state, dungeon_clear)
	ProgressionStore.save_state(progression_state)
	encounter_index += 1
	status_message = "DUNGEON CLEARED. ALL TABLES CONQUERED." if dungeon_clear else "OPPONENT DEFEATED. THE NEXT TABLE AWAITS."
	_refresh_class_selector()
	reward_pending = true
	_show_upgrade_reward()
	_save_active_run()

func _show_upgrade_reward() -> void:
	reward_choices = BuildSystem.roll_choices()
	for index in range(upgrade_buttons.size()):
		var button := upgrade_buttons[index]
		if index >= reward_choices.size():
			button.visible = false
			continue
		var upgrade_id := reward_choices[index]
		var definition := BuildSystem.get_upgrade(upgrade_id)
		button.text = "%s\n%s" % [str(definition.get("name", upgrade_id)), str(definition.get("description", ""))]
		button.visible = true
	upgrade_panel.visible = true
	_set_action_buttons(false)
	next_button.visible = false

func _on_upgrade_reward_button_pressed(index: int) -> void:
	if index < 0 or index >= reward_choices.size():
		return
	_on_upgrade_selected(reward_choices[index])

func _on_upgrade_selected(upgrade_id: String) -> void:
	if not reward_pending or not reward_choices.has(upgrade_id):
		return
	var source_state := {
		"max_health": max_player_health,
		"player_health": player_health,
		"shield": shield,
		"run_damage_bonus": run_damage_bonus,
		"next_damage_bonus": next_damage_bonus,
		"owned_builds": owned_builds
	}
	var result := BuildSystem.apply_upgrade(upgrade_id, source_state)
	if not bool(result.get("success", false)):
		return
	var state: Dictionary = result.get("state", {})
	max_player_health = int(state.get("max_health", max_player_health))
	player_health = mini(max_player_health, int(state.get("player_health", player_health)))
	shield = int(state.get("shield", shield))
	run_damage_bonus = int(state.get("run_damage_bonus", run_damage_bonus))
	next_damage_bonus = int(state.get("next_damage_bonus", next_damage_bonus))
	owned_builds.clear()
	for owned_id in state.get("owned_builds", []):
		owned_builds.append(str(owned_id))
	reward_pending = false
	reward_choices.clear()
	upgrade_panel.visible = false
	status_message = str(result.get("message", "UPGRADE ACQUIRED."))
	var dungeon_complete := mode == "dungeon" and encounter_index >= EncounterDirectorScript.encounter_count()
	audio.reward()
	if dungeon_complete:
		audio.victory()
		status_message = "DUNGEON CLEARED. " + status_message
	_update_ui()
	_set_action_buttons(false)
	next_button.text = "NEXT ENCOUNTER"
	next_button.visible = player_health > 0 and not dungeon_complete
	if player_health <= 0:
		ActiveRunStore.delete_run()
	elif dungeon_complete:
		ActiveRunStore.delete_run()
		_finish_run(true)
		return
	elif mode == "dungeon" and encounter_index < EncounterDirectorScript.encounter_count():
		route_pending = true
		_show_route_choices()
		_save_active_run()
	else:
		_save_active_run()

func _trump_state() -> Dictionary:
	return {
		"player_hand": player_hand,
		"deck": deck,
		"player_health": player_health,
		"max_health": max_player_health,
		"shield": shield,
		"next_damage_bonus": next_damage_bonus,
		"used_trump_cards": used_trump_cards,
		"second_chance_used": second_chance_used
	}

func _can_use_selected_trump() -> bool:
	if selected_trump_index < 0 or selected_trump_index >= trump_card_ids.size():
		return false
	return TrumpCards.can_play(trump_card_ids[selected_trump_index], _trump_state())

func _cycle_trump_card() -> void:
	if not game_active or trump_card_ids.is_empty():
		return
	selected_trump_index = (selected_trump_index + 1) % trump_card_ids.size()
	var card := TrumpCards.get_card(trump_card_ids[selected_trump_index])
	status_message = "Selected Trump Card: " + str(card.get("name", "UNKNOWN"))
	_update_ui()

func _use_trump() -> void:
	if round_finished or not game_active or not _can_use_selected_trump():
		return
	var card_id: String = trump_card_ids[selected_trump_index]
	var result := TrumpCards.apply_effect(card_id, _trump_state())
	if not bool(result.get("success", false)):
		status_message = str(result.get("message", "Trump Card failed."))
		_update_ui()
		return
	var state: Dictionary = result.state
	player_actions_taken += 1
	player_hand = state.get("player_hand", player_hand)
	deck = state.get("deck", deck)
	player_health = int(state.get("player_health", player_health))
	shield = int(state.get("shield", shield))
	next_damage_bonus = int(state.get("next_damage_bonus", next_damage_bonus))
	used_trump_cards = state.get("used_trump_cards", used_trump_cards)
	second_chance_used = used_trump_cards.has("second_chance")
	var combo := ClassSystem.apply_trump_combo(selected_class_id, card_id, {
		"shield": shield,
		"next_damage_bonus": next_damage_bonus
	})
	if bool(combo.triggered):
		shield = int(combo.state.get("shield", shield))
		next_damage_bonus = int(combo.state.get("next_damage_bonus", next_damage_bonus))
		status_message = str(result.message) + " " + str(combo.message)
	else:
		status_message = str(result.message)
	audio.select()
	_update_ui()

func _resolve_round() -> void:
	if round_finished:
		return
	round_finished = true
	_set_encounter_ambience(false)
	var current_encounter := _get_encounter_for_index(mode, encounter_index)
	var opponent_name := str(current_encounter.get("name", "THE DEALER"))
	var opponent_messages: Array[String] = []
	var player_health_before := player_health
	var enemy_health_before := enemy_health
	var shield_before := shield
	var hands_to_resolve: Array = [player_hand.duplicate(true)]
	var doubles_to_resolve: Array = [double_active]
	var was_split := split_active
	if split_active:
		split_hands[split_hand_index] = player_hand.duplicate(true)
		hands_to_resolve = split_hands.duplicate(true)
		doubles_to_resolve = split_double_flags.duplicate()
		split_active = false
	var wins := 0
	var losses := 0
	var pushes := 0
	for index in range(hands_to_resolve.size()):
		var hand: Array = hands_to_resolve[index]
		var outcome := EngineRules.compare_hands(hand, dealer_hand, was_split)
		var damage := 6 if bool(doubles_to_resolve[index]) else 3
		if outcome < 0:
			losses += 1
			var opponent_loss := OpponentRules.resolve_loss(opponent_name, damage, bool(doubles_to_resolve[index]))
			var opponent_damage := int(opponent_loss.get("damage", damage))
			var opponent_message := str(opponent_loss.get("message", ""))
			if not opponent_message.is_empty():
				opponent_messages.append(opponent_message)
			var adjusted_damage := ClassSystem.incoming_damage(selected_class_id, opponent_damage)
			var absorbed := mini(shield, adjusted_damage)
			shield -= absorbed
			player_health -= adjusted_damage - absorbed
			audio.lose()
		elif outcome > 0:
			wins += 1
			var class_result := ClassSystem.outgoing_damage(selected_class_id, damage + next_damage_bonus + run_damage_bonus, hand, was_split, rogue_passive_used)
			var dealt := int(class_result.get("damage", damage + next_damage_bonus + run_damage_bonus))
			rogue_passive_used = bool(class_result.get("passive_used", rogue_passive_used))
			enemy_health -= dealt
			next_damage_bonus = 0
			audio.win()
		else:
			pushes += 1
			var push_effect := OpponentRules.resolve_push(opponent_name)
			var push_health_loss := int(push_effect.get("health_loss", 0))
			if push_health_loss > 0:
				player_health -= push_health_loss
				var push_message := str(push_effect.get("message", ""))
				if not push_message.is_empty():
					opponent_messages.append(push_message)
	run_hands_won += wins
	run_hands_lost += losses
	run_hands_pushed += pushes
	if was_split:
		status_message = "SPLIT COMPLETE — %d WIN, %d LOSS, %d PUSH." % [wins, losses, pushes]
	elif wins > 0:
		status_message = "YOU WIN THE HAND."
	elif losses > 0:
		status_message = "THE HOUSE WINS THE HAND."
	else:
		status_message = "PUSH. Neither side takes damage."
	if not opponent_messages.is_empty():
		status_message += " " + " ".join(opponent_messages)
	split_hands.clear()
	split_double_flags.clear()
	split_hand_index = 0
	split_active = false
	double_active = false
	_update_ui()
	if enemy_health < enemy_health_before:
		_pulse_combat_label(enemy_health_label, Color(1.0, 0.72, 0.34))
		_play_opponent_hit_reaction()
	if player_health < player_health_before:
		_pulse_combat_label(player_health_label, Color(1.0, 0.28, 0.24))
		_play_opponent_attack()
		_play_player_hit_reaction()
	if shield < shield_before:
		_pulse_combat_label(effects_panel, Color(0.38, 0.72, 1.0))
	if enemy_health <= 0:
		_record_encounter_victory()
	if player_health <= 0:
		status_message = "YOUR RUN ENDS HERE. Start a new run from the menu."
		_finish_run(false)
	next_button.text = "NEXT ENCOUNTER" if enemy_health <= 0 else "NEXT HAND"
	if player_health <= 0:
		next_button.text = "RUN ENDED"
	_set_action_buttons(false)
	next_button.visible = player_health > 0 and not reward_pending

func _effect_chip_category(effect_text: String) -> String:
	var normalized := effect_text.to_upper()
	for token in ["GUARD -", "PRESSURE", "CURSE", "POISON", "BURN", "BLEED", "WEAK", "DAMAGE TAKEN", "INJURY", "PENALTY", "VULNERABLE", "EXPOSED"]:
		if normalized.contains(token):
			return "harmful"
	for token in ["SHIELD", "NEXT WIN +", "RUN DMG +", "OPPORTUNIST +", "HOUSE EDGE +", "UPGRADES", "SECOND CHANCE", "CLASS ABILITY READY", "HEAL", "GUARD +"]:
		if normalized.contains(token):
			return "beneficial"
	return "neutral"

func _effect_chip_marker(effect_text: String) -> String:
	match _effect_chip_category(effect_text):
		"beneficial":
			return "+"
		"harmful":
			return "!"
		_:
			return "•"

func _effect_chip_palette(category: String) -> Dictionary:
	match category:
		"beneficial":
			return {"fill": Color("#241B2A"), "border": Color("#A07A3B"), "marker": Color("#D6B56F"), "text": Color("#F2EAD8")}
		"harmful":
			return {"fill": Color("#2A1119"), "border": Color("#8A343E"), "marker": Color("#E08A84"), "text": Color("#F2EAD8")}
		_:
			return {"fill": Color("#19161E"), "border": Color("#5C4B3B"), "marker": Color("#C8BDAA"), "text": Color("#E8DDCC")}

func _truncate_effect_chip_label(value: String, label: Label, max_width: float) -> String:
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var visible_text := value
	var truncated := false
	while true:
		var candidate := visible_text + ("…" if truncated else "")
		if font == null or font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x <= max_width:
			return candidate
		if visible_text.length() <= 1:
			return visible_text + "…"
		visible_text = visible_text.substr(0, visible_text.length() - 1).strip_edges()
		truncated = true
	return visible_text + ("…" if truncated else "")

func _effect_chip_style(category: String) -> StyleBoxFlat:
	var palette := _effect_chip_palette(category)
	var fill_color: Color = palette["fill"]
	var border_color: Color = palette["border"]
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style

func _effect_button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func _effects_rail_max_width(viewport_width: float) -> float:
	var expansion := clampf((viewport_width - 960.0) / 320.0, 0.0, 1.0)
	return lerpf(EFFECTS_RAIL_COMPACT_MAX_WIDTH, EFFECTS_RAIL_MAX_WIDTH, expansion)

func _effect_chip_available_width(include_overflow_button: bool = true) -> float:
	var panel_width := EFFECTS_RAIL_MAX_WIDTH
	if effects_panel != null:
		panel_width = effects_panel.custom_minimum_size.x
		if panel_width <= 1.0:
			panel_width = effects_panel.size.x
	var available_width := panel_width - EFFECTS_RAIL_HORIZONTAL_PADDING - EFFECTS_RAIL_HEADER_WIDTH - EFFECTS_RAIL_HEADER_GAP
	if include_overflow_button and effects_overflow_button != null and effects_overflow_button.visible:
		available_width -= EFFECTS_RAIL_HEADER_GAP + EFFECT_MORE_BUTTON_WIDTH
	return maxf(0.0, available_width)

func _effect_chip_layout_fits(chip_widths: Array[float], visible_count: int, available_width: float) -> bool:
	if visible_count <= 0:
		return true
	if available_width <= 0.0:
		return false
	var row_count := 1
	var row_width := 0.0
	for index in range(visible_count):
		var chip_width := chip_widths[index]
		if chip_width > available_width:
			return false
		var gap := float(EFFECT_CHIP_GAP) if row_width > 0.0 else 0.0
		if row_width + gap + chip_width > available_width:
			row_count += 1
			row_width = chip_width
		else:
			row_width += gap + chip_width
		if row_count > EFFECT_CHIP_MAX_ROWS:
			return false
	return true

func _calculate_visible_effect_chip_count(chip_widths: Array[float], available_width: float) -> int:
	var maximum_visible := mini(chip_widths.size(), EFFECT_CHIP_MAX_VISIBLE)
	for visible_count in range(maximum_visible, -1, -1):
		if _effect_chip_layout_fits(chip_widths, visible_count, available_width):
			return visible_count
	return 0

func _make_effect_chip(effect_text: String, max_chip_width: float = EFFECT_CHIP_MAX_WIDTH) -> PanelContainer:
	var category := _effect_chip_category(effect_text)
	var palette := _effect_chip_palette(category)
	var text_color: Color = palette["text"]
	var marker_color: Color = palette["marker"]
	var marker_width := 16.0
	var marker_gap := 4.0
	var chip := PanelContainer.new()
	chip.name = "EffectChip"
	chip.custom_minimum_size.y = 24
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	chip.tooltip_text = effect_text
	chip.add_theme_stylebox_override("panel", _effect_chip_style(category))
	var chip_content := HBoxContainer.new()
	chip_content.add_theme_constant_override("separation", int(marker_gap))
	chip_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.add_child(chip_content)
	var scale := float(accessibility_state.get("text_scale", 1.0))
	var scaled_font_size := maxi(8, roundi(12.0 * scale))
	var marker_label := _label(_effect_chip_marker(effect_text), 12, marker_color)
	marker_label.name = "EffectChipMarker"
	marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker_label.custom_minimum_size = Vector2(marker_width, 16)
	marker_label.add_theme_font_size_override("font_size", scaled_font_size)
	marker_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	chip_content.add_child(marker_label)
	var chip_label := _label("", 12, text_color)
	chip_label.name = "EffectChipLabel"
	chip_label.set_meta("accessibility_base_font_size", 12)
	chip_label.add_theme_font_size_override("font_size", scaled_font_size)
	chip_label.text = _truncate_effect_chip_label(effect_text, chip_label, max_chip_width - 24.0 - marker_width - marker_gap)
	chip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip_label.custom_minimum_size.y = 16
	chip_label.clip_text = true
	var chip_font := chip_label.get_theme_font("font")
	var measured_width := chip_font.get_string_size(chip_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, scaled_font_size).x if chip_font != null else maxf(0.0, max_chip_width - 24.0 - marker_width - marker_gap)
	var minimum_chip_width := minf(EFFECT_CHIP_MIN_WIDTH, max_chip_width)
	chip.custom_minimum_size.x = clampf(measured_width + 24.0 + marker_width + marker_gap, minimum_chip_width, max_chip_width)
	chip_content.add_child(chip_label)
	return chip

func _render_effect_chips(active_effects: Array[String]) -> void:
	active_effects_cache = active_effects.duplicate()
	if effects_chip_row == null:
		return
	for child in effects_chip_row.get_children():
		effects_chip_row.remove_child(child)
		child.queue_free()
	effects_overflow_items.clear()
	if effects_overflow_button != null:
		effects_overflow_button.visible = false
	if active_effects.is_empty():
		effects_chip_row.add_child(_make_effect_chip("CLEAR", maxf(96.0, EFFECT_CHIP_MIN_WIDTH)))
		_hide_effect_overflow()
		return

	var initial_available_width := _effect_chip_available_width(false)
	var candidate_chips: Array[PanelContainer] = []
	var chip_widths: Array[float] = []
	var initial_max_chip_width := minf(EFFECT_CHIP_MAX_WIDTH, maxf(EFFECT_CHIP_MIN_WIDTH, initial_available_width))
	for effect_text in active_effects:
		var chip := _make_effect_chip(effect_text, initial_max_chip_width)
		candidate_chips.append(chip)
		chip_widths.append(chip.custom_minimum_size.x)
	var visible_count := _calculate_visible_effect_chip_count(chip_widths, initial_available_width)
	var overflow_required := visible_count < active_effects.size()
	if overflow_required and effects_overflow_button != null:
		effects_overflow_button.visible = true
		var overflow_available_width := _effect_chip_available_width(true)
		if overflow_available_width < initial_available_width:
			for chip in candidate_chips:
				chip.free()
			candidate_chips.clear()
			chip_widths.clear()
			var overflow_max_chip_width := minf(EFFECT_CHIP_MAX_WIDTH, maxf(EFFECT_CHIP_MIN_WIDTH, overflow_available_width))
			for effect_text in active_effects:
				var chip := _make_effect_chip(effect_text, overflow_max_chip_width)
				candidate_chips.append(chip)
				chip_widths.append(chip.custom_minimum_size.x)
			visible_count = _calculate_visible_effect_chip_count(chip_widths, overflow_available_width)

	for index in range(active_effects.size()):
		if index < visible_count:
			effects_chip_row.add_child(candidate_chips[index])
		else:
			candidate_chips[index].free()
			effects_overflow_items.append(active_effects[index])

	if not effects_overflow_items.is_empty():
		if effects_overflow_button != null:
			effects_overflow_button.text = "%d MORE" % effects_overflow_items.size()
			effects_overflow_button.tooltip_text = "\n".join(effects_overflow_items)
			effects_overflow_button.visible = true
		if effects_overflow_popup != null and effects_overflow_popup.visible:
			_show_effect_overflow()
	else:
		if effects_overflow_button != null:
			effects_overflow_button.visible = false
		_hide_effect_overflow()

func _show_effect_overflow() -> void:
	if effects_overflow_popup == null or effects_overflow_list == null or effects_overflow_items.is_empty():
		return
	for child in effects_overflow_list.get_children():
		effects_overflow_list.remove_child(child)
		child.queue_free()
	for effect_text in effects_overflow_items:
		var palette := _effect_chip_palette(_effect_chip_category(effect_text))
		var text_color: Color = palette["text"]
		var marker_color: Color = palette["marker"]
		var text_scale := float(accessibility_state.get("text_scale", 1.0))
		var scaled_font_size := maxi(8, roundi(13.0 * text_scale))
		var row := HBoxContainer.new()
		row.name = "OverflowEffectRow"
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		var marker_label := _label(_effect_chip_marker(effect_text), 13, marker_color)
		marker_label.name = "OverflowEffectMarker"
		marker_label.set_meta("accessibility_base_font_size", 13)
		marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker_label.custom_minimum_size = Vector2(18, maxf(22.0, float(scaled_font_size + 8)))
		marker_label.add_theme_font_size_override("font_size", scaled_font_size)
		row.add_child(marker_label)
		var effect_label := _label(effect_text, 13, text_color)
		effect_label.name = "OverflowEffectLabel"
		effect_label.set_meta("accessibility_base_font_size", 13)
		effect_label.add_theme_font_size_override("font_size", scaled_font_size)
		effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		effect_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		effect_label.custom_minimum_size.y = maxf(22.0, float(scaled_font_size + 8))
		row.add_child(effect_label)
		effects_overflow_list.add_child(row)
	effects_overflow_popup.visible = true
	effects_overflow_popup.move_to_front()

func _hide_effect_overflow() -> void:
	if effects_overflow_popup != null:
		effects_overflow_popup.visible = false

func _pulse_combat_label(target: Control, accent: Color) -> void:
	if target == null or not is_instance_valid(target):
		return
	if _reduced_motion_enabled():
		target.scale = Vector2.ONE
		target.modulate = Color.WHITE
		return
	var target_id := target.get_instance_id()
	if combat_feedback_tweens.has(target_id):
		var active_tween: Tween = combat_feedback_tweens[target_id]
		if active_tween != null and active_tween.is_running():
			active_tween.kill()
	target.pivot_offset = target.size * 0.5
	target.scale = Vector2.ONE
	target.modulate = Color.WHITE
	var pulse := create_tween()
	combat_feedback_tweens[target_id] = pulse
	pulse.tween_property(target, "scale", Vector2(1.07, 1.07), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(target, "modulate", accent, 0.07)
	pulse.tween_property(target, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(target, "modulate", Color.WHITE, 0.18)
	pulse.finished.connect(func() -> void:
		if combat_feedback_tweens.get(target_id) == pulse:
			combat_feedback_tweens.erase(target_id)
	)

func _play_opponent_attack() -> void:
	# Reduced motion affects visual movement only; combat audio remains available.
	if not _reduced_motion_enabled():
		if opponent_visuals != null and is_instance_valid(opponent_visuals) and opponent_visuals.has_method("play_attack"):
			opponent_visuals.call("play_attack")
	if audio != null and audio.has_method("attack"):
		audio.call("attack")

func _play_boss_intro() -> void:
	if _reduced_motion_enabled():
		return
	if gameplay_camera == null or not is_instance_valid(gameplay_camera) or opponent_visuals == null or not is_instance_valid(opponent_visuals):
		return
	if boss_intro_tween != null and boss_intro_tween.is_running():
		boss_intro_tween.kill()
	if boss_intro_light != null and is_instance_valid(boss_intro_light):
		boss_intro_light.queue_free()
	var base_fov := gameplay_camera.fov
	var base_scale := opponent_visuals.scale
	boss_intro_light = OmniLight3D.new()
	boss_intro_light.name = "TemporaryBossIntroLight"
	boss_intro_light.light_color = Color(0.82, 0.12, 0.18)
	boss_intro_light.light_energy = 0.0
	boss_intro_light.omni_range = 7.5
	boss_intro_light.position = opponent_visuals.to_global(Vector3(0.0, 2.0, 0.45))
	add_child(boss_intro_light)
	boss_intro_tween = create_tween()
	boss_intro_tween.tween_property(gameplay_camera, "fov", maxf(31.0, base_fov - 7.0), 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	boss_intro_tween.parallel().tween_property(opponent_visuals, "scale", base_scale * 1.08, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	boss_intro_tween.parallel().tween_property(boss_intro_light, "light_energy", 1.65, 0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	boss_intro_tween.tween_interval(0.12)
	boss_intro_tween.tween_property(gameplay_camera, "fov", base_fov, 0.62).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	boss_intro_tween.parallel().tween_property(opponent_visuals, "scale", base_scale, 0.62).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	boss_intro_tween.parallel().tween_property(boss_intro_light, "light_energy", 0.0, 0.68).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	boss_intro_tween.finished.connect(func() -> void:
		if boss_intro_light != null and is_instance_valid(boss_intro_light):
			boss_intro_light.queue_free()
		boss_intro_light = null
	)

func _play_player_hit_reaction() -> void:
	if _reduced_motion_enabled():
		return
	if gameplay_camera == null or not is_instance_valid(gameplay_camera):
		return
	if player_feedback_tween != null and player_feedback_tween.is_running():
		player_feedback_tween.kill()
	var base_position := gameplay_camera.position
	var base_rotation := gameplay_camera.rotation
	player_feedback_tween = create_tween()
	player_feedback_tween.tween_property(gameplay_camera, "position", base_position + Vector3(0.055, 0.025, 0.0), 0.035).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	player_feedback_tween.parallel().tween_property(gameplay_camera, "rotation", base_rotation + Vector3(0.0, 0.0, 0.008), 0.035)
	player_feedback_tween.tween_property(gameplay_camera, "position", base_position + Vector3(-0.035, -0.018, 0.0), 0.045).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	player_feedback_tween.parallel().tween_property(gameplay_camera, "rotation", base_rotation + Vector3(0.0, 0.0, -0.006), 0.045)
	player_feedback_tween.tween_property(gameplay_camera, "position", base_position, 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	player_feedback_tween.parallel().tween_property(gameplay_camera, "rotation", base_rotation, 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _play_opponent_hit_reaction() -> void:
	if _reduced_motion_enabled():
		return
	if opponent_visuals == null or not is_instance_valid(opponent_visuals):
		return
	if opponent_visuals.has_method("play_hit"):
		opponent_visuals.call("play_hit")
	if opponent_feedback_tween != null and opponent_feedback_tween.is_running():
		opponent_feedback_tween.kill()
	var base_position := opponent_visuals.position
	var base_rotation := opponent_visuals.rotation
	var base_scale := opponent_visuals.scale
	var impact_position := base_position + Vector3(0.0, 0.08, -0.14)
	var impact_rotation := base_rotation + Vector3(-0.08, 0.0, -0.06)
	var impact_scale := base_scale * Vector3(0.94, 1.04, 0.94)
	opponent_feedback_tween = create_tween()
	opponent_feedback_tween.tween_property(opponent_visuals, "position", impact_position, 0.075).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	opponent_feedback_tween.parallel().tween_property(opponent_visuals, "rotation", impact_rotation, 0.075).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	opponent_feedback_tween.parallel().tween_property(opponent_visuals, "scale", impact_scale, 0.075).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	opponent_feedback_tween.tween_property(opponent_visuals, "position", base_position, 0.19).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	opponent_feedback_tween.parallel().tween_property(opponent_visuals, "rotation", base_rotation, 0.19).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	opponent_feedback_tween.parallel().tween_property(opponent_visuals, "scale", base_scale, 0.19).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var impact_flash := OmniLight3D.new()
	impact_flash.name = "TemporaryHitFlash"
	impact_flash.light_color = Color(1.0, 0.48, 0.20)
	impact_flash.light_energy = 1.8
	impact_flash.omni_range = 2.8
	impact_flash.position = opponent_visuals.to_global(Vector3(0.0, 1.65, 0.42))
	add_child(impact_flash)
	var flash_tween := create_tween()
	flash_tween.tween_property(impact_flash, "light_energy", 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flash_tween.finished.connect(func() -> void:
		if is_instance_valid(impact_flash):
			impact_flash.queue_free()
	)

func _finish_run(victory: bool) -> void:
	if run_summary_panel == null:
		return
	game_active = false
	if victory:
		audio.call("set_music_state", "victory")
		audio.victory()
	else:
		audio.call("set_music_state", "defeat")
		audio.defeat()
	ActiveRunStore.delete_run()
	progression_state = ProgressionStore.record_run_result(progression_state, {
		"mode": mode,
		"won": victory,
		"encounters_cleared": run_encounters_cleared,
		"hands_won": run_hands_won,
		"hands_lost": run_hands_lost,
		"hands_pushed": run_hands_pushed
	})
	ProgressionStore.save_state(progression_state)
	run_summary_title.text = "DUNGEON CONQUERED" if victory and mode == "dungeon" else "RUN COMPLETE"
	var result_text := "VICTORY" if victory else "DEFEAT"
	run_summary_body.text = "%s\nMODE: %s\nENCOUNTERS CLEARED: %d\nHANDS WON: %d   •   LOST: %d   •   PUSHED: %d\n\nPERSONAL RECORDS\nSURVIVAL BEST: %d\nDUNGEON BEST: %d\nTOTAL RUNS: %d" % [result_text, mode.to_upper(), run_encounters_cleared, run_hands_won, run_hands_lost, run_hands_pushed, int(progression_state.get("survival_best_encounters", 0)), int(progression_state.get("dungeon_best_encounters", 0)), int(progression_state.get("runs_completed", 0))]
	upgrade_panel.visible = false
	route_panel.visible = false
	run_summary_panel.visible = true
	run_summary_panel.pivot_offset = run_summary_panel.size * 0.5
	if result_cinematic_tween != null and result_cinematic_tween.is_running():
		result_cinematic_tween.kill()
	var result_accent := Color(1.0, 0.78, 0.42) if victory else Color(0.92, 0.28, 0.30)
	if _reduced_motion_enabled():
		run_summary_panel.scale = Vector2.ONE
		run_summary_panel.modulate = Color.WHITE
		run_summary_title.modulate = Color.WHITE
	else:
		run_summary_panel.scale = Vector2(0.88, 0.88)
		run_summary_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
		result_cinematic_tween = create_tween()
		result_cinematic_tween.tween_property(run_summary_panel, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		result_cinematic_tween.parallel().tween_property(run_summary_panel, "modulate", Color.WHITE, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		run_summary_title.modulate = result_accent
		result_cinematic_tween.tween_property(run_summary_title, "modulate", Color.WHITE, 0.45).set_trans(Tween.TRANS_SINE)
	next_button.visible = false
	_set_action_buttons(false)

func _next_hand() -> void:
	if not game_active or player_health <= 0:
		return
	if enemy_health <= 0:
		if mode == "dungeon" and encounter_index >= EncounterDirectorScript.encounter_count():
			status_message = "DUNGEON CLEARED. You conquered every table."
			_update_ui()
			next_button.visible = false
			return
		_start_encounter()
	else:
		_start_hand()
	next_button.visible = false

func _set_action_buttons(enabled: bool) -> void:
	enabled = enabled and not reward_pending
	hit_button.disabled = not enabled or insurance_offer
	stand_button.disabled = not enabled or insurance_offer
	double_button.disabled = not enabled or insurance_offer or player_hand.size() != 2
	split_button.disabled = not enabled or insurance_offer or split_active or player_actions_taken > 0 or split_count >= 1 or not EngineRules.can_split(player_hand, split_count, 1)
	surrender_button.disabled = not enabled or insurance_offer or split_active or not EngineRules.can_surrender(player_hand, dealer_hand, player_actions_taken, true)
	trump_button.disabled = not enabled or insurance_offer or not _can_use_selected_trump()
	class_ability_button.disabled = not enabled or insurance_offer or not ClassSystem.can_use_ability(selected_class_id, _class_state())
	trump_cycle_button.disabled = not game_active or player_health <= 0 or insurance_offer
	next_button.visible = not enabled and not reward_pending

func _render_card_visuals(container: HFlowContainer, hand: Array, hide_dealer_hole_card: bool) -> void:
	if container == null:
		return
	var container_id := container.get_instance_id()
	var previous_signatures: Array = card_visual_signatures.get(container_id, [])
	var current_signatures: Array = []
	var existing_children := container.get_children()
	for index in range(hand.size()):
		var card: Dictionary = hand[index]
		var hidden := hide_dealer_hole_card and index == 1
		var suit := str(card.get("suit", ""))
		var rank := str(card.get("rank", "?"))
		var signature := "%s|%s|%s|%s" % [rank, suit, str(card.get("value", "")), str(hidden)]
		current_signatures.append(signature)
		var existing_card: Control = null
		if index < existing_children.size():
			existing_card = existing_children[index] as Control
		var has_existing_card: bool = existing_card != null and is_instance_valid(existing_card) and not existing_card.is_queued_for_deletion()
		var unchanged: bool = has_existing_card and index < previous_signatures.size() and str(previous_signatures[index]) == signature
		if unchanged:
			continue
		var should_animate: bool = index >= previous_signatures.size() or previous_signatures[index] != signature
		var is_reveal_transition := index < previous_signatures.size() and str(previous_signatures[index]).ends_with("|true") and not hidden
		var is_red := suit == "♥" or suit == "♦"
		var suit_texture_path := _suit_texture_path(suit)
		var suit_texture := load(suit_texture_path) as Texture2D if not suit_texture_path.is_empty() else null
		var card_panel := PanelContainer.new()
		card_panel.custom_minimum_size = Vector2(88, 126)
		card_panel.pivot_offset = Vector2(44, 63)
		if hidden:
			var hidden_style := StyleBoxFlat.new()
			hidden_style.bg_color = Color(0.075, 0.045, 0.055)
			hidden_style.border_color = Color(0.72, 0.48, 0.27)
			hidden_style.set_border_width_all(1)
			hidden_style.set_corner_radius_all(6)
			hidden_style.content_margin_left = 3
			hidden_style.content_margin_right = 3
			hidden_style.content_margin_top = 3
			hidden_style.content_margin_bottom = 3
			card_panel.add_theme_stylebox_override("panel", hidden_style)
			var card_back := TextureRect.new()
			card_back.texture = load("res://assets/art/card_back.svg")
			card_back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			card_back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			card_back.custom_minimum_size = Vector2(80, 118)
			card_panel.add_child(card_back)
		else:
			var face_style := StyleBoxTexture.new()
			face_style.texture = load(_card_face_texture_path(suit))
			face_style.texture_margin_left = 10.0
			face_style.texture_margin_right = 10.0
			face_style.texture_margin_top = 10.0
			face_style.texture_margin_bottom = 10.0
			face_style.content_margin_left = 4
			face_style.content_margin_right = 4
			face_style.content_margin_top = 4
			face_style.content_margin_bottom = 4
			card_panel.add_theme_stylebox_override("panel", face_style)
			var face_layout := VBoxContainer.new()
			face_layout.add_theme_constant_override("separation", 0)
			face_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			face_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
			var corner_top := Label.new()
			corner_top.text = "%s %s" % [rank, suit]
			corner_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			corner_top.add_theme_font_size_override("font_size", 14)
			corner_top.add_theme_color_override("font_color", Color(0.62, 0.12, 0.16) if is_red else Color(0.10, 0.09, 0.09))
			face_layout.add_child(corner_top)
			var suit_center := CenterContainer.new()
			suit_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
			if rank in ["J", "Q", "K"]:
				var court_stack := VBoxContainer.new()
				court_stack.alignment = BoxContainer.ALIGNMENT_CENTER
				court_stack.add_theme_constant_override("separation", 0)
				var court_portrait := TextureRect.new()
				court_portrait.texture = load(_court_portrait_texture_path(rank, suit))
				court_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				court_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				court_portrait.custom_minimum_size = Vector2(54, 54)
				court_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
				court_stack.add_child(court_portrait)
				var court_suit := TextureRect.new()
				court_suit.texture = suit_texture
				court_suit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				court_suit.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				court_suit.custom_minimum_size = Vector2(20, 20)
				court_stack.add_child(court_suit)
				suit_center.add_child(court_stack)
			elif rank.is_valid_int() and int(rank) >= 2 and int(rank) <= 10:
				var pip_grid := GridContainer.new()
				pip_grid.columns = 4
				pip_grid.add_theme_constant_override("h_separation", 0)
				pip_grid.add_theme_constant_override("v_separation", 0)
				pip_grid.custom_minimum_size = Vector2(72, 96)
				var pip_positions := _numeric_pip_positions(int(rank))
				for pip_row in range(5):
					for pip_column in range(4):
						var pip := TextureRect.new()
						pip.texture = suit_texture if pip_positions.has(Vector2i(pip_column, pip_row)) else null
						pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						pip.custom_minimum_size = Vector2(18, 18)
						pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
						pip_grid.add_child(pip)
				suit_center.add_child(pip_grid)
			else:
				var suit_glyph := TextureRect.new()
				suit_glyph.texture = suit_texture
				suit_glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				suit_glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				suit_glyph.custom_minimum_size = Vector2(54, 54)
				suit_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
				suit_center.add_child(suit_glyph)
			face_layout.add_child(suit_center)
			var corner_bottom := Label.new()
			corner_bottom.text = "%s %s" % [suit, rank]
			corner_bottom.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			corner_bottom.add_theme_font_size_override("font_size", 14)
			corner_bottom.add_theme_color_override("font_color", Color(0.62, 0.12, 0.16) if is_red else Color(0.10, 0.09, 0.09))
			face_layout.add_child(corner_bottom)
			card_panel.add_child(face_layout)
		card_panel.tooltip_text = "Hidden card" if hidden else "%s of %s" % [rank, suit]
		if should_animate and not _reduced_motion_enabled():
			if is_reveal_transition:
				# A narrow horizontal profile makes the new face read as a card flip.
				card_panel.scale = Vector2(0.035, 1.0)
			else:
				# ART-012: keep the tilt subtle so pip/rank readability is unchanged.
				# Alternate a restrained clockwise/counter-clockwise tilt so a
				# sequence of cards feels dealt rather than simply appearing.
				card_panel.scale = Vector2(0.72, 0.72)
				card_panel.rotation_degrees = -6.0 if index % 2 == 0 else 6.0
				card_panel.modulate = Color(1, 1, 1, 0)
		if has_existing_card:
			_release_card_visual(existing_card)
		container.add_child(card_panel)
		container.move_child(card_panel, index)
		if should_animate and not _reduced_motion_enabled():
			var deal_tween := create_tween()
			card_panel.set_meta("deal_tween", deal_tween)
			deal_tween.tween_interval(float(index) * 0.035)
			if is_reveal_transition:
				deal_tween.tween_property(card_panel, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			else:
				deal_tween.tween_property(card_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				deal_tween.parallel().tween_property(card_panel, "rotation_degrees", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				deal_tween.parallel().tween_property(card_panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for old_index in range(existing_children.size() - 1, hand.size() - 1, -1):
		var removed_card := existing_children[old_index] as Control
		_release_card_visual(removed_card)
	card_visual_signatures[container_id] = current_signatures

func _release_card_visual(card_panel: Control) -> void:
	if card_panel == null or not is_instance_valid(card_panel):
		return
	if card_panel.has_meta("deal_tween"):
		var tween_value: Variant = card_panel.get_meta("deal_tween")
		if tween_value is Tween:
			var deal_tween := tween_value as Tween
			if deal_tween.is_running():
				deal_tween.kill()
	var parent := card_panel.get_parent()
	if parent != null:
		parent.remove_child(card_panel)
	card_panel.queue_free()

func _release_card_visuals(container: HFlowContainer) -> void:
	if container == null:
		return
	for child in container.get_children():
		_release_card_visual(child as Control)
	card_visual_signatures.erase(container.get_instance_id())

func _court_portrait_texture_path(rank: String, suit: String) -> String:
	var rank_key := rank.to_lower()
	var suit_key := ""
	match suit:
		"♠":
			suit_key = "spade"
		"♥":
			suit_key = "heart"
		"♦":
			suit_key = "diamond"
		"♣":
			suit_key = "club"
	if rank_key in ["j", "q", "k"]:
		if not suit_key.is_empty():
			return "res://assets/art/courts/%s_%s.svg" % [rank_key, suit_key]
		return "res://assets/art/court_%s.svg" % rank_key
	return "res://assets/art/court_k.svg"


func _card_face_texture_path(suit: String) -> String:
	match suit:
		"♠":
			return "res://assets/art/card_face_spade.svg"
		"♥":
			return "res://assets/art/card_face_heart.svg"
		"♦":
			return "res://assets/art/card_face_diamond.svg"
		"♣":
			return "res://assets/art/card_face_club.svg"
	return "res://assets/art/card_face.svg"

func _suit_texture_path(suit: String) -> String:
	match suit:
		"♠":
			return "res://assets/art/suit_spade.svg"
		"♥":
			return "res://assets/art/suit_heart.svg"
		"♦":
			return "res://assets/art/suit_diamond.svg"
		"♣":
			return "res://assets/art/suit_club.svg"
	return ""

func _numeric_pip_positions(rank: int) -> Array[Vector2i]:
	match rank:
		2:
			return [Vector2i(1, 0), Vector2i(2, 4)]
		3:
			return [Vector2i(1, 0), Vector2i(2, 2), Vector2i(1, 4)]
		4:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(0, 4), Vector2i(3, 4)]
		5:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(1, 2), Vector2i(0, 4), Vector2i(3, 4)]
		6:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(0, 2), Vector2i(3, 2), Vector2i(0, 4), Vector2i(3, 4)]
		7:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(0, 4), Vector2i(3, 4)]
		8:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(0, 4), Vector2i(3, 4)]
		9:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 3), Vector2i(0, 4), Vector2i(3, 4)]
		10:
			return [Vector2i(0, 0), Vector2i(3, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(1, 3), Vector2i(2, 3), Vector2i(0, 4), Vector2i(3, 4)]
	return []

func _update_ui() -> void:
	var selected_card := TrumpCards.get_card(trump_card_ids[selected_trump_index])
	trump_button.text = "TRUMP: " + str(selected_card.get("name", "UNKNOWN")).to_upper()
	dealer_cards_label.text = EngineRules.format_hand(dealer_hand, not round_finished)
	player_cards_label.text = EngineRules.format_hand(player_hand)
	_render_card_visuals(dealer_card_visuals, dealer_hand, not round_finished)
	_render_card_visuals(player_card_visuals, player_hand, false)
	dealer_score_label.text = "TOTAL  %s" % ("?" if not round_finished else str(EngineRules.hand_value(dealer_hand)))
	player_score_label.text = "TOTAL  %d" % EngineRules.hand_value(player_hand)
	player_health_label.text = "YOU  ♥ %d/%d" % [player_health, max_player_health]
	var current_encounter := _get_encounter_for_index(mode, encounter_index)
	if current_encounter.is_empty():
		current_encounter = EncounterDirectorScript.get_encounter("dungeon", EncounterDirectorScript.encounter_count() - 1)
	enemy_health_label.text = "%s  ♥ %d/%d" % [str(current_encounter.get("name", "OPPONENT")), enemy_health, maxi(enemy_max_health, enemy_health)]
	status_label.text = status_message
	var class_definition := ClassSystem.get_class_definition(selected_class_id)
	class_ability_button.text = str(class_definition.get("ability_name", "CLASS ABILITY")).to_upper()
	var active_effects: Array[String] = [str(class_definition.get("name", selected_class_id)).to_upper()]
	var active_encounter := _get_encounter_for_index(mode, encounter_index)
	var active_opponent := OpponentRules.get_definition(str(active_encounter.get("name", "THE DEALER")))
	active_effects.append(str(active_opponent.get("ability_name", "HOUSE RULES")).to_upper())
	if selected_class_id == "knight":
		active_effects.append("GUARD -1")
	elif selected_class_id == "rogue" and not rogue_passive_used:
		active_effects.append("OPPORTUNIST +2")
	elif selected_class_id == "dealer":
		active_effects.append("HOUSE EDGE +2")
	if shield > 0:
		active_effects.append("SHIELD %d" % shield)
	if next_damage_bonus > 0:
		active_effects.append("NEXT WIN +%d" % next_damage_bonus)
	if run_damage_bonus > 0:
		active_effects.append("RUN DMG +%d" % run_damage_bonus)
	if not owned_builds.is_empty():
		active_effects.append("UPGRADES %d" % owned_builds.size())
	if not used_trump_cards.is_empty():
		active_effects.append("TRUMP USED %d" % used_trump_cards.size())
	_render_effect_chips(active_effects)
	insurance_controls.visible = insurance_offer
	insurance_button.disabled = player_health <= 1
	_set_action_buttons(not round_finished and game_active and player_health > 0)
	if round_finished:
		hit_button.disabled = true
		stand_button.disabled = true
		double_button.disabled = true
		split_button.disabled = true
		surrender_button.disabled = true
		class_ability_button.disabled = true
		trump_button.disabled = true
		next_button.visible = player_health > 0 and not reward_pending
	elif EngineRules.hand_value(player_hand) > 21:
		hit_button.disabled = true
		stand_button.disabled = false
		stand_button.text = "ACCEPT BUST"
		double_button.disabled = true
		split_button.disabled = true
		surrender_button.disabled = true
		trump_button.disabled = not _can_use_selected_trump()
	else:
		stand_button.text = "STAND"
	_apply_accessibility_settings()
	if not gameplay_preview_mode:
		_save_active_run()
