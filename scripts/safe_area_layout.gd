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
	var left := maxf(0.0, float(safe_rect.position.x) * scale.x)
	var top := maxf(0.0, float(safe_rect.position.y) * scale.y)
	var right := maxf(0.0, float(screen_size.x - safe_rect.position.x - safe_rect.size.x) * scale.x)
	var bottom := maxf(0.0, float(screen_size.y - safe_rect.position.y - safe_rect.size.y) * scale.y)
	return Vector4(left, top, right, bottom)
