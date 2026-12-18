extends SceneTree

const AudioDirectorScript = preload("res://scripts/audio_director.gd")
const MUSIC_STATES := ["menu", "survival", "dungeon", "boss", "victory", "defeat"]
const AMBIENCE_STATES := ["menu", "table", "survival", "dungeon", "boss", "victory", "defeat"]
const EFFECTS := [
	"card_draw", "select", "win", "lose", "reward", "route",
	"boss_intro", "victory", "defeat", "attack", "shield", "heal"
]

var failures := 0
var suites := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_all_original_wav_resources()
	_test_all_original_music_resources()
	_test_all_original_ambience_resources()
	await _test_audio_director_dispatch_and_shutdown()
	if failures == 0:
		print("AUDIO DIRECTOR TESTS: PASS (%d suites)" % suites)
	else:
		push_error("AUDIO DIRECTOR TESTS: FAIL (%d checks across %d suites)" % [failures, suites])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("AUDIO DIRECTOR CHECK FAILED: " + message)

func _begin_suite() -> void:
	suites += 1

func _test_all_original_wav_resources() -> void:
	_begin_suite()
	var previous_buffers: Array[PackedByteArray] = []
	for effect in EFFECTS:
		var path: String = "res://assets/audio/sfx/" + str(effect) + ".wav"
		_check(FileAccess.file_exists(path), "Original WAV source exists: " + effect)
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		_check(file != null, "Original WAV source can be opened: " + effect)
		if file == null:
			continue
		var wav_bytes := file.get_buffer(file.get_length())
		file.close()
		_check(wav_bytes.size() >= 44, "WAV source contains a complete header and samples: " + effect)
		if wav_bytes.size() < 44:
			continue
		_check(wav_bytes.slice(0, 4).get_string_from_ascii() == "RIFF", "Source uses RIFF WAV container: " + effect)
		_check(wav_bytes.slice(8, 12).get_string_from_ascii() == "WAVE", "Source identifies WAVE format: " + effect)
		_check(wav_bytes.decode_u16(22) == 1, "Source is mono: " + effect)
		_check(wav_bytes.decode_u32(24) == 22050, "Source uses 22050 Hz sample rate: " + effect)
		_check(wav_bytes.decode_u16(34) == 16, "Source contains original 16-bit PCM: " + effect)
		var data_offset := -1
		var data_size := 0
		var chunk_offset := 12
		while chunk_offset + 8 <= wav_bytes.size():
			var chunk_id := wav_bytes.slice(chunk_offset, chunk_offset + 4).get_string_from_ascii()
			var chunk_size := int(wav_bytes.decode_u32(chunk_offset + 4))
			if chunk_id == "data":
				data_offset = chunk_offset + 8
				data_size = chunk_size
				break
			chunk_offset += 8 + chunk_size + (chunk_size % 2)
		_check(data_offset >= 0 and data_offset + data_size <= wav_bytes.size(), "WAV data chunk is valid: " + effect)
		if data_offset < 0 or data_offset + data_size > wav_bytes.size():
			continue
		var pcm := wav_bytes.slice(data_offset, data_offset + data_size)
		_check(pcm.size() >= 4096 and pcm.size() % 2 == 0, "Original PCM sample is non-trivial and aligned: " + effect)
		if pcm.size() < 2:
			continue
		var peak_sample := 0
		var sum_squares := 0.0
		for offset in range(0, pcm.size(), 2):
			var sample := pcm.decode_s16(offset)
			peak_sample = maxi(peak_sample, absi(sample))
			sum_squares += float(sample) * float(sample)
		var peak_level := float(peak_sample) / 32767.0
		var rms_level := sqrt(sum_squares / float(pcm.size() / 2)) / 32767.0
		_check(peak_level >= 0.68 and peak_level <= 0.72, "Original PCM peak is normalized near -3 dBFS with headroom: " + effect)
		_check(rms_level >= 0.005 and rms_level <= 0.45, "Original PCM RMS is audible without excessive sustained energy: " + effect)
		var source_duration := float(data_size) / 2.0 / 22050.0
		_check(source_duration >= 0.08 and source_duration <= 1.5, "Original WAV duration stays within the designed cue range: " + effect)
		for prior in previous_buffers:
			_check(pcm != prior, "Each gameplay cue has a distinct original PCM waveform: " + effect)
		previous_buffers.append(pcm)
		var stream := load(path) as AudioStreamWAV
		_check(stream != null, "Resource imports as AudioStreamWAV: " + effect)
		if stream != null:
			_check(stream.mix_rate == 22050, "Imported stream uses the 22050 Hz project sample rate: " + effect)
			_check(not stream.stereo, "Imported stream is mono: " + effect)
			_check(stream.get_length() >= 0.08 and stream.get_length() <= 1.5, "Imported stream duration is valid: " + effect)

