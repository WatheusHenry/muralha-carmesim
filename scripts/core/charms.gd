class_name Charms
extends RefCounted
## Amuletos (até 5): modificadores permanentes da run.
## tier: estágio mínimo para aparecer na loja (conteúdo vai liberando aos poucos).
## kind: "tile" = ativa em cada peça que pontua · "hand" = ativa uma vez por mão · "passive".

const DB := {
	# --- Tier 1
	"gato": {"name": "Gato da Sorte", "desc": "+4 Multi.", "price": 3, "tier": 1, "kind": "hand", "color": Pal.ORANGE, "glyph": "=^"},
	"bambuzal": {"name": "Bambuzal", "desc": "Bambus que pontuam dão +3 Multi.", "price": 5, "tier": 1, "kind": "tile", "color": Pal.GREEN, "glyph": "B"},
	"lua": {"name": "Lua Cheia", "desc": "Círculos que pontuam dão +3 Multi.", "price": 5, "tier": 1, "kind": "tile", "color": Pal.BLUE, "glyph": "O"},
	"pincel": {"name": "Pincel do Escriba", "desc": "Caracteres que pontuam dão +3 Multi.", "price": 5, "tier": 1, "kind": "tile", "color": Pal.RED, "glyph": "P"},
	"par_perfeito": {"name": "Par Perfeito", "desc": "+8 Multi se a mão contém um Par.", "price": 4, "tier": 1, "kind": "hand", "color": Pal.PINK, "glyph": "II"},
	"escadinha": {"name": "Escadinha", "desc": "+10 Multi se a mão contém uma Sequência.", "price": 4, "tier": 1, "kind": "hand", "color": Pal.JADE, "glyph": "/"},
	"trio": {"name": "Trio Feroz", "desc": "+12 Multi se a mão contém uma Trinca.", "price": 5, "tier": 1, "kind": "hand", "color": Pal.STONE, "glyph": "3"},
	"lanterna": {"name": "Lanterna", "desc": "+1 Descarte por rodada.", "price": 4, "tier": 1, "kind": "passive", "color": Pal.FIRE, "glyph": "L"},
	"bule": {"name": "Bule de Chá", "desc": "+20 Pontos por Descarte restante.", "price": 4, "tier": 1, "kind": "hand", "color": Pal.JADE, "glyph": "U"},
	# --- Tier 2
	"extremos": {"name": "Extremos", "desc": "Peças 1 e 9 que pontuam dão +30 Pontos.", "price": 5, "tier": 2, "kind": "tile", "color": Pal.BLUE, "glyph": "19"},
	"sete": {"name": "Sete da Sorte", "desc": "Cada 7 que pontua dá +5 Multi.", "price": 6, "tier": 2, "kind": "tile", "color": Pal.GOLD, "glyph": "7"},
	"impar": {"name": "Ímpar Valente", "desc": "Peças ímpares que pontuam dão +15 Pontos.", "price": 5, "tier": 2, "kind": "tile", "color": Pal.ORANGE, "glyph": "1"},
	"zen": {"name": "Mestre Zen", "desc": "x2 Multi se você jogar 3 peças ou menos.", "price": 6, "tier": 2, "kind": "hand", "color": Pal.CREAM_D, "glyph": "~"},
	"abaco": {"name": "Ábaco", "desc": "+1 Mão por rodada.", "price": 6, "tier": 2, "kind": "passive", "color": Pal.CREAM_D, "glyph": "A"},
	"mao_grande": {"name": "Mão Grande", "desc": "+1 peça na mão.", "price": 6, "tier": 2, "kind": "passive", "color": Pal.PURPLE, "glyph": "M"},
	"porquinho": {"name": "Porquinho", "desc": "+$2 ao vencer cada rodada.", "price": 5, "tier": 2, "kind": "passive", "color": Pal.PINK, "glyph": "$"},
	"moeda": {"name": "Moeda Furada", "desc": "Ganhe $1 a cada mão jogada.", "price": 5, "tier": 2, "kind": "hand", "color": Pal.GOLD, "glyph": "o"},
	# --- Tier 3
	"punho": {"name": "Punho de Ferro", "desc": "x2 Multi se a mão contém uma Trinca.", "price": 8, "tier": 3, "kind": "hand", "color": Pal.STONE, "glyph": "x2"},
	"ascensao": {"name": "Ascensão", "desc": "Ganha +1 Multi permanente sempre que você joga uma Sequência.", "price": 7, "tier": 3, "kind": "hand", "color": Pal.PURPLE, "glyph": "^"},
	"lotus": {"name": "Lótus", "desc": "+3 Multi por Amuleto equipado.", "price": 6, "tier": 3, "kind": "hand", "color": Pal.PINK, "glyph": "*"},
	"ultima": {"name": "Última Chance", "desc": "x3 Multi na última mão da rodada.", "price": 7, "tier": 3, "kind": "hand", "color": Pal.RED, "glyph": "!"},
	"dragao": {"name": "Dragão Dourado", "desc": "Peças encantadas que pontuam dão x1.5 Multi.", "price": 8, "tier": 3, "kind": "tile", "color": Pal.GOLD, "glyph": "D"},
}

