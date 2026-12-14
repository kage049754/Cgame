extends Node

var player: AudioStreamPlayer
const SAMPLE_RATE := 22050

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.name = "SFXPlayer"
	add_child(player)

func _play_notes(notes: Array[float], note_duration: float, volume: float, noise_level: float = 0.0) -> void:
	if notes.is_empty():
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

func shield() -> void:
	_play_notes([392.0, 587.33], 0.07, 0.075, 0.01)

func heal() -> void:
	_play_notes([523.25, 659.25, 880.0], 0.075, 0.07, 0.005)
