class_name AccessibilitySettings
extends RefCounted

const SETTINGS_PATH := "user://accessibility_settings.cfg"

static func defaults() -> Dictionary:
	return {
		"reduced_motion": false,
		"high_contrast": false,
		"vibration_enabled": true,
		"text_scale": 1.0
	}

static func normalize(source: Dictionary) -> Dictionary:
	var result := defaults()
	result["reduced_motion"] = bool(source.get("reduced_motion", result["reduced_motion"]))
	result["high_contrast"] = bool(source.get("high_contrast", result["high_contrast"]))
	result["vibration_enabled"] = bool(source.get("vibration_enabled", result["vibration_enabled"]))
	var requested_scale := clampf(float(source.get("text_scale", 1.0)), 1.0, 1.3)
	if requested_scale < 1.075:
		result["text_scale"] = 1.0
	elif requested_scale < 1.225:
		result["text_scale"] = 1.15
	else:
		result["text_scale"] = 1.3
	return result

static func load_settings(path: String = SETTINGS_PATH) -> Dictionary:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return defaults()
	return normalize({
		"reduced_motion": config.get_value("accessibility", "reduced_motion", false),
		"high_contrast": config.get_value("accessibility", "high_contrast", false),
		"vibration_enabled": config.get_value("accessibility", "vibration_enabled", true),
		"text_scale": config.get_value("accessibility", "text_scale", 1.0)
	})

static func save_settings(source: Dictionary, path: String = SETTINGS_PATH) -> bool:
	var settings := normalize(source)
	var config := ConfigFile.new()
	for key in settings.keys():
		config.set_value("accessibility", str(key), settings[key])
	return config.save(path) == OK
