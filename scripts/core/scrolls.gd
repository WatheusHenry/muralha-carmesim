class_name Scrolls
extends RefCounted
## Pergaminhos: compras de efeito imediato. "Manuais" sobem o nível de uma mão.

const ENCHANTS := {
	"jade": {"name": "Pergaminho de Jade", "desc": "3 peças aleatórias da muralha viram Jade (+4 Multi).", "price": 4, "tier": 2, "enh": MTile.Enh.JADE, "n": 3, "color": Pal.JADE},
	"ouro": {"name": "Pergaminho de Ouro", "desc": "3 peças aleatórias viram Ouro (+$1 quando pontuam).", "price": 4, "tier": 2, "enh": MTile.Enh.GOLD, "n": 3, "color": Pal.GOLD},
	"fogo": {"name": "Pergaminho de Fogo", "desc": "2 peças aleatórias viram Fogo (x1.5 Multi).", "price": 5, "tier": 3, "enh": MTile.Enh.FIRE, "n": 2, "color": Pal.FIRE},
	"pedra": {"name": "Pergaminho de Pedra", "desc": "3 peças aleatórias viram Pedra (+50 Pontos).", "price": 3, "tier": 2, "enh": MTile.Enh.STONE, "n": 3, "color": Pal.STONE},
}


static func all_ids() -> Array:
	var ids: Array = []
	for h in Hands.ORDER:
		ids.append("man_" + h)
	ids.append_array(ENCHANTS.keys())
	return ids


static func info(id: String) -> Dictionary:
	if id.begins_with("man_"):
		var h := id.substr(4)
		var inc: Vector2i = Hands.DB[h]["inc"]
		return {"name": "Manual: " + Hands.hand_name(h),
			"desc": "%s: nível %d (+%d Pontos, +%d Multi)." % [Hands.hand_name(h), Hands.level(h) + 1, inc.x, inc.y],
			"price": 3, "tier": 1, "color": Pal.BLUE}
	return ENCHANTS[id]


## Aplica e retorna uma mensagem.
static func apply(id: String) -> String:
	if id.begins_with("man_"):
		var h := id.substr(4)
		Run.hand_levels[h] = Hands.level(h) + 1
		return "%s agora está no nível %d!" % [Hands.hand_name(h), Hands.level(h)]
	var d: Dictionary = ENCHANTS[id]
	var pool := Run.deck.filter(func(t: MTile): return t.enh == MTile.Enh.NONE)
	pool.shuffle()
	var names := PackedStringArray()
	for i in mini(int(d["n"]), pool.size()):
		var t: MTile = pool[i]
		t.enh = d["enh"]
		names.append(t.display_name())
	return "Encantadas: " + ", ".join(names)
