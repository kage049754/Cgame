extends SceneTree

const Opponents = preload("res://scripts/opponent_visuals.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	var visual := Opponents.new()
	root.add_child(visual)
	_test_each_opponent_builds_a_distinct_model(visual)
	_test_unknown_opponent_falls_back_to_dealer(visual)
	visual.queue_free()
	if failures == 0:
		print("OPPONENT VISUAL TESTS: PASS (%d suites)" % suites)
	else:
		push_error("OPPONENT VISUAL TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("OPPONENT VISUAL CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _first_material_color(visual: Node3D) -> Color:
	if visual.get_child_count() == 0:
		return Color.BLACK
	var part := visual.get_child(0) as MeshInstance3D
	if part == null or part.material_override == null:
		return Color.BLACK
	return (part.material_override as StandardMaterial3D).albedo_color

func _test_each_opponent_builds_a_distinct_model(visual: Node3D) -> void:
	_begin_suite()
	visual.call("show_opponent", "THE DEALER")
	var dealer_parts := visual.get_child_count()
	var dealer_color := _first_material_color(visual)
	_check(dealer_parts >= 8, "Dealer model should contain multiple staged mesh parts.")
	visual.call("show_opponent", "THE SHARK")
	var shark_parts := visual.get_child_count()
	var shark_color := _first_material_color(visual)
	_check(shark_parts >= 8, "Shark model should contain multiple staged mesh parts.")
	_check(shark_color != dealer_color, "Shark silhouette should use a distinct material palette.")
	visual.call("show_opponent", "THE REAPER")
	var reaper_parts := visual.get_child_count()
	var reaper_color := _first_material_color(visual)
	_check(reaper_parts >= 8, "Reaper model should contain multiple staged mesh parts.")
	_check(reaper_color != dealer_color and reaper_color != shark_color, "Reaper silhouette should use a distinct material palette.")

func _test_unknown_opponent_falls_back_to_dealer(visual: Node3D) -> void:
	_begin_suite()
	visual.call("show_opponent", "UNKNOWN")
	_check(visual.get_child_count() >= 8, "Unknown opponent IDs should safely render the Dealer fallback.")
