class_name HandBook
extends Control
## Livro de Mãos: todas as mãos, níveis e valores. Mãos ainda não descobertas
## aparecem como "???" com uma dica do que formar.


func _ready() -> void:
	size = Vector2(640, 360)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var p := Pal.panel(Rect2(90, 10, 460, 340), Pal.PANEL, Pal.ORANGE)
	add_child(p)
	Pal.add_label(p, "LIVRO DE MÃOS", Rect2(12, 4, 300, 30), Pal.F_BIG, Pal.ORANGE, HORIZONTAL_ALIGNMENT_LEFT, false, 4)
	var found := 0
	for id in Hands.ORDER:
		if Save.discovered(id):
			found += 1
	Pal.add_label(p, "Descobertas: %d/%d" % [found, Hands.ORDER.size()], Rect2(150, 10, 192, 20), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var y := 38.0
	for id: String in Hands.ORDER:
		var known := Save.discovered(id)
		var d: Dictionary = Hands.DB[id]
		var row := Pal.panel(Rect2(8, y, 444, 31), Pal.PANEL_L, Pal.EDGE)
		p.add_child(row)
		Pal.add_label(row, d["name"] if known else "???", Rect2(6, 0, 110, 30), Pal.F_MED, Pal.TEXT if known else Pal.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, 3)
		var b := Hands.base(id)
		Pal.add_label(row, "nv.%d" % Hands.level(id), Rect2(100, 0, 34, 18), Pal.F_BODY, Pal.MUTED)
		var pb := Pal.panel(Rect2(134, 5, 40, 21), Pal.BLUE, Pal.BLUE.darkened(0.4))
		row.add_child(pb)
		Pal.add_label(pb, str(b.x), Rect2(0, 0, 40, 20), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
		var mb := Pal.panel(Rect2(178, 5, 34, 21), Pal.RED, Pal.RED.darkened(0.4))
		row.add_child(mb)
		Pal.add_label(mb, str(b.y), Rect2(0, 0, 34, 20), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
		var ex: Array = d["example"]
		for i in ex.size():
			var f := TileFace.make(ex[i][0], ex[i][1], true, 0.6)
			f.position = Vector2(218 + i * 19, 3)
			f.modulate = Color.WHITE if known else Color(1, 1, 1, 0.35)
			row.add_child(f)
		var played := int(Run.hands_played.get(id, 0))
		var hint: String = d["hint"]
		if played > 0:
			Pal.add_label(row, "jogada x%d" % played, Rect2(60, 17, 70, 14), Pal.F_BODY, Pal.GREEN, HORIZONTAL_ALIGNMENT_RIGHT)
		Pal.add_label(row, hint, Rect2(316, 0, 126, 30), Pal.F_BODY, Pal.TEXT if known else Pal.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
		y += 33
	var close := Pal.button("Fechar  [Esc]", Rect2(352, 7, 0, 0), Pal.ORANGE, Pal.F_BODY)
	close.size = Vector2(88, 20)
	close.pressed.connect(queue_free)
	p.add_child(close)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		queue_free()
		get_viewport().set_input_as_handled()
