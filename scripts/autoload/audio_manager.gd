extends Node
## Lightweight cozy audio manager with procedural gentle chimes/SFX fallback (offline-ready).

var master_volume: float = 0.8
var bgm_volume: float = 0.65
var sfx_volume: float = 0.8
var is_muted: bool = false

var _sfx_player: AudioStreamPlayer

func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	add_child(_sfx_player)

func play_ui_click() -> void:
	_play_tone(587.33, 0.06, 0.12)

func play_success() -> void:
	_play_tone(783.99, 0.12, 0.18)

func play_dialogue_blip() -> void:
	_play_tone(440.0 + randf_range(-20.0, 20.0), 0.035, 0.08)

func play_harvest() -> void:
	_play_tone(659.25, 0.10, 0.16)

func _play_tone(freq: float, duration: float, amp: float) -> void:
	if is_muted or sfx_volume <= 0.01 or master_volume <= 0.01:
		return
	var sample_rate := 22050
	var count := int(sample_rate * duration)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	var data := PackedByteArray()
	data.resize(count * 2)
	var vol := amp * sfx_volume * master_volume
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var env := 1.0 - (float(i) / float(count))
		var s := sin(TAU * freq * t) * env * vol
		var val := clampi(int(s * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)
	wav.data = data
	_sfx_player.stream = wav
	_sfx_player.play()
