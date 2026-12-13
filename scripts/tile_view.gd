class_name TileView
extends Control
## Desenha uma peça de mahjong inteiramente por código (sem sprites).

signal clicked(view: TileView)

const W := 30
const H := 40
const MINI_SCALE := 0.7

# Posições dos símbolos dentro de uma caixa 24x29 (canto em 3,3).
const POS := {
	1: [Vector2(12, 14)],
	2: [Vector2(12, 7), Vector2(12, 22)],
	3: [Vector2(5, 5), Vector2(12, 14), Vector2(19, 23)],
	4: [Vector2(6, 7), Vector2(18, 7), Vector2(6, 22), Vector2(18, 22)],
	5: [Vector2(5, 5), Vector2(19, 5), Vector2(5, 24), Vector2(19, 24), Vector2(12, 14.5)],
	6: [Vector2(7, 5), Vector2(17, 5), Vector2(7, 14), Vector2(17, 14), Vector2(7, 23), Vector2(17, 23)],
	7: [Vector2(4, 3), Vector2(12, 6), Vector2(20, 9), Vector2(7, 17), Vector2(17, 17), Vector2(7, 25), Vector2(17, 25)],
	8: [Vector2(7, 4), Vector2(17, 4), Vector2(7, 11), Vector2(17, 11), Vector2(7, 18), Vector2(17, 18), Vector2(7, 25), Vector2(17, 25)],
	9: [Vector2(4, 5), Vector2(12, 5), Vector2(20, 5), Vector2(4, 14), Vector2(12, 14), Vector2(20, 14), Vector2(4, 23), Vector2(12, 23), Vector2(20, 23)],
}
const DOT_R := {1: 7.0, 2: 5.0, 3: 4.0, 4: 4.5, 5: 4.0, 6: 3.8, 7: 3.0, 8: 3.0, 9: 3.3}
const STICK_H := {1: 24.0, 2: 11.0, 3: 9.0, 4: 11.0, 5: 9.0, 6: 8.0, 7: 6.0, 8: 6.0, 9: 7.0}

var tile: MTile
var interactive := true
var selected := false:
	set(v):
		selected = v
		queue_redraw()

var _hover := false
var _lift := 0.0
var _bump := 0.0
var _move_tw: Tween


func setup(t: MTile, mini := false, can_click := true) -> TileView:
	tile = t
	var sc := MINI_SCALE if mini else 1.0
	custom_minimum_size = Vector2(W, H) * sc
	size = custom_minimum_size
	interactive = can_click and not mini
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_PASS
	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)
	return self


func move_to(pos: Vector2, duration := 0.18) -> void:
	if _move_tw and _move_tw.is_valid():
		_move_tw.kill()
	_move_tw = create_tween().set_parallel(true)
	_move_tw.tween_property(self, "position", pos, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_move_tw.tween_property(self, "modulate:a", 1.0, duration)


func bump() -> void:
	_bump = 4.0
	queue_redraw()


func _on_enter() -> void:
	_hover = true
	if tile:
		Tip.show_tip(tile.display_name(), tile.describe())


func _on_exit() -> void:
	_hover = false
	Tip.hide_tip()


func _exit_tree() -> void:
	if _hover:
		Tip.hide_tip()


func _gui_input(event: InputEvent) -> void:
	if interactive and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
		accept_event()


func _process(delta: float) -> void:
	var goal := 0.0
	if selected:
		goal = 8.0
	elif _hover and interactive:
		goal = 2.0
	var nl := move_toward(_lift, goal, delta * 70.0)
	var nb := move_toward(_bump, 0.0, delta * 25.0)
	if nl != _lift or nb != _bump:
		_lift = nl
		_bump = nb
		queue_redraw()


func _side_color() -> Color:
	match tile.enh:
		MTile.Enh.JADE: return Pal.JADE
		MTile.Enh.GOLD: return Pal.GOLD
		MTile.Enh.FIRE: return Pal.FIRE
		MTile.Enh.STONE: return Pal.STONE
	return Pal.ROSE


func _draw() -> void:
	if tile == null:
		return
	var sc := size.x / W
	# Sombra fica no "chão" mesmo quando a peça sobe.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sc, sc))
	draw_rect(Rect2(2, 4, W - 1, H - 3), Color(0, 0, 0, 0.45))
	draw_set_transform(Vector2(0, -round(_lift + _bump)), 0.0, Vector2(sc, sc))

	var side := _side_color()
	draw_rect(Rect2(0, 0, W, H), Pal.INK)
	draw_rect(Rect2(1, 1, W - 2, H - 2), side)
	var face := Pal.CREAM
	if tile.enh == MTile.Enh.STONE:
		face = Color("d6cfd2")
	if selected:
		face = Color("fff6dc")
	draw_rect(Rect2(1, 1, W - 2, H - 7), face)
	draw_rect(Rect2(1, H - 7, W - 2, 1), side.darkened(0.35))
	draw_rect(Rect2(2, 2, W - 4, 1), Color(1, 1, 1, 0.6))
	_draw_symbol()
	if tile.enh != MTile.Enh.NONE:
		var c := Vector2(W - 5, 5)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -3), c + Vector2(3, 0), c + Vector2(0, 3), c + Vector2(-3, 0)]), side.darkened(0.15))
	if selected:
		_outline(Rect2(-1, -1, W + 2, H + 2), Pal.GOLD)


