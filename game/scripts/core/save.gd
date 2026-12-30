extends RefCounted
## Kahramanın kayda dönüşmesi ve geri kurulması (GDD 11). Dosya ve kahraman listesi roster.gd'dedir.

const Roster := preload("res://game/scripts/core/roster.gd")
const Attempts := Roster.Migrations.Attempts
const VERSION := Roster.Migrations.VERSION
const PATH := "user://save.json"

static var hold := false ## Kahraman seçilmeden (ilk açılış) kendiliğinden kayıt yapılmaz.
static var _clock := 0.0
static var _bound := "" ## Sahnedeki kahraman ve denemesi, yalnız `_bound_path` dosyası için; sahne yokken (sınama) bakılmaz.
static var _bound_path := ""

## Sahne kurulurken: bundan sonra yalnız bu kahraman yazılır. Seçim değişip sahne yeniden kurulurken eskisi yenisinin üstüne yazamaz.
static func bind(path := PATH) -> void:
	_bound_path = path
	_bound = _mark(Roster.current(Roster.open(path)))

static func _mark(hero: Dictionary) -> String:
	return "%d:%s" % [int(hero.get("no", 0)), hero.get("zorluk", "normal")]

static func snapshot(hero: RefCounted, inventory: RefCounted, book: RefCounted, game_version: String, stash: RefCounted = null, quests: Dictionary = {}) -> Dictionary:
	return {"save_version": VERSION, "game_version": game_version, "kahraman": {
		"sinif": hero.base["id"], "seviye": hero.level, "tecrube": hero.xp,
		"puan": hero.points, "yetenek_puani": hero.skill_points, "nitelik": hero.spent,
		"yetenekler": book.ranks, "yuvalar": book.slots,
		"canta": inventory.bag, "kusanilan": inventory.equipped,
		"altin": inventory.gold, "tomar": inventory.scrolls, "kemer": inventory.belt,
		"donus": inventory.portals, "sandik": stash.bag if stash else [], "gorevler": quests,
		"gecitler": hero.waypoints, "sifirlandi": hero.reset_used,
		"yolculuk": hero.journey.pack(), "zorluk": hero.difficulty, "denemeler": hero.attempts,
	}}

## Kaydı yeni kurulmuş nesnelere uygular. Bilinmeyen kimlik atlanır.
static func apply(data: Dictionary, hero: RefCounted, inventory: RefCounted, book: RefCounted, stash: RefCounted = null) -> void:
	var k: Dictionary = data["kahraman"]
	hero.title = k.get("ad", "")
	hero.level = int(k["seviye"])
	hero.xp = float(k["tecrube"])
	hero.skill_points = int(k["yetenek_puani"])
	# Geçitlerden önceki kayıtlar mezarlıkta başlıyordu.
	hero.waypoints = k.get("gecitler", ["MAP_009", "MAP_001"])
	hero.reset_used = bool(k.get("sifirlandi", false))
	hero.journey.unpack(k.get("yolculuk", {}))
	hero.difficulty = k.get("zorluk", "normal")
	hero.attempts = k.get("denemeler", ["normal"]).duplicate()
	# Nitelikler yeniden harcanarak uygulanır.
	var total := 0
	for attribute: String in k["nitelik"]:
		total += int(k["nitelik"][attribute])
	hero.points = total
	for attribute: String in k["nitelik"]:
		for n in int(k["nitelik"][attribute]):
			hero.spend(attribute)
	hero.points = int(k["puan"])
	for id: String in k["yetenekler"]:
		if not book.skills.has(id):
			continue
		book.raise(id, int(k["yetenekler"][id]))
	# Eski kayıtta 2 yuva vardı.
	for slot in mini(book.slots.size(), (k["yuvalar"] as Array).size()):
		var id: String = k["yuvalar"][slot]
		book.slots[slot] = id if book.ranks.has(id) else ""
	_fill(inventory, k["canta"])
	if stash:
		_fill(stash, k.get("sandik", []))
	inventory.portals = int(k.get("donus", inventory.portals))
	for slot: String in k["kusanilan"]:
		if _known(k["kusanilan"][slot], inventory):
			inventory.equipped[slot] = k["kusanilan"][slot]
	inventory.gold = int(k["altin"])
	inventory.scrolls = int(k["tomar"])
	inventory.belt.assign(k["kemer"])
	inventory.changed.emit()
	hero.refresh()
	hero.health.hp = hero.health.max_hp
	hero.health.mana = hero.health.max_mana

