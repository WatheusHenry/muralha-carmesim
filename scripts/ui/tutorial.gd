class_name Tutorial
extends Node
## Tutorial guiado da primeira rodada: a muralha é "arrumada" para ensinar
## Par → Sequência → Descarte → Casa Cheia. O jogador só avança fazendo.

# Ordem de compra (naipe*10 + número): Círculos 0x, Bambus 1x, Caracteres 2x.
const DRAWS := [1, 5, 5, 12, 13, 14, 27, 29, 16, 21, 27, 8, 19, 27, 29]

const STEPS := [
	{"text": "Olá! Eu sou o Mestre Bigode. Vou te ensinar a jogar em poucos passos.", "wait": "continue"},
	{"text": "Estas são as suas peças. Cada uma tem um NAIPE (Círculos, Bambus ou Caracteres) e um NÚMERO de 1 a 9.", "wait": "continue"},
	{"text": "Vamos formar um PAR: clique nas duas peças 5 de Círculos (as que estão piscando).", "wait": "select", "keys": [5, 5]},
	{"text": "Isso! À esquerda aparece a mão: PAR vale 10 Pontos × 2 Multi. Agora aperte JOGAR MÃO.", "wait": "play"},
	{"text": "Cada peça que pontua soma o seu número aos Pontos (azul). No fim, Pontos × Multi (vermelho) vira a sua pontuação!", "wait": "continue"},
	{"text": "Agora uma SEQUÊNCIA: 3 números seguidos do mesmo naipe. Selecione 2, 3 e 4 de Bambus.", "wait": "select", "keys": [12, 13, 14]},
	{"text": "Sequência vale 30 × 3, bem mais que um Par! Jogue a mão.", "wait": "play"},
	{"text": "Peças soltas atrapalham. Selecione o 1 de Círculos e o 1 de Caracteres...", "wait": "select", "keys": [1, 21]},
	{"text": "...e aperte DESCARTAR. Você recebe peças novas, mas os descartes por rodada são poucos.", "wait": "discard"},
	{"text": "Olha só: três 7 e dois 9! Isso é uma CASA CHEIA (Trinca + Par), uma das melhores mãos. Dá para jogar até 5 peças.", "wait": "continue"},
	{"text": "Agora é com você: bata a META antes de acabarem as suas Mãos. As mãos que você descobrir ficam no Livro de Mãos!", "wait": "free"},
]

var round: RoundScreen
var coach: Coach
var step := -1


func _init(r: RoundScreen) -> void:
	round = r


func _ready() -> void:
	coach = Coach.new()
	round.add_child(coach)
	coach.continued.connect(_on_continue)


## Coloca as peças do roteiro no topo da muralha.
func arrange(pile: Array) -> Array:
	var top: Array = []
	for k: int in DRAWS:
		for i in pile.size():
			if (pile[i] as MTile).key() == k:
				top.append(pile[i])
				pile.remove_at(i)
				break
	top.reverse()
	pile.append_array(top)
	return pile


func start() -> void:
	_go(0)


func current() -> Dictionary:
	return STEPS[step] if step >= 0 and step < STEPS.size() else {}


func wait() -> String:
	return current().get("wait", "done")


func _go(i: int) -> void:
	step = i
	var s := current()
	if s.is_empty():
		_finish()
		return
	match s["wait"]:
		"continue":
			coach.say(s["text"], "Continuar")
		"free":
			coach.say(s["text"], "Vamos lá!")
		_:
			coach.say(s["text"])
	_update_hints()


func _update_hints() -> void:
	for v: Tile3D in round.views.values():
		v.hinted = false
	var keys: Array = []
	match wait():
		"select":
			keys = current()["keys"]
		"play", "discard":
			keys = STEPS[step - 1]["keys"]
	var used := {}
	for k: int in keys:
		for t: MTile in round.hand:
			if t.key() == k and not used.has(t.uid):
				used[t.uid] = true
				(round.views[t.uid] as Tile3D).hinted = true
				break


func _matches(tiles: Array, keys: Array) -> bool:
	var a: Array = tiles.map(func(t: MTile): return t.key())
	var b: Array = keys.duplicate()
	a.sort()
	b.sort()
	return a == b


func _on_continue() -> void:
	if wait() == "free":
		_finish()
	else:
		_go(step + 1)


func _finish() -> void:
	step = STEPS.size()
	coach.hide_coach()
	Save.set_flag("tutorial_done")
	Run.tutorial = false
	for v: Tile3D in round.views.values():
		v.hinted = false
	round.on_tutorial_finished()


func can_select() -> bool:
	return wait() != "continue"


func allow(action: String, tiles: Array) -> bool:
	match wait():
		"free", "done":
			return true
		"play":
			return action == "play" and _matches(tiles, STEPS[step - 1]["keys"])
		"discard":
			return action == "discard" and _matches(tiles, STEPS[step - 1]["keys"])
	return false


func on_selection(tiles: Array) -> void:
	if wait() == "select" and _matches(tiles, current()["keys"]):
		_go(step + 1)
	elif (wait() == "play" or wait() == "discard") and not _matches(tiles, STEPS[step - 1]["keys"]):
		_go(step - 1)


func on_played() -> void:
	if wait() == "play":
		_go(step + 1)


func on_discarded() -> void:
	if wait() == "discard":
		_go(step + 1)


func on_hand_changed() -> void:
	_update_hints()