func _outline(r: Rect2, c: Color) -> void:
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), c)
	draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), c)
	draw_rect(Rect2(r.position.x, r.position.y, 1, r.size.y), c)
	draw_rect(Rect2(r.end.x - 1, r.position.y, 1, r.size.y), c)


func _draw_symbol() -> void:
	var o := Vector2(3, 3)
	var font := Pal.font()
	match tile.suit:
		MTile.Suit.DOTS:
			var pts: Array = POS[tile.rank]
			var r: float = DOT_R[tile.rank]
			for i in pts.size():
				var c := Pal.BLUE
				if tile.rank == 1 or (tile.rank == 5 and i == 4) or (tile.rank == 7 and i < 3):
					c = Pal.RED
				var p: Vector2 = o + pts[i]
				draw_circle(p, r, c)
				draw_circle(p, r * 0.55, Pal.CREAM)
				draw_circle(p, maxf(1.0, r * 0.25), c)
		MTile.Suit.BAMBOO:
			if tile.rank == 1:
				var cx := 15.0
				draw_rect(Rect2(cx - 3, 5, 6, 26), Pal.GREEN)
				for y in [12, 19, 26]:
					draw_rect(Rect2(cx - 4, y, 8, 1), Pal.INK.lerp(Pal.GREEN, 0.4))
				draw_rect(Rect2(cx - 2, 3, 4, 3), Pal.RED)
				return
			var pts: Array = POS[tile.rank]
			var h: float = STICK_H[tile.rank]
			for i in pts.size():
				var c := Pal.GREEN
				if (tile.rank == 5 and i == 4) or (tile.rank == 7 and i == 0) or (tile.rank == 9 and i % 3 == 1):
					c = Pal.RED
				var p: Vector2 = o + pts[i]
				draw_rect(Rect2(p.x - 1.5, p.y - h / 2.0, 3, h), c)
				draw_rect(Rect2(p.x - 2, p.y - 0.5, 4, 1), c.darkened(0.45))
		MTile.Suit.CHARS:
			draw_string(font, Vector2(0, 16), str(tile.rank), HORIZONTAL_ALIGNMENT_CENTER, W, 16, Pal.INK)
			var r := Pal.RED
			draw_line(Vector2(8, 19), Vector2(22, 19), r, 2)
			draw_line(Vector2(14, 19), Vector2(10, 31), r, 2)
			draw_line(Vector2(13, 25), Vector2(21, 25), r, 2)
			draw_line(Vector2(21, 25), Vector2(19, 31), r, 2)
		MTile.Suit.WIND:
			draw_string(font, Vector2(0, 27), MTile.WIND_LETTERS[tile.rank - 1], HORIZONTAL_ALIGNMENT_CENTER, W, 32, Pal.INK)
		MTile.Suit.DRAGON:
			match tile.rank:
				1:
					draw_rect(Rect2(8, 11, 14, 10), Pal.RED, false, 2.0)
					draw_line(Vector2(15, 4), Vector2(15, 31), Pal.RED, 2)
				2:
					var c := Vector2(15, 17)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -12), c + Vector2(9, 0), c + Vector2(0, 13), c + Vector2(-9, 0)]), Pal.GREEN)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(5, 0), c + Vector2(0, 8), c + Vector2(-5, 0)]), Pal.CREAM)
					draw_circle(c, 2.0, Pal.GREEN)
				3:
					draw_rect(Rect2(6, 5, 18, 25), Pal.BLUE, false, 2.0)
					draw_rect(Rect2(10, 9, 10, 17), Pal.BLUE, false, 1.0)
