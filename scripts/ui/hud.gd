class_name Hud
extends Control
## Painel lateral (meta, pontuação, mão atual, Mãos/Descartes, dinheiro) +
## fileira de Amuletos + contador da muralha. Persiste entre rodada e loja.

signal book_pressed
signal rules_pressed
signal sell_requested(index: int)

var charm_cards: Array = []
var selling := false:
	set(v):
		selling = v
		_selected = -1
		_refresh_charms()
var _selected := -1

var _blind_head: Panel
var _blind_name: Label
var _blind_target: Label
var _blind_reward: Label
var _score: Label
var _hand_name: Label
var _hand_lvl: Label
var _pts_box: Panel
var _mult_box: Panel
var _pts: Label
var _mult: Label
var _hands_box: Panel
var _hands: Label
var _discards: Label
var _money: Label
var _stage: Label
var _round: Label
var _charm_count: Label
var _deck: Label
var _sell_btn: Button
var _book_btn: Button
var _score_value := 0.0
var _score_tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	var side := Pal.panel(Rect2(4, 4, 146, 352), Color(Pal.PANEL, 0.96), Pal.EDGE)
	add_child(side)

	# Rodada / meta
	var blind := Pal.panel(Rect2(4, 4, 138, 66), Pal.PANEL_L, Pal.EDGE)
	side.add_child(blind)
	_blind_head = Pal.panel(Rect2(0, 0, 138, 22), Pal.BLUE, Pal.BLUE.darkened(0.4))
	blind.add_child(_blind_head)
	_blind_name = Pal.add_label(_blind_head, "", Rect2(0, 0, 138, 20), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
	Pal.add_label(blind, "Meta", Rect2(8, 24, 50, 18), Pal.F_BODY, Pal.MUTED)
	_blind_target = Pal.add_label(blind, "", Rect2(40, 20, 92, 26), Pal.F_BIG, Pal.RED, HORIZONTAL_ALIGNMENT_RIGHT, false, 4)
	_blind_reward = Pal.add_label(blind, "", Rect2(8, 46, 124, 16), Pal.F_BODY, Pal.GOLD)

	# Pontuação da rodada
	var sc := Pal.panel(Rect2(4, 74, 138, 38), Pal.PANEL_L, Pal.EDGE)
	side.add_child(sc)
	Pal.add_label(sc, "Pontuação", Rect2(6, 2, 80, 14), Pal.F_BODY, Pal.MUTED)
	_score = Pal.add_label(sc, "0", Rect2(6, 10, 126, 28), Pal.F_BIG, Pal.TEXT, HORIZONTAL_ALIGNMENT_RIGHT, false, 4)

	# Mão atual: Pontos × Multi
	var hb := Pal.panel(Rect2(4, 116, 138, 70), Pal.PANEL_L, Pal.EDGE)
	side.add_child(hb)
	_hand_name = Pal.add_label(hb, "", Rect2(4, 2, 104, 22), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, 3)
	_hand_lvl = Pal.add_label(hb, "", Rect2(96, 4, 38, 18), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_pts_box = Pal.panel(Rect2(4, 28, 58, 36), Pal.BLUE, Pal.BLUE.darkened(0.45))
	hb.add_child(_pts_box)
	_pts = Pal.add_label(_pts_box, "0", Rect2(0, 2, 58, 30), Pal.F_BIG, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 4)
	Pal.add_label(hb, "×", Rect2(62, 32, 14, 26), Pal.F_BIG, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
	_mult_box = Pal.panel(Rect2(76, 28, 58, 36), Pal.RED, Pal.RED.darkened(0.45))
	hb.add_child(_mult_box)
	_mult = Pal.add_label(_mult_box, "0", Rect2(0, 2, 58, 30), Pal.F_BIG, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 4)

	# Mãos e descartes
	_hands_box = Pal.panel(Rect2(4, 190, 67, 42), Pal.PANEL_L, Pal.EDGE)
	side.add_child(_hands_box)
	Pal.add_label(_hands_box, "Mãos", Rect2(0, 1, 67, 14), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_hands = Pal.add_label(_hands_box, "", Rect2(0, 12, 67, 28), Pal.F_BIG, Pal.BLUE, HORIZONTAL_ALIGNMENT_CENTER, false, 4)
	var db := Pal.panel(Rect2(75, 190, 67, 42), Pal.PANEL_L, Pal.EDGE)
	side.add_child(db)
	Pal.add_label(db, "Descartes", Rect2(0, 1, 67, 14), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_discards = Pal.add_label(db, "", Rect2(0, 12, 67, 28), Pal.F_BIG, Pal.RED, HORIZONTAL_ALIGNMENT_CENTER, false, 4)

	# Dinheiro
	var mb := Pal.panel(Rect2(4, 236, 138, 34), Pal.PANEL_L, Pal.EDGE)
	side.add_child(mb)
	_money = Pal.add_label(mb, "", Rect2(0, 2, 138, 30), Pal.F_BIG, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, 4)

	# Estágio / rodada
	var stb := Pal.panel(Rect2(4, 274, 67, 34), Pal.PANEL_L, Pal.EDGE)
	side.add_child(stb)
	Pal.add_label(stb, "Estágio", Rect2(0, 0, 67, 14), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_stage = Pal.add_label(stb, "", Rect2(0, 12, 67, 20), Pal.F_MED, Pal.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, false, 3)
	var rdb := Pal.panel(Rect2(75, 274, 67, 34), Pal.PANEL_L, Pal.EDGE)
	side.add_child(rdb)
	Pal.add_label(rdb, "Rodada", Rect2(0, 0, 67, 14), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_round = Pal.add_label(rdb, "", Rect2(0, 12, 67, 20), Pal.F_MED, Pal.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, false, 3)

	_book_btn = Pal.button("Livro de Mãos", Rect2(4, 311, 138, 18), Pal.ORANGE, Pal.F_BODY)
	_book_btn.pressed.connect(func(): book_pressed.emit())
	side.add_child(_book_btn)
	var rules := Pal.button("Regras", Rect2(4, 331, 138, 17), Pal.PANEL_L, Pal.F_BODY)
	rules.pressed.connect(func(): rules_pressed.emit())
	side.add_child(rules)

	# Amuletos + muralha ficam num grupo que o Mestre Bigode esconde quando fala
	var top := Control.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_to_group("hud_top")
	add_child(top)
	for i in 5:
		var c := CharmCard.new().setup("", i)
		c.position = Vector2(160 + i * 52, 6)
		c.clicked.connect(_on_charm_clicked)
		top.add_child(c)
		charm_cards.append(c)
	_charm_count = Pal.add_label(top, "", Rect2(160, 64, 120, 14), Pal.F_BODY, Pal.MUTED)
	_sell_btn = Pal.button("", Rect2(0, 64, 46, 16), Pal.GREEN, Pal.F_BODY)
	_sell_btn.visible = false
	_sell_btn.pressed.connect(func(): sell_requested.emit(_selected))
	top.add_child(_sell_btn)

	# Muralha
	var deck_p := Pal.panel(Rect2(546, 6, 90, 40), Color(Pal.PANEL, 0.92), Pal.EDGE)
	deck_p.mouse_filter = Control.MOUSE_FILTER_STOP
	deck_p.mouse_entered.connect(func(): Tip.show_tip("Sua muralha", Run.deck_summary()))
	deck_p.mouse_exited.connect(func(): Tip.hide_tip())
	top.add_child(deck_p)
	Pal.add_label(deck_p, "Muralha", Rect2(0, 1, 90, 14), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_deck = Pal.add_label(deck_p, "", Rect2(0, 12, 90, 26), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, 3)

	clear_hand()
	refresh()


func refresh() -> void:
	_money.text = "$%d" % Run.money
	_stage.text = "%d/%d" % [Run.stage, Run.MAX_STAGE]
	_round.text = "%d/3" % Run.round_in_stage
	_refresh_charms()


func _refresh_charms() -> void:
	if charm_cards.is_empty():
		return
	for i in charm_cards.size():
		var c: CharmCard = charm_cards[i]
		var id: String = Run.charms[i] if i < Run.charms.size() else ""
		c.setup(id, i)
		c.highlighted = selling and i == _selected
		c.hint = "Clique para vender ($%d)." % Charms.sell_value(id) if (selling and id != "") else ""
	_charm_count.text = "Amuletos %d/%d" % [Run.charms.size(), Run.max_charms]
	_charm_count.visible = not selling or _selected < 0
	_sell_btn.visible = selling and _selected >= 0 and _selected < Run.charms.size()
	if _sell_btn.visible:
		_sell_btn.position.x = 160 + _selected * 52 - 1
		_sell_btn.text = "+$%d" % Charms.sell_value(Run.charms[_selected])


func _on_charm_clicked(c: CharmCard) -> void:
	if not selling or c.charm_id == "":
		return
	_selected = -1 if _selected == c.index else c.index
	_refresh_charms()


func set_blind(title: String, target: int, reward: int, color: Color) -> void:
	_blind_head.add_theme_stylebox_override("panel", Pal.box(color, color.darkened(0.4), 2, 4, 3, 4))
	_blind_name.text = title
	_blind_target.text = Pal.fmt(target)
	_blind_reward.text = "Recompensa: " + "$".repeat(reward)


func set_counts(hands: int, discards: int) -> void:
	_hands.text = str(hands)
	_discards.text = str(discards)


func set_deck(left: int, total: int) -> void:
	_deck.text = "%d/%d" % [left, total]


func set_score(v: float, animate := true) -> void:
	if _score_tw and _score_tw.is_valid():
		_score_tw.kill()
	if not animate:
		_set_score_value(v)
		return
	_score_tw = create_tween()
	_score_tw.tween_method(_set_score_value, _score_value, v, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_score_value(v: float) -> void:
	_score_value = v
	_score.text = Pal.fmt(round(v))


func set_hand(id: String, pts: float, mult: float) -> void:
	_hand_name.text = Hands.hand_name(id)
	var lv := Hands.level(id)
	_hand_lvl.text = "nv.%d" % lv
	_pts.text = Pal.fmt(pts)
	_mult.text = Pal.fmt(mult)


func clear_hand() -> void:
	_hand_name.text = ""
	_hand_lvl.text = ""
	_pts.text = "0"
	_mult.text = "0"


func set_pts(v: float) -> void:
	_pts.text = Pal.fmt(v)
	FX.pulse(_pts_box, 1.12)


func set_mult(v: float) -> void:
	_mult.text = Pal.fmt(v)
	FX.pulse(_mult_box, 1.12)


func show_total(total: int) -> void:
	_hand_name.text = "= " + Pal.fmt(total)
	_hand_lvl.text = ""
	FX.pulse(_hand_name.get_parent() as Control, 1.08)


func flash_book() -> void:
	FX.pulse(_book_btn, 1.2)


## Posição (em tela) do centro da caixa de Pontos/Multi, para efeitos.
func hand_box_center() -> Vector2:
	return Vector2(77, 172)
