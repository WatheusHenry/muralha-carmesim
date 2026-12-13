class_name MTile
extends RefCounted
## Uma peça: naipe (3) × número (1-9) + encantamento opcional.

enum Suit { DOTS, BAMBOO, CHARS }
enum Enh { NONE, JADE, GOLD, FIRE, STONE }

const SUIT_NAMES := ["Círculos", "Bambus", "Caracteres"]
const ENH_NAMES := ["", "Jade", "Ouro", "Fogo", "Pedra"]
const ENH_DESC := ["", "+4 Multi quando pontua.", "+$1 quando pontua.", "x1.5 Multi quando pontua.", "+50 Pontos quando pontua."]

static var _next_uid := 0

var suit: int
var rank: int
var enh: int = Enh.NONE
var uid: int


func _init(s: int, r: int, e: int = Enh.NONE) -> void:
	suit = s
	rank = r
	enh = e
	_next_uid += 1
	uid = _next_uid


func key() -> int:
	return suit * 10 + rank


func same_as(o: MTile) -> bool:
	return suit == o.suit and rank == o.rank


func is_terminal() -> bool:
	return rank == 1 or rank == 9


func sort_value(by_rank := false) -> int:
	return rank * 10 + suit if by_rank else suit * 10 + rank


func display_name() -> String:
	return "%d de %s" % [rank, SUIT_NAMES[suit]]


func describe() -> String:
	var s := "Vale %d Pontos." % rank
	if enh != Enh.NONE:
		s += "\n%s: %s" % [ENH_NAMES[enh], ENH_DESC[enh]]
	return s
