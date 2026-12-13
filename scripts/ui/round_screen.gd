class_name RoundScreen
extends Control
## Uma rodada: selecione até 5 peças, jogue a melhor mão, descarte, bata a meta.

signal finished(won: bool)
signal menu_requested

const MAX_SELECT := 5

var table: Table3D
var hud: Hud
var tutorial: Tutorial
var coach: Coach

var draw_pile: Array = []
var hand: Array = []
var views := {}
var selected_uids: Array = []
var score := 0
var target := 0
var hands_left := 0
var discards_left := 0
var hand_size := 8
var busy := true
var ended := false
var sort_by_rank := false
var won_hands := 0

var btn_play: Button
var btn_discard: Button
var btn_suit: Button
var btn_rank: Button
var lbl_msg: Label
var _msg_tw: Tween


func setup(t: Table3D, h: Hud) -> RoundScreen:
	table = t
	hud = h
	return self


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Run.start_round()
	target = Run.target_score()
	hand_size = Run.hand_size()
	hands_left = Run.hands()
	discards_left = Run.discards()
	draw_pile = Run.deck.duplicate()
	draw_pile.shuffle()
	if Run.tutorial:
		tutorial = Tutorial.new(self)
		add_child(tutorial)
		draw_pile = tutorial.arrange(draw_pile)
	_build_ui()
	var color := Pal.RED if Run.is_boss_round() else (Pal.BLUE if Run.round_in_stage == 1 else Pal.ORANGE)
	hud.set_blind(Run.round_name(), target, Run.round_reward(), color)
	hud.set_score(0, false)
	hud.clear_hand()
	hud.refresh()
	_update_counts()
	table.set_deck_count(draw_pile.size())
	await _wait(0.3)
	if Run.boss_id != "":
		FX.banner(self, Run.round_name(), Pal.RED, Pal.F_HUGE, 110, 0.9)
		FX.popup(self, Vector2(398, 170), Run.boss_desc(Run.boss_id), Pal.TEXT, Pal.F_MED)
		await _wait(1.1)
	await _refill_hand()
	if tutorial:
		tutorial.start()
	else:
		_progress_tips()
	busy = false
	_update_preview()


