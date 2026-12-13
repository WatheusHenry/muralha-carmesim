extends Node
## Teste automático: valida regras e joga algumas rodadas sozinho.
## Rode com: godot --path . res://tests/smoke_test.tscn  (opcional: -- --shots=<pasta>)

var shots_dir := ""
var failures := 0


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		push_error("FALHOU: " + msg)
	else:
		print("ok  ", msg)


func t(s: int, r: int, e := MTile.Enh.NONE) -> MTile:
	return MTile.new(s, r, e)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	Run.new_run()
	var D := MTile.Suit.DOTS
	check(Melds.identify([t(D, 5), t(D, 5)]) == Melds.Type.PAIR, "par")
	check(Melds.identify([t(D, 3), t(D, 5), t(D, 4)]) == Melds.Type.CHOW, "sequência fora de ordem")
	check(Melds.identify([t(D, 3), t(MTile.Suit.BAMBOO, 4), t(D, 5)]) == Melds.Type.NONE, "sequência de naipes mistos é inválida")
	check(Melds.identify([t(MTile.Suit.WIND, 1), t(MTile.Suit.WIND, 2), t(MTile.Suit.WIND, 3)]) == Melds.Type.NONE, "ventos não formam sequência")
	check(Melds.identify([t(D, 9), t(D, 9), t(D, 9)]) == Melds.Type.PUNG, "trinca")
	check(Melds.identify([t(D, 9), t(D, 9), t(D, 9), t(D, 9)]) == Melds.Type.KONG, "quadra")
	check(Run.deck.size() == 136, "muralha padrão com 136 peças")

	var res := Scoring.compute([t(D, 5), t(D, 5), t(D, 5)], Melds.Type.PUNG, {}, false)
	check(res["total"] == (30 + 15) * 3, "trinca de 5 = 135 (foi %d)" % res["total"])
	Run.charms = ["punho_ferro", "lua_cheia"]
	res = Scoring.compute([t(D, 5), t(D, 5), t(D, 5, MTile.Enh.JADE)], Melds.Type.PUNG, {"mahjong": true}, false)
	# (30+15+30) pts; mult (3+3)*2*3 = 36
	check(res["total"] == 75 * 36, "amuletos + jade + mahjong (foi %d)" % res["total"])
	Run.new_run()

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(10)
	await _shot("01_title")
	main.start_run()
	var rounds_won := 0
	for r in 3:
		var rs: RoundScreen = main.screen
		await _until(func(): return not rs.busy)
		if r == 0:
			await _shot("02_round_start")
		var guard := 0
		while not rs.ended and guard < 30:
			guard += 1
			var play := rs.suggest_play()
			if play.is_empty():
				rs.select_tiles(rs.hand.slice(0, 3))
				rs._on_discard()
			else:
				rs.select_tiles(play)
				if r == 0 and guard == 1:
					await _frames(5)
					await _shot("03_selected")
				rs._on_play()
				if r == 0 and guard == 1:
					await _wait(0.9)
					await _shot("04_scoring")
			await _until(func(): return not rs.busy or rs.ended)
		await _wait(1.0)
		var won := rs.score >= rs.target
		print("rodada %d: %d / %d  (%s)" % [r + 1, rs.score, rs.target, "vitória" if won else "derrota"])
		if r == 0:
			await _shot("05_result")
		if not won:
			break
		rounds_won += 1
		rs.finished.emit(true)
		await _frames(5)
		var shop: ShopScreen = main.screen
		Run.money += 20
		shop._refresh()
		shop._buy_charm(0)
		shop._buy_scroll(0)
		await _frames(5)
		if r == 0:
			await _shot("06_shop")
		shop.done.emit()
		await _frames(5)
	print("rodadas vencidas pelo autoplay: %d" % rounds_won)
	if rounds_won == 0:
		Run.money = 25
		main.show_shop()
		await _frames(5)
		var shop2: ShopScreen = main.screen
		shop2._buy_charm(0)
		shop2._on_owned_clicked(shop2.owned_views[0])
		await _frames(5)
		await _shot("06_shop")
	main.show_rules()
	await _frames(5)
	await _shot("07_rules")
	print("FALHAS: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _until(cond: Callable, timeout := 15.0) -> void:
	var tt := 0.0
	while not cond.call() and tt < timeout:
		await get_tree().process_frame
		tt += get_process_delta_time()


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(shots_dir.path_join(name + ".png"))
