extends RefCounted
## Hangi dosya hangi perdenin paketinde (data/paketler.json; tools/paketler.py yazar). İndirme: packs.gd.

const LIST := "res://data/paketler.json"

static var _plan := {} ## Perde -> {"gerek": [paket], "dosya": [yol]}.
static var _late := {} ## İleri perdelerin modelleri.

static func plan() -> Dictionary:
	if _plan.is_empty():
		_plan = JSON.parse_string(FileAccess.get_file_as_string(LIST))
		for pack: Dictionary in _plan.values():
			for path: String in pack["dosya"]:
				if path.ends_with(".glb"):
					_late[path.get_file().get_basename()] = true
	return _plan

## Yalnız ileri perdelerin kullandığı model mi? Öyleyse açılışta yüklenmez, bölgesinden çıkınca bellekten düşer.
static func is_late(model: String) -> bool:
	plan()
	return _late.has(model) or not ResourceLoader.exists("res://assets/models/%s.glb" % model) # Modeli henüz yapılmamış canavar da açılışta istenmez.
