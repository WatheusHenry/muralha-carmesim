class_name TitleScreen
extends Control
## Tela inicial.

signal start_pressed
signal rules_pressed

var _deco: Array = []
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 2:
		var txt := "MURALHA" if i == 0 else "CARMESIM"
		var col := Pal.CREAM if i == 0 else Pal.ROSE_L
		var l := Pal.label(txt, 64, col, HORIZONTAL_ALIGNMENT_CENTER)
		l.add_theme_color_override("font_outline_color", Pal.INK)
		l.add_theme_constant_override("outline_size", 10)
		add_child(Pal.place(l, Rect2(0, 26 + i * 50, 640, 60)))
	add_child(Pal.place(Pal.label("~ um mahjong roguelike ~", 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER), Rect2(0, 140, 640, 18)))

	var samples := [
		MTile.new(MTile.Suit.DRAGON, 1), MTile.new(MTile.Suit.DOTS, 5), MTile.new(MTile.Suit.BAMBOO, 3),
		MTile.new(MTile.Suit.CHARS, 7), MTile.new(MTile.Suit.WIND, 1), MTile.new(MTile.Suit.DOTS, 1, MTile.Enh.GOLD),
		MTile.new(MTile.Suit.DRAGON, 2),
	]
	var x0 := 320.0 - (samples.size() * 34 - 4) / 2.0
	for i in samples.size():
		var v := TileView.new().setup(samples[i], false, false)
		v.position = Vector2(x0 + i * 34, 172)
		add_child(v)
		_deco.append(v)

	var b1 := Pal.button("Nova Partida", Rect2(250, 236, 140, 30))
	b1.pressed.connect(func(): start_pressed.emit())
	add_child(b1)
	var b2 := Pal.button("Como Jogar", Rect2(250, 272, 140, 26))
	b2.pressed.connect(func(): rules_pressed.emit())
	add_child(b2)
	var b3 := Pal.button("Sair", Rect2(250, 304, 140, 26))
	b3.pressed.connect(func(): get_tree().quit())
	add_child(b3)
	add_child(Pal.place(Pal.label("v0.1 · Godot 4", 16, Pal.ROSE, HORIZONTAL_ALIGNMENT_RIGHT), Rect2(440, 338, 192, 18)))


func _process(delta: float) -> void:
	_t += delta
	for i in _deco.size():
		var v: TileView = _deco[i]
		v.position.y = 172 + round(sin(_t * 2.2 + i * 0.7) * 4.0)
