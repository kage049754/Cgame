extends Node

var player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var music_state := "menu"
var music_transition_tween: Tween
const SAMPLE_RATE := 22050
const SETTINGS_PATH := "user://audio_settings.cfg"
const SFX_BUS := "SFX"
const MUSIC_BUS := "Music"
const AMBIENCE_BUS := "Ambience"

var music_volume := 0.48
var sfx_volume := 0.78
var ambience_volume := 0.28
var music_enabled := true
var sfx_enabled := true
var ambience_enabled := true

func _exit_tree() -> void:
	_release_audio_resources()

func shutdown_audio() -> void:
	# Stop active voices first, then allow the audio server to process the stop
	# before their generated streams and player nodes are destroyed.
	if music_transition_tween != null and music_transition_tween.is_running():
		music_transition_tween.kill()
	for candidate in [player, music_player, ambience_player]:
		var audio_player := candidate as AudioStreamPlayer
		if audio_player != null and is_instance_valid(audio_player):
			audio_player.stop()
	await get_tree().create_timer(0.15).timeout
	_release_audio_resources()
	await get_tree().process_frame

func _release_audio_resources() -> void:
	if music_transition_tween != null:
		if music_transition_tween.is_running():
			music_transition_tween.kill()
		music_transition_tween = null
	var players_to_release: Array[AudioStreamPlayer] = []
	for candidate in [player, music_player, ambience_player]:
		var audio_player := candidate as AudioStreamPlayer
		if audio_player == null or not is_instance_valid(audio_player):
			continue
		audio_player.stop()
		audio_player.stream = null
		players_to_release.append(audio_player)
	# AudioStreamPlayer owns an internal AudioStreamPlayback reference. Free
	# the nodes immediately so playback objects are released before engine exit.
	for audio_player in players_to_release:
		# The graceful path waits for AudioServer before reaching this free().
		audio_player.free()
	player = null
	music_player = null
	ambience_player = null

func _ready() -> void:
	_ensure_audio_bus(SFX_BUS)
	_ensure_audio_bus(MUSIC_BUS)
	_ensure_audio_bus(AMBIENCE_BUS)
	_load_settings()
	player = AudioStreamPlayer.new()
	player.name = "SFXPlayer"
	player.bus = SFX_BUS
	add_child(player)
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = MUSIC_BUS
	music_player.stream = _build_music_loop(music_state)
	add_child(music_player)
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "AmbiencePlayer"
	ambience_player.bus = AMBIENCE_BUS
	ambience_player.stream = _build_ambience_loop()
	add_child(ambience_player)
	_apply_volumes()
	if music_enabled:
		music_player.play()
	if ambience_enabled:
		ambience_player.play()

func _ensure_audio_bus(bus_name: String) -> int:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		AudioServer.add_bus()
		bus_index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")
	return bus_index

func _set_bus_mix(bus_name: String, volume: float, enabled: bool) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	AudioServer.set_bus_volume_linear(bus_index, maxf(0.0001, volume))
	AudioServer.set_bus_mute(bus_index, not enabled or volume <= 0.0)

