extends RefCounted
## Ölçüm araçlarının beklenen kuşamı: denge_dovus.gd ve bot_zorluk.gd aynı eşyayla dövüşür.

const WORTH := {"silah_hasari": 0.1, "ates_hasar": 0.06, "buz_hasar": 0.06, "isik_hasar": 0.06, "zehir_hasar": 0.06, "savunma": 0.05, "can": 4.0, "hasar": 5.0, "yetenek_hasar": 4.0, "kritik": 5.0, "kritik_hasar": 1.0, "bekleme": -5.0, "direnc_hepsi": 6.0, "direnc_ates": 1.5, "direnc_buz": 1.5, "direnc_isik": 1.5, "direnc_zehir": 1.5}

## Beklenen kuşam: her yuvaya beş düşüş (üçü nadir, ikisi büyülü), en değerlisi takılır. Özel güçler sayılmaz.
## `wearer`: kahraman (core/hero.gd) verilirse gücü ya da seviyesi yetmeyen düşüş takılmaz: oyunda etkisiz kalır, kahraman silahsız dövüşür.
static func bag(db: Node, who: String, ilvl: int, wearer: RefCounted = null) -> RefCounted:
	var l: RefCounted = load("res://game/scripts/items/loot.gd").new()
	var bag_: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	l.items = db.all("ITM_")
	l.affixes = db.all("AFX_")
	l.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	if OS.has_environment("ESKI_EK"): # ESKI_EK=1: 25. seviyenin üstündeki ekler kapalı (önce / sonra karşılaştırması).
		l.rules["kapali_ekler"] = l.affixes.keys().filter(func(id: String) -> bool: return int(l.affixes[id]["seviye"]) > 25)
		l.rules["ek_eskime"] = 1.0
	l.class_id = who
	l.rng.seed = 11 + randi() % 1000
	bag_.items = l.items
	bag_.affixes = l.affixes
	if wearer:
		bag_.class_id = who
		bag_.wearer = wearer
	for slot: String in ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "muska", "yuzuk", "yuzuk"]:
		var best := {}
		var top := -INF
		for k in 5:
			var item: Dictionary = l.make_item("nadir" if k < 3 else "buyulu", ilvl, slot)
			for more in 30 if wearer else 0:
				if bag_.usable(item):
					break
				item = l.make_item("nadir" if k < 3 else "buyulu", ilvl, slot)
			if wearer and not bag_.usable(item):
				continue
			var worth := 0.0
			var gives: Dictionary = bag_.stats_of(item)
			for stat: String in gives:
				worth += float(WORTH.get(stat, 0.0)) * float(gives[stat])
			if worth > top:
				top = worth
				best = item
		if best.is_empty():
			continue
		best["tanimli"] = true
		bag_.equipped[bag_.slot_for(best)] = best
	return bag_

static func sums(db: Node, who: String, ilvl: int) -> Dictionary:
	return bag(db, who, ilvl).totals()
