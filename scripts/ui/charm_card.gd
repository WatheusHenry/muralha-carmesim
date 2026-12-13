class_name CharmCard
extends Control
## Card de Amuleto (44x58), com balanço suave, brilho ao ativar e dica ao passar o mouse.

signal clicked(card: CharmCard)

const SIZE := Vector2(44, 58)

var charm_id := ""
var index := -1
var hint := ""
var highlighted := false:
	set(v):
		highlighted = v
		queue_redraw()

var _hover := false
var _phase := randf() * TAU
var _flash := 0.0


func setup(id: String, idx := -1) -> CharmCard:
	charm_id = id
	index = idx
	custom_minimum_size = SIZE
	size = SIZE
	pivot_offset = SIZE / 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not mouse_entered.is_connected(_on_enter):
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)
	queue_redraw()
	return self


func pulse_card() -> void:
	_flash = 1.0
	FX.pulse(self, 1.25)


func _on_enter() -> void:
	_hover = true
	if charm_id == "":
		return
	Sfx.play("hover", 1.2)
	var d: Dictionary = Charms.DB[charm_id]
	var body := Charms.describe(charm_id) + "\n[%s]" % Charms.TIER_NAMES[d["tier"]]
	if hint != "":
		body += "\n" + hint
	Tip.show_tip(d["name"], body)


func _on_exit() -> void:
	_hover = false
	Tip.hide_tip()


func _exit_tree() -> void:
	if _hover:
		Tip.hide_tip()


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
		accept_event()


func _process(delta: float) -> void:
	if charm_id == "":
		return
	var t := Time.get_ticks_msec() / 1000.0
	rotation = sin(t * 1.4 + _phase) * 0.035 + (sin(t * 9.0) * 0.05 if _hover else 0.0)
	_flash = move_toward(_flash, 0.0, delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var w := SIZE.x
	var h := SIZE.y
	if charm_id == "":
		var c := Color(Pal.EDGE, 0.5)
		for x in range(2, int(w) - 2, 6):
			draw_rect(Rect2(x, 2, 3, 1), c)
			draw_rect(Rect2(x, h - 3, 3, 1), c)
		for y in range(2, int(h) - 2, 6):
			draw_rect(Rect2(2, y, 1, 3), c)
			draw_rect(Rect2(w - 3, y, 1, 3), c)
		return
	var d: Dictionary = Charms.DB[charm_id]
	var col: Color = d["color"]
	var lift := -3.0 if _hover else 0.0
	draw_rect(Rect2(2, 4, w, h), Color(0, 0, 0, 0.4))
	var r := Rect2(0, lift, w, h)
	draw_rect(r, Pal.INK)
	var frame: Color = Pal.GOLD if highlighted else Charms.TIER_COLORS[d["tier"]]
	draw_rect(r.grow(-1), frame)
	draw_rect(r.grow(-3), Pal.CREAM)
	var art := Rect2(5, 5 + lift, w - 10, 30)
	draw_rect(art, col.darkened(0.35))
	draw_rect(Rect2(art.position, Vector2(art.size.x, art.size.y - 3)), col)
	draw_rect(Rect2(art.position + Vector2(1, 1), Vector2(art.size.x - 2, 1)), Color(1, 1, 1, 0.45))
	var f := Pal.font()
	var glyph: String = d["glyph"]
	var fs := 30 if glyph.length() <= 1 else 20
	var by := art.position.y + (24.0 if glyph.length() <= 1 else 21.0)
	draw_string_outline(f, Vector2(art.position.x, by), glyph, HORIZONTAL_ALIGNMENT_CENTER, art.size.x, fs, 6, Pal.INK)
	draw_string(f, Vector2(art.position.x, by), glyph, HORIZONTAL_ALIGNMENT_CENTER, art.size.x, fs, Pal.TEXT)
	var nm: String = d["name"].split(" ")[0]
	draw_string(f, Vector2(2, h - 9 + lift), nm, HORIZONTAL_ALIGNMENT_CENTER, w - 4, 14, Pal.INK)
	if _flash > 0.0:
		draw_rect(r, Color(1, 1, 1, _flash * 0.6))
