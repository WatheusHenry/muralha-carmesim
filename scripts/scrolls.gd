class_name Scrolls
extends RefCounted
## Pergaminhos: itens de uso imediato comprados na loja.

const DB := {
	"man_par": {"name": "Manual do Par", "desc": "Pares: +10 Pontos e +1 Multi.", "price": 3, "kind": "level", "meld": Melds.Type.PAIR, "color": Pal.ROSE_L},
	"man_seq": {"name": "Manual da Sequência", "desc": "Sequências: +15 Pontos e +1 Multi.", "price": 3, "kind": "level", "meld": Melds.Type.CHOW, "color": Pal.JADE},
	"man_tri": {"name": "Manual da Trinca", "desc": "Trincas: +20 Pontos e +2 Multi.", "price": 4, "kind": "level", "meld": Melds.Type.PUNG, "color": Pal.SKY},
	"man_qua": {"name": "Manual da Quadra", "desc": "Quadras: +30 Pontos e +2 Multi.", "price": 4, "kind": "level", "meld": Melds.Type.KONG, "color": Pal.PURPLE},
	"jade": {"name": "Pergaminho de Jade", "desc": "3 peças aleatórias viram Jade (+3 Multi).", "price": 4, "kind": "enh", "enh": MTile.Enh.JADE, "n": 3, "color": Pal.JADE},
	"ouro": {"name": "Pergaminho de Ouro", "desc": "3 peças aleatórias viram Ouro (+$1 ao jogar).", "price": 4, "kind": "enh", "enh": MTile.Enh.GOLD, "n": 3, "color": Pal.GOLD},
	"fogo": {"name": "Pergaminho de Fogo", "desc": "2 peças aleatórias viram Fogo (x1.5 Multi).", "price": 5, "kind": "enh", "enh": MTile.Enh.FIRE, "n": 2, "color": Pal.FIRE},
	"pedra": {"name": "Pergaminho de Pedra", "desc": "3 peças aleatórias viram Pedra (+50 Pontos).", "price": 3, "kind": "enh", "enh": MTile.Enh.STONE, "n": 3, "color": Pal.STONE},
	"exo_ventos": {"name": "Exorcismo dos Ventos", "desc": "Remove todos os Ventos da muralha.", "price": 5, "kind": "purge", "suit": MTile.Suit.WIND, "color": Pal.SKY},
	"exo_dragoes": {"name": "Exorcismo dos Dragões", "desc": "Remove todos os Dragões da muralha.", "price": 4, "kind": "purge", "suit": MTile.Suit.DRAGON, "color": Pal.RED},
}


static func available(id: String) -> bool:
	var d: Dictionary = DB[id]
	if d["kind"] == "purge":
		var suit: int = d["suit"]
		return Run.deck.any(func(t: MTile): return t.suit == suit)
	return true


## Aplica o pergaminho e retorna uma mensagem para o jogador.
static func apply(id: String) -> String:
	var d: Dictionary = DB[id]
	match d["kind"]:
		"level":
			var m: int = d["meld"]
			Run.meld_levels[m] = Melds.level(m) + 1
			return "%s agora está no nível %d!" % [Melds.NAMES[m], Melds.level(m)]
		"enh":
			var pool := Run.deck.filter(func(t: MTile): return t.enh == MTile.Enh.NONE)
			pool.shuffle()
			var names := PackedStringArray()
			for i in mini(int(d["n"]), pool.size()):
				var t: MTile = pool[i]
				t.enh = d["enh"]
				names.append(t.display_name())
			return "Encantadas: " + ", ".join(names)
		"purge":
			var suit: int = d["suit"]
			var before := Run.deck.size()
			Run.deck = Run.deck.filter(func(t: MTile): return t.suit != suit)
			return "%d peças removidas da muralha." % (before - Run.deck.size())
	return ""
