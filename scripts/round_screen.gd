class_name RoundScreen
extends Control
## Uma rodada: selecionar peças, jogar combinações, descartar, bater a meta.

signal finished(won: bool)
signal rules_requested

const MAX_SELECT := 4
const HAND_Y := 212.0
const TILE_GAP := 3
const CENTER_X := 320.0
const MESA_RECT := Rect2(70, 62, 500, 94)
const WALL_RECT := Rect2(578, 40, 56, 150)
const BAR_W := 160.0

var draw_pile: Array = []
var hand: Array = []
var views := {}               # uid -> TileView
var selected_uids: Array = []
var score := 0
var shown_score := 0.0
var target := 0
var plays_left := 0
var discards_left := 0
var hand_size := 13
var busy := true
var ended := false
var mesa_melds: Array = []
var mesa_pair: Array = []
var mahjongs := 0
var best_play := 0
var sort_by_rank := false

var hand_layer: Control
var mesa: Control
var meld_slots: Array = []
var pair_slot: Panel
var charm_views: Array = []
var wall_draw: Control
var bar_fill: ColorRect
var lbl_stage: Label
var lbl_target: Label
var lbl_score: Label
var lbl_money: Label
var lbl_wall: Label
var lbl_meld_name: Label
var lbl_meld_val: Label
var lbl_progress: Label
var lbl_msg: Label
var btn_play: Button
var btn_discard: Button
var btn_sort: Button
var btn_hint: Button
var _msg_tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Run.start_round()
	target = Run.target_score()
	hand_size = Run.hand_size()
	plays_left = Run.plays()
	discards_left = Run.discards()
	draw_pile = Run.deck.duplicate()
	draw_pile.shuffle()
	_build_ui()
	_update_labels()
	_update_preview()
	await _wait(0.3)
	_refill_hand()
	busy = false
	_update_preview()


# ------------------------------------------------------------------ UI