func _test_all_original_music_resources() -> void:
	_begin_suite()
	var previous_buffers: Array[PackedByteArray] = []
	for state in MUSIC_STATES:
		var path: String = "res://assets/audio/music/" + str(state) + ".wav"
		_check(FileAccess.file_exists(path), "Original arranged music WAV exists: " + state)
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		_check(file != null, "Music WAV can be opened: " + state)
		if file == null:
			continue
		var wav_bytes := file.get_buffer(file.get_length())
		file.close()
		_check(wav_bytes.size() >= 44, "Music WAV contains a complete header and samples: " + state)
		if wav_bytes.size() < 44:
			continue
		_check(wav_bytes.slice(0, 4).get_string_from_ascii() == "RIFF", "Music uses RIFF WAV container: " + state)
		_check(wav_bytes.slice(8, 12).get_string_from_ascii() == "WAVE", "Music identifies WAVE format: " + state)
		_check(wav_bytes.decode_u16(22) == 1, "Music source is mono: " + state)
		_check(wav_bytes.decode_u32(24) == 22050, "Music uses 22050 Hz sample rate: " + state)
		_check(wav_bytes.decode_u16(34) == 16, "Music uses 16-bit PCM: " + state)
		var data_size := int(wav_bytes.decode_u32(40))
		_check(data_size >= 22050 * 2 * 10 and data_size % 2 == 0, "Music contains at least ten seconds of aligned PCM: " + state)
		_check(44 + data_size <= wav_bytes.size(), "Music data chunk fits the WAV file: " + state)
		if 44 + data_size > wav_bytes.size():
			continue
		var pcm := wav_bytes.slice(44, 44 + data_size)
		var peak_sample := 0
		var sum_squares := 0.0
		for offset in range(0, pcm.size(), 2):
			var sample := pcm.decode_s16(offset)
			peak_sample = maxi(peak_sample, absi(sample))
			sum_squares += float(sample) * float(sample)
		var peak_level := float(peak_sample) / 32767.0
		var rms_level := sqrt(sum_squares / float(pcm.size() / 2)) / 32767.0
		_check(peak_level >= 0.65 and peak_level <= 0.72, "Music peak is normalized with headroom: " + state)
		_check(rms_level >= 0.015 and rms_level <= 0.50, "Music RMS is audible without excessive sustained energy: " + state)
		for prior in previous_buffers:
			_check(pcm != prior, "Each game state has a distinct original music arrangement: " + state)
		previous_buffers.append(pcm)
		var stream := load(path) as AudioStreamWAV
		_check(stream != null, "Music imports as AudioStreamWAV: " + state)
		if stream != null:
			_check(stream.mix_rate == 22050 and not stream.stereo, "Imported music format matches the project mix: " + state)
			_check(stream.get_length() >= 10.0 and stream.get_length() <= 13.0, "Imported music duration is valid: " + state)