func _build_ui() -> void:
	btn_play = Pal.button("Jogar Mão", Rect2(234, 322, 104, 32), Pal.BLUE, Pal.F_MED)
	btn_play.pressed.connect(_on_play)
	add_child(btn_play)
	Pal.add_label(self, "Ordenar por", Rect2(342, 316, 112, 12), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	btn_suit = Pal.button("Naipe", Rect2(342, 330, 55, 24), Pal.ORANGE, Pal.F_BODY)
	btn_suit.pressed.connect(_on_sort.bind(false))
	add_child(btn_suit)
	btn_rank = Pal.button("Número", Rect2(399, 330, 55, 24), Pal.ORANGE, Pal.F_BODY)
	btn_rank.pressed.connect(_on_sort.bind(true))
	add_child(btn_rank)
	btn_discard = Pal.button("Descartar", Rect2(458, 322, 104, 32), Pal.RED, Pal.F_MED)
	btn_discard.pressed.connect(_on_discard)
	add_child(btn_discard)
	lbl_msg = Pal.add_label(self, "", Rect2(160, 296, 476, 18), Pal.F_MED, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, 4)
	if Run.boss_id != "":
		var bp := Pal.panel(Rect2(436, 50, 200, 34), Color(Pal.RED.darkened(0.55), 0.95), Pal.RED)
		add_child(bp)
		Pal.add_label(bp, Run.boss_desc(Run.boss_id), Rect2(6, 2, 188, 30), Pal.F_BODY, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, true)


## Dicas que aparecem uma única vez, conforme o jogador avança.
func _progress_tips() -> void:
	var tip := ""
	var key := ""
	if Run.boss_id != "" and not Save.flag("tip_boss"):
		key = "tip_boss"
		tip = "Cuidado! A 3ª rodada de cada estágio é um CHEFE, com uma regra especial. Ela aparece no canto da mesa."
	elif Run.stage == 2 and not Save.flag("tip_stage2"):
		key = "tip_stage2"
		tip = "Estágio 2! As metas sobem, mas a loja agora vende Amuletos Incomuns e Pergaminhos que encantam peças."
	elif Run.stage == 4 and not Save.flag("tip_stage4"):
		key = "tip_stage4"
		tip = "Estágio 4: Amuletos Raros liberados! Combine efeitos x Multi para alcançar números enormes."
	if tip == "":
		return
	coach = Coach.new()
	add_child(coach)
	coach.say(tip, "Entendi")
	coach.continued.connect(func():
		Save.set_flag(key)
		coach.hide_coach())


func on_tutorial_finished() -> void:
	_update_preview()


# ------------------------------------------------------------------ mão

func _selected_tiles() -> Array:
	return hand.filter(func(t: MTile): return selected_uids.has(t.uid))


func _cmp(a: MTile, b: MTile) -> bool:
	var va := a.sort_value(sort_by_rank)
	var vb := b.sort_value(sort_by_rank)
	return va < vb if va != vb else a.uid < b.uid


func _layout_hand(skip := {}) -> void:
	var n := hand.size()
	for i in n:
		var t: MTile = hand[i]
		if skip.has(t.uid):
			continue
		var v: Tile3D = views[t.uid]
		v.target_pos = table.hand_slot(i, n)
		v.target_rot = table.hand_rot()


func _refill_hand() -> void:
	var pending := {}
	var fresh: Array = []
	while hand.size() < hand_size and not draw_pile.is_empty():
		var t: MTile = draw_pile.pop_back()
		hand.append(t)
		var v := table.spawn_tile(t)
		v.target_pos = v.position
		v.target_rot = v.rotation
		v.clicked.connect(_on_tile_clicked)
		views[t.uid] = v
		pending[t.uid] = true
		fresh.append(t)
	hand.sort_custom(_cmp)
	table.set_deck_count(draw_pile.size())
	hud.set_deck(draw_pile.size(), Run.deck.size())
	_layout_hand(pending)
	for t: MTile in hand:
		if pending.has(t.uid):
			pending.erase(t.uid)
			_layout_hand(pending)
			Sfx.play("draw", randf_range(0.9, 1.2))
			await _wait(0.06)
	if tutorial:
		tutorial.on_hand_changed()
	await _wait(0.15)


func _clear_selection() -> void:
	for uid in selected_uids:
		if views.has(uid):
			(views[uid] as Tile3D).selected = false
	selected_uids.clear()
	_update_preview()


func select_tiles(tiles: Array) -> void:
	_clear_selection()
	for t: MTile in tiles:
		selected_uids.append(t.uid)
		(views[t.uid] as Tile3D).selected = true
	_update_preview()


func _on_tile_clicked(v: Tile3D) -> void:
	if busy or ended or (tutorial and not tutorial.can_select()):
		return
	var uid := v.tile.uid
	if selected_uids.has(uid):
		selected_uids.erase(uid)
		v.selected = false
		Sfx.play("deselect")
	elif selected_uids.size() < MAX_SELECT:
		selected_uids.append(uid)
		v.selected = true
		Sfx.play("select", 1.0 + selected_uids.size() * 0.06)
	else:
		_flash("Máximo de %d peças" % MAX_SELECT)
		Sfx.play("error")
	_update_preview()
	if tutorial:
		tutorial.on_selection(_selected_tiles())
		_update_preview()


func _update_preview() -> void:
	var tiles := _selected_tiles()
	if tiles.is_empty():
		hud.clear_hand()
	else:
		var ev := Hands.evaluate(tiles)
		var b := Hands.base(ev["id"])
		hud.set_hand(ev["id"], b.x, b.y)
		var scoring: Array = ev["scoring"]
		for t: MTile in tiles:
			(views[t.uid] as Tile3D).lift = 0.24 if scoring.has(t) else 0.13
	var locked := busy or ended
	btn_play.disabled = locked or tiles.is_empty() or hands_left <= 0 or (tutorial != null and not tutorial.allow("play", tiles))
	btn_discard.disabled = locked or tiles.is_empty() or discards_left <= 0 or (tutorial != null and not tutorial.allow("discard", tiles))
	btn_suit.disabled = locked
	btn_rank.disabled = locked


func _update_counts() -> void:
	hud.set_counts(hands_left, discards_left)


func _flash(msg: String) -> void:
	lbl_msg.text = msg
	lbl_msg.modulate.a = 1.0
	if _msg_tw and _msg_tw.is_valid():
		_msg_tw.kill()
	_msg_tw = create_tween()
	_msg_tw.tween_interval(1.4)
	_msg_tw.tween_property(lbl_msg, "modulate:a", 0.0, 0.4)


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT and not busy:
		_clear_selection()
		return
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_SPACE, KEY_ENTER:
			_on_play()
		KEY_X, KEY_D:
			_on_discard()


func _on_sort(by_rank: bool) -> void:
	if busy or ended:
		return
	sort_by_rank = by_rank
	hand.sort_custom(_cmp)
	_layout_hand()


## Sugere uma boa jogada (usada pelo teste automático).
func suggest_play() -> Array:
	var best: Array = []
	var best_v := -1.0
	var n := hand.size()
	for mask in range(1, 1 << n):
		var c := 0
		for i in n:
			if mask & (1 << i):
				c += 1
		if c > MAX_SELECT:
			continue
		var tiles: Array = []
		for i in n:
			if mask & (1 << i):
				tiles.append(hand[i])
		if Run.boss_id == "glutao" and tiles.size() != 5:
			continue
		var ev := Hands.evaluate(tiles)
		if (ev["scoring"] as Array).size() != tiles.size() and ev["id"] != "solta":
			continue
		var r := Scoring.compute(tiles, ev, {"played": tiles.size(), "discards_left": discards_left}, false)
		if float(r["total"]) > best_v:
			best_v = r["total"]
			best = tiles
	return best


# ------------------------------------------------------------------ ações

func _play_error(tiles: Array) -> String:
	if tiles.is_empty():
		return "Selecione peças"
	if hands_left <= 0:
		return "Sem mãos restantes"
	if Run.boss_id == "glutao" and tiles.size() != 5:
		return "O Glutão exige 5 peças!"
	return ""


func _on_play() -> void:
	if busy or ended:
		return
	var tiles := _selected_tiles()
	var err := _play_error(tiles)
	if err != "":
		_flash(err)
		Sfx.play("error")
		return
	if tutorial and not tutorial.allow("play", tiles):
		return
	busy = true
	hands_left -= 1
	selected_uids.clear()
	_update_counts()
	var ev := Hands.evaluate(tiles)
	var hid: String = ev["id"]
	Run.hands_played[hid] = int(Run.hands_played.get(hid, 0)) + 1

	var played: Array = []
	for t: MTile in tiles:
		hand.erase(t)
		var v: Tile3D = views[t.uid]
		views.erase(t.uid)
		v.selected = false
		v.interactive = false
		v.hinted = false
		played.append(v)
	_layout_hand()
	_update_preview()
	for i in played.size():
		var v: Tile3D = played[i]
		v.target_pos = table.play_slot(i, played.size())
		v.target_rot = Vector3(-0.2, 0, 0)
		Sfx.play("play", 1.0 + i * 0.08)
		await _wait(0.07)
	await _wait(0.3)
	var scoring: Array = ev["scoring"]
	for i in tiles.size():
		if not scoring.has(tiles[i]):
			(played[i] as Tile3D).dimmed = true

	var ctx := {"is_last": hands_left == 0, "discards_left": discards_left, "played": tiles.size()}
	var res := Scoring.compute(tiles, ev, ctx, true)
	await _animate(res, played)
	if int(res["money"]) > 0:
		Run.money += int(res["money"])
		hud.refresh()
	if Save.discover(hid):
		Sfx.play("discover")
		FX.banner(self, "Nova mão: %s!" % Hands.hand_name(hid), Pal.GOLD, Pal.F_BIG, 90, 0.9)
		hud.flash_book()
		await _wait(1.0)
	await _wait(0.25)
	for v: Tile3D in played:
		v.speed = 7.0
		v.target_pos = Table3D.OFFSCREEN + Vector3(0, randf() * 0.4, randf())
		v.target_rot = Vector3(randf(), randf(), randf())
		get_tree().create_timer(1.0).timeout.connect(v.queue_free)
	hud.clear_hand()
	await _wait(0.2)
	if tutorial:
		tutorial.on_played()
	if score < target:
		await _refill_hand()
	busy = false
	_update_preview()
	_check_end()


func _animate(res: Dictionary, played: Array) -> void:
	var steps: Array = res["steps"]
	var first: Dictionary = steps[0]
	hud.set_hand(res["id"], first["pts"], first["mult"])
	await _wait(0.3)
	var chips := 0
	for step: Dictionary in steps:
		var src: String = step["src"]
		if src == "base":
			continue
		var kind: String = step.get("kind", "pts")
		if src == "charm":
			var card: CharmCard = hud.charm_cards[step["charm"]]
			card.pulse_card()
			FX.popup(self, card.position + Vector2(22, 70), step["text"], step["color"])
		else:
			var v: Tile3D = played[step["i"]]
			v.pop()
			FX.popup(self, table.screen_pos(v.global_position + Vector3(0, 0.55, 0)), step["text"], step["color"])
			if src == "tile_charm":
				(hud.charm_cards[step["charm"]] as CharmCard).pulse_card()
		match kind:
			"pts":
				hud.set_pts(step["pts"])
				chips += 1
				Sfx.play("chip", 1.0 + chips * 0.07)
			"mult":
				hud.set_mult(step["mult"])
				Sfx.play("xmult" if "x" in String(step["text"]).substr(0, 1) else "mult")
			"money":
				Sfx.play("coin")
		await _wait(0.2 if src == "charm" else 0.16)
	var total: int = res["total"]
	hud.show_total(total)
	Sfx.play("score")
	Run.best_hand = maxi(Run.best_hand, total)
	score += total
	hud.set_score(score)
	if total >= target / 2:
		FX.shake(self, 3.0)
		FX.shake(hud, 3.0)
	await _wait(0.7)


func _on_discard() -> void:
	if busy or ended or discards_left <= 0:
		return
	var tiles := _selected_tiles()
	if tiles.is_empty():
		return
	if tutorial and not tutorial.allow("discard", tiles):
		return
	busy = true
	discards_left -= 1
	_update_counts()
	for t: MTile in tiles:
		hand.erase(t)
		var v: Tile3D = views[t.uid]
		views.erase(t.uid)
		v.interactive = false
		v.selected = false
		v.speed = 8.0
		v.target_pos = Table3D.OFFSCREEN + Vector3(0, -0.6, 1.5)
		v.target_rot = Vector3(0, 0, 1.2)
		get_tree().create_timer(0.9).timeout.connect(v.queue_free)
		Sfx.play("draw", 0.7)
	selected_uids.clear()
	_update_preview()
	await _wait(0.25)
	if tutorial:
		tutorial.on_discarded()
	await _refill_hand()
	busy = false
	_update_preview()


# ------------------------------------------------------------------ fim

func _check_end() -> void:
	if ended:
		return
	if score >= target:
		_win()
	elif hands_left <= 0 or hand.is_empty():
		_lose()


func _clear_table() -> void:
	for v: Tile3D in views.values():
		v.interactive = false
		v.speed = 6.0
		v.target_pos = Table3D.DECK_POS + Vector3(0, 0.5, 0)
		v.target_rot = Vector3(-PI / 2.0, 0, PI)
		get_tree().create_timer(0.8).timeout.connect(v.queue_free)
	views.clear()
	hand.clear()


func _win() -> void:
	ended = true
	busy = true
	_update_preview()
	Sfx.play("win")
	FX.banner(self, "Meta batida!", Pal.GOLD, Pal.F_HUGE, 110, 0.6)
	await _wait(0.9)
	_clear_table()
	var lines: Array = [["Rodada vencida", Run.round_reward()]]
	if hands_left > 0:
		lines.append(["Mãos restantes (%d)" % hands_left, hands_left])
	var interest := Run.interest()
	if interest > 0:
		lines.append(["Juros ($1 a cada $5)", interest])
	if Run.has_charm("porquinho"):
		lines.append(["Porquinho", 2])
	var total := 0
	for l: Array in lines:
		total += int(l[1])
	Run.money += total
	hud.refresh()
	_result_panel(true, lines, total)


func _lose() -> void:
	ended = true
	busy = true
	_update_preview()
	Sfx.play("lose")
	FX.shake(self, 6.0, 0.4)
	await _wait(0.6)
	_clear_table()
	Save.submit_best("hand", Run.best_hand)
	Save.submit_best("stage", Run.stage)
	_result_panel(false, [], 0)


func _result_panel(won: bool, lines: Array, total: int) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.position = Vector2(154, 0)
	dim.size = Vector2(486, 360)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var p := Pal.panel(Rect2(250 - 154, 86, 296, 210), Pal.PANEL, Pal.GOLD if won else Pal.RED)
	dim.add_child(p)
	Pal.add_label(p, "VITÓRIA!" if won else "FIM DE JOGO", Rect2(0, 6, 296, 40), Pal.F_HUGE, Pal.GOLD if won else Pal.RED, HORIZONTAL_ALIGNMENT_CENTER, false, 6)
	var y := 52.0
	var btn: Button
	if won:
		Pal.add_label(p, "Pontuação: %s / %s" % [Pal.fmt(score), Pal.fmt(target)], Rect2(0, y, 296, 18), Pal.F_BODY, Pal.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		y += 22
		for l: Array in lines:
			Pal.add_label(p, l[0], Rect2(24, y, 180, 18), Pal.F_MED)
			Pal.add_label(p, "+$%d" % int(l[1]), Rect2(200, y, 72, 18), Pal.F_MED, Pal.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 20
		var sep := ColorRect.new()
		sep.color = Pal.EDGE
		sep.position = Vector2(24, y + 2)
		sep.size = Vector2(248, 2)
		p.add_child(sep)
		Pal.add_label(p, "Total", Rect2(24, y + 6, 180, 20), Pal.F_MED)
		Pal.add_label(p, "+$%d" % total, Rect2(180, y + 4, 92, 24), Pal.F_BIG, Pal.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, false, 4)
		btn = Pal.button("Ir à loja", Rect2(88, 170, 120, 30), Pal.BLUE)
		btn.pressed.connect(func(): finished.emit(true))
		p.add_child(btn)
	else:
		var info := "A muralha caiu no Estágio %d, %s.\n\nPontuação: %s / %s\nMelhor mão: %s\nRecorde de estágio: %d" % [
			Run.stage, Run.round_name(), Pal.fmt(score), Pal.fmt(target), Pal.fmt(Run.best_hand), Save.best("stage")]
		Pal.add_label(p, info, Rect2(16, y, 264, 110), Pal.F_BODY, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, true)
		btn = Pal.button("Nova partida", Rect2(30, 170, 116, 30), Pal.BLUE)
		btn.pressed.connect(func(): finished.emit(false))
		p.add_child(btn)
		var menu := Pal.button("Menu", Rect2(150, 170, 116, 30), Pal.PANEL_L)
		menu.pressed.connect(func(): menu_requested.emit())
		p.add_child(menu)
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.6, 0.6)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