static func _fill(inventory: RefCounted, entries: Array) -> void:
	for entry: Dictionary in entries:
		if _known(entry["esya"], inventory):
			inventory.bag.append({"esya": entry["esya"], "x": int(entry["x"]), "y": int(entry["y"])})

static func _known(item: Dictionary, inventory: RefCounted) -> bool:
	if not inventory.items.has(item.get("item", "")):
		push_warning("Kayıtta bilinmeyen eşya: %s" % str(item))
		return false
	item["ekler"] = (item["ekler"] as Array).filter(func(e: Array) -> bool: return inventory.affixes.has(e[0]))
	if item.has("yuvalar"):
		item["yuvalar"] = (item["yuvalar"] as Array).map(func(id: String) -> String: return id if inventory.items.has(id) else "")
	if item.has("seviye"):
		item["seviye"] = int(item["seviye"])
	return true

## Seçili kahramanı dosyadaki yerine yazar; kahraman yoksa açar. Sandık bütün kahramanların ortak malıdır.
static func write(data: Dictionary, path := PATH) -> bool:
	if hold:
		return false
	var all := Roster.open(path)
	var hero := Roster.current(all)
	if path == _bound_path and _bound != _mark(hero):
		return false
	if hero.is_empty():
		Roster.create("Courier", data["kahraman"]["sinif"], path)
		hero = Roster.current(all)
	hero.erase("yeni")
	hero.merge(Attempts.fold(data["kahraman"], hero), true)
	all["sandik"] = hero.get("sandik", [])
	hero.erase("sandik")
	var now := Time.get_unix_time_from_system()
	var gap: float = now - _clock
	hero["oynama_sn"] = float(hero.get("oynama_sn", 0.0)) + (gap if gap > 0.0 and gap < 30.0 else 0.0)
	hero["son"] = now
	_clock = now
	all["save_version"] = VERSION
	all["game_version"] = data.get("game_version", "")
	if path == _bound_path:
		_bound = _mark(hero)
	return Roster.store(all, path)

## Bütün kahramanları siler.
static func erase(path := PATH) -> void:
	Roster.erase(path)

## Seçili kahramanın kaydı: {"kahraman": ...}; hiç oynanmamışsa ya da yoksa {}.
static func read(path := PATH) -> Dictionary:
	var all := Roster.read(path)
	var hero := Roster.current(all)
	if hero.is_empty() or hero.has("yeni"):
		return {}
	var copy := Attempts.unfold(hero)
	copy["sandik"] = (all["sandik"] as Array).duplicate(true)
	return {"save_version": VERSION, "game_version": all["game_version"], "kahraman": copy}

## Seçili kahramanın sınıfı; verisi henüz olmayan sınıf Kurye olarak açılır.
static func active_class(path := PATH) -> String:
	var id: String = Roster.current(Roster.open(path)).get("sinif", "CHR_001")
	return id if FileAccess.file_exists("res://data/characters/%s.json" % id) else "CHR_001"

## Seçili kahramanın denemesi (difficulty.gd: now).
static func active_tier(path := PATH) -> String:
	return Roster.current(Roster.open(path)).get("zorluk", "normal")

## Seçili kahramanı öbür denemeye geçirir; sahne ardından yeniden kurulur.
static func change_tier(id: String, path := PATH) -> bool:
	var all := Roster.open(path)
	Roster.current(all)["zorluk"] = id
	return Roster.store(all, path)

static func active_name(path := PATH) -> String:
	return Roster.current(Roster.open(path)).get("ad", "")
