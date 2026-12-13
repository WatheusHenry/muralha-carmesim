class_name TitleScreen
extends Control
## Tela inicial: peças 3D girando e logo com letras que balançam.

signal play_pressed
signal tutorial_pressed

var table: Table3D
var _letters: Array = []
var _tiles: Array = []
var _t := 0.0


func setup(t: Table3D) -> TitleScreen:
	table = t
	return self


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := ["MURALHA", "CARMESIM"]
	for w in 2:
		var word: String = words[w]
		var x0 := 320.0 - word.length() * 26 / 2.0
		for i in word.length():
			var l := Pal.label(word[i], 56, Pal.CREAM if w == 0 else Pal.CRIMSON.lightened(0.2), HORIZONTAL_ALIGNMENT_CENTER, 10)
			l.size = Vector2(26, 60)
			l.position = Vector2(x0 + i * 26, 20 + w * 52)
			add_child(l)
			_letters.append(l)
	Pal.add_label(self, "um roguelike de mahjong", Rect2(0, 126, 640, 20), Pal.F_MED, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, 4)

	var first := not Save.flag("tutorial_done")
	var b1 := Pal.button("Jogar", Rect2(250, 236, 140, 34), Pal.BLUE, Pal.F_BIG)
	b1.pressed.connect(func(): play_pressed.emit())
	add_child(b1)
	var b2 := Pal.button("Tutorial", Rect2(250, 276, 140, 26), Pal.ORANGE)
	b2.pressed.connect(func(): tutorial_pressed.emit())
	add_child(b2)
	var b3 := Pal.button("Sair", Rect2(250, 308, 140, 26), Pal.RED)
	b3.pressed.connect(func(): get_tree().quit())
	add_child(b3)
	if first:
		Pal.add_label(self, "Primeira vez? O jogo começa com um tutorial.", Rect2(0, 216, 640, 16), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	Pal.add_label(self, "Recorde: estágio %d · melhor mão %s" % [Save.best("stage"), Pal.fmt(Save.best("hand"))], Rect2(8, 340, 400, 16), Pal.F_BODY, Pal.MUTED)
	Pal.add_label(self, "v0.2 · Godot 4", Rect2(440, 340, 192, 16), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)

	var samples := [[0, 1], [1, 5], [2, 7], [0, 9], [1, 3], [2, 2], [0, 5]]
	for i in samples.size():
		var v := table.spawn_tile(MTile.new(samples[i][0], samples[i][1], [0, 0, 2, 0, 1, 0, 3][i]))
		v.interactive = false
		_tiles.append(v)


func _exit_tree() -> void:
	for v: Tile3D in _tiles:
		if is_instance_valid(v):
			v.queue_free()


func _process(delta: float) -> void:
	_t += delta
	for i in _letters.size():
		var l: Label = _letters[i]
		var base_y := 20.0 if i < 7 else 72.0
		l.position.y = base_y + round(sin(_t * 2.4 + i * 0.45) * 3.0)
		l.rotation = sin(_t * 1.8 + i * 0.6) * 0.06
	var n := _tiles.size()
	for i in n:
		var v: Tile3D = _tiles[i]
		var a := (float(i) - (n - 1) / 2.0) * 0.62
		v.target_pos = Vector3(a - 0.95, 0.95 + sin(_t * 1.5 + i) * 0.08, 0.6)
		v.target_rot = Vector3(-0.35, sin(_t * 0.9 + i * 0.8) * 0.6, 0)
