class_name ShopScreen
extends Control
## Loja entre rodadas: compre Amuletos e Pergaminhos, venda Amuletos.

signal done

var charm_offers: Array = []
var scroll_offers: Array = []
var reroll_cost := 2
var selected_owned := -1

var cards: Control
var owned_views: Array = []
var lbl_money: Label
var lbl_msg: Label
var lbl_next: Label
var lbl_levels: Label
var btn_sell: Button
var btn_reroll: Button
var _msg_tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	charm_offers = Run.roll_charms(3)
	scroll_offers = Run.roll_scrolls(2)
	_build()
	_refresh()


func _lbl(parent: Node, text: String, rect: Rect2, size := 16, color := Pal.CREAM, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := false) -> Label:
	var l := Pal.label(text, size, color, align)
	if wrap:
		# Precisa vir antes de definir o tamanho, senão o Label estica para caber o texto.
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = rect.position
	l.size = rect.size
	parent.add_child(l)
	return l


func _build() -> void:
	var owned := Pal.panel(Rect2(6, 6, 56, 232), "cream")
	add_child(owned)
	for i in Run.max_charms:
		var cv := CharmView.new().setup("", i)
		cv.position = Vector2(10, 10 + i * 44)
		cv.clicked.connect(_on_owned_clicked)
		owned.add_child(cv)
		owned_views.append(cv)
	btn_sell = Pal.button("Vender", Rect2(6, 244, 56, 26))
	btn_sell.pressed.connect(_on_sell)
	add_child(btn_sell)

	var money_p := Pal.panel(Rect2(578, 6, 56, 30), "cream")
	add_child(money_p)
	lbl_money = _lbl(money_p, "", Rect2(0, 4, 56, 18), 16, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER)

	var title := _lbl(self, "LOJA", Rect2(70, 0, 500, 34), 32, Pal.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Pal.INK)
	title.add_theme_constant_override("outline_size", 6)

	cards = Control.new()
	cards.size = Vector2(640, 360)
	cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cards)

	var side := Pal.panel(Rect2(406, 170, 160, 110))
	add_child(side)
	_lbl(side, "Amuletos novos?", Rect2(0, 6, 160, 18), 16, Pal.ROSE_L, HORIZONTAL_ALIGNMENT_CENTER)
	btn_reroll = Pal.button("", Rect2(12, 26, 136, 26))
	btn_reroll.pressed.connect(_on_reroll)
	side.add_child(btn_reroll)
	var btn_next := Pal.button("Próxima rodada", Rect2(12, 66, 136, 32))
	btn_next.pressed.connect(func(): done.emit())
	side.add_child(btn_next)

	lbl_next = _lbl(self, "", Rect2(70, 286, 500, 18), 16, Pal.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_levels = _lbl(self, "", Rect2(70, 306, 500, 18), 16, Pal.SKY, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_msg = _lbl(self, "", Rect2(70, 330, 500, 18), 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER)


func _refresh() -> void:
	for c in cards.get_children():
		c.queue_free()
	for i in charm_offers.size():
		_make_charm_card(i, Vector2(70 + i * 168, 36))
	for i in scroll_offers.size():
		_make_scroll_card(i, Vector2(70 + i * 168, 170))

	for i in owned_views.size():
		var cv: CharmView = owned_views[i]
		var id: String = Run.charms[i] if i < Run.charms.size() else ""
		cv.setup(id, i)
		cv.highlighted = i == selected_owned
		cv.hint = "" if id == "" else "Clique para selecionar e vender ($%d)." % Charms.sell_value(id)
	var can_sell := selected_owned >= 0 and selected_owned < Run.charms.size()
	btn_sell.disabled = not can_sell
	btn_sell.text = "+$%d" % Charms.sell_value(Run.charms[selected_owned]) if can_sell else "Vender"

	lbl_money.text = "$%d" % Run.money
	btn_reroll.text = "Renovar ($%d)" % reroll_cost
	btn_reroll.disabled = Run.money < reroll_cost

	var boss: Dictionary = Run.BOSSES[Run.upcoming_boss]
	var next := "Próxima: Estágio %d · Rodada %d/3 — Meta %d" % [Run.stage, Run.round_in_stage, Run.target_score()]
	if Run.is_boss_round():
		next += "  ·  CHEFE: %s" % boss["name"]
	lbl_next.text = next
	lbl_next.tooltip_text = ""
	lbl_levels.text = "Níveis — Par %d · Sequência %d · Trinca %d · Quadra %d" % [
		Melds.level(Melds.Type.PAIR), Melds.level(Melds.Type.CHOW), Melds.level(Melds.Type.PUNG), Melds.level(Melds.Type.KONG)]


func _make_charm_card(i: int, pos: Vector2) -> void:
	var p := Pal.panel(Rect2(pos, Vector2(160, 128)))
	cards.add_child(p)
	var id: String = charm_offers[i]
	if id == "":
		_lbl(p, "VENDIDO", Rect2(0, 54, 160, 20), 16, Pal.STONE, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var d: Dictionary = Charms.DB[id]
	var cv := CharmView.new().setup(id)
	cv.position = Vector2(8, 8)
	p.add_child(cv)
	_lbl(p, d["name"], Rect2(50, 6, 104, 36), 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	_lbl(p, d["desc"], Rect2(8, 48, 144, 48), 16, Pal.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var price: int = d["price"]
	var b := Pal.button("Comprar $%d" % price, Rect2(8, 98, 144, 24))
	if Run.charms.size() >= Run.max_charms:
		b.text = "Sem espaço"
		b.disabled = true
	elif Run.money < price:
		b.disabled = true
	b.pressed.connect(_buy_charm.bind(i))
	p.add_child(b)


func _make_scroll_card(i: int, pos: Vector2) -> void:
	var p := Pal.panel(Rect2(pos, Vector2(160, 110)))
	cards.add_child(p)
	var id: String = scroll_offers[i]
	if id == "":
		_lbl(p, "VENDIDO", Rect2(0, 46, 160, 20), 16, Pal.STONE, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var d: Dictionary = Scrolls.DB[id]
	var icon := Control.new()
	icon.position = Vector2(8, 6)
	icon.size = Vector2(36, 36)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(_draw_scroll_icon.bind(icon, d["color"]))
	p.add_child(icon)
	_lbl(p, d["name"], Rect2(50, 6, 104, 36), 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	_lbl(p, d["desc"], Rect2(8, 40, 144, 40), 16, Pal.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var price: int = d["price"]
	var b := Pal.button("Comprar $%d" % price, Rect2(8, 82, 144, 24))
	b.disabled = Run.money < price
	b.pressed.connect(_buy_scroll.bind(i))
	p.add_child(b)


func _draw_scroll_icon(icon: Control, col: Color) -> void:
	icon.draw_rect(Rect2(8, 5, 20, 26), Pal.INK)
	icon.draw_rect(Rect2(9, 6, 18, 24), Pal.CREAM)
	for y in [11, 15, 19, 23]:
		icon.draw_rect(Rect2(12, y, 12, 1), Pal.ROSE)
	for y in [2, 29]:
		icon.draw_rect(Rect2(5, y, 26, 6), Pal.INK)
		icon.draw_rect(Rect2(6, y + 1, 24, 4), col)


func _msg(text: String) -> void:
	lbl_msg.text = text
	lbl_msg.modulate.a = 1.0
	if _msg_tw and _msg_tw.is_valid():
		_msg_tw.kill()
	_msg_tw = create_tween()
	_msg_tw.tween_interval(2.5)
	_msg_tw.tween_property(lbl_msg, "modulate:a", 0.0, 0.5)


func _buy_charm(i: int) -> void:
	var id: String = charm_offers[i]
	if id == "":
		return
	var price: int = Charms.DB[id]["price"]
	if Run.money < price or not Run.add_charm(id):
		return
	Run.money -= price
	charm_offers[i] = ""
	_msg("Você equipou %s!" % Charms.DB[id]["name"])
	_refresh()
	(owned_views[Run.charms.size() - 1] as CharmView).pulse()


func _buy_scroll(i: int) -> void:
	var id: String = scroll_offers[i]
	if id == "":
		return
	var price: int = Scrolls.DB[id]["price"]
	if Run.money < price:
		return
	Run.money -= price
	scroll_offers[i] = ""
	_msg(Scrolls.apply(id))
	_refresh()


func _on_reroll() -> void:
	if Run.money < reroll_cost:
		return
	Run.money -= reroll_cost
	reroll_cost += 1
	charm_offers = Run.roll_charms(3)
	_refresh()


func _on_owned_clicked(cv: CharmView) -> void:
	if cv.charm_id == "":
		return
	selected_owned = -1 if selected_owned == cv.index else cv.index
	_refresh()


func _on_sell() -> void:
	if selected_owned < 0 or selected_owned >= Run.charms.size():
		return
	var cname: String = Charms.DB[Run.charms[selected_owned]]["name"]
	var v := Run.sell_charm(selected_owned)
	selected_owned = -1
	_msg("%s vendido por $%d." % [cname, v])
	_refresh()