const TIER_COLORS := {1: Pal.BLUE, 2: Pal.GREEN, 3: Pal.PURPLE}
const TIER_NAMES := {1: "Comum", 2: "Incomum", 3: "Raro"}


static func describe(id: String) -> String:
	var d: Dictionary = DB[id]
	var s: String = d["desc"]
	if id == "ascensao":
		s += "\n(Atual: +%d Multi)" % int(Run.charm_state.get("ascensao", 0))
	return s


static func sell_value(id: String) -> int:
	return maxi(1, int(DB[id]["price"]) / 2)


## Efeito por peça que pontua. Retorna {} ou {"pts","mult","text"}.
static func on_tile(id: String, t: MTile, pts: float, mult: float) -> Dictionary:
	match id:
		"bambuzal", "lua", "pincel":
			var suit: int = {"bambuzal": MTile.Suit.BAMBOO, "lua": MTile.Suit.DOTS, "pincel": MTile.Suit.CHARS}[id]
			if t.suit == suit:
				return {"pts": pts, "mult": mult + 3, "text": "+3 Multi"}
		"extremos":
			if t.is_terminal():
				return {"pts": pts + 30, "mult": mult, "text": "+30"}
		"sete":
			if t.rank == 7:
				return {"pts": pts, "mult": mult + 5, "text": "+5 Multi"}
		"impar":
			if t.rank % 2 == 1:
				return {"pts": pts + 15, "mult": mult, "text": "+15"}
		"dragao":
			if t.enh != MTile.Enh.NONE:
				return {"pts": pts, "mult": mult * 1.5, "text": "x1.5 Multi"}
	return {}


## Efeito uma vez por mão, depois das peças.
static func on_hand(id: String, hand_id: String, ctx: Dictionary, pts: float, mult: float, commit: bool) -> Dictionary:
	match id:
		"gato":
			return {"pts": pts, "mult": mult + 4, "text": "+4 Multi"}
		"par_perfeito":
			if Hands.contains(hand_id, "par"):
				return {"pts": pts, "mult": mult + 8, "text": "+8 Multi"}
		"escadinha":
			if Hands.contains(hand_id, "sequencia"):
				return {"pts": pts, "mult": mult + 10, "text": "+10 Multi"}
		"trio":
			if Hands.contains(hand_id, "trinca"):
				return {"pts": pts, "mult": mult + 12, "text": "+12 Multi"}
		"bule":
			var d: int = ctx.get("discards_left", 0)
			if d > 0:
				return {"pts": pts + 20 * d, "mult": mult, "text": "+%d" % (20 * d)}
		"zen":
			if int(ctx.get("played", 5)) <= 3:
				return {"pts": pts, "mult": mult * 2, "text": "x2 Multi"}
		"moeda":
			return {"pts": pts, "mult": mult, "money": 1, "text": "+$1"}
		"punho":
			if Hands.contains(hand_id, "trinca"):
				return {"pts": pts, "mult": mult * 2, "text": "x2 Multi"}
		"ascensao":
			var stacks := int(Run.charm_state.get("ascensao", 0))
			if commit and Hands.contains(hand_id, "sequencia"):
				stacks += 1
				Run.charm_state["ascensao"] = stacks
			if stacks > 0:
				return {"pts": pts, "mult": mult + stacks, "text": "+%d Multi" % stacks}
		"lotus":
			var n := Run.charms.size()
			return {"pts": pts, "mult": mult + 3 * n, "text": "+%d Multi" % (3 * n)}
		"ultima":
			if ctx.get("is_last", false):
				return {"pts": pts, "mult": mult * 3, "text": "x3 Multi"}
	return {}
