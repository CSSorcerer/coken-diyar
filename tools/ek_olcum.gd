extends SceneTree
## Yüksek seviye eklerinin ölçüsü (GDD 05, 19): `godot --headless --script tools/ek_olcum.gd`.
## Eşya seviyesine göre: nadir eşyanın eklerinden kaçı 25. seviyenin üstünde, kaçı 10'un altında; beklenen kuşamın (kusam.gd) toplamları.
## `ESKI_EK=1` ile bir kez daha koşulunca yeni ekler yokmuş gibi ölçer.

const Outfit := preload("res://tools/kusam.gd")
const SHOW := ["hasar", "yetenek_hasar", "can", "savunma", "silah_hasari", "kritik", "kritik_hasar", "direnc_ates", "direnc_hepsi", "oldurme_can"]

func _initialize() -> void:
	seed(7)
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db._ready()
	for ilvl: int in [28, 34, 40, 46, 52, 58, 62]:
		var l: RefCounted = load("res://game/scripts/items/loot.gd").new()
		l.items = db.all("ITM_")
		l.affixes = db.all("AFX_")
		l.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
		if OS.has_environment("ESKI_EK"):
			l.rules["kapali_ekler"] = l.affixes.keys().filter(func(id: String) -> bool: return int(l.affixes[id]["seviye"]) > 25)
			l.rules["ek_eskime"] = 1.0
		l.rng.seed = 5
		var high := 0
		var low := 0
		var all := 0
		for n in 1500:
			for rolled: Array in l.make_item("nadir", ilvl)["ekler"]:
				all += 1
				high += int(int(l.affixes[rolled[0]]["seviye"]) > 25)
				low += int(int(l.affixes[rolled[0]]["seviye"]) < 10)
		var sums := {}
		for n in 40:
			var got: Dictionary = Outfit.sums(db, "CHR_001", ilvl)
			for stat: String in SHOW:
				sums[stat] = float(sums.get(stat, 0.0)) + float(got.get(stat, 0.0)) / 40.0
		print("EK sv%d: yüksek %%%d, düşük %%%d | %s" % [ilvl, high * 100 / all, low * 100 / all, ", ".join(SHOW.map(func(s: String) -> String: return "%s %.2f" % [s, sums[s]]))])
	db.free()
	quit()
