extends SceneTree
const MainScript = preload("res://scripts/main.gd")
const SUITS := [
	{"glyph":"♠","icon":"res://assets/art/suit_spade.svg","face":"res://assets/art/card_face_spade.svg"},
	{"glyph":"♥","icon":"res://assets/art/suit_heart.svg","face":"res://assets/art/card_face_heart.svg"},
	{"glyph":"♦","icon":"res://assets/art/suit_diamond.svg","face":"res://assets/art/card_face_diamond.svg"},
	{"glyph":"♣","icon":"res://assets/art/suit_club.svg","face":"res://assets/art/card_face_club.svg"}
]
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var helper := MainScript.new()
	for data in SUITS:
		var glyph := str(data["glyph"])
		var icon_path := str(data["icon"])
		var face_path := str(data["face"])
		_check(str(helper.call("_suit_texture_path", glyph)) == icon_path, "Suit %s should map to its pip icon." % glyph)
		_check(str(helper.call("_card_face_texture_path", glyph)) == face_path, "Suit %s should map to its own illustrated face." % glyph)
		var icon := load(icon_path) as Texture2D
		var face := load(face_path) as Texture2D
		_check(icon != null and icon.get_width() == 64 and icon.get_height() == 64, "Suit %s pip icon should import at 64x64." % glyph)
		_check(face != null and face.get_width() == 256 and face.get_height() == 384, "Suit %s face illustration should import at 256x384." % glyph)
	_check(str(helper.call("_card_face_texture_path", "?")) == "res://assets/art/card_face.svg", "Unknown suit should retain generic parchment fallback.")
	helper.free()
	print("CARD_ART_TEST: instantiate main scene")
	var game := preload("res://scenes/main.tscn").instantiate() as Node3D
	root.add_child(game)
	await process_frame
	print("CARD_ART_TEST: main scene ready")
	var container := HFlowContainer.new()
	game.add_child(container)
	for data in SUITS:
		var glyph := str(data["glyph"])
		var face_path := str(data["face"])
		for rank in range(2, 11):
			print("CARD_ART_TEST: checking %s rank %d" % [glyph, rank])
			game.call("_render_card_visuals", container, [{"rank":str(rank),"suit":glyph}], false)
			await process_frame
			var center := _get_suit_center(container)
			var grid := center.get_child(0) as GridContainer if center != null and center.get_child_count() > 0 else null
			var count := 0
			if grid != null:
				for child in grid.get_children():
					var pip := child as TextureRect
					if pip != null and pip.texture != null:
						count += 1
			_check(count == rank, "%s of %s should retain exactly %d pips." % [rank,glyph,rank])
			var panel := container.get_child(0) as PanelContainer if container.get_child_count() > 0 else null
			var style := panel.get_theme_stylebox("panel") as StyleBoxTexture if panel != null else null
			_check(style != null and style.texture != null and style.texture.resource_path == face_path, "%s of %s should use its suit-specific face." % [rank,glyph])
	print("CARD_ART_TEST: checking all twelve suit-specific court portraits")
	var portrait_helper := MainScript.new()
	var portrait_paths := {}
	for data in SUITS:
		var glyph := str(data["glyph"])
		var suit_key := str(data["face"]).get_file().trim_prefix("card_face_").trim_suffix(".svg")
		for rank in ["J", "Q", "K"]:
			var expected_path := "res://assets/art/courts/%s_%s.svg" % [rank.to_lower(), suit_key]
			var mapped_path := str(portrait_helper.call("_court_portrait_texture_path", rank, glyph))
			_check(mapped_path == expected_path, "%s of %s should map to its dedicated portrait." % [rank, glyph])
			_check(not portrait_paths.has(mapped_path), "Each court card should use a unique portrait asset.")
			portrait_paths[mapped_path] = true
			var portrait := load(mapped_path) as Texture2D
			_check(portrait != null and portrait.get_width() == 256 and portrait.get_height() == 320, "%s portrait should import at 256x320." % mapped_path)
			game.call("_render_card_visuals", container, [{"rank":rank,"suit":glyph}], false)
			await process_frame
			var court := _get_suit_center(container)
			var stack := court.get_child(0) as VBoxContainer if court != null and court.get_child_count() > 0 else null
			var portrait_node := stack.get_child(0) as TextureRect if stack != null and stack.get_child_count() >= 2 else null
			var suit_node := stack.get_child(1) as TextureRect if stack != null and stack.get_child_count() >= 2 else null
			_check(portrait_node != null and portrait_node.texture != null and portrait_node.texture.resource_path == expected_path, "Rendered %s of %s should display its dedicated portrait." % [rank, glyph])
			_check(suit_node != null and suit_node.texture != null and suit_node.texture.resource_path == str(data["icon"]), "Rendered %s of %s should retain its correct suit mark." % [rank, glyph])
	_check(portrait_paths.size() == 12, "The complete court deck should contain twelve unique portraits.")
	_check(str(portrait_helper.call("_court_portrait_texture_path", "J", "?")) == "res://assets/art/court_j.svg", "Unknown suit should retain the generic Jack portrait fallback.")
	_check(str(portrait_helper.call("_court_portrait_texture_path", "?", "♠")) == "res://assets/art/court_k.svg", "Unknown rank should retain a safe generic court portrait fallback.")
	portrait_helper.free()
	print("CARD_ART_TEST: checking Ace mark")
	game.call("_render_card_visuals", container, [{"rank":"A","suit":"♦"}], false)
	await process_frame
	var ace := _get_suit_center(container)
	_check(ace != null and ace.get_child_count() > 0 and (ace.get_child(0) as TextureRect).texture != null, "Ace center mark should retain its diamond icon.")
	print("CARD_ART_TEST: checking hidden House back")
	game.call("_render_card_visuals", container, [{"rank":"9","suit":"♣"},{"rank":"K","suit":"♠"}], true)
	await process_frame
	var hidden := container.get_child(1) as PanelContainer if container.get_child_count() > 1 else null
	var back := hidden.get_child(0) as TextureRect if hidden != null and hidden.get_child_count() > 0 else null
	_check(back != null and back.texture != null and back.texture.resource_path == "res://assets/art/card_back.svg", "Hidden dealer card should retain the House back.")
	var audio_director := game.get("audio") as Node
	var audio_shutdown_ok: bool = await audio_director.call("shutdown_audio") if audio_director != null else false
	_check(audio_shutdown_ok, "Card-art test should await complete AudioServer playback release before freeing the main scene.")
	game.queue_free()
	await process_frame
	await process_frame
	if failures > 0:
		push_error("%d card-art test(s) failed." % failures)
	else:
		print("CARD ART TESTS: PASS (four suit illustrations, 2-10 pip counts, court portraits and hidden back)")
	quit(1 if failures > 0 else 0)
func _get_suit_center(container: HFlowContainer) -> CenterContainer:
	if container == null or container.get_child_count() == 0:
		return null
	var panel := container.get_child(0) as PanelContainer
	if panel == null or panel.get_child_count() == 0:
		return null
	var layout := panel.get_child(0) as VBoxContainer
	if layout == null or layout.get_child_count() < 2:
		return null
	return layout.get_child(1) as CenterContainer
func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
