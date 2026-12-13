class_name Coach
extends Control
## Mestre Bigode: balão de fala que ensina o jogador (tutorial e dicas).

signal continued

var _text: Label
var _btn: Button
var _panel: Panel
var _portrait: Control
var _tw: Tween
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	_panel = Pal.panel(Rect2(160, 4, 476, 64), Color(Pal.CREAM, 0.98), Pal.INK)
	add_child(_panel)
	_portrait = Control.new()
	_portrait.position = Vector2(6, 6)
	_portrait.size = Vector2(52, 52)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.draw.connect(_draw_cat)
	_panel.add_child(_portrait)
	Pal.add_label(_panel, "Mestre Bigode", Rect2(64, 2, 200, 16), Pal.F_BODY, Pal.CRIMSON)
	_text = Pal.add_label(_panel, "", Rect2(64, 16, 404, 46), Pal.F_BODY, Pal.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_btn = Pal.button("Continuar", Rect2(546, 70, 90, 20), Pal.BLUE, Pal.F_BODY)
	_btn.pressed.connect(func(): continued.emit())
	add_child(_btn)
	visible = false
	visibility_changed.connect(_sync_hud)
	tree_exiting.connect(func():
		if visible:
			get_tree().call_group("hud_top", "set_visible", true))


## O balão cobre a fileira de Amuletos e a muralha: esconde-as enquanto fala.
func _sync_hud() -> void:
	if is_inside_tree():
		get_tree().call_group("hud_top", "set_visible", not visible)


func say(text: String, button_text := "") -> void:
	visible = true
	_text.text = text
	_text.visible_ratio = 0.0
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(_text, "visible_ratio", 1.0, clampf(text.length() * 0.012, 0.2, 1.2))
	_btn.visible = button_text != ""
	_btn.text = button_text
	FX.pulse(_panel, 1.03)
	Sfx.play("select", 0.8)


func hide_coach() -> void:
	visible = false


func _process(delta: float) -> void:
	if visible:
		_t += delta
		_portrait.queue_redraw()


func _draw_cat() -> void:
	var p := _portrait
	var bob := roundf(sin(_t * 3.0))
	p.draw_rect(Rect2(0, 0, 52, 52), Pal.PANEL_L)
	var o := Vector2(26, 30 + bob)
	var fur := Pal.ORANGE
	p.draw_colored_polygon(PackedVector2Array([o + Vector2(-17, -8), o + Vector2(-14, -24), o + Vector2(-4, -14)]), fur)
	p.draw_colored_polygon(PackedVector2Array([o + Vector2(17, -8), o + Vector2(14, -24), o + Vector2(4, -14)]), fur)
	p.draw_colored_polygon(PackedVector2Array([o + Vector2(-14, -11), o + Vector2(-13, -20), o + Vector2(-7, -14)]), Pal.PINK)
	p.draw_colored_polygon(PackedVector2Array([o + Vector2(14, -11), o + Vector2(13, -20), o + Vector2(7, -14)]), Pal.PINK)
	p.draw_circle(o, 17, fur)
	p.draw_circle(o + Vector2(0, 6), 10, Pal.CREAM)
	var blink := fmod(_t, 3.5) < 0.12
	for sx in [-1, 1]:
		var e: Vector2 = o + Vector2(7 * sx, -4)
		if blink:
			p.draw_rect(Rect2(e.x - 3, e.y, 6, 1), Pal.INK)
		else:
			p.draw_rect(Rect2(e.x - 2, e.y - 3, 4, 5), Pal.INK)
			p.draw_rect(Rect2(e.x - 1, e.y - 2, 1, 1), Color.WHITE)
	p.draw_rect(Rect2(o.x - 2, o.y + 2, 4, 2), Pal.PINK)
	# o bigode
	for sx in [-1, 1]:
		p.draw_line(o + Vector2(2 * sx, 5), o + Vector2(14 * sx, 3), Pal.INK, 2)
		p.draw_line(o + Vector2(2 * sx, 6), o + Vector2(13 * sx, 9), Pal.INK, 2)
	# chapéu de mestre
	p.draw_rect(Rect2(o.x - 12, o.y - 20, 24, 4), Pal.CRIMSON)
	p.draw_rect(Rect2(o.x - 7, o.y - 27, 14, 8), Pal.CRIMSON)
	p.draw_rect(Rect2(o.x - 7, o.y - 22, 14, 2), Pal.GOLD)
