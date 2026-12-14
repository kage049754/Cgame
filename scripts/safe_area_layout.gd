class_name SafeAreaLayout
extends RefCounted

static func calculate_insets(viewport_size: Vector2, screen_size: Vector2, safe_rect: Rect2i) -> Vector4:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return Vector4.ZERO
	if screen_size.x <= 0.0 or screen_size.y <= 0.0:
		return Vector4.ZERO
	if safe_rect.size.x <= 0 or safe_rect.size.y <= 0:
		return Vector4.ZERO
	var scale := Vector2(viewport_size.x / screen_size.x, viewport_size.y / screen_size.y)
	var safe_left_px := clampi(safe_rect.position.x, 0, screen_size.x)
	var safe_top_px := clampi(safe_rect.position.y, 0, screen_size.y)
	var safe_right_px := clampi(safe_rect.position.x + safe_rect.size.x, safe_left_px, screen_size.x)
	var safe_bottom_px := clampi(safe_rect.position.y + safe_rect.size.y, safe_top_px, screen_size.y)
	var left := float(safe_left_px) * scale.x
	var top := float(safe_top_px) * scale.y
	var right := float(screen_size.x - safe_right_px) * scale.x
	var bottom := float(screen_size.y - safe_bottom_px) * scale.y
	return Vector4(left, top, right, bottom)
