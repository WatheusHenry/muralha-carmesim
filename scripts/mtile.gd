class_name MTile
extends RefCounted
## Uma peça de mahjong.

enum Suit { DOTS, BAMBOO, CHARS, WIND, DRAGON }
enum Enh { NONE, JADE, GOLD, FIRE, STONE }

const SUIT_NAMES := ["Círculos", "Bambus", "Caracteres", "Vento", "Dragão"]
const WIND_NAMES := ["Leste", "Sul", "Oeste", "Norte"]
const WIND_LETTERS := ["L", "S", "O", "N"]
const DRAGON_NAMES := ["Vermelho", "Verde", "Branco"]
const ENH_NAMES := ["", "Jade", "Ouro", "Fogo", "Pedra"]
const ENH_DESC := ["", "+3 Multi ao jogar.", "+$1 ao jogar.", "x1.5 Multi ao jogar.", "+50 Pontos ao jogar."]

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


func is_honor() -> bool:
	return suit >= Suit.WIND


func is_terminal() -> bool:
	return not is_honor() and (rank == 1 or rank == 9)


func same_as(o: MTile) -> bool:
	return suit == o.suit and rank == o.rank


func key() -> int:
	return suit * 10 + rank


func base_points() -> int:
	return 10 if is_honor() else rank


func sort_value(by_rank := false) -> int:
	if by_rank and not is_honor():
		return rank * 10 + suit
	return 100 + key() if by_rank else key()


func display_name() -> String:
	match suit:
		Suit.WIND:
			return "Vento " + WIND_NAMES[rank - 1]
		Suit.DRAGON:
			return "Dragão " + DRAGON_NAMES[rank - 1]
	return "%d de %s" % [rank, SUIT_NAMES[suit]]


func describe() -> String:
	var s := "Vale %d Pontos." % base_points()
	if enh != Enh.NONE:
		s += "\n%s: %s" % [ENH_NAMES[enh], ENH_DESC[enh]]
	return s
