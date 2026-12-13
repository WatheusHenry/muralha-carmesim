class_name Pal
extends RefCounted
## Paleta de cores e pequenos helpers de UI (visual pixel art + CRT).

const BG := Color("140a17")
const INK := Color("2b0f1e")
const WINE := Color("7a2e45")
const ROSE := Color("b9606f")
const ROSE_L := Color("dc8f97")
const CREAM := Color("f4e4c9")
const CREAM_D := Color("d8bf9f")
const GOLD := Color("f2c14e")
const JADE := Color("4fb286")
const FIRE := Color("e8663d")
const STONE := Color("8d8a93")
const BLUE := Color("3e5c9a")
const SKY := Color("8fb4ea")
const GREEN := Color("3f8f5a")
const RED := Color("c8343e")
const PURPLE := Color("8a4fbf")

const FONT_PATH := "res://assets/fonts/VT323-Regular.ttf"

static var _font: Font
static var _theme: Theme


static func font() -> Font:
	if _font == null:
		if ResourceLoader.exists(FONT_PATH):
			var f := load(FONT_PATH) as FontFile
			f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			f.hinting = TextServer.HINTING_NONE
			f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			_font = f
		else:
			_font = ThemeDB.fallback_font
	return _font


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = 16
	t.set_stylebox("normal", "Button", box(CREAM, WINE, 2, 6, 4))
	t.set_stylebox("hover", "Button", box(Color("fff5e2"), WINE, 2, 6, 4))
	t.set_stylebox("pressed", "Button", box(CREAM_D, INK, 2, 6, 2))
	t.set_stylebox("disabled", "Button", box(Color("8f6f78"), Color("4a2433"), 2, 6, 4))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", WINE)
	t.set_color("font_pressed_color", "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("4a2433"))
	t.set_color("font_color", "Label", CREAM)
	t.set_constant("line_spacing", "Label", -3)
	_theme = t
	return t


static func box(bg: Color, border: Color, bw := 2, pad := 4, bottom := -1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	if bottom >= 0:
		s.border_width_bottom = bottom
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s


## Painel posicionado de forma absoluta. kind: "dark", "cream" ou "slot".
static func panel(rect: Rect2, kind := "dark") -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match kind:
		"cream":
			p.add_theme_stylebox_override("panel", box(CREAM, WINE, 2, 4, 4))
		"slot":
			p.add_theme_stylebox_override("panel", box(Color(INK, 0.78), Color(WINE, 0.9), 1))
		_:
			p.add_theme_stylebox_override("panel", box(Color(INK, 0.9), WINE, 2, 4, 3))
	return p


static func label(text: String, size := 16, color := CREAM, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func place(c: Control, rect: Rect2) -> Control:
	c.position = rect.position
	c.size = rect.size
	return c


static func button(text: String, rect: Rect2, font_size := 16) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	b.position = rect.position
	b.size = rect.size
	return b


static func fmt(v: float) -> String:
	if is_equal_approx(v, round(v)):
		return str(int(round(v)))
	return "%.1f" % v
