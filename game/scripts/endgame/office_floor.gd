extends RefCounted
## Ölü Mektuplar Dairesi'nin katları (GDD 19 "Oyun sonu"): katın haritası, şerhleri ve ödülü. Sayılar MAP_020 `kademe`dedir; sahne bilmez.

## `n`. katta geçerli şerhler: `serh_her` katta bir yenisi eklenir; `serh_en_cok` dolunca en eskisinin üstü çizilir.
static func notes(order: Array, n: int, cfg: Dictionary) -> Array:
	var count := n / int(cfg["serh_her"])
	var out: Array = []
	for k in range(maxi(count - int(cfg["serh_en_cok"]), 0), count):
		out.append(order[k % order.size()])
	return out

## Bu katta yeni eklenen şerh; yoksa "".
static func fresh(order: Array, n: int, cfg: Dictionary) -> String:
	return notes(order, n, cfg)[-1] if n > 0 and n % int(cfg["serh_her"]) == 0 else ""

## Şerhlerin bir seferlik sırası.
static func shuffled(cfg: Dictionary, rng: RandomNumberGenerator) -> Array:
	var out: Array = (cfg["serhler"] as Dictionary).keys()
	for n in range(out.size() - 1, 0, -1):
		var k := rng.randi_range(0, n)
		var keep: Variant = out[n]
		out[n] = out[k]
		out[k] = keep
	return out

static func strength(n: int, cfg: Dictionary) -> float:
	return pow(1.0 + float(cfg["guc_artis"]), n - 1)

## Katın haritası: bölgenin kopyası, boyu, canavarları, gücü ve şerhlerin değiştirdikleriyle.
static func plan(map: Dictionary, n: int, active: Array, rng: RandomNumberGenerator) -> Dictionary:
	var cfg: Dictionary = map["kademe"]
	var out := map.duplicate(true)
	var sizes: Array = []
	for row: Array in cfg["boyut"]:
		if n >= int(row[0]):
			sizes = row[1]
	var size: Array = sizes[rng.randi_range(0, sizes.size() - 1)]
	out["boyut"] = size
	out["baslangic"] = [0 if int(size[0]) % 2 else -12, int(size[1]) * 12 - 6] # Alt sıranın ortası.
	var rooms := int(size[0]) * int(size[1])
	out["obek"]["sayi"] = roundi(rooms * float(cfg["oda_obek"]))
	out["obek"]["benzersiz"] = maxi(roundi(rooms * float(cfg["oda_benzersiz"])), 1)
	out["kat"] = n
	out["kat_guc"] = strength(n, cfg)
	out["esya_seviyesi"] = mini(int(map["esya_seviyesi"]) + (n - 1) * int(cfg["seviye_art"]), int(cfg["seviye_en_cok"]))
	var pool: Array = out["dusmanlar"]
	var must: Array = []
	for id: String in active:
		var note: Dictionary = cfg["serhler"][id]
		pool = pool.filter(func(e: String) -> bool: return not note.get("cikar", []).has(e))
		must += note.get("ekle", [])
		out.merge(note.get("harita", {}), true)
		out["obek"].merge(note.get("obek", {}), true)
		out["mekanik"] = out["mekanik"] + note.get("mekanik", [])
	while pool.size() > int(cfg["tur"]): # Katta en çok üç tür: her biri bir çizim, her kat başka bir yüz.
		var free := pool.filter(func(e: String) -> bool: return not must.has(e))
		pool.erase(free[rng.randi_range(0, free.size() - 1)])
	out["dusmanlar"] = pool
	return out

## Katı bitirmek için kesilecek canavar.
static func quota(total: int, cfg: Dictionary) -> int:
	return ceili(total * float(cfg["pay"]))

## Yeniden girişte başlanabilecek katlar: 1 ve bitirilen her üç katın bir sonrası.
static func landings(deepest: int, cfg: Dictionary) -> Array:
	var out: Array = [1]
	var step := int(cfg["serh_her"])
	for n in range(step + 1, deepest + 2, step):
		out.append(n)
	return out

## Katın kolisi: {"altin": sayı, "esyalar": [eşya]}. Her şerh bir eşya daha koyar; Taksa altını eşyaya çevirir.
static func reward(loot: RefCounted, n: int, active: Array, cfg: Dictionary, coin: float) -> Dictionary:
	var rule: Dictionary = cfg["odul"]
	var due := has_rule(active, "taksa", cfg)
	var count := int(rule["esya"]) + active.size() * int(rule["serh_esya"]) + n / int(rule["kat_esya"])
	var items: Array = []
	for k in count * (2 if due else 1):
		var rarity := "nadir" if k == 0 or loot.rng.randf() < float(rule["nadir"]) else "buyulu"
		if k == 0 and n % int(rule["adli_her"]) == 0:
			rarity = "set" if loot.rng.randf() < 0.4 else "benzersiz"
		items.append(loot.make_item(rarity, loot.level + 2))
	if n % int(rule["tas_her"]) == 0:
		items.append(loot.make_gem("run" if n % (int(rule["tas_her"]) * 2) == 0 else "tas", loot.level))
	for item: Dictionary in items:
		item["tanimli"] = true # Daire her kolinin içindekini yazar.
	return {"altin": 0 if due else roundi(float(rule["altin"]) * coin), "esyalar": items}

static func has_rule(active: Array, rule: String, cfg: Dictionary) -> bool:
	return active.any(func(id: String) -> bool: return cfg["serhler"][id].get("kural", "") == rule)

## Kayıp Eşya'nın (MAP_022) benzersizleri kaybolmuş şeylerin adını taşır.
static func lost_names(s: RefCounted) -> void:
	var names := {}
	for i: int in s.count():
		if s.title[i] != "":
			if not names.has(s.pack[i]):
				names[s.pack[i]] = TranslationServer.translate("UI_LOST_%d" % (names.size() % 4 + 1))
			s.title[i] = names[s.pack[i]]
	for i: int in s.count():
		if s.mind[i].has("efendi") and names.has(s.pack[i]):
			s.mind[i]["efendi"] = names[s.pack[i]]
