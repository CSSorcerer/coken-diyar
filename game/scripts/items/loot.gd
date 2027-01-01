extends RefCounted
## Eşya üretimi ve düşen ganimet (GDD 05). Atılan değerler eşyada saklanır.

const NAMED := ["benzersiz", "set"]

var items := {} ## ITM kimliği -> veri.
var affixes := {} ## AFX kimliği -> veri.
var rules := {} ## denge.json: ganimet.
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Growth := preload("res://game/scripts/items/growth.gd")

var class_id := "" ## Yalnız bu sınıfın silahı düşer; boşsa hepsi.
var level := 12 ## Bölgenin eşya seviyesi; canavarın rütbesi üstüne eklenir.
var gold_find := 0.0
var gold_scale := 1.0 ## Bölgenin altın payı (difficulty.gd: enter).
var due := false ## "Postage Due" şerhi: altın düşmez, eşya iki kat.
var boss_sure := 1.0 ## Boss'un adlı eşya bırakma şansı.
var rng := RandomNumberGenerator.new()
var _better := {} ## Ek -> aynı işi yapan daha yüksek ekler.

## Bölge verisinden eşya seviyesi; yazılmamışsa bölge gücünden.
static func level_of(map: Dictionary) -> int:
	return Difficulty.item_level(int(map.get("esya_seviyesi", maxi(roundi(float(map.get("guc", 1.0)) * 6.0), 1))))

## `luck` sıradan dışındaki ağırlıkları artırır.
func roll_rarity(luck: float) -> String:
	var weights: Dictionary = rules["agirlik"].duplicate()
	for key: String in weights:
		if key != "siradan":
			weights[key] *= (1.0 + luck) * Difficulty.loot_factor(key)
	return _pick(weights)

## Ağırlıklı seçim: anahtar -> ağırlık. Boşsa "".
func _pick(weights: Dictionary) -> String:
	var total := 0.0
	for key: String in weights:
		total += float(weights[key])
	var roll := rng.randf() * total
	for key: String in weights:
		roll -= float(weights[key])
		if roll <= 0.0:
			return key
	return "" if weights.is_empty() else weights.keys()[-1]

## Sabit özellikli eşyalar: benzersiz (altın) ya da set (yeşil). `zorluk` yazan yalnız o denemede düşer (Final Notice).
func fixed_items(rarity: String) -> Array:
	return items.keys().filter(func(id: String) -> bool:
		return items[id].has("sabit") and items[id].has("set") == (rarity == "set") and items[id].get("zorluk", Difficulty.now) == Difficulty.now and not items[id].has("yalniz_boss") and _ours(id)) # Ek boss'un eşyası yalnız ondan düşer.

## Yalnız bu boss'un bıraktığı adlı eşyalar (`yalniz_boss`).
func own_items(boss: String) -> Array:
	return items.keys().filter(func(id: String) -> bool: return boss != "" and items[id].get("yalniz_boss", "") == boss and _ours(id))

## Taban olabilecekler: adlı değil, taş ya da rün değil.
func base_items(slot := "") -> Array:
	return items.keys().filter(func(id: String) -> bool:
		return items[id].has("temel") and not items[id].has("sabit") and (slot == "" or items[id]["yuva"] == slot) and _ours(id))

## Başka sınıfın silahı düşmez.
func _ours(id: String) -> bool:
	if class_id != "" and items[id].get("kahraman", class_id) != class_id: # Kahraman setinin ortak parçası da yalnız sahibine düşer.
		return false
	return ClassGear.fits(items[id], class_id if class_id != "" else "CHR_001")

## Seviyesi yeten eşyalardan; bölgeye yakın olan daha sık. Hiçbiri yetmezse en düşüğü.
func _by_level(ids: Array, ilvl: int) -> String:
	var weights := {}
	var lowest: String = ids[0]
	for id: String in ids:
		var q := int(items[id].get("seviye", 1))
		if q <= ilvl:
			weights[id] = float(items[id].get("siklik", 1.0)) / (1.0 + float(ilvl - q) / float(rules["taban_yayilim"]))
		if q < int(items[lowest].get("seviye", 1)):
			lowest = id
	return _pick(weights) if not weights.is_empty() else lowest

