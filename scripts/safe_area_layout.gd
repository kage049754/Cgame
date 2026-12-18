class_name SafeAreaLayout
extends RefCounted

static func calculate_insets(viewport_size: Vector2, screen_size: Vector2, safe_rect: Rect2i) -> Vector4:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return Vector4.ZERO
	if screen_size.x <= 0.0 or screen_size.y <= 0.0:
		return Vector4.ZERO
	if safe_rect.size.x <= 0 or safe_rect.size.y <= 0:
		return Vector4.ZERO
	# Android may report the physical panel in portrait coordinates while its
	# safe rectangle and the running viewport are already rotated to landscape.
	# Normalize the screen dimensions when the safe rectangle proves it uses the
	# viewport's coordinate orientation (for example, x=128..2274 on a 1080x2400 panel).
	var coordinate_screen_size := screen_size
	var viewport_is_landscape := viewport_size.x > viewport_size.y
	var screen_is_landscape := screen_size.x > screen_size.y
	if viewport_is_landscape != screen_is_landscape:
		var safe_right := safe_rect.position.x + safe_rect.size.x
		var safe_bottom := safe_rect.position.y + safe_rect.size.y
		var safe_rect_exceeds_physical_bounds := safe_right > screen_size.x or safe_bottom > screen_size.y
		var swapped_size := Vector2(screen_size.y, screen_size.x)
		var safe_rect_fits_swapped_bounds := safe_right <= swapped_size.x and safe_bottom <= swapped_size.y
		if safe_rect_exceeds_physical_bounds and safe_rect_fits_swapped_bounds:
			coordinate_screen_size = swapped_size
	var scale := Vector2(viewport_size.x / coordinate_screen_size.x, viewport_size.y / coordinate_screen_size.y)
	var safe_left_px := clampi(safe_rect.position.x, 0, int(coordinate_screen_size.x))
	var safe_top_px := clampi(safe_rect.position.y, 0, int(coordinate_screen_size.y))
	var safe_right_px := clampi(safe_rect.position.x + safe_rect.size.x, safe_left_px, int(coordinate_screen_size.x))
	var safe_bottom_px := clampi(safe_rect.position.y + safe_rect.size.y, safe_top_px, int(coordinate_screen_size.y))
	var left := float(safe_left_px) * scale.x
	var top := float(safe_top_px) * scale.y
	var right := float(coordinate_screen_size.x - safe_right_px) * scale.x
	var bottom := float(coordinate_screen_size.y - safe_bottom_px) * scale.y
	return Vector4(left, top, right, bottom)
