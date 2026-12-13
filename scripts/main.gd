extends Node
## Cena raiz. O mundo 3D é renderizado em 640x360 (pixel art) num SubViewport;
## a interface é desenhada na resolução real da janela (texto nítido).

const SCREEN := Vector2(640, 360)

const RULES := """OBJETIVO: faça pontos suficientes para bater a META de cada rodada antes que suas Mãos acabem.

• Selecione até 5 peças e aperte JOGAR MÃO. O jogo reconhece a melhor combinação e só as peças dela pontuam.
• Pontuação = Pontos (azul) × Multi (vermelho). Cada peça que pontua soma o seu número aos Pontos.
• DESCARTAR troca as peças selecionadas por novas da muralha.
• Mãos, da mais fraca à mais forte: Peça Solta, Par, Dois Pares, Sequência, Trinca, Mão Pronta, Casa Cheia, Escada e Quadra. Veja o Livro de Mãos.
• Entre as rodadas, use o seu $ na loja: Amuletos mudam a pontuação para sempre, Manuais sobem o nível das mãos.
• Cada estágio tem 3 rodadas; a 3ª é um CHEFE com regra especial. Vença os 8 estágios!

Atalhos: Espaço joga · X descarta · botão direito limpa a seleção."""

var table: Table3D
var ui_root: Control
var hud: Hud
var screen: Control


func _ready() -> void:
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.size = SCREEN
	svc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(svc)
	var vp := SubViewport.new()
	vp.size = Vector2i(SCREEN)
	vp.physics_object_picking = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.audio_listener_enable_3d = false
	svc.add_child(vp)
	table = Table3D.new()
	vp.add_child(table)

	var ui := CanvasLayer.new()
	ui.layer = 1
	add_child(ui)
	ui_root = Control.new()
	ui_root.theme = Pal.theme()
	ui_root.size = SCREEN
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(ui_root)
	hud = Hud.new()
	hud.book_pressed.connect(show_book)
	hud.rules_pressed.connect(show_rules)
	ui_root.add_child(hud)

	var crt_layer := CanvasLayer.new()
	crt_layer.layer = 100
	add_child(crt_layer)
	var crt := ColorRect.new()
	crt.size = SCREEN
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/crt.gdshader")
	crt.material = m
	crt_layer.add_child(crt)

	show_title()


func set_screen(c: Control) -> void:
	Tip.hide_tip()
	if screen and is_instance_valid(screen):
		screen.queue_free()
	screen = c
	c.size = SCREEN
	ui_root.add_child(c)
	ui_root.move_child(c, 0)
	ui_root.move_child(hud, 0)


func show_title() -> void:
	hud.visible = false
	var t := TitleScreen.new().setup(table)
	t.play_pressed.connect(func(): start_run(not Save.flag("tutorial_done")))
	t.tutorial_pressed.connect(func(): start_run(true))
	set_screen(t)


func start_run(with_tutorial := false) -> void:
	Run.new_run(with_tutorial)
	hud.visible = true
	start_round()


func start_round() -> void:
	var r := RoundScreen.new().setup(table, hud)
	r.finished.connect(_on_round_finished)
	r.menu_requested.connect(show_title)
	set_screen(r)


func _on_round_finished(won: bool) -> void:
	if not won:
		start_run(false)
		return
	if Run.advance():
		show_victory()
	else:
		show_shop()


func show_shop() -> void:
	var s := ShopScreen.new().setup(hud)
	s.done.connect(start_round)
	set_screen(s)


func show_victory() -> void:
	Save.submit_best("stage", Run.MAX_STAGE + 1)
	Save.submit_best("hand", Run.best_hand)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_screen(c)
	var p := Pal.panel(Rect2(200, 70, 380, 220), Pal.PANEL, Pal.GOLD)
	c.add_child(p)
	Pal.add_label(p, "VOCÊ VENCEU!", Rect2(0, 10, 380, 44), Pal.F_HUGE, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, 6)
	var txt := "A Muralha Carmesim caiu diante de você!\n\nMelhor mão: %s\nDinheiro final: $%d" % [Pal.fmt(Run.best_hand), Run.money]
	Pal.add_label(p, txt, Rect2(20, 60, 340, 100), Pal.F_MED, Pal.TEXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var b := Pal.button("Voltar ao início", Rect2(110, 170, 160, 32), Pal.BLUE)
	b.pressed.connect(show_title)
	p.add_child(b)
	Sfx.play("win")


func show_book() -> void:
	ui_root.add_child(HandBook.new())


func show_rules() -> void:
	var o := Control.new()
	o.size = SCREEN
	ui_root.add_child(o)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.size = SCREEN
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	o.add_child(dim)
	var p := Pal.panel(Rect2(70, 16, 500, 328), Pal.PANEL, Pal.BLUE)
	o.add_child(p)
	Pal.add_label(p, "COMO JOGAR", Rect2(0, 4, 500, 32), Pal.F_BIG, Pal.BLUE, HORIZONTAL_ALIGNMENT_CENTER, false, 4)
	Pal.add_label(p, RULES, Rect2(16, 38, 468, 250), Pal.F_BODY, Pal.TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	var b := Pal.button("Entendi", Rect2(200, 294, 100, 24), Pal.BLUE)
	b.pressed.connect(o.queue_free)
	p.add_child(b)
