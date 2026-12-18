extends SceneTree

const SafeArea = preload("res://scripts/safe_area_layout.gd")

var failures := 0
var suites := 0

func _initialize() -> void:
	_test_full_screen_has_no_insets()
	_test_notch_insets_scale_to_viewport()
	_test_invalid_dimensions_fall_back_safely()
	_test_safe_rect_is_clamped()
	_test_landscape_cutouts_scale_correctly()
	_test_landscape_viewport_with_portrait_physical_screen()
	if failures == 0:
		print("SAFE AREA LAYOUT TESTS: PASS (%d suites)" % suites)
	else:
		push_error("SAFE AREA LAYOUT TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("SAFE AREA CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_full_screen_has_no_insets() -> void:
	_begin_suite()
	var insets := SafeArea.calculate_insets(Vector2(1080, 2400), Vector2(1080, 2400), Rect2i(0, 0, 1080, 2400))
	_check(insets == Vector4.ZERO, "A full-screen safe rectangle should produce zero insets.")

func _test_notch_insets_scale_to_viewport() -> void:
	_begin_suite()
	var insets := SafeArea.calculate_insets(Vector2(540, 1200), Vector2(1080, 2400), Rect2i(40, 100, 1000, 2200))
	_check(is_equal_approx(insets.x, 20.0) and is_equal_approx(insets.y, 50.0), "Left and top cutouts should scale to viewport coordinates.")
	_check(is_equal_approx(insets.z, 20.0) and is_equal_approx(insets.w, 50.0), "Right and bottom cutouts should scale to viewport coordinates.")

func _test_invalid_dimensions_fall_back_safely() -> void:
	_begin_suite()
	_check(SafeArea.calculate_insets(Vector2.ZERO, Vector2(1080, 2400), Rect2i(0, 0, 1080, 2400)) == Vector4.ZERO, "Zero viewport dimensions should fall back to zero insets.")
	_check(SafeArea.calculate_insets(Vector2(540, 1200), Vector2.ZERO, Rect2i(0, 0, 1080, 2400)) == Vector4.ZERO, "Unknown screen dimensions should fall back to zero insets.")

func _test_safe_rect_is_clamped() -> void:
	_begin_suite()
	var insets := SafeArea.calculate_insets(Vector2(100, 200), Vector2(100, 200), Rect2i(-20, -10, 150, 250))
	_check(insets == Vector4.ZERO, "Out-of-bounds safe rectangles should be clamped to the physical display.")


func _test_landscape_viewport_with_portrait_physical_screen() -> void:
	_begin_suite()
	# Android's physical panel remains 1080x2400 while the app and safe rect
	# are rotated to a 2400x1080 landscape coordinate space.
	var insets := SafeArea.calculate_insets(Vector2(1200, 540), Vector2(1080, 2400), Rect2i(128, 0, 2146, 1080))
	_check(is_equal_approx(insets.x, 64.0) and is_equal_approx(insets.z, 63.0), "Rotated landscape safe rect should use swapped physical screen dimensions.")
	_check(is_equal_approx(insets.y, 0.0) and is_equal_approx(insets.w, 0.0), "Rotated landscape safe rect must not create a false bottom inset.")

func _test_landscape_cutouts_scale_correctly() -> void:
	_begin_suite()
	var insets := SafeArea.calculate_insets(Vector2(1200, 540), Vector2(2400, 1080), Rect2i(100, 0, 2200, 1040))
	_check(is_equal_approx(insets.x, 50.0) and is_equal_approx(insets.z, 50.0), "Landscape side cutouts should scale correctly.")
	_check(is_equal_approx(insets.w, 20.0), "Landscape bottom gesture inset should scale correctly.")
