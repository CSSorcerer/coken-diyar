extends RefCounted
## Kaydı dosyaya verme ve dosyadan alma. Dosya biçimi save.json'ın kendisidir; ağ kullanılmaz. Ekranı ui/care_screen.gd.
## Dışarıdan gelen dosya elle değiştirilmiş olabilir: `check` oyunun okuduğu her alanın türüne ve aralığına bakar.
## Bilinmeyen alan, eşya ve ek korunur; yalnız oyunun açamayacağı dosya geri çevrilir, zararsız tutarsızlık onarılır.

const Roster := preload("res://game/scripts/core/roster.gd")
const Inventory := preload("res://game/scripts/items/inventory.gd")
const Parked := preload("res://game/scripts/items/parked.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const World := preload("res://game/scripts/core/world.gd")
const PATH := "user://save.json"
const CAP := 4 * 1024 * 1024 ## Dolu bir kayıt 1 MB'ın altındadır (bayt).
const MUCH := 1e12
const LEVEL := 100 ## Kahraman seviyesinin kaba sınırı; oyundaki en yüksek 60.
const NEEDED := {"seviye": [1, LEVEL], "tecrube": [0, MUCH], "puan": [0, 10000], "yetenek_puani": [0, 10000], "altin": [0, MUCH], "tomar": [0, MUCH]}

static var _where := "" ## Bozuk bulunan ilk yer (sınama için).

## {"hata": "" ya da UI_CARE_ERR_..., "yer", "veri": yazılmaya hazır kayıt, "ozet": [{"ad", "sinif", "seviye"}]}.
static func check(text: String) -> Dictionary:
	if text.length() > CAP:
		return {"hata": "UI_CARE_ERR_BIG"}
	var seen := Roster.examine(text.trim_prefix("\ufeff"))
	if seen["durum"] != "iyi":
		return {"hata": "UI_CARE_ERR_NEWER" if seen["durum"] == "yeni" else "UI_CARE_ERR_BROKEN"}
	_where = ""
	var data: Dictionary = seen["veri"]
	data = Roster.Migrations.upgrade(data)
	data["save_version"] = Roster.Migrations.VERSION
	_all(data)
	if _where != "":
		return {"hata": "UI_CARE_ERR_BROKEN", "yer": _where}
	return {"hata": "", "veri": data, "ozet": summary(data)}

static func summary(data: Dictionary) -> Array:
	return (data["kahramanlar"] as Array).map(func(h: Dictionary) -> Dictionary: return {"ad": h["ad"], "sinif": h["sinif"], "seviye": int(h.get("seviye", 1))})

## Bellekteki kayıt: diske yazılamıyorsa bile oyuncunun elindeki son hâl çıkar.
static func export_text(path := PATH) -> String:
	return JSON.stringify(Roster.open(path))

static func file_name() -> String:
	return "coken-diyar-save-%s.json" % Time.get_date_string_from_system()

## Önce şimdiki kaydı saklar, sonra `data`yı yerine yazar. Olmazsa neden (UI_CARE_ERR_...); eski kayıt yerinde kalır.
## Çağıran, sahnedeki kahraman üstüne yazmasın diye önce Save.hold'u açar.
static func replace(data: Dictionary, path := PATH) -> String:
	for place: String in [path, path + ".bak"]: # Asıl dosya bozuksa oyun yedekten açılmıştır.
		if Roster.look(place)["durum"] == "iyi":
			if Roster.keep(place, "import", path) == "":
				return "UI_CARE_ERR_BACKUP"
			break
	var had: Variant = Roster._cache.get(path)
	if Roster.store(data, path):
		return ""
	if had == null:
		Roster._cache.erase(path)
	else:
		Roster._cache[path] = had
	return "UI_CARE_ERR_BACKUP" if Roster.fault == "kenar" else "UI_CARE_ERR_WRITE"

# --- Biçim denetimi. Her adım doğru/yanlış döner, ilk yanlışın yeri `_where`dedir. ---

static func _ok(good: bool, where: String) -> bool:
	if not good and _where == "":
		_where = where
	return good

static func _num(v: Variant, low: float, high: float) -> bool:
	return (v is float or v is int) and is_finite(v) and v >= low and v <= high

static func _words(v: Variant) -> bool:
	return v is Array and (v as Array).all(func(w: Variant) -> bool: return w is String)

## İçeriğin verisi; bilinmiyorsa {}.
static func _content(folder: String, id: String) -> Dictionary:
	var path := "res://data/%s/%s.json" % [folder, id]
	if not id.is_valid_ascii_identifier() or not FileAccess.file_exists(path):
		return {}
	return JSON.parse_string(FileAccess.get_file_as_string(path))

static func _all(data: Dictionary) -> void:
	if not data.get("game_version") is String:
		data["game_version"] = ""
	var heroes: Array = data["kahramanlar"]
	_ok(heroes.size() <= Roster.LIMIT, "kahraman_sayisi")
	_ok(_num(data["secili"], 0, 1e9) and _num(data["sonraki"], 0, 1e9), "secili/sonraki")
	_bag(data["sandik"], "sandik")
	_parked(data.get("sandik_kenar", []), "sandik_kenar")
	var used := {}
	for hero: Dictionary in heroes:
		if _where != "":
			return
		var no: Variant = hero["no"]
		if _ok(_num(no, 1, 1e9) and int(no) == no and not used.has(int(no)), "no"):
			used[int(no)] = true
			_hero(hero)
	if _where != "":
		return
	data["sonraki"] = maxi(int(data["sonraki"]), (used.keys().max() if not used.is_empty() else 0) + 1)
	if not used.has(int(data["secili"])): # Seçili olan yok: en son oynanan.
		var latest := -1.0
		data["secili"] = 0
		for hero: Dictionary in heroes:
			if float(hero.get("son", 0.0)) > latest:
				latest = float(hero.get("son", 0.0))
				data["secili"] = int(hero["no"])

static func _hero(hero: Dictionary) -> void:
	_ok(not _content("characters", hero["sinif"]).is_empty(), "sinif")
	if _ok(hero.get("ad", "") is String, "ad"):
		var clean := Roster.clean_name(String(hero.get("ad", "")).left(200))
		hero["ad"] = clean if clean != "" else "Courier"
	var fresh := hero.has("yeni") # Açılmış ama hiç oynanmamış: geri kalan alanlar henüz yok.
	for key: String in NEEDED:
		if hero.has(key) or not fresh:
			_ok(_num(hero.get(key), NEEDED[key][0], NEEDED[key][1]), key)
	for key: String in ["donus", "oynama_sn", "son"]:
		_ok(_num(hero.get(key, 0), 0, MUCH), key)
	for key: String in ["nitelik", "yetenekler", "kusanilan"]:
		if not _ok(hero.get(key, {} if fresh else null) is Dictionary, key):
			return
	for key: String in ["yuvalar", "canta", "kemer"]:
		if not _ok(hero.get(key, [] if fresh else null) is Array, key):
			return
	for n: Variant in (hero.get("nitelik", {}) as Dictionary).values() + (hero.get("yetenekler", {}) as Dictionary).values():
		_ok(_num(n, 0, 1000), "nitelik/yetenek")
	if _ok(_words(hero.get("yuvalar", [])), "yuvalar") and hero.has("yuvalar"):
		hero["yuvalar"] = (hero["yuvalar"] as Array).map(func(id: String) -> String: return id if _content("skills", id).get("tur", "aktif") == "aktif" else "")
	_ok((hero.get("kemer", []) as Array).size() <= 20 and (hero.get("kemer", []) as Array).all(func(p: Variant) -> bool: return p is String and p in ["can", "mana"]), "kemer")
	_bag(hero.get("canta", []), "canta")
	for slot: String in hero.get("kusanilan", {}):
		if _ok(Inventory.SLOTS.has(slot), "kusanilan"):
			_item(hero["kusanilan"][slot], "kusanilan")
	_parked(hero.get("kenar", []), "kenar")
	_tiers(hero)

## Denemesi ayrı tutulan alanlar (attempts.gd) ve yolculuk (journey.gd).
static func _tiers(hero: Dictionary) -> void:
	_ok(World.TIERS.has(hero.get("zorluk", "normal")), "zorluk")
	var open: Variant = hero.get("denemeler", ["normal"])
	_ok(_words(open) and open.has("normal") and (open as Array).all(func(id: String) -> bool: return World.TIERS.has(id)), "denemeler")
	var road: Variant = hero.get("yolculuk", {})
	if not _ok(road is Dictionary, "yolculuk"):
		return
	_each(hero, "gorevler", func(v: Variant) -> bool: return v is Dictionary and (v as Dictionary).keys().all(func(id: String) -> bool: return _quest(id, v[id])))
	_each(hero, "gecitler", _words)
	_each(hero, "sifirlandi", func(v: Variant) -> bool: return v is bool or _num(v, 0, 1))
	for key: String in ["boss", "ekran"]:
		_each(road, key, _words)
	_each(road, "konak", func(v: Variant) -> bool: return v is String)
	_each(road, "kat", func(v: Variant) -> bool: return _num(v, 0, 1e6))
	_ok(_words(road.get("mektup", [])) and _words(road.get("soz", [])), "mektup/soz")
	_ok(road.get("son", "") is String and road.get("son", "") in ["", "teslim", "iade"], "son")
	_ok(_num(road.get("deneme", 0), 0, 1e6) and _num(road.get("emanet_altin", 0), 0, MUCH), "deneme/emanet_altin")
	_items(road.get("emanet", []), "emanet")
	var parcel: Variant = road.get("koli", {})
	if _ok(parcel is Dictionary, "koli") and not parcel.is_empty():
		_ok(_num(parcel.get("altin"), 0, MUCH) and parcel.get("mektup", "") is String, "koli")
		_items(parcel.get("esyalar"), "koli")
	if _where != "":
		return
	for tier: String in hero.get("gecitler", {}): # Yolun başı her zaman bilinir; ekranlar ilk taşa güvenir.
		if World.TIERS.has(tier) and not (hero["gecitler"][tier] as Array).has("MAP_009"):
			(hero["gecitler"][tier] as Array).push_front("MAP_009")

## `key` alanı deneme -> değer sözlüğüdür; bilinen denemelerin değeri `good` olmalı.
static func _each(from: Dictionary, key: String, good: Callable) -> void:
	if from.has(key) and _ok(from[key] is Dictionary, key):
		for tier: String in World.TIERS:
			_ok(not from[key].has(tier) or good.call(from[key][tier]), key)

static func _quest(id: String, q: Variant) -> bool:
	if not (q is Dictionary and q.get("durum") is String and q["durum"] in ["aktif", "hazir", "bitti"] and _num(q.get("sayi"), 0, 1e6) and _words(q.get("yer", [])) and _num(q.get("kalan", 0), -1e6, 1e6)):
		return false
	var def := _content("quests", id)
	if def.get("tur", "") == "tasi" and q["durum"] == "aktif" and not q.has("kalan"):
		q["kalan"] = def["sure"]
	return true

static func _bag(list: Variant, where: String) -> void:
	if not _ok(list is Array, where):
		return
	for entry: Variant in list:
		if not _ok(entry is Dictionary and _num(entry.get("x"), 0, Inventory.WIDTH - 1) and _num(entry.get("y"), 0, Parked.DEEPEST), where):
			return
		_item(entry.get("esya"), where)

static func _items(list: Variant, where: String) -> void:
	if _ok(list is Array, where):
		for item: Variant in list:
			_item(item, where)

static func _item(item: Variant, where: String) -> void:
	if not _ok(item is Dictionary and item.get("item") is String and item.get("nadirlik") is String and ItemText.INKS.has(item["nadirlik"]) and item.get("tanimli") is bool and item.get("ekler") is Array, where + ": esya"):
		return
	_ok((item["ekler"] as Array).all(_affix) and _parts_ok(item.get("kenar", {})), where + ": ek")
	_ok(_num(item.get("seviye", 1), 0, 1000) and item.get("soz", "") is String, where + ": esya_seviyesi")
	var name: Variant = item.get("ad", [1, 1])
	_ok(name is Array and name.size() == 2 and _num(name[0], 0, 1000) and _num(name[1], 0, 1000), where + ": esya_adi")
	if item.has("yuvalar") and _ok(_words(item["yuvalar"]) and item["yuvalar"].size() <= 10, where + ": yuva"):
		item["yuvalar"] = (item["yuvalar"] as Array).map(func(id: String) -> String: # Taş olmayan şey yuvada durmaz; bilinmeyene dokunulmaz.
			var data := _content("items", id)
			return id if data.is_empty() or data.has("yuvada") else "")

## Kenarda duran eşyalar (items/parked.gd): [{"esya", "yer", "x", "y"}]; yeri çanta değilse x ve y aranmaz.
static func _parked(list: Variant, where: String) -> void:
	if not _ok(list is Array, where):
		return
	for one: Variant in list:
		if not _ok(one is Dictionary and one.get("yer") is String and (one["yer"] != Parked.GRID or _num(one.get("x"), 0, 1000) and _num(one.get("y"), 0, Parked.DEEPEST)), where):
			return
		_item(one.get("esya"), where)

## Eşyanın içindeki kenar: tanınmayan ekler [[sıra, ek]] ve taşlar [[sıra, kimlik]].
static func _parts_ok(aside: Variant) -> bool:
	if not (aside is Dictionary and aside.get("ekler", []) is Array and aside.get("yuvalar", []) is Array):
		return false
	var row := func(r: Variant) -> bool: return r is Array and r.size() == 2 and _num(r[0], 0, 1000)
	return (aside.get("ekler", []) as Array).all(func(r: Variant) -> bool: return row.call(r) and _affix(r[1])) and (aside.get("yuvalar", []) as Array).all(func(r: Variant) -> bool: return row.call(r) and r[1] is String)

static func _affix(e: Variant) -> bool:
	return e is Array and e.size() >= 2 and e[0] is String and _num(e[1], -1e6, 1e6)
