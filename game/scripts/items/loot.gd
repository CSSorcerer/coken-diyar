extends RefCounted
## Eşya üretimi ve düşen ganimet (GDD 05). Atılan değerler eşyada saklanır.

var items := {} ## ITM kimliği -> veri.
var affixes := {} ## AFX kimliği -> veri.
var rules := {} ## denge.json: ganimet.
var rng := RandomNumberGenerator.new()

## `luck` sıradan dışındaki ağırlıkları artırır.
func roll_rarity(luck: float) -> String:
	var weights: Dictionary = rules["agirlik"].duplicate()
	var total := 0.0
	for key: String in weights:
		if key != "siradan":
			weights[key] *= 1.0 + luck
		total += weights[key]
	var roll := rng.randf() * total
	for key: String in weights:
		roll -= weights[key]
		if roll <= 0.0:
			return key
	return "siradan"

func make_item(rarity: String) -> Dictionary:
	var ids: Array = items.keys()
	var pool: Array = affixes.keys().filter(func(id: String) -> bool: return not (rules["kapali_ekler"] as Array).has(id))
	var range_count: Array = rules["ek_sayisi"][rarity]
	var rolled: Array = []
	for n in mini(rng.randi_range(int(range_count[0]), int(range_count[1])), pool.size()):
		var id: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		var a: Dictionary = affixes[id]
		rolled.append([id, snappedf(rng.randf_range(a["min"], a["max"]), 0.01)])
	return {"item": ids[rng.randi_range(0, ids.size() - 1)], "nadirlik": rarity, "ekler": rolled, "tanimli": rarity == "siradan"}

## Ölen canavardan düşenler: {"tur": "altin"|"tomar"|"esya", ...}
func drops(monster: Dictionary, luck: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var champion: bool = monster.get("sampiyon", false)
	if champion or rng.randf() < float(rules["altin_sans"]):
		var amount := rng.randi_range(int(rules["altin"][0]), int(rules["altin"][1]))
		out.append({"tur": "altin", "miktar": amount * int(monster["tecrube"])})
	if rng.randf() < float(rules.get("iksir_sans", 0.0)):
		out.append({"tur": "iksir", "cins": "can" if rng.randf() < 0.6 else "mana"})
	if rng.randf() < float(rules.get("donus_sans", 0.0)):
		out.append({"tur": "donus"})
	if rng.randf() < float(rules["tomar_sans"]):
		out.append({"tur": "tomar"})
	var count := int(rules["benzersiz_adet" if monster.get("benzersiz", false) else "sampiyon_adet"]) if champion else int(rng.randf() < float(rules["dusman_sans"]))
	for n in count:
		var rarity := roll_rarity(luck)
		# Şampiyonun ilk eşyası en az büyülü.
		if champion and n == 0 and rarity == "siradan":
			rarity = "buyulu"
		if n == 0 and monster.get("benzersiz", false):
			rarity = "nadir"
		out.append({"tur": "esya", "esya": make_item(rarity)})
	return out
