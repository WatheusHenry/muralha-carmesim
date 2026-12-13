class_name CharmView
extends Control
## Ícone de um amuleto (ou espaço vazio).

signal clicked(view: CharmView)

const SIZE := 36

var charm_id := ""
var index := -1
var hint := ""
var highlighted := false:
	set(v):
		highlighted = v
		queue_redraw()

var _hover := false


func setup(id: String, idx := -1) -> CharmView:
	charm_id = id
	index = idx
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not mouse_entered.is_connected(_on_enter):
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)
	queue_redraw()
	return self


func pulse() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.3, 1.3), 0.06)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14)


func _on_enter() -> void:
	_hover = true
	if charm_id != "":
		var body := Charms.describe(charm_id)
		if hint != "":
			body += "\n" + hint
		Tip.show_tip(Charms.DB[charm_id]["name"], body)


func _on_exit() -> void:
	_hover = false
	Tip.hide_tip()


func _exit_tree() -> void:
	if _hover:
		Tip.hide_tip()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
		accept_event()


func _draw() -> void:
	if charm_id == "":
		draw_circle(Vector2(SIZE, SIZE) / 2.0, 4.5, Pal.INK)
		return
	var d: Dictionary = Charms.DB[charm_id]
	var col: Color = d["color"]
	draw_rect(Rect2(2, 4, SIZE, SIZE), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(0, 0, SIZE, SIZE), Pal.INK)
	draw_rect(Rect2(1, 1, SIZE - 2, SIZE - 2), Pal.GOLD if highlighted else Pal.WINE)
	draw_rect(Rect2(3, 3, SIZE - 6, SIZE - 6), col.darkened(0.4))
	draw_rect(Rect2(3, 3, SIZE - 6, SIZE - 9), col)
	draw_rect(Rect2(4, 4, SIZE - 8, 1), Color(1, 1, 1, 0.4))
	var glyph: String = d["glyph"]
	var fs := 24 if glyph.length() <= 1 else 16
	var base_y := 25 if glyph.length() <= 1 else 22
	var f := Pal.font()
	draw_string_outline(f, Vector2(3, base_y), glyph, HORIZONTAL_ALIGNMENT_CENTER, SIZE - 6, fs, 4, Pal.INK)
	draw_string(f, Vector2(3, base_y), glyph, HORIZONTAL_ALIGNMENT_CENTER, SIZE - 6, fs, Pal.CREAM)
