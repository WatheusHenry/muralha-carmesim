class_name Pal
extends RefCounted
## Paleta, fonte e helpers de UI. Coordenadas de UI são em 640x360 (escala inteira na janela).

const INK := Color("12161c")
const PANEL := Color("1d2731")
const PANEL_L := Color("2b3946")
const EDGE := Color("4a5f70")
const TEXT := Color("f2ead8")
const MUTED := Color("8aa0b0")
const CREAM := Color("f4e9d2")
const CREAM_D := Color("d6c4a3")
const BLUE := Color("2f8fe0")
const RED := Color("e0484f")
const GOLD := Color("f5b83d")
const ORANGE := Color("ef8a3a")
const GREEN := Color("3fae6a")
const JADE := Color("43c08f")
const FIRE := Color("f06a32")
const STONE := Color("8f949c")
const PURPLE := Color("9a5bd6")
const PINK := Color("e87fa8")
const CRIMSON := Color("b8243a")
# símbolos das peças
const SYM_BLUE := Color("2d4f9a")
const SYM_RED := Color("c8343e")
const SYM_GREEN := Color("2f8a52")

# Tamanhos de fonte (Jersey 10). Em escala 2x viram 28/40/60/80 px reais.
const F_BODY := 14
const F_MED := 20
const F_BIG := 30
const F_HUGE := 40

const FONT_PATH := "res://assets/fonts/Jersey10-Regular.ttf"

static var _font: Font
static var _theme: Theme


static func font() -> Font:
	if _font == null:
		var f := load(FONT_PATH) as FontFile
		if f:
			f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
			f.hinting = TextServer.HINTING_LIGHT
			_font = f
		else:
			_font = ThemeDB.fallback_font
	return _font


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = F_BODY
	_style_button(t, "Button", PANEL_L)
	t.set_color("font_color", "Label", TEXT)
	t.set_constant("line_spacing", "Label", -2)
	_theme = t
	return t


static func _style_button(t: Theme, type: String, c: Color) -> void:
	t.set_stylebox("normal", type, box(c, c.darkened(0.45), 0, 6, 3, 3))
	t.set_stylebox("hover", type, box(c.lightened(0.15), c.darkened(0.4), 0, 6, 3, 3))
	var pressed := box(c.darkened(0.1), c.darkened(0.45), 0, 6, 1, 3)
	pressed.content_margin_top += 2
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("disabled", type, box(Color("3a4450"), Color("252c34"), 0, 6, 3, 3))
	t.set_stylebox("focus", type, StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(k, type, TEXT)
	t.set_color("font_disabled_color", type, Color("6f7b86"))
	t.set_color("font_outline_color", type, INK)
	t.set_constant("outline_size", type, 3)


static func box(bg: Color, border: Color, bw := 2, pad := 4, bottom := -1, radius := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	if bottom >= 0:
		s.border_width_bottom = bottom
	s.set_content_margin_all(pad)
	s.set_corner_radius_all(radius)
	s.anti_aliasing = false
	return s


## Painel posicionado de forma absoluta.
static func panel(rect: Rect2, bg := PANEL, border := EDGE) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(bg, border, 2, 4, 3, 4))
	return p


static func label(text: String, size := F_BODY, color := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", outline)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Label posicionado; se wrap=true quebra linhas dentro da largura.
static func add_label(parent: Node, text: String, rect: Rect2, size := F_BODY, color := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := false, outline := 0) -> Label:
	var l := label(text, size, color, align, outline)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.position = rect.position
	l.size = rect.size
	parent.add_child(l)
	return l


## Botão colorido com "espessura" embaixo.
static func button(text: String, rect: Rect2, color := PANEL_L, size := F_MED) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	if color != PANEL_L:
		var t := Theme.new()
		_style_button(t, "Button", color)
		b.theme = t
	b.position = rect.position
	b.size = rect.size
	b.mouse_entered.connect(func(): Sfx.play("hover", 1.3))
	b.pressed.connect(func(): Sfx.play("select"))
	return b


static func fmt(v: float) -> String:
	if absf(v) >= 1e6:
		return "%.2fM" % (v / 1e6)
	if is_equal_approx(v, round(v)):
		return str(int(round(v)))
	return "%.1f" % v
