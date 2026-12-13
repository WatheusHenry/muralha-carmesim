class_name FX
extends RefCounted
## Efeitos de "juice": textos flutuantes, faixas e tremidas de tela.


static func _styled_label(text: String, color: Color, size: int) -> Label:
	var l := Pal.label(text, size, color, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Pal.INK)
	l.add_theme_constant_override("outline_size", 4)
	l.z_index = 50
	return l


## Texto que sobe e some. `pos` é em coordenadas locais de `parent`.
static func popup(parent: Control, pos: Vector2, text: String, color: Color, size := 16) -> void:
	var l := _styled_label(text, color, size)
	parent.add_child(l)
	l.reset_size()
	l.position = (pos - l.size / 2.0).floor()
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 18, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.45)
	tw.tween_callback(l.queue_free)


## Faixa grande no centro da tela (ex.: "MAHJONG!").
static func banner(parent: Control, text: String, color: Color, size := 48) -> void:
	var l := _styled_label(text, color, size)
	l.add_theme_constant_override("outline_size", 8)
	parent.add_child(l)
	l.reset_size()
	l.position = ((parent.size - l.size) / 2.0).floor() + Vector2(0, -30)
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(0.2, 0.2)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


static func shake(node: Control, strength := 4.0, duration := 0.25) -> void:
	if not node.has_meta("shake_origin"):
		node.set_meta("shake_origin", node.position)
	var origin: Vector2 = node.get_meta("shake_origin")
	var tw := node.create_tween()
	var steps := 6
	for i in steps:
		var k := 1.0 - float(i) / steps
		var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * k
		tw.tween_property(node, "position", origin + off.round(), duration / steps)
	tw.tween_property(node, "position", origin, 0.03)
