extends Node

var player: AudioStreamPlayer

func _ready() -> void:
	player = AudioStreamPlayer.new()
	add_child(player)

func play_tone(frequency: float, duration: float = 0.08, volume: float = 0.12) -> void:
	var sample_rate := 22050
	var frames := maxi(1, int(sample_rate * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var envelope := 1.0 - (float(i) / float(frames))
		var sample := sin(TAU * frequency * float(i) / float(sample_rate)) * envelope * volume
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	player.stream = stream
	player.play()

func card_draw() -> void:
	play_tone(520.0, 0.045, 0.07)

func win() -> void:
	play_tone(740.0, 0.16, 0.11)

func lose() -> void:
	play_tone(145.0, 0.22, 0.12)

func select() -> void:
	play_tone(430.0, 0.04, 0.06)
