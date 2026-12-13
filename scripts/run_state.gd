extends Node
## Autoload "Run": todo o estado persistente de uma partida (run).

const STAGE_TARGETS := [200, 500, 1200, 3000, 7000, 15000, 30000, 60000]
const ROUND_FACTOR := [1.0, 1.5, 2.0]
const MAX_STAGE := 8

const BOSSES := {
	"neblina": {"name": "A Neblina", "desc": "Ventos e Dragões não dão Pontos."},
	"muralha": {"name": "A Muralha", "desc": "Sua mão tem 2 peças a menos."},
	"purista": {"name": "O Purista", "desc": "Sequências não podem ser jogadas."},
	"silencio": {"name": "O Silêncio", "desc": "Nenhum descarte nesta rodada."},
	"tempestade": {"name": "A Tempestade", "desc": "Uma jogada a menos."},
	"solidao": {"name": "A Solidão", "desc": "Pares não podem ser jogados."},
	"vazio": {"name": "O Vazio", "desc": "O Multi base de toda combinação é 1."},
}

var rng := RandomNumberGenerator.new()
var money := 4
var stage := 1
var round_in_stage := 1
var deck: Array = []
var charms: Array = []
var charm_state := {}
var meld_levels := {}
var boss_id := ""
var upcoming_boss := ""
var max_charms := 5
var base_hand_size := 13
var base_plays := 5
var base_discards := 3
var total_mahjongs := 0
var best_play := 0


func new_run() -> void:
	rng.randomize()
	money = 4
	stage = 1
	round_in_stage = 1
	charms.clear()
	charm_state.clear()
	meld_levels.clear()
	total_mahjongs = 0
	best_play = 0
	deck = build_standard_deck()
	upcoming_boss = _pick_boss()
	boss_id = ""


func build_standard_deck() -> Array:
	var d: Array = []
	for _copy in 4:
		for s in [MTile.Suit.DOTS, MTile.Suit.BAMBOO, MTile.Suit.CHARS]:
			for r in range(1, 10):
				d.append(MTile.new(s, r))
		for r in range(1, 5):
			d.append(MTile.new(MTile.Suit.WIND, r))
		for r in range(1, 4):
			d.append(MTile.new(MTile.Suit.DRAGON, r))
	return d


func is_boss_round() -> bool:
	return round_in_stage == 3


func target_score() -> int:
	var t: float = STAGE_TARGETS[mini(stage, MAX_STAGE) - 1] * ROUND_FACTOR[round_in_stage - 1]
	return int(t)


func start_round() -> void:
	boss_id = upcoming_boss if is_boss_round() else ""


func hand_size() -> int:
	var h := base_hand_size
	if has_charm("mao_grande"):
		h += 1
	if boss_id == "muralha":
		h -= 2
	return h


func plays() -> int:
	var p := base_plays
	if has_charm("abaco"):
		p += 1
	if boss_id == "tempestade":
		p -= 1
	return p


func discards() -> int:
	if boss_id == "silencio":
		return 0
	return base_discards + (1 if has_charm("lanterna") else 0)


func interest() -> int:
	return mini(int(money / 5.0), 5)


## Avança para a próxima rodada. Retorna true se a run foi vencida.
func advance() -> bool:
	round_in_stage += 1
	if round_in_stage > 3:
		round_in_stage = 1
		stage += 1
		if stage > MAX_STAGE:
			return true
		upcoming_boss = _pick_boss()
	return false


func has_charm(id: String) -> bool:
	return charms.has(id)


func add_charm(id: String) -> bool:
	if charms.size() >= max_charms or charms.has(id):
		return false
	charms.append(id)
	return true


func sell_charm(idx: int) -> int:
	var id: String = charms[idx]
	var v := Charms.sell_value(id)
	charms.remove_at(idx)
	charm_state.erase(id)
	money += v
	return v


func roll_charms(n: int) -> Array:
	var pool := Charms.DB.keys().filter(func(id): return not charms.has(id))
	pool.shuffle()
	return pool.slice(0, n)


func roll_scrolls(n: int) -> Array:
	var pool := Scrolls.DB.keys().filter(func(id): return Scrolls.available(id))
	pool.shuffle()
	return pool.slice(0, n)


func deck_summary() -> String:
	var counts := [0, 0, 0, 0, 0]
	var enh := 0
	for t: MTile in deck:
		counts[t.suit] += 1
		if t.enh != MTile.Enh.NONE:
			enh += 1
	var lines := PackedStringArray()
	for s in 5:
		lines.append("%s: %d" % [MTile.SUIT_NAMES[s], counts[s]])
	lines.append("Encantadas: %d" % enh)
	return "\n".join(lines)


func _pick_boss() -> String:
	var keys := BOSSES.keys()
	return keys[rng.randi_range(0, keys.size() - 1)]
