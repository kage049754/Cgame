extends SceneTree

const AudioDirectorScript = preload("res://scripts/audio_director.gd")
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

func _test_audio_director_dispatch_and_shutdown() -> void:
	_begin_suite()
	var director := AudioDirectorScript.new()
	root.add_child(director)
	await process_frame
	_check(director.player != null, "SFX AudioStreamPlayer is initialized.")
	_check(director.player.bus == "SFX", "SFX playback routes through the dedicated SFX bus.")
	_check(director.sfx_stream_cache.size() == EFFECTS.size(), "All twelve WAV resources are loaded into the playback cache.")
	for effect in EFFECTS:
		var cached := director.sfx_stream_cache.get(effect) as AudioStreamWAV
		_check(cached != null, "Cached stream exists for " + effect)
		director.call(effect)
		_check(director.player.stream == cached, "Cue dispatch reuses the cached WAV stream for " + effect)
	_check(director.call("_load_sfx_resource", "not_a_gameplay_effect") == null, "Unknown cue identifiers fail closed without synthesizing a fallback.")
	var missing_stream = director.call("_load_sfx_resource_at_path", "card_draw", "res://assets/audio/sfx/missing_regression_fixture.wav")
	_check(missing_stream == null, "A missing known cue resource fails gracefully without generating a replacement tone.")
	_check(director.missing_sfx_resources.has("card_draw"), "A missing known cue resource is recorded for one-time diagnostics.")
	var shutdown_complete: bool = await director.shutdown_audio()
	_check(shutdown_complete, "Audio playback references are released during graceful shutdown.")
	director.queue_free()
	await process_frame
