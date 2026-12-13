class_name Charms
extends RefCounted
## Amuletos: modificadores permanentes da run (até 5 equipados).
## Para criar um novo: adicione uma entrada em DB e trate o id em apply().

const DB := {
	"dragao_rubro": {"name": "Dragão Rubro", "desc": "+4 Multi por Dragão na jogada.", "price": 5, "color": Pal.RED, "glyph": "D"},
	"bambuzal": {"name": "Bambuzal", "desc": "Peças de Bambu dão +10 Pontos.", "price": 4, "color": Pal.GREEN, "glyph": "B"},
	"lua_cheia": {"name": "Lua Cheia", "desc": "Peças de Círculo dão +10 Pontos.", "price": 4, "color": Pal.BLUE, "glyph": "O"},
	"pincel": {"name": "Pincel do Escriba", "desc": "Peças de Caractere dão +10 Pontos.", "price": 4, "color": Pal.WINE, "glyph": "P"},
	"rosa_ventos": {"name": "Rosa dos Ventos", "desc": "+3 Multi por Vento na jogada.", "price": 5, "color": Pal.SKY, "glyph": "+"},
	"escadinha": {"name": "Escadinha", "desc": "Sequências ganham +5 Multi.", "price": 5, "color": Pal.JADE, "glyph": "/"},
	"punho_ferro": {"name": "Punho de Ferro", "desc": "Trincas ganham x2 Multi.", "price": 7, "color": Pal.STONE, "glyph": "x2"},
	"quatro_muralhas": {"name": "Quatro Muralhas", "desc": "Quadras ganham x3 Multi.", "price": 6, "color": Pal.ROSE, "glyph": "#"},
	"gemeos": {"name": "Gêmeos", "desc": "Pares ganham +40 Pontos e +4 Multi.", "price": 4, "color": Pal.ROSE_L, "glyph": "II"},
	"sete_sorte": {"name": "Sete da Sorte", "desc": "Cada 7 jogado dá +7 Multi.", "price": 6, "color": Pal.GOLD, "glyph": "7"},
	"moeda_furada": {"name": "Moeda Furada", "desc": "Ganhe $1 a cada jogada.", "price": 5, "color": Pal.GOLD, "glyph": "$"},
	"lanterna": {"name": "Lanterna", "desc": "+1 Descarte por rodada.", "price": 4, "color": Pal.FIRE, "glyph": "L"},
	"abaco": {"name": "Ábaco", "desc": "+1 Jogada por rodada.", "price": 6, "color": Pal.CREAM_D, "glyph": "A"},
	"mao_grande": {"name": "Mão Grande", "desc": "+1 peça na mão.", "price": 5, "color": Pal.PURPLE, "glyph": "M"},
	"extremos": {"name": "Extremos", "desc": "Peças 1 e 9 dão +20 Pontos.", "price": 4, "color": Pal.BLUE, "glyph": "19"},
	"ascensao": {"name": "Ascensão", "desc": "Ganha +2 Multi permanente a cada Trinca ou Quadra jogada.", "price": 6, "color": Pal.PURPLE, "glyph": "^"},
	"leque_dourado": {"name": "Leque Dourado", "desc": "O bônus de Mahjong vira x6 em vez de x3.", "price": 6, "color": Pal.GOLD, "glyph": "F"},
	"gato_sorte": {"name": "Gato da Sorte", "desc": "x2 Multi na última jogada da rodada.", "price": 6, "color": Pal.CREAM, "glyph": "=^"},
	"bule": {"name": "Bule de Chá", "desc": "+25 Pontos por Descarte restante.", "price": 4, "color": Pal.JADE, "glyph": "U"},
	"lotus": {"name": "Lótus", "desc": "+1 Multi por Amuleto equipado.", "price": 5, "color": Pal.ROSE_L, "glyph": "*"},
	"espelho": {"name": "Espelho", "desc": "Pares usam os valores base de uma Trinca.", "price": 5, "color": Pal.SKY, "glyph": "<>"},
}