func _test_all_original_ambience_resources() -> void:
	_begin_suite()
	var previous_buffers: Array[PackedByteArray] = []
	for state in AMBIENCE_STATES:
		var path: String = "res://assets/audio/ambience/" + str(state) + ".wav"
		_check(FileAccess.file_exists(path), "Original state-aware ambience WAV exists: " + state)
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		_check(file != null, "Ambience WAV can be opened: " + state)
		if file == null:
			continue
		var wav_bytes := file.get_buffer(file.get_length())
		file.close()
		_check(wav_bytes.size() >= 44, "Ambience WAV contains a complete header and samples: " + state)
		if wav_bytes.size() < 44:
			continue
		_check(wav_bytes.slice(0, 4).get_string_from_ascii() == "RIFF", "Ambience uses RIFF WAV container: " + state)
		_check(wav_bytes.slice(8, 12).get_string_from_ascii() == "WAVE", "Ambience identifies WAVE format: " + state)
		_check(wav_bytes.decode_u16(22) == 1, "Ambience source is mono: " + state)
		_check(wav_bytes.decode_u32(24) == 22050, "Ambience uses 22050 Hz sample rate: " + state)
		_check(wav_bytes.decode_u16(34) == 16, "Ambience uses 16-bit PCM: " + state)
		var data_size := int(wav_bytes.decode_u32(40))
		_check(data_size >= 22050 * 2 * 7 and data_size % 2 == 0, "Ambience contains a non-trivial aligned loop: " + state)
		_check(44 + data_size <= wav_bytes.size(), "Ambience data chunk fits the WAV file: " + state)
		if 44 + data_size > wav_bytes.size():
			continue
		var pcm := wav_bytes.slice(44, 44 + data_size)
		var peak_sample := 0
		var sum_squares := 0.0
		var sum_samples := 0.0
		for offset in range(0, pcm.size(), 2):
			var sample := pcm.decode_s16(offset)
			peak_sample = maxi(peak_sample, absi(sample))
			sum_squares += float(sample) * float(sample)
			sum_samples += float(sample)
		var peak_level := float(peak_sample) / 32767.0
		var rms_level := sqrt(sum_squares / float(pcm.size() / 2)) / 32767.0
		var mean_level := absf(sum_samples / float(pcm.size() / 2)) / 32767.0
		var first_sample := absf(float(pcm.decode_s16(0)))
		var last_sample := absf(float(pcm.decode_s16(pcm.size() - 2)))
		_check(peak_level >= 0.14 and peak_level <= 0.17, "Ambience peak remains quiet beneath music/SFX: " + state)
		_check(rms_level >= 0.035 and rms_level <= 0.08, "Ambience RMS remains present but restrained: " + state)
		_check(mean_level <= 0.01, "Ambience waveform has no meaningful DC offset: " + state)
		_check(absf(first_sample - last_sample) <= 8.0, "Ambience loop endpoints are click-safe: " + state)
		for prior in previous_buffers:
			_check(pcm != prior, "Each ambience state has a distinct original waveform: " + state)
		previous_buffers.append(pcm)
		var stream := load(path) as AudioStreamWAV
		_check(stream != null, "Ambience imports as AudioStreamWAV: " + state)
		if stream != null:
			_check(stream.mix_rate == 22050 and not stream.stereo, "Imported ambience format matches the project mix: " + state)
			_check(stream.get_length() >= 7.9 and stream.get_length() <= 8.1, "Imported ambience duration is valid: " + state)

