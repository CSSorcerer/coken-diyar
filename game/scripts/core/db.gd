extends Node
## data/ altındaki tüm içeriği kimlikle verir: Db.get_data("ENM_001")

var _items: Dictionary = {}
var registry: Dictionary = {}

func _ready() -> void:
	reload()

func reload() -> void:
	_items.clear()
	registry = read_json("res://data/id_registry.json")
	for folder in DirAccess.get_directories_at("res://data"):
		for file in DirAccess.get_files_at("res://data/" + folder):
			if file.ends_with(".json"):
				var d: Dictionary = read_json("res://data/%s/%s" % [folder, file])
				_items[d["id"]] = d

func get_data(id: String) -> Dictionary:
	if not _items.has(id):
		push_error("Bilinmeyen kimlik: " + id)
		return {}
	return _items[id]

func has_id(id: String) -> bool:
	return _items.has(id)

func count() -> int:
	return _items.size()

static func read_json(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}

## Ön eki tutan bütün veriler: kimlik -> veri.
func all(prefix: String) -> Dictionary:
	var out := {}
	for id: String in registry:
		if id.begins_with(prefix) and has_id(id):
			out[id] = get_data(id)
	return out
