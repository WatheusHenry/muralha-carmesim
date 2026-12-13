class_name FX
extends RefCounted
## "Juice": textos flutuantes, faixas, tremidas e pulsos.


static func _styled(text: String, color: Color, size: int, outline: int) -> Label:
	var l := Pal.label(text, size, color, HORIZONTAL_ALIGNMENT_CENTER, outline)
	l.z_index = 50
	return l


## Texto que salta e some. `pos` em coordenadas locais de `parent`.
static func popup(parent: Control, pos: Vector2, text: String, color: Color, size := Pal.F_MED) -> void:
	var l := _styled(text, color, size, 5)
	parent.add_child(l)
	l.reset_size()
	l.position = (pos - l.size / 2.0).round()
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(0.4, 0.4)
	l.rotation = randf_range(-0.12, 0.12)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "position:y", l.position.y - 16, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.45)
	tw.tween_callback(l.queue_free)


static func banner(parent: Control, text: String, color: Color, size := Pal.F_HUGE, y := 120.0, hold := 0.7) -> void:
	var l := _styled(text, color, size, 8)
	parent.add_child(l)
	l.reset_size()
	l.position = Vector2(round((parent.size.x - l.size.x) / 2.0), y)
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(0.2, 0.2)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(hold)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


static func shake(node: CanvasItem, strength := 4.0, duration := 0.25) -> void:
	if not node.has_meta("shake_origin"):
		node.set_meta("shake_origin", node.get("position"))
	var origin: Vector2 = node.get_meta("shake_origin")
	var tw := node.create_tween()
	var steps := 6
	for i in steps:
		var k := 1.0 - float(i) / steps
		var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * k
		tw.tween_property(node, "position", origin + off.round(), duration / steps)
	tw.tween_property(node, "position", origin, 0.03)


static func pulse(c: Control, amount := 1.2) -> void:
	c.pivot_offset = c.size / 2.0
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(amount, amount), 0.06)
	tw.tween_property(c, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
