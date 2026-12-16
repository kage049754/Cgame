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
		_check(ResourceLoader.exists(path), "Original audio resource exists: " + effect)
		if not ResourceLoader.exists(path):
			continue
		var stream := load(path) as AudioStreamWAV
		_check(stream != null, "Resource imports as AudioStreamWAV: " + effect)
		if stream == null:
			continue
		_check(stream.format == AudioStreamWAV.FORMAT_16_BITS, "Effect uses 16-bit PCM: " + effect)
		_check(stream.mix_rate == 22050, "Effect uses the 22050 Hz project sample rate: " + effect)
		_check(not stream.stereo, "Effect is mono to keep mobile memory and decode costs low: " + effect)
		_check(stream.data.size() >= 4096, "Effect contains a non-trivial PCM sample: " + effect)
		var peak_sample := 0
		var sum_squares := 0.0
		for offset in range(0, stream.data.size(), 2):
			var sample := stream.data.decode_s16(offset)
			peak_sample = maxi(peak_sample, absi(sample))
			sum_squares += float(sample) * float(sample)
		var peak_level := float(peak_sample) / 32767.0
		var rms_level := sqrt(sum_squares / float(stream.data.size() / 2)) / 32767.0
		_check(peak_level >= 0.68 and peak_level <= 0.72, "Effect peak should be normalized near -3 dBFS with headroom: " + effect)
		_check(rms_level >= 0.005 and rms_level <= 0.45, "Effect RMS should be audible without excessive sustained energy: " + effect)
		_check(stream.get_length() >= 0.08 and stream.get_length() <= 1.5, "Effect duration stays within the designed cue range: " + effect)
		for prior in previous_buffers:
			_check(stream.data != prior, "Each gameplay cue has a distinct rendered waveform: " + effect)
		previous_buffers.append(stream.data)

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
