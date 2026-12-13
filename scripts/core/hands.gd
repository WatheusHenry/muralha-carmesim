class_name Hands
extends RefCounted
## Os tipos de "mão" (como no pôquer, mas com combinações de mahjong).
## Jogue até 5 peças: vale a melhor mão encontrada. Só as peças da mão pontuam.

const ORDER := ["quadra", "escada", "casa_cheia", "mao_pronta", "trinca", "sequencia", "dois_pares", "par", "solta"]

# example: lista de [naipe, número]
const DB := {
	"solta": {"name": "Peça Solta", "pts": 5, "mult": 1, "inc": Vector2i(10, 1),
		"hint": "Sem combinação: só a peça mais alta pontua.", "example": [[0, 9]]},
	"par": {"name": "Par", "pts": 10, "mult": 2, "inc": Vector2i(15, 1),
		"hint": "2 peças iguais.", "example": [[0, 5], [0, 5]]},
	"dois_pares": {"name": "Dois Pares", "pts": 20, "mult": 2, "inc": Vector2i(20, 1),
		"hint": "2 pares diferentes.", "example": [[0, 3], [0, 3], [1, 8], [1, 8]]},
	"sequencia": {"name": "Sequência", "pts": 30, "mult": 3, "inc": Vector2i(20, 2),
		"hint": "3 números seguidos do mesmo naipe.", "example": [[1, 2], [1, 3], [1, 4]]},
	"trinca": {"name": "Trinca", "pts": 35, "mult": 3, "inc": Vector2i(25, 2),
		"hint": "3 peças iguais.", "example": [[2, 7], [2, 7], [2, 7]]},
	"mao_pronta": {"name": "Mão Pronta", "pts": 45, "mult": 4, "inc": Vector2i(25, 2),
		"hint": "Uma Sequência + um Par.", "example": [[0, 4], [0, 5], [0, 6], [2, 9], [2, 9]]},
	"casa_cheia": {"name": "Casa Cheia", "pts": 50, "mult": 4, "inc": Vector2i(30, 2),
		"hint": "Uma Trinca + um Par.", "example": [[1, 6], [1, 6], [1, 6], [0, 2], [0, 2]]},
	"escada": {"name": "Escada", "pts": 70, "mult": 5, "inc": Vector2i(35, 3),
		"hint": "5 números seguidos do mesmo naipe.", "example": [[2, 3], [2, 4], [2, 5], [2, 6], [2, 7]]},
	"quadra": {"name": "Quadra", "pts": 80, "mult": 7, "inc": Vector2i(35, 3),
		"hint": "4 peças iguais.", "example": [[0, 8], [0, 8], [0, 8], [0, 8]]},
}

# Mãos que "contêm" um Par / Sequência / Trinca (usado por Amuletos).
const CONTAINS := {
	"par": ["par", "dois_pares", "mao_pronta", "casa_cheia"],
	"sequencia": ["sequencia", "mao_pronta", "escada"],
	"trinca": ["trinca", "casa_cheia", "quadra"],
}


static func hand_name(id: String) -> String:
	return DB[id]["name"] if DB.has(id) else ""


static func contains(id: String, kind: String) -> bool:
	return id in CONTAINS[kind]


static func level(id: String) -> int:
	return int(Run.hand_levels.get(id, 1))


static func base(id: String) -> Vector2i:
	var d: Dictionary = DB[id]
	var inc: Vector2i = d["inc"]
	return Vector2i(d["pts"], d["mult"]) + inc * (level(id) - 1)


## Retorna {"id": String, "scoring": Array[MTile]}.
static func evaluate(tiles: Array) -> Dictionary:
	if tiles.is_empty():
		return {"id": "", "scoring": []}
	var groups := {}
	for t: MTile in tiles:
		if not groups.has(t.key()):
			groups[t.key()] = []
		groups[t.key()].append(t)
	var gs: Array = groups.values()
	gs.sort_custom(func(a: Array, b: Array): return a.size() > b.size() or (a.size() == b.size() and (a[0] as MTile).rank > (b[0] as MTile).rank))

	if (gs[0] as Array).size() >= 4:
		return _r("quadra", (gs[0] as Array).slice(0, 4))
	if tiles.size() == 5 and is_run(tiles):
		return _r("escada", tiles)
	if tiles.size() == 5 and gs.size() == 2 and (gs[0] as Array).size() == 3:
		return _r("casa_cheia", tiles)
	if tiles.size() == 5:
		for combo in _combos3(tiles):
			if is_run(combo):
				var rest := tiles.filter(func(t): return not combo.has(t))
				if (rest[0] as MTile).same_as(rest[1]):
					return _r("mao_pronta", tiles)
	if (gs[0] as Array).size() >= 3:
		return _r("trinca", (gs[0] as Array).slice(0, 3))
	var best_run: Array = []
	for combo in _combos3(tiles):
		if is_run(combo) and (best_run.is_empty() or _sum(combo) > _sum(best_run)):
			best_run = combo
	if not best_run.is_empty():
		return _r("sequencia", _ordered(tiles, best_run))
	var pairs := gs.filter(func(g: Array): return g.size() >= 2)
	if pairs.size() >= 2:
		return _r("dois_pares", _ordered(tiles, (pairs[0] as Array).slice(0, 2) + (pairs[1] as Array).slice(0, 2)))
	if pairs.size() == 1:
		return _r("par", (pairs[0] as Array).slice(0, 2))
	var high: MTile = tiles[0]
	for t: MTile in tiles:
		if t.rank > high.rank:
			high = t
	return _r("solta", [high])


static func _r(id: String, scoring: Array) -> Dictionary:
	return {"id": id, "scoring": scoring}


## Números seguidos e distintos do mesmo naipe.
static func is_run(tiles: Array) -> bool:
	var first: MTile = tiles[0]
	var ranks: Array[int] = []
	for t: MTile in tiles:
		if t.suit != first.suit:
			return false
		ranks.append(t.rank)
	ranks.sort()
	for i in range(1, ranks.size()):
		if ranks[i] != ranks[i - 1] + 1:
			return false
	return true


static func _combos3(tiles: Array) -> Array:
	var out: Array = []
	var n := tiles.size()
	for a in n:
		for b in range(a + 1, n):
			for c in range(b + 1, n):
				out.append([tiles[a], tiles[b], tiles[c]])
	return out


static func _sum(tiles: Array) -> int:
	var s := 0
	for t: MTile in tiles:
		s += t.rank
	return s


## Mantém a ordem em que as peças foram jogadas.
static func _ordered(all: Array, subset: Array) -> Array:
	return all.filter(func(t): return subset.has(t))
