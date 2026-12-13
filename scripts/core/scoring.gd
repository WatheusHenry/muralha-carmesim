class_name Scoring
extends RefCounted
## Pontuação = Pontos × Multi. Gera os passos usados na animação.
## Ordem: base da mão → cada peça que pontua (e Amuletos de peça) → Amuletos de mão.


static func compute(played: Array, ev: Dictionary, ctx: Dictionary, commit: bool) -> Dictionary:
	var hand_id: String = ev["id"]
	var scoring: Array = ev["scoring"]
	var b := Hands.base(hand_id)
	var pts := float(b.x)
	var mult := float(b.y)
	if Run.boss_id == "vazio":
		pts = ceilf(pts / 2.0)
		mult = maxf(1.0, ceilf(mult / 2.0))
	var money := 0
	var steps: Array = [{"src": "base", "pts": pts, "mult": mult}]

	for t: MTile in scoring:
		var i := played.find(t)
		if Run.boss_id == "neblina" and t.suit == Run.boss_suit:
			steps.append({"src": "tile", "i": i, "text": "Bloqueada!", "color": Pal.MUTED, "pts": pts, "mult": mult})
			continue
		pts += t.rank
		steps.append({"src": "tile", "i": i, "text": "+%d" % t.rank, "color": Pal.BLUE, "pts": pts, "mult": mult, "kind": "pts"})
		match t.enh:
			MTile.Enh.JADE:
				mult += 4
				steps.append({"src": "tile", "i": i, "text": "+4 Multi", "color": Pal.RED, "pts": pts, "mult": mult, "kind": "mult"})
			MTile.Enh.FIRE:
				mult *= 1.5
				steps.append({"src": "tile", "i": i, "text": "x1.5 Multi", "color": Pal.RED, "pts": pts, "mult": mult, "kind": "mult"})
			MTile.Enh.STONE:
				pts += 50
				steps.append({"src": "tile", "i": i, "text": "+50", "color": Pal.BLUE, "pts": pts, "mult": mult, "kind": "pts"})
			MTile.Enh.GOLD:
				money += 1
				steps.append({"src": "tile", "i": i, "text": "+$1", "color": Pal.GOLD, "pts": pts, "mult": mult, "kind": "money"})
		for ci in Run.charms.size():
			var r := Charms.on_tile(Run.charms[ci], t, pts, mult)
			if r.is_empty():
				continue
			pts = r["pts"]
			mult = r["mult"]
			steps.append({"src": "tile_charm", "i": i, "charm": ci, "text": r["text"], "color": _col(r), "pts": pts, "mult": mult, "kind": _kind(r)})

	for ci in Run.charms.size():
		var r := Charms.on_hand(Run.charms[ci], hand_id, ctx, pts, mult, commit)
		if r.is_empty():
			continue
		pts = r["pts"]
		mult = r["mult"]
		money += int(r.get("money", 0))
		steps.append({"src": "charm", "charm": ci, "text": r["text"], "color": _col(r), "pts": pts, "mult": mult, "kind": _kind(r)})

	return {"id": hand_id, "pts": pts, "mult": mult, "total": int(round(pts * mult)), "money": money, "steps": steps}


static func _kind(r: Dictionary) -> String:
	if r.has("money"):
		return "money"
	return "mult" if "Multi" in String(r["text"]) else "pts"


static func _col(r: Dictionary) -> Color:
	match _kind(r):
		"money": return Pal.GOLD
		"mult": return Pal.RED
	return Pal.BLUE