func _lbl(parent: Node, text: String, rect: Rect2, size := 16, color := Pal.CREAM, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Pal.label(text, size, color, align)
	l.position = rect.position
	l.size = rect.size
	parent.add_child(l)
	return l


func _build_ui() -> void:
	# Amuletos (esquerda)
	var left := Pal.panel(Rect2(6, 6, 56, 232), "cream")
	add_child(left)
	for i in Run.max_charms:
		var id: String = Run.charms[i] if i < Run.charms.size() else ""
		var cv := CharmView.new().setup(id, i)
		cv.position = Vector2(10, 10 + i * 44)
		left.add_child(cv)
		charm_views.append(cv)
	btn_hint = Pal.button("Dica", Rect2(6, 294, 56, 26))
	btn_hint.pressed.connect(_on_hint)
	add_child(btn_hint)
	var btn_rules := Pal.button("Regras", Rect2(6, 326, 56, 26))
	btn_rules.pressed.connect(func(): rules_requested.emit())
	add_child(btn_rules)

	# Barra superior
	var top := Pal.panel(Rect2(70, 6, 500, 30))
	add_child(top)
	lbl_stage = _lbl(top, "", Rect2(8, 5, 120, 18), 16, Pal.GOLD)
	lbl_target = _lbl(top, "", Rect2(124, 5, 96, 18))
	var bar_bg := ColorRect.new()
	bar_bg.color = Pal.WINE.darkened(0.55)
	bar_bg.position = Vector2(224, 10)
	bar_bg.size = Vector2(BAR_W, 10)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(bar_bg)
	bar_fill = ColorRect.new()
	bar_fill.color = Pal.GOLD
	bar_fill.size = Vector2(0, 10)
	bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_bg.add_child(bar_fill)
	lbl_score = _lbl(top, "0", Rect2(390, 5, 100, 18), 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)

	# Chefe
	if Run.boss_id != "":
		var bd: Dictionary = Run.BOSSES[Run.boss_id]
		var bb := Pal.panel(Rect2(70, 39, 500, 20))
		bb.add_theme_stylebox_override("panel", Pal.box(Color(Pal.RED.darkened(0.6), 0.92), Pal.RED, 1, 2))
		add_child(bb)
		_lbl(bb, "CHEFE · %s — %s" % [bd["name"], bd["desc"]], Rect2(0, 0, 500, 18), 16, Pal.ROSE_L, HORIZONTAL_ALIGNMENT_CENTER)

	# Mesa com os espaços para o Mahjong
	mesa = Control.new()
	mesa.position = MESA_RECT.position
	mesa.size = MESA_RECT.size
	mesa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mesa.draw.connect(_draw_mesa)
	add_child(mesa)
	var x := 12.0
	for i in 4:
		var s := Pal.panel(Rect2(x, 14, 96, 40), "slot")
		mesa.add_child(s)
		_lbl(s, "COMB. %d" % (i + 1), Rect2(0, 10, 96, 18), 16, Color(Pal.CREAM, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
		meld_slots.append(s)
		x += 104
	pair_slot = Pal.panel(Rect2(x, 14, 52, 40), "slot")
	mesa.add_child(pair_slot)
	_lbl(pair_slot, "PAR", Rect2(0, 10, 52, 18), 16, Color(Pal.CREAM, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
	var strip := Pal.panel(Rect2(130, 64, 240, 22), "slot")
	mesa.add_child(strip)
	lbl_progress = _lbl(strip, "", Rect2(0, 1, 240, 18), 16, Pal.CREAM, HORIZONTAL_ALIGNMENT_CENTER)

	# Prévia da combinação selecionada
	var prev := Pal.panel(Rect2(190, 162, 260, 28))
	add_child(prev)
	lbl_meld_name = _lbl(prev, "", Rect2(8, 4, 150, 18))
	lbl_meld_val = _lbl(prev, "", Rect2(110, 4, 142, 18), 16, Pal.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_msg = _lbl(self, "", Rect2(70, 192, 500, 16), 16, Pal.ROSE_L, HORIZONTAL_ALIGNMENT_CENTER)

	# Direita: dinheiro e muralha
	var money_p := Pal.panel(Rect2(578, 6, 56, 30), "cream")
	add_child(money_p)
	lbl_money = _lbl(money_p, "", Rect2(0, 4, 56, 18), 16, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER)
	var wall_p := Pal.panel(WALL_RECT)
	wall_p.mouse_filter = Control.MOUSE_FILTER_STOP
	wall_p.mouse_entered.connect(func(): Tip.show_tip("Muralha", "Restam %d peças nesta rodada.\n\nSua muralha:\n%s" % [draw_pile.size(), Run.deck_summary()]))
	wall_p.mouse_exited.connect(func(): Tip.hide_tip())
	add_child(wall_p)
	wall_draw = Control.new()
	wall_draw.size = WALL_RECT.size
	wall_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall_draw.draw.connect(_draw_wall)
	wall_p.add_child(wall_draw)
	_lbl(wall_p, "MURALHA", Rect2(0, 4, 56, 18), 16, Pal.ROSE_L, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_wall = _lbl(wall_p, "", Rect2(0, 126, 56, 18), 16, Pal.CREAM, HORIZONTAL_ALIGNMENT_CENTER)

	# Mão
	hand_layer = Control.new()
	hand_layer.size = Vector2(640, 360)
	hand_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hand_layer)

	# Botões
	var bottom := Pal.panel(Rect2(140, 262, 360, 90), "cream")
	add_child(bottom)
	btn_sort = Pal.button("", Rect2(152, 278, 96, 32))
	btn_sort.pressed.connect(_on_sort)
	add_child(btn_sort)
	btn_discard = Pal.button("", Rect2(256, 278, 116, 32))
	btn_discard.pressed.connect(_on_discard)
	add_child(btn_discard)
	btn_play = Pal.button("", Rect2(380, 278, 108, 32))
	btn_play.pressed.connect(_on_play)
	add_child(btn_play)
	_lbl(self, "[Espaço] jogar  [X] descartar  [S] ordenar", Rect2(140, 322, 360, 18), 16, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_mesa() -> void:
	var sq := 16.0
	var r := Rect2(Vector2.ZERO, mesa.size)
	mesa.draw_rect(Rect2(-2, -2, r.size.x + 4, r.size.y + 7), Pal.INK)
	for yy in int(ceil(r.size.y / sq)):
		for xx in int(ceil(r.size.x / sq)):
			var c := Pal.CREAM if (xx + yy) % 2 == 0 else Pal.ROSE
			mesa.draw_rect(Rect2(xx * sq, yy * sq, sq, sq).intersection(r), c)
	mesa.draw_rect(Rect2(0, r.size.y, r.size.x, 3), Pal.WINE)


func _draw_wall() -> void:
	var slabs := clampi(int(ceil(draw_pile.size() / 10.0)), 0, 12)
	for i in slabs:
		var y := 112.0 - i * 7
		wall_draw.draw_rect(Rect2(11, y, 34, 9), Pal.INK)
		wall_draw.draw_rect(Rect2(12, y + 1, 32, 7), Pal.ROSE)
		wall_draw.draw_rect(Rect2(12, y + 1, 32, 2), Pal.CREAM)


func _update_labels() -> void:
	lbl_stage.text = "Estágio %d · %d/3" % [Run.stage, Run.round_in_stage]
	lbl_target.text = "Meta %d" % target
	lbl_money.text = "$%d" % Run.money
	lbl_wall.text = str(draw_pile.size())
	btn_play.text = "Jogar (%d)" % plays_left
	btn_discard.text = "Descartar (%d)" % discards_left
	btn_sort.text = "Ordem: Nº" if sort_by_rank else "Ordem: Naipe"
	lbl_progress.text = "Mahjong: %d/4 comb. + %d/1 par" % [mesa_melds.size(), 0 if mesa_pair.is_empty() else 1]
	wall_draw.queue_redraw()
	_set_shown_score(shown_score)


func _set_shown_score(v: float) -> void:
	shown_score = v
	lbl_score.text = str(int(v))
	bar_fill.size.x = round(BAR_W * clampf(v / maxf(1.0, target), 0.0, 1.0))


func _update_preview() -> void:
	var tiles := _selected_tiles()
	var can_play := false
	if tiles.is_empty():
		lbl_meld_name.text = "Selecione peças"
		lbl_meld_val.text = ""
	else:
		var t := Melds.identify(tiles)
		var err := _play_error(t)
		if t == Melds.Type.NONE:
			lbl_meld_name.text = "Inválido"
			lbl_meld_val.text = ""
		else:
			var eff: int = Melds.Type.PUNG if (t == Melds.Type.PAIR and Run.has_charm("espelho")) else t
			var b := Melds.base(eff)
			var mult := 1 if Run.boss_id == "vazio" else b.y
			var lv := Melds.level(t)
			lbl_meld_name.text = String(Melds.NAMES[t]) + ("  nv.%d" % lv if lv > 1 else "")
			lbl_meld_val.text = "%d × %d" % [b.x, mult]
		can_play = err == ""
		if err != "" and t != Melds.Type.NONE:
			_flash(err)
	btn_play.disabled = busy or ended or not can_play
	btn_discard.disabled = busy or ended or tiles.is_empty() or discards_left <= 0
	btn_sort.disabled = busy or ended
	btn_hint.disabled = busy or ended


func _flash(msg: String) -> void:
	lbl_msg.text = msg
	lbl_msg.modulate.a = 1.0
	if _msg_tw and _msg_tw.is_valid():
		_msg_tw.kill()
	_msg_tw = create_tween()
	_msg_tw.tween_interval(1.4)
	_msg_tw.tween_property(lbl_msg, "modulate:a", 0.0, 0.4)


# ------------------------------------------------------------------ Mão

func _selected_tiles() -> Array:
	return hand.filter(func(t: MTile): return selected_uids.has(t.uid))


func _play_error(type: int) -> String:
	if plays_left <= 0:
		return "Sem jogadas restantes"
	if type == Melds.Type.NONE:
		return "Não é uma combinação"
	if type == Melds.Type.CHOW and Run.boss_id == "purista":
		return "O Purista proíbe Sequências!"
	if type == Melds.Type.PAIR and Run.boss_id == "solidao":
		return "A Solidão proíbe Pares!"
	return ""


func _cmp_tiles(a: MTile, b: MTile) -> bool:
	var va := a.sort_value(sort_by_rank)
	var vb := b.sort_value(sort_by_rank)
	if va != vb:
		return va < vb
	return a.uid < b.uid


func _create_view(t: MTile) -> void:
	var v := TileView.new().setup(t)
	v.clicked.connect(_on_tile_clicked)
	v.position = WALL_RECT.position + Vector2(13, 60)
	v.modulate.a = 0.0
	hand_layer.add_child(v)
	views[t.uid] = v


func _layout_hand() -> void:
	var n := hand.size()
	var total := n * TileView.W + maxi(n - 1, 0) * TILE_GAP
	var x0 := floorf(CENTER_X - total / 2.0)
	for i in n:
		var t: MTile = hand[i]
		var v: TileView = views[t.uid]
		hand_layer.move_child(v, i)
		v.move_to(Vector2(x0 + i * (TileView.W + TILE_GAP), HAND_Y), 0.2 + i * 0.012)


func _refill_hand() -> void:
	while hand.size() < hand_size and not draw_pile.is_empty():
		var t: MTile = draw_pile.pop_back()
		hand.append(t)
		_create_view(t)
	hand.sort_custom(_cmp_tiles)
	_layout_hand()
	_update_labels()


func _clear_selection() -> void:
	for uid in selected_uids:
		if views.has(uid):
			(views[uid] as TileView).selected = false
	selected_uids.clear()
	_update_preview()


func select_tiles(tiles: Array) -> void:
	_clear_selection()
	for t: MTile in tiles:
		selected_uids.append(t.uid)
		(views[t.uid] as TileView).selected = true
	_update_preview()


func _on_tile_clicked(v: TileView) -> void:
	if busy or ended:
		return
	var uid := v.tile.uid
	if selected_uids.has(uid):
		selected_uids.erase(uid)
		v.selected = false
	elif selected_uids.size() < MAX_SELECT:
		selected_uids.append(uid)
		v.selected = true
	else:
		_flash("Máximo de %d peças" % MAX_SELECT)
	_update_preview()


func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT and not busy:
		_clear_selection()


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_SPACE, KEY_ENTER:
			_on_play()
		KEY_X, KEY_D:
			_on_discard()
		KEY_S:
			_on_sort()


func _on_sort() -> void:
	if busy or ended:
		return
	sort_by_rank = not sort_by_rank
	hand.sort_custom(_cmp_tiles)
	_layout_hand()
	_update_labels()


func _on_hint() -> void:
	if busy or ended:
		return
	var s := suggest_play()
	if s.is_empty():
		_flash("Nenhuma combinação na mão. Descarte!")
	else:
		select_tiles(s)


## Sugere uma combinação válida (Quadra > Trinca > Sequência > Par).
func suggest_play() -> Array:
	var groups := {}
	for t: MTile in hand:
		if not groups.has(t.key()):
			groups[t.key()] = []
		groups[t.key()].append(t)
	var best: Array = []
	for k in groups:
		var g: Array = groups[k]
		if g.size() >= 3 and g.size() > best.size():
			best = g.slice(0, mini(g.size(), 4))
	if not best.is_empty():
		return best
	if Run.boss_id != "purista":
		var keys := groups.keys()
		keys.sort()
		keys.reverse()
		for k in keys:
			var kk: int = k
			if kk < 30 and kk % 10 <= 7 and groups.has(kk + 1) and groups.has(kk + 2):
				return [groups[kk][0], groups[kk + 1][0], groups[kk + 2][0]]
	if Run.boss_id != "solidao":
		for k in groups:
			var g: Array = groups[k]
			if g.size() >= 2:
				return g.slice(0, 2)
	return []


# ------------------------------------------------------------------ Ações

func _on_discard() -> void:
	if busy or ended or discards_left <= 0:
		return
	var tiles := _selected_tiles()
	if tiles.is_empty():
		return
	busy = true
	discards_left -= 1
	for t: MTile in tiles:
		hand.erase(t)
		var v: TileView = views[t.uid]
		views.erase(t.uid)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tw := v.create_tween().set_parallel(true)
		tw.tween_property(v, "position:y", v.position.y + 50, 0.22)
		tw.tween_property(v, "modulate:a", 0.0, 0.22)
		tw.chain().tween_callback(v.queue_free)
	selected_uids.clear()
	_update_preview()
	await _wait(0.24)
	_refill_hand()
	busy = false
	_update_preview()
	_check_stuck()


func _on_play() -> void:
	if busy or ended:
		return
	var tiles := _selected_tiles()
	var type := Melds.identify(tiles)
	var err := _play_error(type)
	if err != "":
		if not tiles.is_empty():
			_flash(err)
		return
	busy = true
	plays_left -= 1
	selected_uids.clear()

	var slot: Control = null
	if type == Melds.Type.PAIR:
		if mesa_pair.is_empty():
			mesa_pair = tiles.duplicate()
			slot = pair_slot
	elif mesa_melds.size() < 4:
		mesa_melds.append(tiles.duplicate())
		slot = meld_slots[mesa_melds.size() - 1]
	var is_mj := slot != null and mesa_melds.size() == 4 and not mesa_pair.is_empty()

	var minis := _move_to_mesa(tiles, slot)
	_layout_hand()
	_update_labels()
	_update_preview()
	await _wait(0.3)

	var ctx := {"is_last": plays_left == 0, "discards_left": discards_left, "mahjong": is_mj}
	var res := Scoring.compute(tiles, type, ctx, true)
	await _animate_scoring(res, minis)
	Run.money += int(res["money"])

	if is_mj:
		mahjongs += 1
		Run.total_mahjongs += 1
		await _clear_mesa()
	elif slot == null:
		for m: TileView in minis:
			var tw := m.create_tween()
			tw.tween_property(m, "modulate:a", 0.0, 0.25)
			tw.tween_callback(m.queue_free)

	_refill_hand()
	busy = false
	_update_labels()
	_update_preview()
	_check_end()


func _move_to_mesa(tiles: Array, slot: Control) -> Array:
	var minis: Array = []
	var parent: Control = slot if slot != null else mesa
	var n := tiles.size()
	var mw := TileView.W * TileView.MINI_SCALE
	var total := n * mw + (n - 1) * 2
	var origin := Vector2((parent.size.x - total) / 2.0, 6.0)
	if slot != null:
		slot.get_child(0).visible = false
	else:
		origin.y = 24.0
	for i in n:
		var t: MTile = tiles[i]
		var hv: TileView = views[t.uid]
		views.erase(t.uid)
		hand.erase(t)
		var m := TileView.new().setup(t, true)
		parent.add_child(m)
		m.global_position = hv.global_position
		m.move_to((origin + Vector2(i * (mw + 2), 0)).floor(), 0.25)
		hv.queue_free()
		minis.append(m)
	return minis


func _animate_scoring(res: Dictionary, minis: Array) -> void:
	lbl_meld_name.text = String(Melds.NAMES[res["type"]]).to_upper()
	for step: Dictionary in res["steps"]:
		lbl_meld_val.text = "%s × %s" % [Pal.fmt(step["pts"]), Pal.fmt(step["mult"])]
		match step["src"]:
			"base":
				await _wait(0.25)
			"tile":
				var mv: TileView = minis[step["i"]]
				mv.bump()
				FX.popup(self, _local(mv.global_position) + Vector2(mv.size.x / 2.0, -8), step["text"], step["color"])
				await _wait(0.16)
			"charm":
				var cv: CharmView = charm_views[step["i"]]
				cv.pulse()
				FX.popup(self, _local(cv.global_position) + Vector2(CharmView.SIZE + 26, 18), step["text"], step["color"])
				await _wait(0.24)
			"mahjong":
				FX.banner(self, "MAHJONG!", Pal.GOLD)
				FX.shake(self, 5.0, 0.35)
				FX.popup(self, Vector2(400, 150), step["text"], Pal.GOLD, 32)
				await _wait(1.0)
	var total: int = res["total"]
	lbl_meld_val.text = "= %d" % total
	best_play = maxi(best_play, total)
	Run.best_play = maxi(Run.best_play, total)
	FX.popup(self, Vector2(320, 150), "+%d" % total, Pal.GOLD, 32)
	if total >= target / 2:
		FX.shake(self, 3.0)
	score += total
	var tw := create_tween()
	tw.tween_method(_set_shown_score, shown_score, float(score), 0.45)
	await _wait(0.55)


func _clear_mesa() -> void:
	await _wait(0.2)
	var slots: Array = meld_slots.duplicate()
	slots.append(pair_slot)
	for s: Control in slots:
		for c in s.get_children():
			if c is TileView:
				var tw := (c as TileView).create_tween()
				tw.tween_property(c, "modulate:a", 0.0, 0.25)
				tw.tween_callback(c.queue_free)
		s.get_child(0).visible = true
	mesa_melds.clear()
	mesa_pair.clear()
	_update_labels()
	await _wait(0.3)


# ------------------------------------------------------------------ Fim da rodada

func _has_valid_play() -> bool:
	return not suggest_play().is_empty()


func _check_end() -> void:
	if ended:
		return
	if score >= target:
		_win()
	elif plays_left <= 0:
		_lose("Suas jogadas acabaram.")
	else:
		_check_stuck()


func _check_stuck() -> void:
	if ended:
		return
	if not _has_valid_play() and (discards_left <= 0 or draw_pile.is_empty()):
		_lose("Nenhuma combinação possível.")


func _win() -> void:
	ended = true
	busy = true
	_update_preview()
	await _wait(0.5)
	var lines: Array = []
	lines.append(["Rodada vencida", 5 if Run.is_boss_round() else 3])
	if plays_left > 0:
		lines.append(["Jogadas restantes (%d)" % plays_left, plays_left])
	var interest := Run.interest()
	if interest > 0:
		lines.append(["Juros ($1 a cada $5)", interest])
	if mahjongs > 0:
		lines.append(["Mahjong x%d" % mahjongs, 5 * mahjongs])
	var total := 0
	for l: Array in lines:
		total += int(l[1])
	Run.money += total
	_update_labels()
	_show_result(true, lines, total)


func _lose(reason: String) -> void:
	ended = true
	busy = true
	_update_preview()
	await _wait(0.5)
	FX.shake(self, 6.0, 0.4)
	_show_result(false, [reason], 0)


func _show_result(won: bool, lines: Array, total: int) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.size = Vector2(640, 360)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var p := Pal.panel(Rect2(180, 60, 280, 230), "cream")
	dim.add_child(p)
	_lbl(p, "VITÓRIA!" if won else "A MURALHA DESABOU", Rect2(0, 8, 280, 34), 32, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 50.0
	var btn: Button
	if won:
		_lbl(p, "Pontos: %d / %d" % [score, target], Rect2(16, y, 248, 18), 16, Pal.INK, HORIZONTAL_ALIGNMENT_CENTER)
		y += 26
		for l: Array in lines:
			_lbl(p, l[0], Rect2(20, y, 180, 18), 16, Pal.INK)
			_lbl(p, "+$%d" % int(l[1]), Rect2(190, y, 70, 18), 16, Pal.WINE, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 18
		var sep := ColorRect.new()
		sep.color = Pal.WINE
		sep.position = Vector2(20, y + 3)
		sep.size = Vector2(240, 2)
		p.add_child(sep)
		_lbl(p, "Total", Rect2(20, y + 8, 180, 18), 16, Pal.INK)
		_lbl(p, "+$%d" % total, Rect2(190, y + 8, 70, 18), 16, Pal.WINE, HORIZONTAL_ALIGNMENT_RIGHT)
		btn = Pal.button("Ir à loja", Rect2(80, 188, 120, 28))
		btn.pressed.connect(func(): finished.emit(true))
	else:
		var info := "%s\n\nEstágio %d · Rodada %d/3\nPontos: %d / %d\nMelhor jogada: %d\nMahjongs na run: %d" % [
			lines[0], Run.stage, Run.round_in_stage, score, target, Run.best_play, Run.total_mahjongs]
		_lbl(p, info, Rect2(16, y, 248, 130), 16, Pal.INK, HORIZONTAL_ALIGNMENT_CENTER)
		btn = Pal.button("Nova partida", Rect2(80, 188, 120, 28))
		btn.pressed.connect(func(): finished.emit(false))
	p.add_child(btn)
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.6, 0.6)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ------------------------------------------------------------------ Util

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _local(global_pos: Vector2) -> Vector2:
	return get_global_transform().affine_inverse() * global_pos
