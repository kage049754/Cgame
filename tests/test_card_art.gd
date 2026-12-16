extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const SUITS := [
	{"glyph": "♠", "path": "res://assets/art/suit_spade.svg"},
	{"glyph": "♥", "path": "res://assets/art/suit_heart.svg"},
	{"glyph": "♦", "path": "res://assets/art/suit_diamond.svg"},
	{"glyph": "♣", "path": "res://assets/art/suit_club.svg"}
]
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var helper := MainScript.new()
	for suit_data in SUITS:
		var glyph := str(suit_data["glyph"])
		var expected_path := str(suit_data["path"])
		var mapped_path := str(helper.call("_suit_texture_path", glyph))
		_check(mapped_path == expected_path, "Suit %s should map to its original SVG asset." % glyph)
		var texture := load(mapped_path) as Texture2D
		_check(texture != null, "Suit %s SVG should import as a Texture2D." % glyph)
		if texture != null:
			_check(texture.get_width() == 64 and texture.get_height() == 64, "Suit %s icon should import at 64x64." % glyph)
	helper.free()

	var game := preload("res://scenes/main.tscn").instantiate() as Node3D
	root.add_child(game)
	await process_frame
	var card_container := HFlowContainer.new()
	game.add_child(card_container)

	game.call("_render_card_visuals", card_container, [{"rank": "8", "suit": "♠"}], false)
	await process_frame
	var numeric_center := _get_suit_center(card_container)
	var pip_grid := numeric_center.get_child(0) as GridContainer if numeric_center != null and numeric_center.get_child_count() > 0 else null
	var filled_pips := 0
	if pip_grid != null:
		for pip_cell in pip_grid.get_children():
			var pip_icon := pip_cell as TextureRect
			if pip_icon != null and pip_icon.texture != null:
				filled_pips += 1
	_check(filled_pips == 8, "Eight of spades should render eight original TextureRect suit icons.")

	game.call("_render_card_visuals", card_container, [{"rank": "K", "suit": "♥"}], false)
	await process_frame
	var court_center := _get_suit_center(card_container)
	var court_stack := court_center.get_child(0) as VBoxContainer if court_center != null and court_center.get_child_count() > 0 else null
	var court_mark := court_stack.get_child(1) as TextureRect if court_stack != null and court_stack.get_child_count() > 1 else null
	_check(court_mark != null and court_mark.texture != null, "King court portrait should use the original heart suit icon.")

	game.call("_render_card_visuals", card_container, [{"rank": "A", "suit": "♦"}], false)
	await process_frame
	var ace_center := _get_suit_center(card_container)
	var ace_mark := ace_center.get_child(0) as TextureRect if ace_center != null and ace_center.get_child_count() > 0 else null
	_check(ace_mark != null and ace_mark.texture != null, "Ace center mark should use the original diamond suit icon.")
	game.queue_free()
	await process_frame
	if failures > 0:
		push_error("%d card-art test(s) failed." % failures)
	else:
		print("CARD ART TESTS: PASS (four original 64x64 vector suit icons)")
	quit(1 if failures > 0 else 0)

func _get_suit_center(container: HFlowContainer) -> CenterContainer:
	if container == null or container.get_child_count() == 0:
		return null
	var card_panel := container.get_child(0) as PanelContainer
	if card_panel == null or card_panel.get_child_count() == 0:
		return null
	var face_layout := card_panel.get_child(0) as VBoxContainer
	if face_layout == null or face_layout.get_child_count() < 2:
		return null
	return face_layout.get_child(1) as CenterContainer

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
