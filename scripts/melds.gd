class_name Melds
extends RefCounted
## Reconhece combinações e guarda os valores base de cada uma.

enum Type { NONE, PAIR, CHOW, PUNG, KONG }

const NAMES := {
	Type.NONE: "Inválido",
	Type.PAIR: "Par",
	Type.CHOW: "Sequência",
	Type.PUNG: "Trinca",
	Type.KONG: "Quadra",
}
# Pontos, Multi no nível 1.
const BASE := {
	Type.PAIR: Vector2i(10, 1),
	Type.CHOW: Vector2i(20, 2),
	Type.PUNG: Vector2i(30, 3),
	Type.KONG: Vector2i(50, 5),
}
# Quanto cada nível extra adiciona.
const LEVEL_INC := {
	Type.PAIR: Vector2i(10, 1),
	Type.CHOW: Vector2i(15, 1),
	Type.PUNG: Vector2i(20, 2),
	Type.KONG: Vector2i(30, 2),
}


static func identify(tiles: Array) -> int:
	var n := tiles.size()
	if n < 2 or n > 4:
		return Type.NONE
	var first: MTile = tiles[0]
	var all_same := true
	for t: MTile in tiles:
		if not first.same_as(t):
			all_same = false
			break
	if all_same:
		match n:
			2: return Type.PAIR
			3: return Type.PUNG
			4: return Type.KONG
	if n == 3 and is_chow(tiles):
		return Type.CHOW
	return Type.NONE


static func is_chow(tiles: Array) -> bool:
	var first: MTile = tiles[0]
	var ranks: Array[int] = []
	for t: MTile in tiles:
		if t.is_honor() or t.suit != first.suit:
			return false
		ranks.append(t.rank)
	ranks.sort()
	return ranks[1] == ranks[0] + 1 and ranks[2] == ranks[1] + 1


static func level(type: int) -> int:
	return int(Run.meld_levels.get(type, 1))


static func base(type: int) -> Vector2i:
	var b: Vector2i = BASE[type]
	var inc: Vector2i = LEVEL_INC[type]
	return b + inc * (level(type) - 1)
