extends Node
## Cena raiz: monta fundo, camada de UI e filtro CRT; troca entre telas.

const SCREEN_SIZE := Vector2(640, 360)

const RULES := """OBJETIVO: alcance a META de pontos de cada rodada antes que suas jogadas acabem.

• Clique nas peças da mão para selecioná-las e JOGUE uma combinação:
   Par (2 iguais) · Sequência (3 seguidas do mesmo naipe)
   Trinca (3 iguais) · Quadra (4 iguais)
• Pontuação = Pontos × Multi. Cada peça soma seu número; Ventos e Dragões valem 10.
• DESCARTAR troca as peças selecionadas por novas da muralha.
• Forme 4 combinações + 1 par na mesa para um MAHJONG: x3 Multi e +$5!
• Entre rodadas, gaste $ na loja em Amuletos (efeitos permanentes) e Pergaminhos.
• A 3ª rodada de cada estágio tem um CHEFE com uma regra especial. Vença os 8 estágios!

Atalhos: Espaço jogar · X descartar · S ordenar · botão direito limpa a seleção"""

var ui_root: Control
var screen: Control


func _ready() -> void:
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_mat := ShaderMaterial.new()
	bg_mat.shader = load("res://shaders/background.gdshader")
	bg.material = bg_mat
	bg_layer.add_child(bg)

	var ui := CanvasLayer.new()
	add_child(ui)
	ui_root = Control.new()
	ui_root.theme = Pal.theme()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(ui_root)

	var crt_layer := CanvasLayer.new()
	crt_layer.layer = 100
	add_child(crt_layer)
	var crt := ColorRect.new()
	crt.set_anchors_preset(Control.PRESET_FULL_RECT)
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var crt_mat := ShaderMaterial.new()
	crt_mat.shader = load("res://shaders/crt.gdshader")
	crt.material = crt_mat
	crt_layer.add_child(crt)

	show_title()


func set_screen(c: Control) -> void:
	Tip.hide_tip()
	if screen and is_instance_valid(screen):
		screen.queue_free()
	screen = c
	c.position = Vector2.ZERO
	c.size = SCREEN_SIZE
	ui_root.add_child(c)


func show_title() -> void:
	var t := TitleScreen.new()
	t.start_pressed.connect(start_run)
	t.rules_pressed.connect(show_rules)
	set_screen(t)


func start_run() -> void:
	Run.new_run()
	start_round()


func start_round() -> void:
	var r := RoundScreen.new()
	r.finished.connect(_on_round_finished)
	r.rules_requested.connect(show_rules)
	set_screen(r)


func _on_round_finished(won: bool) -> void:
	if not won:
		show_title()
		return
	if Run.advance():
		show_victory()
	else:
		show_shop()


func show_shop() -> void:
	var s := ShopScreen.new()
	s.done.connect(start_round)
	set_screen(s)


func show_victory() -> void:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_screen(c)
	var p := Pal.panel(Rect2(150, 60, 340, 220), "cream")
	c.add_child(p)
	p.add_child(Pal.place(Pal.label("VOCÊ VENCEU!", 48, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER), Rect2(0, 14, 340, 50)))
	var stats := "A Muralha Carmesim caiu diante de você.\n\nMahjongs: %d\nMelhor jogada: %d\nDinheiro final: $%d" % [Run.total_mahjongs, Run.best_play, Run.money]
	var l := Pal.label(stats, 16, Pal.INK, HORIZONTAL_ALIGNMENT_CENTER)
	p.add_child(Pal.place(l, Rect2(10, 70, 320, 100)))
	var b := Pal.button("Voltar ao início", Rect2(95, 178, 150, 30))
	b.pressed.connect(show_title)
	p.add_child(b)
	FX.banner(c, "MAHJONG!", Pal.GOLD, 64)


func show_rules() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.position = Vector2.ZERO
	dim.size = SCREEN_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_root.add_child(dim)
	var p := Pal.panel(Rect2(60, 20, 520, 320), "cream")
	dim.add_child(p)
	p.add_child(Pal.place(Pal.label("COMO JOGAR", 32, Pal.WINE, HORIZONTAL_ALIGNMENT_CENTER), Rect2(0, 6, 520, 32)))
	var body := Pal.label(RULES, 16, Pal.INK)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(Pal.place(body, Rect2(16, 40, 488, 240)))
	var b := Pal.button("Entendi", Rect2(210, 284, 100, 26))
	b.pressed.connect(dim.queue_free)
	p.add_child(b)
