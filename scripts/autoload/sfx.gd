extends Node
## Autoload "Sfx": efeitos sonoros sintetizados na hora (nenhum arquivo de áudio).

const RATE := 22050

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_streams["hover"] = _synth([1400.0], 0.018, "square", 0.08)
	_streams["select"] = _synth([660.0, 880.0], 0.03, "square", 0.18)
	_streams["deselect"] = _synth([660.0, 440.0], 0.03, "square", 0.15)
	_streams["draw"] = _synth([300.0], 0.03, "noise", 0.12)
	_streams["play"] = _synth([200.0, 400.0], 0.05, "noise", 0.2)
	_streams["chip"] = _synth([520.0, 780.0], 0.035, "triangle", 0.35)
	_streams["mult"] = _synth([330.0, 495.0, 660.0], 0.035, "square", 0.25)
	_streams["xmult"] = _synth([220.0, 440.0, 880.0], 0.05, "square", 0.3)
	_streams["coin"] = _synth([988.0, 1319.0], 0.06, "square", 0.2)
	_streams["score"] = _synth([392.0, 523.0, 659.0, 784.0], 0.06, "triangle", 0.35)
	_streams["win"] = _synth([523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0], 0.09, "square", 0.25)
	_streams["lose"] = _synth([392.0, 349.0, 311.0, 262.0], 0.16, "triangle", 0.35)
	_streams["discover"] = _synth([784.0, 988.0, 1175.0, 1568.0], 0.07, "triangle", 0.35)
	_streams["buy"] = _synth([880.0, 1175.0, 1760.0], 0.05, "square", 0.2)
	_streams["error"] = _synth([180.0, 150.0], 0.07, "square", 0.2)


func play(sound: String, pitch := 1.0) -> void:
	if not _streams.has(sound):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.pitch_scale = pitch
	p.play()


## Gera uma sequência de notas com envelope curto.
func _synth(notes: Array, note_len: float, wave: String, vol: float) -> AudioStreamWAV:
	var n_per := int(RATE * note_len)
	var data := PackedByteArray()
	data.resize(n_per * notes.size() * 2)
	var idx := 0
	var phase := 0.0
	for f: float in notes:
		for i in n_per:
			var t := float(i) / n_per
			var env := minf(1.0, t * 20.0) * pow(1.0 - t, 1.5)
			phase += f / RATE
			var s := 0.0
			match wave:
				"square":
					s = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
				"triangle":
					s = 4.0 * absf(fmod(phase, 1.0) - 0.5) - 1.0
				"noise":
					s = randf_range(-1.0, 1.0) * (1.0 - t)
			data.encode_s16(idx, int(clampf(s * env * vol, -1.0, 1.0) * 32000))
			idx += 2
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