static func describe(id: String) -> String:
	var d: Dictionary = DB[id]
	var s: String = d["desc"]
	if id == "ascensao":
		s += "\n(Atual: +%d Multi)" % int(Run.charm_state.get("ascensao", 0))
	return s


static func sell_value(id: String) -> int:
	return maxi(1, int(DB[id]["price"]) / 2)


static func _count(tiles: Array, pred: Callable) -> int:
	var n := 0
	for t in tiles:
		if pred.call(t):
			n += 1
	return n


## Aplica o amuleto a uma jogada. Retorna {} se não ativou, ou
## {"pts", "mult", "money", "text"} com os novos valores.
static func apply(id: String, tiles: Array, type: int, ctx: Dictionary, pts: float, mult: float, commit: bool) -> Dictionary:
	match id:
		"dragao_rubro":
			var n := _count(tiles, func(t: MTile): return t.suit == MTile.Suit.DRAGON)
			if n > 0:
				return {"pts": pts, "mult": mult + 4 * n, "text": "+%d Multi" % (4 * n)}
		"bambuzal", "lua_cheia", "pincel":
			var suit: int = {"bambuzal": MTile.Suit.BAMBOO, "lua_cheia": MTile.Suit.DOTS, "pincel": MTile.Suit.CHARS}[id]
			var n := _count(tiles, func(t: MTile): return t.suit == suit)
			if n > 0:
				return {"pts": pts + 10 * n, "mult": mult, "text": "+%d" % (10 * n)}
		"rosa_ventos":
			var n := _count(tiles, func(t: MTile): return t.suit == MTile.Suit.WIND)
			if n > 0:
				return {"pts": pts, "mult": mult + 3 * n, "text": "+%d Multi" % (3 * n)}
		"escadinha":
			if type == Melds.Type.CHOW:
				return {"pts": pts, "mult": mult + 5, "text": "+5 Multi"}
		"punho_ferro":
			if type == Melds.Type.PUNG:
				return {"pts": pts, "mult": mult * 2, "text": "x2 Multi"}
		"quatro_muralhas":
			if type == Melds.Type.KONG:
				return {"pts": pts, "mult": mult * 3, "text": "x3 Multi"}
		"gemeos":
			if type == Melds.Type.PAIR:
				return {"pts": pts + 40, "mult": mult + 4, "text": "+40 +4 Multi"}
		"sete_sorte":
			var n := _count(tiles, func(t: MTile): return not t.is_honor() and t.rank == 7)
			if n > 0:
				return {"pts": pts, "mult": mult + 7 * n, "text": "+%d Multi" % (7 * n)}
		"moeda_furada":
			return {"pts": pts, "mult": mult, "money": 1, "text": "+$1"}
		"extremos":
			var n := _count(tiles, func(t: MTile): return t.is_terminal())
			if n > 0:
				return {"pts": pts + 20 * n, "mult": mult, "text": "+%d" % (20 * n)}
		"ascensao":
			var stacks := int(Run.charm_state.get("ascensao", 0))
			if commit and (type == Melds.Type.PUNG or type == Melds.Type.KONG):
				Run.charm_state["ascensao"] = stacks + 2
			if stacks > 0:
				return {"pts": pts, "mult": mult + stacks, "text": "+%d Multi" % stacks}
		"gato_sorte":
			if ctx.get("is_last", false):
				return {"pts": pts, "mult": mult * 2, "text": "x2 Multi"}
		"bule":
			var d: int = ctx.get("discards_left", 0)
			if d > 0:
				return {"pts": pts + 25 * d, "mult": mult, "text": "+%d" % (25 * d)}
		"lotus":
			return {"pts": pts, "mult": mult + Run.charms.size(), "text": "+%d Multi" % Run.charms.size()}
		"espelho":
			if type == Melds.Type.PAIR:
				return {"pts": pts, "mult": mult, "text": "Reflexo!"}
	return {}
