extends RefCounted
## Kayıttaki kahramanlar (GDD 11): bir dosyada en çok sekiz kahraman, ortak sandık. Yazma: geçici dosya -> yedek -> ad değiştirme.

const Migrations := preload("res://game/scripts/core/migrations.gd")
const LIMIT := 8
const NAME_LIMIT := 14

static var _cache := {} ## Yol -> en son yazılan içerik: her kayıtta dosya yeniden okunmasın.
static var _last := {} ## Yol -> bu oturumda son yazılan metin: dosya hâlâ buysa yeniden denetlenmez.
static var _rival := {} ## Yol -> bu oturumda başka pencerenin kaydı saklandı mı.
static var closed := false ## Oyun başka pencerede sürüyor (one_window.gd): bu pencere bir daha yazmaz.
static var fault := "" ## Son yazma: "" oldu, "yazma" diske yazılamadı, "kenar" açılamayan eski dosya saklanamadığı için yazılmadı. Kasıtlı atlama (Save.hold, bind) buraya girmez.
static var aside: Array[Dictionary] = [] ## Bu oturumda saklanan, oyuncuya henüz söylenmemiş dosyalar: {"dosya", "neden": "broken" | "newer" | "partial" (bir kısmı okunamadı) | "other" (başka pencere yazmış)}.

static func blank() -> Dictionary:
	return {"save_version": Migrations.VERSION, "game_version": "", "secili": 0, "sonraki": 1, "kahramanlar": [], "sandik": []}

## Bozuksa yedek açılır; ikisi de yoksa {}. Açılamayan dosya `keep` ile ayrı adda saklanır.
static func read(path: String) -> Dictionary:
	if fault != "" and _cache.has(path): # Diske yazılamadı: dosya eskidir, doğrusu bellektekidir. Eskisi okunsaydı kahramanların sınıfı ve ilerlemesi karışırdı.
		return _cache[path]
	var data := {}
	var from := path
	for place: String in [path, path + ".bak"]:
		var seen := look(place)
		if seen["durum"] == "iyi":
			data = seen["veri"]
			from = place
			break
		if seen["durum"] != "yok" and path.begins_with("user://"):
			_set_aside(place, seen, path)
	if data.is_empty():
		return {}
	if int(data.get("save_version", 1)) < Migrations.VERSION:
		# Eski biçimdeki dosya olduğu gibi bir kenarda da durur.
		var copy := "%s_v%d.json" % [path.get_basename(), int(data.get("save_version", 1))]
		if path.begins_with("user://") and not FileAccess.file_exists(copy):
			DirAccess.copy_absolute(from, copy)
		data = Migrations.upgrade(data)
	_cache[path] = data
	return data

static func look(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"durum": "yok"}
	var text := FileAccess.get_file_as_string(path)
	if text == "" and FileAccess.get_open_error() == OK and FileAccess.get_size(path) <= 0:
		return {"durum": "yok"} # Boş dosyada saklanacak bir şey yok.
	return examine(text)