func _build_music_loop(state: String = "menu") -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 8
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var roots := [130.81, 103.83, 116.54, 130.81]
	match state:
		"survival":
			roots = [110.0, 130.81, 146.83, 123.47]
		"dungeon":
			roots = [98.0, 116.54, 130.81, 103.83]
		"boss":
			roots = [82.41, 92.5, 110.0, 73.42]
		"victory":
			roots = [196.0, 246.94, 293.66, 392.0]
		"defeat":
			roots = [110.0, 98.0, 82.41, 73.42]
	for frame in range(frames):
		var time := float(frame) / float(SAMPLE_RATE)
		var bar := int(time / 2.0) % roots.size()
		var previous := (bar + roots.size() - 1) % roots.size()
		var bar_progress := fmod(time, 2.0)
		var blend := smoothstep(0.0, 0.16, bar_progress)
		var root := lerpf(roots[previous], roots[bar], blend)
		var chord := sin(TAU * root * time) * 0.34
		chord += sin(TAU * root * 1.1892 * time) * 0.23
		chord += sin(TAU * root * 1.4983 * time) * 0.18
		chord += sin(TAU * root * 2.0 * time) * 0.07
		var pulse := 0.82 + 0.18 * sin(TAU * 0.25 * time)
		var sample := chord * pulse * 0.075
		bytes.encode_s16(frame * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func set_music_state(state: String) -> void:
	var next_state := state if ["menu", "survival", "dungeon", "boss", "victory", "defeat"].has(state) else "menu"
	if music_state == next_state:
		return
	music_state = next_state
	if music_player == null:
		return
	if music_transition_tween != null and music_transition_tween.is_running():
		music_transition_tween.kill()
	var target_volume := 0.0 if music_enabled else -80.0
	music_transition_tween = create_tween()
	music_transition_tween.tween_property(music_player, "volume_db", -80.0, 0.16).set_trans(Tween.TRANS_SINE)
	music_transition_tween.tween_callback(func() -> void:
		music_player.stream = _build_music_loop(music_state)
		if music_enabled:
			# Assigning a new stream may stop the current playback. Always restart
			# so the new state loop begins at its first frame.
			music_player.play()
	)
	music_transition_tween.tween_property(music_player, "volume_db", target_volume, 0.32).set_trans(Tween.TRANS_SINE)

func _build_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 6
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for frame in range(frames):
		var time := float(frame) / float(SAMPLE_RATE)
		var low_drone := sin(TAU * 49.0 * time) * 0.48
		low_drone += sin(TAU * 73.42 * time) * 0.24
		low_drone += sin(TAU * 98.0 * time) * 0.12
		var slow_wind := sin(TAU * 0.17 * time) * 0.5 + 0.5
		var sample := low_drone * (0.55 + slow_wind * 0.25) * 0.035
		bytes.encode_s16(frame * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	music_volume = clampf(float(config.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)
	ambience_volume = clampf(float(config.get_value("audio", "ambience_volume", ambience_volume)), 0.0, 1.0)
	music_enabled = bool(config.get_value("audio", "music_enabled", music_enabled))
	sfx_enabled = bool(config.get_value("audio", "sfx_enabled", sfx_enabled))
	ambience_enabled = bool(config.get_value("audio", "ambience_enabled", ambience_enabled))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "ambience_volume", ambience_volume)
	config.set_value("audio", "music_enabled", music_enabled)
	config.set_value("audio", "sfx_enabled", sfx_enabled)
	config.set_value("audio", "ambience_enabled", ambience_enabled)
	config.save(SETTINGS_PATH)

func _apply_volumes() -> void:
	# Keep all player nodes at unity gain; independent mix controls live on
	# dedicated buses so effects, music, and ambience can be processed separately.
	if player != null:
		player.volume_db = 0.0
	if ambience_player != null:
		ambience_player.volume_db = 0.0
	_set_bus_mix(SFX_BUS, sfx_volume, sfx_enabled)
	_set_bus_mix(MUSIC_BUS, music_volume, music_enabled)
	_set_bus_mix(AMBIENCE_BUS, ambience_volume, ambience_enabled)

func get_settings() -> Dictionary:
	return {
		"music_volume": music_volume, "sfx_volume": sfx_volume, "ambience_volume": ambience_volume,
		"music_enabled": music_enabled, "sfx_enabled": sfx_enabled, "ambience_enabled": ambience_enabled
	}

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func set_ambience_volume(value: float) -> void:
	ambience_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	_apply_volumes()
	if enabled and music_player != null:
		if music_transition_tween != null and music_transition_tween.is_running():
			music_transition_tween.kill()
			music_transition_tween = null
			music_player.stream = _build_music_loop(music_state)
		music_player.volume_db = -80.0
		if not music_player.playing:
			music_player.play()
		var enable_tween := create_tween()
		music_transition_tween = enable_tween
		enable_tween.tween_property(music_player, "volume_db", 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_save_settings()

func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	_apply_volumes()
	_save_settings()

func set_ambience_enabled(enabled: bool) -> void:
	ambience_enabled = enabled
	_apply_volumes()
	if enabled and ambience_player != null and not ambience_player.playing:
		ambience_player.play()
	_save_settings()

func _play_notes(notes: Array[float], note_duration: float, volume: float, noise_level: float = 0.0) -> void:
	if notes.is_empty() or not sfx_enabled or sfx_volume <= 0.0:
		return
	var frames_per_note := maxi(1, int(SAMPLE_RATE * note_duration))
	var total_frames := frames_per_note * notes.size()
	var bytes := PackedByteArray()
	bytes.resize(total_frames * 2)
	for frame in range(total_frames):
		var note_index := mini(int(frame / frames_per_note), notes.size() - 1)
		var note_frame := frame % frames_per_note
		var frequency := notes[note_index]
		var time := float(note_frame) / float(SAMPLE_RATE)
		var progress := float(note_frame) / float(frames_per_note)
		var attack := minf(1.0, float(note_frame) / maxf(1.0, float(SAMPLE_RATE) * 0.008))
		var release := pow(1.0 - progress, 1.65)
		var fundamental := sin(TAU * frequency * time)
		var overtone := sin(TAU * frequency * 2.01 * time) * 0.22
		var upper_harmonic := sin(TAU * frequency * 3.98 * time) * 0.07
		var noise := randf_range(-1.0, 1.0) * noise_level * (1.0 - progress)
		var sample := (fundamental + overtone + upper_harmonic + noise) * attack * release * volume
		bytes.encode_s16(frame * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	player.stream = stream
	player.play()

func play_tone(frequency: float, duration: float = 0.08, volume: float = 0.12) -> void:
	_play_notes([frequency], duration, volume)

func card_draw() -> void:
	_play_notes([760.0, 570.0], 0.035, 0.075, 0.20)

func win() -> void:
	_play_notes([523.25, 659.25, 783.99], 0.095, 0.11, 0.015)

func lose() -> void:
	_play_notes([220.0, 174.61, 130.81], 0.12, 0.12, 0.025)

func select() -> void:
	_play_notes([440.0], 0.045, 0.06)

func reward() -> void:
	_play_notes([523.25, 659.25, 783.99, 1046.5], 0.075, 0.10, 0.01)

func route() -> void:
	_play_notes([392.0, 493.88, 587.33], 0.09, 0.075, 0.005)

func boss_intro() -> void:
	_play_notes([146.83, 110.0, 82.41, 65.41], 0.14, 0.13, 0.035)

func victory() -> void:
	_play_notes([392.0, 493.88, 587.33, 783.99, 987.77], 0.13, 0.12, 0.01)

func defeat() -> void:
	_play_notes([293.66, 220.0, 196.0, 146.83, 110.0], 0.16, 0.12, 0.02)

func attack() -> void:
	_play_notes([196.0, 261.63, 155.56], 0.055, 0.085, 0.12)

func shield() -> void:
	_play_notes([392.0, 587.33], 0.07, 0.075, 0.01)

func heal() -> void:
	_play_notes([523.25, 659.25, 880.0], 0.075, 0.07, 0.005)
