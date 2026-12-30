extends RefCounted
## Ses kapsamı (GDD 09): yeni bölge, yeni canavar ya da yeni etki sessiz kalmasın. Ayrıntılı döküm: python3 tools/ses/kapsam.py

var check: Callable

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func run(tree: SceneTree) -> void:
	check = tree.check
	var config := _json("res://data/ses_olaylari.json")
	var rules: Dictionary = config["olaylar"]
	for file in DirAccess.get_files_at("res://data/maps"):
		if file.ends_with(".json"):
			var look: String = _json("res://data/maps/" + file)["gorunum"]
			check.call(config["bolgeler"].has(look), "%s: bölgenin sesi ve müziği yok, varsayılan çalar: %s" % [file, look])
	for look: String in config["bolgeler"]:
		check.call(rules.has("adim_" + String(config["bolgeler"][look]["zemin"])), look + ": zeminin adım sesi yok")
	for folder: String in ["enemies", "bosses"]:
		for file in DirAccess.get_files_at("res://data/" + folder):
			if file.ends_with(".json"):
				check.call(config["canavarlar"].has(file.get_basename()), "canavarın sesi yok: " + file)
	# Kahramana bulaşabilen her etki duyulur; korku yalnız canavara konur.
	for kind: String in _json("res://data/denge.json")["etki"]:
		check.call(kind == "korku" or rules.has("bulasir_" + kind), "bulaşan etkinin sesi yok: " + kind)
	for what: String in ["imzasiz_kollar_acilir", "canavar_yaylim"]:
		check.call(rules.has(what), "uyarı anı sessiz: " + what)
