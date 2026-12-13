class_name Scoring
extends RefCounted
## Calcula a pontuação de uma jogada: Pontos x Multi.
## Retorna também a lista de "passos" usada para animar a contagem.


static func compute(tiles: Array, type: int, ctx: Dictionary, commit: bool) -> Dictionary:
	var steps: Array = []
	var eff_type := type
	if type == Melds.Type.PAIR and Run.has_charm("espelho"):
		eff_type = Melds.Type.PUNG
	var b := Melds.base(eff_type)
	var pts := float(b.x)
	var mult := float(b.y)
	if Run.boss_id == "vazio":
		mult = 1.0
	var money := 0
	steps.append({"src": "base", "pts": pts, "mult": mult})

	# 1) Peças, da esquerda para a direita.
	for i in tiles.size():
		var t: MTile = tiles[i]
		var p := t.base_points()
		if Run.boss_id == "neblina" and t.is_honor():
			p = 0
		pts += p
		steps.append({"src": "tile", "i": i, "text": "+%d" % p, "color": Pal.SKY, "pts": pts, "mult": mult})
		match t.enh:
			MTile.Enh.JADE:
				mult += 3
				steps.append({"src": "tile", "i": i, "text": "+3 Multi", "color": Pal.RED, "pts": pts, "mult": mult})
			MTile.Enh.STONE:
				pts += 50
				steps.append({"src": "tile", "i": i, "text": "+50", "color": Pal.SKY, "pts": pts, "mult": mult})
			MTile.Enh.FIRE:
				mult *= 1.5
				steps.append({"src": "tile", "i": i, "text": "x1.5 Multi", "color": Pal.FIRE, "pts": pts, "mult": mult})
			MTile.Enh.GOLD:
				money += 1
				steps.append({"src": "tile", "i": i, "text": "+$1", "color": Pal.GOLD, "pts": pts, "mult": mult})

	# 2) Amuletos, na ordem em que estão equipados.
	for ci in Run.charms.size():
		var r := Charms.apply(Run.charms[ci], tiles, type, ctx, pts, mult, commit)
		if r.is_empty():
			continue
		pts = r["pts"]
		mult = r["mult"]
		money += int(r.get("money", 0))
		var col := Pal.GOLD if r.has("money") else (Pal.RED if "Multi" in String(r["text"]) else Pal.SKY)
		steps.append({"src": "charm", "i": ci, "text": r["text"], "color": col, "pts": pts, "mult": mult})

	# 3) Mahjong!
	if ctx.get("mahjong", false):
		var x := 6.0 if Run.has_charm("leque_dourado") else 3.0
		mult *= x
		steps.append({"src": "mahjong", "text": "x%d Multi" % int(x), "color": Pal.GOLD, "pts": pts, "mult": mult})

	var total := int(round(pts * mult))
	return {"type": type, "pts": pts, "mult": mult, "total": total, "money": money, "steps": steps}
