extends SceneTree

const Accessibility = preload("res://scripts/accessibility_settings.gd")

var failures := 0

func _initialize() -> void:
	var defaults := Accessibility.defaults()
	_check(not bool(defaults.reduced_motion), "Reduced motion should be disabled by default.")
	_check(not bool(defaults.high_contrast), "High contrast should be disabled by default.")
	_check(bool(defaults.vibration_enabled), "Haptic feedback should be enabled by default.")
	_check(is_equal_approx(float(defaults.text_scale), 1.0), "Text scale should default to 100%.")
	var normalized := Accessibility.normalize({
		"reduced_motion": true,
		"high_contrast": true,
		"vibration_enabled": false,
		"text_scale": 1.19
	})
	_check(bool(normalized.reduced_motion) and bool(normalized.high_contrast), "Boolean accessibility settings should be retained.")
	_check(not bool(normalized.vibration_enabled), "Disabled haptics should remain disabled.")
	_check(is_equal_approx(float(normalized.text_scale), 1.15), "Text scale should snap to the nearest supported size.")
	var clamped := Accessibility.normalize({"text_scale": 9.0})
	_check(is_equal_approx(float(clamped.text_scale), 1.3), "Text scale should clamp to the largest supported size.")
	var path := "user://accessibility_settings_test.cfg"
	_check(Accessibility.save_settings(normalized, path), "Accessibility settings should save to disk.")
	var loaded := Accessibility.load_settings(path)
	_check(loaded == normalized, "Saved accessibility settings should load without changes.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if failures > 0:
		push_error("%d accessibility settings test(s) failed." % failures)
		quit(1)
	else:
		print("Accessibility settings tests passed.")
		quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