## `ilvl` verilmezse bölgenin seviyesi. `slot`: yalnız o yuvanın eşyası (kumar).
func make_item(rarity: String, ilvl := 0, slot := "") -> Dictionary:
	var at := ilvl if ilvl > 0 else level
	if NAMED.has(rarity):
		var named := fixed_items(rarity).filter(func(id: String) -> bool: return slot == "" or items[id]["yuva"] == slot)
		named = named.filter(func(id: String) -> bool: return int(items[id].get("seviye", 1)) <= at + int(rules["adli_pay"]))
		if named.is_empty():
			named = fixed_items(rarity) if slot == "" else []
		if not named.is_empty():
			return {"item": _by_level(named, at + int(rules["adli_pay"])), "nadirlik": rarity, "ekler": [], "tanimli": false, "seviye": at}
		rarity = "nadir"
	var id := _by_level(base_items(slot), at)
	var item := {"item": id, "nadirlik": rarity, "ekler": roll_affixes(items[id]["yuva"], rarity, at), "tanimli": rarity == "siradan", "seviye": at}
	if rarity == "nadir":
		item["ad"] = [rng.randi_range(1, 16), rng.randi_range(1, 16)]
	var most := mini(int(items[id].get("yuva_sayisi", 0)), 1 + at / int(rules["yuva_seviye"]))
	if most > 0 and rng.randf() < float(rules["yuva_sans"].get(rarity, 0.0)):
		var holes: Array = []
		holes.resize(rng.randi_range(1, most))
		holes.fill("")
		item["yuvalar"] = holes
	return item

## Ek çekme: seviye ve yuva süzer, aynı gruptan iki ek gelmez, ön ve son ek sayısı sınırlıdır.
func roll_affixes(slot: String, rarity: String, ilvl: int) -> Array:
	var span: Array = rules["ek_sayisi"][rarity]
	var side_limit := 1 if rarity == "buyulu" else 2
	var sides := {"on": 0, "son": 0}
	var groups := {}
	var out: Array = []
	for n in rng.randi_range(int(span[0]), int(span[1])):
		var pool := {}
		for id: String in affixes:
			var a: Dictionary = affixes[id]
			if int(a["seviye"]) > ilvl or groups.has(a["grup"]) or sides[a["tur"]] >= side_limit or not (a["yuvalar"] as Array).has(slot) or (rules["kapali_ekler"] as Array).has(id) or class_id != "" and a.get("kahraman", class_id) != class_id:
				continue
			pool[id] = float(a["siklik"]) * _fresh(id, slot, ilvl)
		if pool.is_empty():
			break
		var picked := _pick(pool)
		var a: Dictionary = affixes[picked]
		groups[a["grup"]] = true
		sides[a["tur"]] += 1
		out.append([picked, roll_value(a)])
	return out

## Normal'in ötesinde, daha iyisi çıkabilen ek seyrekleşir: Cehennem'in eşyası ilk bölgenin ekleriyle dolmaz.
func _fresh(id: String, slot: String, ilvl: int) -> float:
	if ilvl <= int(Growth.rules()["seviye"]):
		return 1.0
	if not _better.has(id):
		var a: Dictionary = affixes[id]
		_better[id] = affixes.values().filter(func(b: Dictionary) -> bool: return b["stat"] == a["stat"] and b["tur"] == a["tur"] and int(b["seviye"]) > int(a["seviye"]))
	var out := 1.0
	for b: Dictionary in _better[id]:
		if int(b["seviye"]) <= ilvl and (b["yuvalar"] as Array).has(slot):
			out *= float(rules.get("ek_eskime", 1.0))
	return out

func roll_value(a: Dictionary) -> float:
	var step := 1.0 if absf(float(a["max"])) >= 1.0 else (0.1 if a["stat"] == "can_dolum" else 0.01)
	return snappedf(rng.randf_range(a["min"], a["max"]), step)

