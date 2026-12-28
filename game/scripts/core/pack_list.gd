extends RefCounted
## Hangi dosya hangi perdenin ya da kahramanın paketinde (data/paketler.json; tools/paketler.py yazar). İndirme: packs.gd.

const LIST := "res://data/paketler.json"

const HERO := 100 ## Kahramanın paketi: 100 + sınıfın sırası (CHR_002 -> 102). Kurye'nin paketi yoktur, ana pakettedir.

static var _plan := {} ## Paket -> {"gerek": [paket], "dosya": [yol]}.
static var _late := {} ## İleri perdelerin modelleri.
static var _heroes := {} ## Kendi paketindeki kahramanın modelleri -> sınıfı.

static func plan() -> Dictionary:
	if _plan.is_empty():
		_plan = JSON.parse_string(FileAccess.get_file_as_string(LIST))
		for key: String in _plan:
			for path: String in _plan[key]["dosya"]:
				if path.ends_with(".glb") and int(key) < HERO:
					_late[path.get_file().get_basename()] = true
				elif path.ends_with(".glb"):
					_heroes[path.get_file().get_basename()] = "CHR_%03d" % (int(key) - HERO)
	return _plan

## Yalnız ileri perdelerin kullandığı model mi? Öyleyse açılışta yüklenmez, bölgesinden çıkınca bellekten düşer.
static func is_late(model: String) -> bool:
	plan()
	return _late.has(model) or not ResourceLoader.exists("res://assets/models/%s.glb" % model) # Modeli henüz yapılmamış canavar da açılışta istenmez.

## Modelin sahibi olan kahraman; Kurye'nin ve ortak modelde "".
static func hero_of(model: String) -> String:
	plan()
	return _heroes.get(model, "")

## Sınıfın paketi; ana pakettekinde 0.
static func pack_of(class_id: String) -> int:
	var pack := HERO + int(class_id.get_slice("_", 1))
	return pack if plan().has(str(pack)) else 0
