class_name TileFace
extends Control
## Desenha a face de uma peça (30x40). Usado como textura das peças 3D (Faces)
## e, com `framed = true`, como peça 2D em miniatura (Livro de Mãos, tutorial).

const W := 30
const H := 40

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

var suit := 0
var rank := 1
var enh := MTile.Enh.NONE
var framed := false
var scale_px := 1.0


static func make(s: int, r: int, is_framed := false, px := 1.0, e := MTile.Enh.NONE) -> TileFace:
	var f := TileFace.new()
	f.suit = s
	f.rank = r
	f.enh = e
	f.framed = is_framed
	f.scale_px = px
	f.custom_minimum_size = Vector2(W, H) * px
	f.size = f.custom_minimum_size
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return f


static func enh_color(e: int) -> Color:
	match e:
		MTile.Enh.JADE: return Pal.JADE
		MTile.Enh.GOLD: return Pal.GOLD
		MTile.Enh.FIRE: return Pal.FIRE
		MTile.Enh.STONE: return Pal.STONE
	return Pal.CRIMSON


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale_px, scale_px))
	if framed:
		draw_rect(Rect2(1, 3, W, H - 1), Color(0, 0, 0, 0.4))
		draw_rect(Rect2(0, 0, W, H), Pal.INK)
		draw_rect(Rect2(1, 1, W - 2, H - 2), enh_color(enh))
		draw_rect(Rect2(1, 1, W - 2, H - 7), Pal.CREAM)
		draw_rect(Rect2(2, 2, W - 4, 1), Color(1, 1, 1, 0.6))
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(scale_px, scale_px))
	else:
		draw_rect(Rect2(0, 0, W, H), Pal.CREAM)
		draw_rect(Rect2(0, 0, W, 1), Color(1, 1, 1, 0.7))
		draw_rect(Rect2(0, H - 1, W, 1), Pal.CREAM_D)
		draw_set_transform(Vector2(0, 2.5) * scale_px, 0.0, Vector2(scale_px, scale_px))
	_draw_symbol()


func _draw_symbol() -> void:
	var o := Vector2(3, 3)
	match suit:
		MTile.Suit.DOTS:
			var pts: Array = POS[rank]
			var r: float = DOT_R[rank]
			for i in pts.size():
				var c := Pal.SYM_BLUE
				if rank == 1 or (rank == 5 and i == 4) or (rank == 7 and i < 3):
					c = Pal.SYM_RED
				elif rank == 9 and i >= 3 and i < 6:
					c = Pal.SYM_RED
				var p: Vector2 = o + pts[i]
				draw_circle(p, r, c)
				draw_circle(p, r * 0.55, Pal.CREAM)
				draw_circle(p, maxf(1.0, r * 0.25), c)
		MTile.Suit.BAMBOO:
			if rank == 1:
				draw_rect(Rect2(12, 5, 6, 26), Pal.SYM_GREEN)
				for y in [12, 19, 26]:
					draw_rect(Rect2(11, y, 8, 1), Pal.SYM_GREEN.darkened(0.5))
				draw_rect(Rect2(13, 3, 4, 3), Pal.SYM_RED)
				return
			var pts: Array = POS[rank]
			var h: float = STICK_H[rank]
			for i in pts.size():
				var c := Pal.SYM_GREEN
				if (rank == 5 and i == 4) or (rank == 7 and i == 0) or (rank == 9 and i % 3 == 1):
					c = Pal.SYM_RED
				var p: Vector2 = o + pts[i]
				draw_rect(Rect2(p.x - 1.5, p.y - h / 2.0, 3, h), c)
				draw_rect(Rect2(p.x - 2, p.y - 0.5, 4, 1), c.darkened(0.45))
		MTile.Suit.CHARS:
			draw_string(Pal.font(), Vector2(0, 16), str(rank), HORIZONTAL_ALIGNMENT_CENTER, W, 20, Pal.INK)
			var r := Pal.SYM_RED
			draw_line(Vector2(8, 19), Vector2(22, 19), r, 2)
			draw_line(Vector2(14, 19), Vector2(10, 31), r, 2)
			draw_line(Vector2(13, 25), Vector2(21, 25), r, 2)
			draw_line(Vector2(21, 25), Vector2(19, 31), r, 2)