## Taş ya da rün: seviyesi yetenlerden; üst kademe seyrek.
func make_gem(kind: String, ilvl := 0) -> Dictionary:
	var at := ilvl if ilvl > 0 else level
	var ids: Array = items.keys().filter(func(id: String) -> bool: return items[id]["yuva"] == kind)
	var weights := {}
	for id: String in ids:
		if int(items[id]["seviye"]) <= at:
			weights[id] = 1.0 / float(items[id].get("sira", int(items[id].get("kademe", 1)) * 2))
	return {"item": _pick(weights) if not weights.is_empty() else ids[0], "nadirlik": kind, "ekler": [], "tanimli": true}

func _entry(item: Dictionary) -> Dictionary:
	return {"tur": "esya", "esya": item}

## Ganimeti belirleyen veri: bölünen canavarın ganimetini yalnız son parçası, bölünmemiş gibi bırakır (enemies/traits.gd portion).
static func yield_of(monster: Dictionary) -> Dictionary:
	return monster.merged({"ganimetsiz": true}) if monster.has("bolundu") else monster.merged(monster.get("ganimet", {}), true)

## Ölen canavardan düşenler: {"tur": "altin"|"tomar"|"esya", ...}
func drops(monster: Dictionary, luck: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	monster = yield_of(monster)
	if monster.has("ganimetsiz"): # Çağrılan yavru, yankı.
		return out
	var champion: bool = monster.get("sampiyon", false)
	var unique: bool = monster.get("benzersiz", false)
	var boss := monster.has("evre_esikleri")
	var at := level + int(rules["rutbe_seviye"][3 if boss else (2 if unique else int(champion))])
	if champion or rng.randf() < float(rules["altin_sans"]):
		var amount := rng.randi_range(int(rules["altin"][0]), int(rules["altin"][1]))
		out.append({"tur": "altin", "miktar": maxi(int(amount * float(monster["tecrube"]) * gold_scale * (1.0 + gold_find)), 1)})
	if rng.randf() < float(rules.get("iksir_sans", 0.0)):
		out.append({"tur": "iksir", "cins": "can" if rng.randf() < 0.6 else "mana"})
	if rng.randf() < float(rules.get("donus_sans", 0.0)):
		out.append({"tur": "donus"})
	if rng.randf() < float(rules["tomar_sans"]):
		out.append({"tur": "tomar"})
	for kind: String in ["tas", "run"]:
		if rng.randf() < float(rules[kind + "_sans"]) * (float(rules["rutbe_tas"]) if champion else 1.0):
			out.append(_entry(make_gem(kind, at)))
	var count := int(rules["benzersiz_adet" if unique else "sampiyon_adet"]) if champion else int(rng.randf() < float(rules["dusman_sans"]))
	for n in count:
		var rarity := roll_rarity(luck)
		# Şampiyonun ilk eşyası en az büyülü.
		if champion and n == 0 and rarity == "siradan":
			rarity = "buyulu"
		if n == 0 and unique:
			rarity = "benzersiz" if rng.randf() < float(rules.get("benzersiz_sans", 0.0)) else "nadir"
		# Boss her zaman adlı bir eşya bırakır.
		if n == 0 and boss:
			rarity = "benzersiz" if boss_sure >= 1.0 or rng.randf() < boss_sure else "nadir"
		if n == 0 and boss and rarity == "benzersiz" and not own_items(monster.get("id", "")).is_empty():
			var mine := own_items(monster.get("id", ""))
			out.append(_entry({"item": mine[rng.randi_range(0, mine.size() - 1)], "nadirlik": "benzersiz", "ekler": [], "tanimli": true, "seviye": at}))
			continue
		out.append(_entry(make_item(rarity, at)))
	if due:
		out = out.filter(func(e: Dictionary) -> bool: return e["tur"] != "altin")
		for e: Dictionary in out.filter(func(e: Dictionary) -> bool: return e["tur"] == "esya"):
			out.append(_entry(make_gem(e["esya"]["nadirlik"], at) if e["esya"]["nadirlik"] in ["tas", "run"] else make_item(e["esya"]["nadirlik"], at)))
	return out
