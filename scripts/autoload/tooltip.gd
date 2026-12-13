extends CanvasLayer
## Autoload "Tip": caixa de dica que segue o mouse.

var panel: PanelContainer
var title: Label
var body: Label


func _ready() -> void:
	layer = 90
	panel = PanelContainer.new()
	panel.theme = Pal.theme()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", Pal.box(Color(Pal.INK, 0.97), Pal.CREAM, 1, 6, 3))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	title = Pal.label("", Pal.F_MED, Pal.GOLD)
	body = Pal.label("", Pal.F_BODY, Pal.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 150
	v.add_child(title)
	v.add_child(body)
	panel.visible = false
	add_child(panel)


func show_tip(t: String, b := "") -> void:
	title.text = t
	body.text = b
	body.visible = b != ""
	panel.visible = true
	panel.reset_size()
	_follow()


func hide_tip() -> void:
	panel.visible = false


func _process(_delta: float) -> void:
	if panel.visible:
		_follow()


func _follow() -> void:
	var mp := panel.get_viewport().get_mouse_position()
	var vs := panel.get_viewport().get_visible_rect().size
	var pos := mp + Vector2(12, 14)
	if pos.x + panel.size.x > vs.x:
		pos.x = mp.x - panel.size.x - 8
	if pos.y + panel.size.y > vs.y:
		pos.y = mp.y - panel.size.y - 8
	panel.position = pos.round()
