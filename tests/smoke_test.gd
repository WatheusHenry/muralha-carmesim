extends Node
## Teste automático: valida as regras, joga o tutorial como um jogador e mais algumas rodadas.
## godot --path . res://tests/smoke_test.tscn            (headless funciona)
## godot --path . res://tests/smoke_test.tscn -- --shots=/pasta   (salva capturas)

var shots_dir := ""
var failures := 0
var main: Node


func check(cond: bool, msg: String) -> void:
	if cond:
		print("ok  ", msg)
	else:
		failures += 1
		push_error("FALHOU: " + msg)


func T(s: int, r: int, e := MTile.Enh.NONE) -> MTile:
	return MTile.new(s, r, e)


func ev_id(tiles: Array) -> String:
	return Hands.evaluate(tiles)["id"]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
	Save.use_path("user://teste_automatico.cfg")
	Save.wipe()
	Run.new_run()
	_rules()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(20)
	await _shot("01_titulo")
	await _tutorial()
	await _more_rounds()
	main.show_book()
	await _frames(5)
	await _shot("09_livro")
	print("FALHAS: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func _rules() -> void:
	var D := 0
	var B := 1
	var K := 2
	check(ev_id([T(D, 5), T(D, 5)]) == "par", "par")
	check(ev_id([T(D, 5), T(D, 5), T(B, 9)]) == "par", "par com peça sobrando")
	check(Hands.evaluate([T(D, 5), T(D, 5), T(B, 9)])["scoring"].size() == 2, "peça sobrando não pontua")
	check(ev_id([T(D, 3), T(D, 3), T(B, 8), T(B, 8)]) == "dois_pares", "dois pares")
	check(ev_id([T(B, 4), T(B, 2), T(B, 3)]) == "sequencia", "sequência fora de ordem")
	check(ev_id([T(B, 4), T(D, 2), T(B, 3)]) == "solta", "naipes misturados não formam sequência")
	check(ev_id([T(K, 7), T(K, 7), T(K, 7)]) == "trinca", "trinca")
	check(ev_id([T(D, 4), T(D, 5), T(D, 6), T(K, 9), T(K, 9)]) == "mao_pronta", "mão pronta")
	check(ev_id([T(B, 6), T(B, 6), T(B, 6), T(D, 2), T(D, 2)]) == "casa_cheia", "casa cheia")
	check(ev_id([T(K, 3), T(K, 7), T(K, 5), T(K, 4), T(K, 6)]) == "escada", "escada")
	check(ev_id([T(D, 8), T(D, 8), T(D, 8), T(D, 8), T(B, 1)]) == "quadra", "quadra")
	check(ev_id([T(D, 1), T(B, 9), T(K, 4)]) == "solta", "peça solta")
	check(Run.deck.size() == 108, "muralha com 108 peças")
	var tiles := [T(K, 7), T(K, 7), T(K, 7)]
	var r := Scoring.compute(tiles, Hands.evaluate(tiles), {}, false)
	check(r["total"] == (35 + 21) * 3, "trinca de 7 = 168 (foi %d)" % r["total"])
	Run.charms = ["gato", "trio", "pincel"]
	tiles = [T(K, 7), T(K, 7), T(K, 7, MTile.Enh.JADE)]
	r = Scoring.compute(tiles, Hands.evaluate(tiles), {}, false)
	# pontos 35+21 = 56; multi 3 +4 (jade) +9 (pincel x3) +4 (gato) +12 (trio) = 32
	check(r["total"] == 56 * 32, "amuletos + jade (foi %d)" % r["total"])
	Run.new_run()


func _rs() -> RoundScreen:
	return main.screen as RoundScreen


func _click_keys(rs: RoundScreen, keys: Array) -> void:
	var used := {}
	for k: int in keys:
		for t: MTile in rs.hand:
			if t.key() == k and not used.has(t.uid):
				used[t.uid] = true
				rs._on_tile_clicked(rs.views[t.uid])
				break
	await _frames(2)


func _continue(rs: RoundScreen) -> void:
	await _wait(0.3)
	rs.tutorial.coach.continued.emit()
	await _frames(2)


func _tutorial() -> void:
	main.start_run(true)
	await _wait(0.2)
	var rs := _rs()
	await _until(func(): return not rs.busy)
	check(rs.tutorial != null, "tutorial ativo na primeira partida")
	await _wait(0.6)
	await _shot("02_tutorial_inicio")
	await _continue(rs)
	await _continue(rs)
	check(rs.tutorial.wait() == "select", "tutorial pede para selecionar o par")
	rs._on_play()   # bloqueado: nada selecionado
	check(rs.hands_left == 4, "não deixa jogar antes da hora")
	await _click_keys(rs, [5, 5])
	check(rs.tutorial.wait() == "play", "seleção certa avança o tutorial")
	await _wait(0.4)
	await _shot("03_tutorial_par")
	rs._on_play()
	await _wait(1.0)
	await _shot("04_pontuando")
	await _until(func(): return not rs.busy)
	await _continue(rs)
	await _click_keys(rs, [12, 13, 14])
	rs._on_play()
	await _until(func(): return not rs.busy)
	await _click_keys(rs, [1, 21])
	check(rs.tutorial.wait() == "discard", "tutorial pede descarte")
	rs._on_discard()
	await _until(func(): return not rs.busy)
	check(rs.tutorial.wait() == "continue", "depois do descarte vem a Casa Cheia")
	var best := rs.suggest_play()
	check(Hands.evaluate(best)["id"] == "casa_cheia", "a muralha arrumada entrega uma Casa Cheia")
	await _continue(rs)
	await _continue(rs)
	check(Save.flag("tutorial_done"), "tutorial marcado como concluído")
	rs.select_tiles(best)
	await _wait(0.4)
	await _shot("05_casa_cheia")
	rs._on_play()
	await _until(func(): return rs.ended)
	await _wait(1.6)
	await _shot("06_vitoria")
	check(rs.score >= rs.target, "tutorial vencido (%d/%d)" % [rs.score, rs.target])
	check(Save.discovered("casa_cheia"), "Casa Cheia descoberta")
	rs.finished.emit(true)
	await _wait(0.5)
	var shop := main.screen as ShopScreen
	check(shop != null, "loja aberta")
	await _shot("07_loja")
	shop._buy_charm(0)
	await _frames(5)
	check(Run.charms.size() == 1, "comprou um amuleto")


func _more_rounds() -> void:
	(main.screen as ShopScreen).done.emit()
	for r in 3:
		await _wait(0.2)
		var rs := _rs()
		await _until(func(): return not rs.busy)
		var guard := 0
		while not rs.ended and guard < 20:
			guard += 1
			var play := rs.suggest_play()
			var ev := Hands.evaluate(play)
			if rs.discards_left > 0 and ev["id"] in ["solta", "par"] and rs.hands_left > 1:
				var keep := play
				rs.select_tiles(rs.hand.filter(func(t): return not keep.has(t)).slice(0, 5))
				rs._on_discard()
			else:
				rs.select_tiles(play)
				if r == 0 and guard == 1:
					await _wait(0.3)
					await _shot("08_rodada2")
				rs._on_play()
			await _until(func(): return not rs.busy or rs.ended)
		await _wait(1.2)
		print("rodada %d/%d: %d / %d" % [Run.stage, Run.round_in_stage, rs.score, rs.target])
		if rs.score < rs.target:
			print("autoplay perdeu (aceitável)")
			return
		rs.finished.emit(true)
		await _wait(0.3)
		var shop := main.screen as ShopScreen
		if shop == null:
			return
		shop.done.emit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _until(cond: Callable, timeout := 20.0) -> void:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < timeout * 1000.0:
		await get_tree().process_frame


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots_dir.path_join(name + ".png"))