## Kayıt metni bu sürümde açılır mı: {"durum": "iyi" | "bozuk" | "yeni", "surum": int, "veri": Dictionary (yalnız iyi)}. Yalnız iskelete bakar, dosyaya dokunmaz.
static func examine(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return {"durum": "bozuk", "surum": 0}
	var data: Dictionary = json.data
	var version: Variant = data.get("save_version", 1)
	if not (version is float or version is int):
		return {"durum": "bozuk", "surum": 0}
	if int(version) > Migrations.VERSION:
		return {"durum": "yeni", "surum": int(version)}
	var ok := false
	if int(version) < 2:
		ok = data.get("kahraman") is Dictionary and _old_ok(data["kahraman"])
	elif data.get("kahramanlar") is Array and data.get("sandik") is Array:
		ok = data.has("secili") and data.has("sonraki") and (data["kahramanlar"] as Array).all(func(h: Variant) -> bool: return h is Dictionary and h.has("no") and h.get("sinif") is String and (int(version) > 2 or _old_ok(h)))
	return {"durum": "iyi", "surum": int(version), "veri": data} if ok else {"durum": "bozuk", "surum": int(version)}

## Eski biçimi çeviren kod (migrations.gd, attempts.gd) bu alanları sormadan okur.
static func _old_ok(hero: Dictionary) -> bool:
	return hero.get("sinif") is String and hero.get("sandik", []) is Array and hero.get("yolculuk", {}) is Dictionary and hero.get("zorluk", "normal") is String

## Saklanan dosyanın adı içeriğinden gelir: aynı dosya ikinci kez saklanmaz, farklısı öncekini ezmez.
static func kept_name(path: String, reason: String, md5: String) -> String:
	return "%s_kept_%s_%s.json" % [path.get_basename(), reason, md5.left(10)]

## Dosyayı olduğu gibi ayrı adla saklar. `reason`: "broken", "newer", "import", "other". Saklanan yolu döner, olmazsa "".
static func keep(from: String, reason: String, path: String) -> String:
	var bytes := FileAccess.get_file_as_bytes(from)
	var spot := kept_name(path, reason, FileAccess.get_md5(from))
	if FileAccess.file_exists(spot) and FileAccess.get_file_as_bytes(spot) == bytes:
		return spot
	if DirAccess.copy_absolute(from, spot) != OK or FileAccess.get_file_as_bytes(spot) != bytes:
		return ""
	return spot

## Saklanan bütün dosyalar, yenisi önce: [{"dosya", "neden", "zaman"}].
static func kept(path: String) -> Array:
	var out := []
	var head := path.get_basename().get_file() + "_kept_"
	for file in DirAccess.get_files_at(path.get_base_dir()):
		if file.begins_with(head) and file.ends_with(".json"):
			var full := path.get_base_dir().path_join(file)
			out.append({"dosya": full, "neden": file.trim_prefix(head).get_slice("_", 0), "zaman": FileAccess.get_modified_time(full)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["zaman"] > b["zaman"])
	return out

## Açılamayan dosyayı saklar ve oyuncuya söylenecekler listesine bir kez ekler.
static func _set_aside(from: String, seen: Dictionary, path: String) -> bool:
	var reason := "newer" if seen["durum"] == "yeni" else "broken"
	var before := kept(path).size()
	var spot := keep(from, reason, path)
	if spot != "" and kept(path).size() > before:
		aside.append({"dosya": spot, "neden": reason})
	return spot != ""

## Dosya açıldı ama kahraman yarım kuruldu (eksik ya da yanlış alan): üstüne yazılmadan önce olduğu gibi saklanır. Saklanamazsa false.
static func keep_partial(path: String) -> bool:
	var from := path if look(path)["durum"] == "iyi" else path + ".bak" # Oyun yedekten açılmış olabilir.
	if keep(from, "broken", path) == "":
		return false
	aside.append({"dosya": path, "neden": "partial"})
	return true

static func open(path: String) -> Dictionary:
	if not _cache.has(path):
		var data := read(path)
		_cache[path] = data if not data.is_empty() else blank()
	return _cache[path]

## Yazılamazsa eski kayıt yerinde kalır, `fault` dolar; sonraki kayıtta yeniden denenir.
static func store(data: Dictionary, path: String) -> bool:
	if closed:
		return false
	_cache[path] = data
	fault = _put(JSON.stringify(data), path)
	return fault == ""

static func _put(text: String, path: String) -> String:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return "yazma"
	var ok := file.store_string(text)
	file.close()
	if not ok or FileAccess.get_file_as_string(temp) != text: # Disk doluysa yarım kalır.
		DirAccess.remove_absolute(temp)
		return "yazma"
	# Bu sürümün açamadığı dosya, üstüne yazılmadan önce saklanmış olmalı.
	var held := {"durum": "iyi"} if _last.has(path) and FileAccess.get_file_as_string(path) == _last[path] else look(path)
	if held["durum"] in ["bozuk", "yeni"] and not _set_aside(path, held, path):
		return "kenar"
	if held["durum"] == "iyi":
		if _last.has(path) and held.has("veri") and not _rival.has(path): # Oyun iki pencerede açık: öbürünün yazdığı ilk kez ezilirken saklanır.
			if keep(path, "other", path) == "":
				return "kenar"
			_rival[path] = true
			aside.append({"dosya": path, "neden": "other"})
		if not _last.has(path):
			var spare := look(path + ".bak")
			if spare["durum"] in ["bozuk", "yeni"] and not _set_aside(path + ".bak", spare, path):
				return "kenar"
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			return "yazma"
	if DirAccess.rename_absolute(temp, path) != OK:
		if held["durum"] == "iyi":
			DirAccess.copy_absolute(path + ".bak", path)
		return "yazma"
	_last[path] = text
	return ""

static func erase(path: String) -> void:
	_cache.erase(path)
	_last.erase(path)
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)

## Seçili kahraman; yoksa {}.
static func current(data: Dictionary) -> Dictionary:
	for hero: Dictionary in data.get("kahramanlar", []):
		if int(hero["no"]) == int(data["secili"]):
			return hero
	return {}

## Harf, rakam, boşluk, kesme ve tire kalır.
static func clean_name(raw: String) -> String:
	var out := ""
	for letter in raw.strip_edges():
		if letter.to_upper() != letter.to_lower() or letter in [" ", "'", "-"] or letter >= "0" and letter <= "9":
			out += letter
	return out.strip_edges().left(NAME_LIMIT).strip_edges()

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
