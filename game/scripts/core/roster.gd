extends RefCounted
## Kayıttaki kahramanlar (GDD 11): bir dosyada en çok sekiz kahraman, ortak sandık. Yazma: geçici dosya -> yedek -> ad değiştirme.

const Migrations := preload("res://game/scripts/core/migrations.gd")
const LIMIT := 8
const NAME_LIMIT := 14

static var _cache := {} ## Yol -> en son yazılan içerik: her kayıtta dosya yeniden okunmasın.

static func blank() -> Dictionary:
	return {"save_version": Migrations.VERSION, "game_version": "", "secili": 0, "sonraki": 1, "kahramanlar": [], "sandik": []}

## Bozuksa yedek açılır; ikisi de yoksa {}.
static func read(path: String) -> Dictionary:
	var data := read_file(path)
	if data.is_empty():
		data = read_file(path + ".bak")
	if data.is_empty():
		return {}
	if int(data.get("save_version", 1)) < Migrations.VERSION:
		# Eski biçimdeki dosya olduğu gibi bir kenarda da durur.
		var copy := "%s_v%d.json" % [path.get_basename(), int(data.get("save_version", 1))]
		if path.begins_with("user://") and not FileAccess.file_exists(copy):
			DirAccess.copy_absolute(path, copy)
		data = Migrations.upgrade(data)
	_cache[path] = data
	return data

static func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not (json.data is Dictionary):
		return {}
	var data: Dictionary = json.data
	return data if data.has("kahraman") or data.has("kahramanlar") else {}

static func open(path: String) -> Dictionary:
	if not _cache.has(path):
		var data := read(path)
		_cache[path] = data if not data.is_empty() else blank()
	return _cache[path]

static func store(data: Dictionary, path: String) -> bool:
	_cache[path] = data
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	if FileAccess.file_exists(path) and not read_file(path).is_empty():
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(temp, path) == OK

static func erase(path: String) -> void:
	_cache.erase(path)
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)

## Seçili kahraman; yoksa {}.
static func current(data: Dictionary) -> Dictionary:
	for hero: Dictionary in data.get("kahramanlar", []):
		if int(hero["no"]) == int(data["secili"]):
			return hero
	return {}

static func clean_name(raw: String) -> String:
	var out := ""
	for letter in raw.strip_edges():
		if letter.to_upper() != letter.to_lower() or letter in [" ", "'", "-"]:
			out += letter
	return out.strip_edges().left(NAME_LIMIT)

## Yeni kahramanı ekler ve seçer; yer yoksa 0. Kahramanın geri kalanı ilk kayıtta yazılır.
static func create(name: String, hero_class: String, path: String) -> int:
	var data := open(path)
	if (data["kahramanlar"] as Array).size() >= LIMIT:
		return 0
	var no := int(data["sonraki"])
	data["sonraki"] = no + 1
	data["kahramanlar"].append({"no": no, "ad": clean_name(name), "sinif": hero_class, "yeni": true})
	data["secili"] = no
	store(data, path)
	return no

static func select(no: int, path: String) -> bool:
	var data := open(path)
	for hero: Dictionary in data["kahramanlar"]:
		if int(hero["no"]) == no:
			data["secili"] = no
			return store(data, path)
	return false

## Siler; seçili olan gittiyse en son oynanan seçilir. Sandık kalır.
static func remove(no: int, path: String) -> void:
	var data := open(path)
	data["kahramanlar"] = (data["kahramanlar"] as Array).filter(func(h: Dictionary) -> bool: return int(h["no"]) != no)
	if int(data["secili"]) == no:
		data["secili"] = 0
		var latest := -1.0
		for hero: Dictionary in data["kahramanlar"]:
			if float(hero.get("son", 0.0)) > latest:
				latest = float(hero.get("son", 0.0))
				data["secili"] = int(hero["no"])
	store(data, path)
