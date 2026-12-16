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
	if failures > 0:
		push_error("%d card-art test(s) failed." % failures)
	else:
		print("CARD ART TESTS: PASS (four original 64x64 vector suit icons)")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
