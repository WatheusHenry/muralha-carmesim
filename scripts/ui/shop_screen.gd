class_name ShopScreen
extends Control
## Loja entre rodadas. Os Amuletos equipados (no topo) podem ser vendidos.

signal done

const COLS := [164.0, 322.0, 480.0]

var hud: Hud
var charm_offers: Array = []
var scroll_offers: Array = []
var reroll_cost := 3
var _items: Control
var _msg: Label
var _reroll: Button
var _msg_tw: Tween


func setup(h: Hud) -> ShopScreen:
	hud = h
	return self


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	charm_offers = Run.roll_charms(3)
	if not Save.flag("tip_shop") and not charm_offers.has("gato"):
		charm_offers[0] = "gato"   # primeira loja: um amuleto barato e fácil de entender
	scroll_offers = Run.roll_scrolls(2)
	var color := Pal.RED if Run.is_boss_round() else (Pal.BLUE if Run.round_in_stage == 1 else Pal.ORANGE)
	hud.set_blind(Run.round_name(), Run.target_score(), Run.round_reward(), color)
	hud.set_score(0, false)
	hud.clear_hand()
	hud.set_counts(Run.hands(), Run.discards())
	hud.selling = true
	hud.sell_requested.connect(_on_sell)

	Pal.add_label(self, "LOJA", Rect2(164, 76, 200, 34), Pal.F_HUGE, Pal.GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, 6)
	Pal.add_label(self, "Passe o mouse para ver detalhes", Rect2(300, 92, 330, 18), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_items = Control.new()
	_items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_items.size = Vector2(640, 360)
	add_child(_items)
	var side := Pal.panel(Rect2(COLS[2], 230, 150, 112), Color(Pal.PANEL, 0.95))
	add_child(side)
	_reroll = Pal.button("", Rect2(8, 10, 134, 30), Pal.GREEN)
	_reroll.pressed.connect(_on_reroll)
	side.add_child(_reroll)
	var nxt := Pal.button("Próxima rodada", Rect2(8, 50, 134, 52), Pal.RED, Pal.F_MED)
	nxt.pressed.connect(_on_next)
	side.add_child(nxt)
	_msg = Pal.add_label(self, "", Rect2(164, 342, 466, 16), Pal.F_BODY, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
	_refresh()

	if not Save.flag("tip_shop"):
		var coach := Coach.new()
		add_child(coach)
		coach.say("Esta é a LOJA! AMULETOS ficam equipados lá em cima e mudam a pontuação para sempre. MANUAIS sobem o nível de uma mão. Compre algo com o seu $!", "Entendi")
		coach.continued.connect(func():
			Save.set_flag("tip_shop")
			coach.queue_free())


func _exit_tree() -> void:
	if hud:
		hud.selling = false
		if hud.sell_requested.is_connected(_on_sell):
			hud.sell_requested.disconnect(_on_sell)


func _refresh() -> void:
	for c in _items.get_children():
		c.queue_free()
	for i in charm_offers.size():
		_charm_item(i, Vector2(COLS[i], 110))
	for i in scroll_offers.size():
		_scroll_item(i, Vector2(COLS[i], 230))
	_reroll.text = "Renovar $%d" % reroll_cost
	_reroll.disabled = Run.money < reroll_cost
	hud.refresh()


func _item_box(pos: Vector2) -> Panel:
	var p := Pal.panel(Rect2(pos, Vector2(150, 112)), Color(Pal.PANEL, 0.95))
	_items.add_child(p)
	return p


func _charm_item(i: int, pos: Vector2) -> void:
	var p := _item_box(pos)
	var id: String = charm_offers[i]
	if id == "":
		Pal.add_label(p, "Vendido", Rect2(0, 44, 150, 20), Pal.F_MED, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var d: Dictionary = Charms.DB[id]
	var card := CharmCard.new().setup(id)
	card.position = Vector2(6, 6)
	p.add_child(card)
	Pal.add_label(p, d["name"], Rect2(56, 4, 90, 40), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 3)
	Pal.add_label(p, Charms.TIER_NAMES[d["tier"]], Rect2(56, 44, 90, 14), Pal.F_BODY, Charms.TIER_COLORS[d["tier"]])
	Pal.add_label(p, d["desc"], Rect2(6, 64, 138, 28), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true)
	var price: int = d["price"]
	var b := Pal.button("Comprar $%d" % price, Rect2(6, 90, 138, 18), Pal.BLUE, Pal.F_BODY)
	if Run.charms.size() >= Run.max_charms:
		b.text = "Sem espaço"
		b.disabled = true
	elif Run.money < price:
		b.disabled = true
	b.pressed.connect(_buy_charm.bind(i))
	p.add_child(b)


func _scroll_item(i: int, pos: Vector2) -> void:
	var p := _item_box(pos)
	var id: String = scroll_offers[i]
	if id == "":
		Pal.add_label(p, "Vendido", Rect2(0, 44, 150, 20), Pal.F_MED, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var d := Scrolls.info(id)
	var icon := Control.new()
	icon.position = Vector2(6, 6)
	icon.size = Vector2(44, 58)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(_draw_scroll.bind(icon, d["color"]))
	p.add_child(icon)
	Pal.add_label(p, d["name"], Rect2(56, 4, 90, 40), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 3)
	Pal.add_label(p, "Pergaminho", Rect2(56, 44, 90, 14), Pal.F_BODY, Pal.GOLD)
	Pal.add_label(p, d["desc"], Rect2(6, 64, 138, 28), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true)
	var price: int = d["price"]
	var b := Pal.button("Comprar $%d" % price, Rect2(6, 90, 138, 18), Pal.BLUE, Pal.F_BODY)
	b.disabled = Run.money < price
	b.pressed.connect(_buy_scroll.bind(i))
	p.add_child(b)


func _draw_scroll(c: Control, col: Color) -> void:
	c.draw_rect(Rect2(8, 9, 28, 40), Pal.INK)
	c.draw_rect(Rect2(9, 10, 26, 38), Pal.CREAM)
	for y in [17, 23, 29, 35, 41]:
		c.draw_rect(Rect2(13, y, 18, 2), Pal.CREAM_D)
	for y in [4, 47]:
		c.draw_rect(Rect2(4, y, 36, 8), Pal.INK)
		c.draw_rect(Rect2(5, y + 1, 34, 6), col)
		c.draw_rect(Rect2(5, y + 1, 34, 2), col.lightened(0.3))


func _say(text: String) -> void:
	_msg.text = text
	_msg.modulate.a = 1.0
	if _msg_tw and _msg_tw.is_valid():
		_msg_tw.kill()
	_msg_tw = create_tween()
	_msg_tw.tween_interval(2.5)
	_msg_tw.tween_property(_msg, "modulate:a", 0.0, 0.5)


func _buy_charm(i: int) -> void:
	var id: String = charm_offers[i]
	var price: int = Charms.DB[id]["price"]
	if Run.money < price or not Run.add_charm(id):
		return
	Run.money -= price
	charm_offers[i] = ""
	Sfx.play("buy")
	_say("%s equipado!" % Charms.DB[id]["name"])
	_refresh()
	(hud.charm_cards[Run.charms.size() - 1] as CharmCard).pulse_card()


func _buy_scroll(i: int) -> void:
	var id: String = scroll_offers[i]
	var price: int = Scrolls.info(id)["price"]
	if Run.money < price:
		return
	Run.money -= price
	scroll_offers[i] = ""
	Sfx.play("buy")
	_say(Scrolls.apply(id))
	_refresh()


func _on_reroll() -> void:
	if Run.money < reroll_cost:
		return
	Run.money -= reroll_cost
	reroll_cost += 1
	charm_offers = Run.roll_charms(3)
	Sfx.play("coin")
	_refresh()


func _on_sell(idx: int) -> void:
	if idx < 0 or idx >= Run.charms.size():
		return
	var cname: String = Charms.DB[Run.charms[idx]]["name"]
	var v := Run.sell_charm(idx)
	Sfx.play("coin")
	hud.selling = true
	_say("%s vendido por $%d." % [cname, v])
	_refresh()


func _on_next() -> void:
	done.emit()
