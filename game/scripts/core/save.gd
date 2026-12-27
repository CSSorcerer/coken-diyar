extends RefCounted
## Kahraman kaydı (GDD 11): geçici dosya -> yedek -> ad değiştirme. Bozuksa yedek açılır.

const VERSION := 1
const PATH := "user://save.json"

static func snapshot(hero: RefCounted, inventory: RefCounted, book: RefCounted, game_version: String, stash: RefCounted = null, quests: Dictionary = {}) -> Dictionary:
	return {"save_version": VERSION, "game_version": game_version, "kahraman": {
		"sinif": hero.base["id"], "seviye": hero.level, "tecrube": hero.xp,
		"puan": hero.points, "yetenek_puani": hero.skill_points, "nitelik": hero.spent,
		"yetenekler": book.ranks, "yuvalar": book.slots,
		"canta": inventory.bag, "kusanilan": inventory.equipped,
		"altin": inventory.gold, "tomar": inventory.scrolls, "kemer": inventory.belt,
		"donus": inventory.portals, "sandik": stash.bag if stash else [], "gorevler": quests,
		"gecitler": hero.waypoints, "sifirlandi": hero.reset_used,
	}}

## Kaydı yeni kurulmuş nesnelere uygular. Bilinmeyen kimlik atlanır.
static func apply(data: Dictionary, hero: RefCounted, inventory: RefCounted, book: RefCounted, stash: RefCounted = null) -> void:
	var k: Dictionary = data["kahraman"]
	hero.level = int(k["seviye"])
	hero.xp = float(k["tecrube"])
	hero.skill_points = int(k["yetenek_puani"])
	# Geçitlerden önceki kayıtlar mezarlıkta başlıyordu.
	hero.waypoints = k.get("gecitler", ["MAP_009", "MAP_001"])
	hero.reset_used = bool(k.get("sifirlandi", false))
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
		book.ranks[id] = int(k["yetenekler"][id])
		var s: Dictionary = book.skills[id]
		if s["tur"] == "pasif":
			book.stats.add(s["stat"], float(s["artis"]) * book.ranks[id])
	for slot in 2:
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
	return true

static func write(data: Dictionary, path := PATH) -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	if FileAccess.file_exists(path) and not read_file(path).is_empty():
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(temp, path) == OK

## Kahramanı siler (yeni kahraman).
static func erase(path := PATH) -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)

## Geçerli kayıt yoksa {}.
static func read(path := PATH) -> Dictionary:
	var data := read_file(path)
	return data if not data.is_empty() else read_file(path + ".bak")

static func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not (json.data is Dictionary):
		return {}
	var data: Dictionary = json.data
	return data if data.has("kahraman") else {}
