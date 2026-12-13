extends Node
## Autoload "Run": estado da partida atual.

const STAGE_TARGETS := [300, 800, 2000, 5000, 11000, 20000, 35000, 50000]
const ROUND_FACTOR := [1.0, 1.5, 2.0]
const ROUND_NAMES := ["Rodada Pequena", "Rodada Grande"]
const ROUND_REWARD := [3, 4, 5]
const MAX_STAGE := 8

# tier: estágio a partir do qual o chefe pode aparecer.
const BOSSES := {
	"neblina": {"name": "A Neblina", "desc": "Peças de %s não pontuam.", "tier": 1},
	"muralha": {"name": "A Muralha", "desc": "Sua mão tem 1 peça a menos.", "tier": 1},
	"tempestade": {"name": "A Tempestade", "desc": "Você tem 1 Mão a menos.", "tier": 1},
	"silencio": {"name": "O Silêncio", "desc": "Nenhum descarte nesta rodada.", "tier": 2},
	"glutao": {"name": "O Glutão", "desc": "Toda mão precisa ter 5 peças.", "tier": 2},
	"vazio": {"name": "O Vazio", "desc": "Pontos e Multi base das mãos pela metade.", "tier": 3},
}

var rng := RandomNumberGenerator.new()
var money := 4
var stage := 1
var round_in_stage := 1
var deck: Array = []
var charms: Array = []
var charm_state := {}
var hand_levels := {}
var hands_played := {}
var boss_id := ""
var boss_suit := 0
var upcoming_boss := ""
var max_charms := 5
var base_hand_size := 8
var base_hands := 4
var base_discards := 3
var best_hand := 0
var tutorial := false


func new_run(with_tutorial := false) -> void:
	rng.randomize()
	money = 4
	stage = 1
	round_in_stage = 1
	charms.clear()
	charm_state.clear()
	hand_levels.clear()
	hands_played.clear()
	best_hand = 0
	tutorial = with_tutorial
	deck = build_standard_deck()
	upcoming_boss = _pick_boss()
	boss_id = ""


func build_standard_deck() -> Array:
	var d: Array = []
	for _copy in 4:
		for s in 3:
			for r in range(1, 10):
				d.append(MTile.new(s, r))
	return d


func content_tier() -> int:
	if stage >= 4:
		return 3
	return 2 if stage >= 2 else 1


func is_boss_round() -> bool:
	return round_in_stage == 3


func round_name() -> String:
	return BOSSES[upcoming_boss]["name"] if is_boss_round() else ROUND_NAMES[round_in_stage - 1]


func boss_desc(id: String) -> String:
	var d: String = BOSSES[id]["desc"]
	return d % MTile.SUIT_NAMES[boss_suit] if "%s" in d else d


func round_reward() -> int:
	return ROUND_REWARD[round_in_stage - 1]


func target_score() -> int:
	var t: float = STAGE_TARGETS[mini(stage, MAX_STAGE) - 1] * ROUND_FACTOR[round_in_stage - 1]
	return int(t)


func start_round() -> void:
	boss_id = upcoming_boss if is_boss_round() else ""


func hand_size() -> int:
	return base_hand_size + (1 if has_charm("mao_grande") else 0) - (1 if boss_id == "muralha" else 0)


func hands() -> int:
	return base_hands + (1 if has_charm("abaco") else 0) - (1 if boss_id == "tempestade" else 0)


func discards() -> int:
	if boss_id == "silencio":
		return 0
	return base_discards + (1 if has_charm("lanterna") else 0)


func interest() -> int:
	return mini(int(money / 5.0), 5)


## Retorna true se a run foi vencida.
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
	var tier := content_tier()
	var pool := Charms.DB.keys().filter(func(id): return not charms.has(id) and int(Charms.DB[id]["tier"]) <= tier)
	pool.shuffle()
	return pool.slice(0, n)


func roll_scrolls(n: int) -> Array:
	var tier := content_tier()
	var pool := Scrolls.all_ids().filter(func(id): return int(Scrolls.info(id)["tier"]) <= tier)
	pool.shuffle()
	return pool.slice(0, n)


func deck_summary() -> String:
	var counts := [0, 0, 0]
	var enh := 0
	for t: MTile in deck:
		counts[t.suit] += 1
		if t.enh != MTile.Enh.NONE:
			enh += 1
	return "Círculos: %d\nBambus: %d\nCaracteres: %d\nEncantadas: %d" % [counts[0], counts[1], counts[2], enh]


func _pick_boss() -> String:
	var tier := content_tier()
	var keys := BOSSES.keys().filter(func(k): return int(BOSSES[k]["tier"]) <= tier)
	boss_suit = rng.randi_range(0, 2)
	return keys[rng.randi_range(0, keys.size() - 1)]