func _test_audio_director_dispatch_and_shutdown() -> void:
	_begin_suite()
	var director := AudioDirectorScript.new()
	root.add_child(director)
	await process_frame
	_check(director.player != null, "SFX AudioStreamPlayer is initialized.")
	_check(director.player.bus == "SFX", "SFX playback routes through the dedicated SFX bus.")
	_check(director.sfx_stream_cache.size() == EFFECTS.size(), "All twelve WAV resources are loaded into the playback cache.")
	_check(director.music_stream_cache.size() == MUSIC_STATES.size(), "All six original music arrangements are loaded into the playback cache.")
	_check(director.ambience_stream_cache.size() == AMBIENCE_STATES.size(), "All seven original ambience loops are loaded into the playback cache.")
	for state in MUSIC_STATES:
		var music_stream := director.music_stream_cache.get(state) as AudioStreamWAV
		_check(music_stream != null and music_stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and music_stream.loop_end == int(music_stream.data.size() / 2), "AudioDirector configures complete forward loop bounds for " + state)
	_check(director.call("_load_music_resource", "not_a_music_state") == null, "Unknown music state resources fail closed.")
	_check(director.music_player != null and director.music_player.bus == "Music", "Music playback routes through the dedicated Music bus.")
	_check(director.music_player != null and director.music_player.stream == director.music_stream_cache.get("menu"), "Menu music starts from its authored loop resource.")
	_check(director.ambience_player != null and director.ambience_player.bus == "Ambience", "Ambience playback routes through the dedicated Ambience bus.")
	_check(director.ambience_transition_player != null and director.ambience_transition_player.bus == "Ambience", "Ambience crossfade player shares the dedicated Ambience bus.")
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("menu"), "Menu ambience starts from its authored loop resource.")
	for state in AMBIENCE_STATES:
		var ambience_stream := director.ambience_stream_cache.get(state) as AudioStreamWAV
		_check(ambience_stream != null and ambience_stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and ambience_stream.loop_end == int(ambience_stream.data.size() / 2), "AudioDirector configures complete forward loop bounds for " + state)
	_check(director.call("_load_ambience_resource", "not_an_ambience_state") == null, "Unknown ambience resource identifiers fail closed.")
	for effect in EFFECTS:
		var cached := director.sfx_stream_cache.get(effect) as AudioStreamWAV
		_check(cached != null, "Cached stream exists for " + effect)
		director.call(effect)
		_check(director.player.stream == cached, "Cue dispatch reuses the cached WAV stream for " + effect)
	_check(director.call("_load_sfx_resource", "not_a_gameplay_effect") == null, "Unknown cue identifiers fail closed without synthesizing a fallback.")
	var missing_stream = director.call("_load_sfx_resource_at_path", "card_draw", "res://assets/audio/sfx/missing_regression_fixture.wav")
	_check(missing_stream == null, "A missing known cue resource fails gracefully without generating a replacement tone.")
	_check(director.missing_sfx_resources.has("card_draw"), "A missing known cue resource is recorded for one-time diagnostics.")
	director.call("set_music_state", "boss")
	_check(director.music_state == "boss", "Boss encounter selects its distinct music arrangement.")
	_check(director.music_transition_player != null and director.music_transition_player.playing, "Music state changes start the incoming stream during the crossfade.")
	_check(director.ambience_state == "boss" and director.ambience_transition_player.playing, "Boss state also starts the matching ambience crossfade.")
	await create_timer(0.82).timeout
	_check(director.music_player.stream == director.music_stream_cache.get("boss"), "Crossfade promotes the boss arrangement to the active music player.")
	_check(director.music_transition_player != null and not director.music_transition_player.playing, "Crossfade stops the outgoing music player after transition.")
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("boss"), "Boss ambience becomes the active loop after crossfade.")
	_check(not director.ambience_transition_player.playing, "Ambience crossfade stops the outgoing player after transition.")
	director.call("set_music_enabled", false)
	director.call("set_music_state", "victory")
	director.call("set_music_enabled", true)
	_check(director.music_player.stream == director.music_stream_cache.get("victory"), "Re-enabling music selects the latest state after muted state changes.")
	await create_timer(0.82).timeout
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("victory"), "Victory ambience follows the game-state transition.")
	director.call("set_ambience_enabled", false)
	director.call("set_ambience_state", "dungeon")
	_check(director.ambience_state == "dungeon" and not director.ambience_transition_player.playing, "Muted ambience records the latest state without starting a transition.")
	director.call("set_ambience_enabled", true)
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("dungeon") and director.ambience_player.playing, "Re-enabling ambience immediately selects the latest muted state.")
	director.call("set_ambience_state", "boss")
	director.call("set_ambience_state", "table")
	_check(director.ambience_transition_player.stream == director.ambience_stream_cache.get("table"), "Interrupted ambience transition replaces the incoming stream with the newest state.")
	await create_timer(0.82).timeout
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("table"), "Table ambience becomes active after its crossfade.")
	director.call("set_music_state", "victory")
	_check(director.ambience_state == "victory" and director.ambience_transition_player.playing, "Repeated music state call resynchronizes ambience when its state was independently changed.")
	await create_timer(0.82).timeout
	_check(director.ambience_player.stream == director.ambience_stream_cache.get("victory"), "Repeated music state restores the matching ambience loop.")
	var shutdown_complete: bool = await director.shutdown_audio()
	_check(shutdown_complete, "Audio playback references are released during graceful shutdown.")
	director.queue_free()
	await process_frame
