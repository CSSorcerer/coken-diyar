extends RefCounted
## Ses sınamaları (GDD 09): her olayın dosyası var, her dosyanın kaydı var, kod yalnız var olan olayı çağırır.

var check: Callable ## run.gd'nin check'i.

func _rules() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))

func _files(id: String) -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/audio/%s.json" % id))
	var out: Array = []
	for n in int(data.get("cesit", 1)):
		out.append("res://" + String(data["dosya"]).replace(".ogg", ".ogg" if n == 0 else "_%d.ogg" % (n + 1)))
	return out

func run(tree: SceneTree) -> void:
	check = tree.check
	_files_exist()
	_names_exist()
	_player()
	_music_sets()

func _files_exist() -> void:
	var config := _rules()
	var registry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/id_registry.json"))
	var wanted := {}
	for what: String in config["olaylar"]:
		var rule: Dictionary = config["olaylar"][what]
		for id: String in rule["ses"]:
			wanted[id] = what
		for layer: Array in rule.get("katman", []):
			check.call(config["olaylar"].has(layer[0]), "%s: katman olayı yok: %s" % [what, layer[0]])
	for look: String in config["bolgeler"]:
		var region: Dictionary = config["bolgeler"][look]
		wanted[region["yatak"]] = look
		for list: Array in region["muzik"].values():
			for id: String in list:
				wanted[id] = look
		for item: Array in region["tekil"]:
			check.call(config["olaylar"].has(item[0]), "%s: tekil olay yok: %s" % [look, item[0]])
	for id: String in [config["zafer"], config["yenilgi"], config["son"]]:
		wanted[id] = "ezgi"
	var known := {}
	for id: String in registry:
		if id.begins_with("SFX_") or id.begins_with("MUS_"):
			check.call(wanted.has(id), id + " hiçbir olayda kullanılmıyor")
			for path: String in _files(id):
				known[path.get_file()] = true
				check.call(ResourceLoader.exists(path), "%s: dosya yok: %s" % [id, path])
	for id: String in wanted:
		check.call(registry.has(id), "%s kayıtsız ses kullanıyor: %s" % [wanted[id], id])
	var size := 0
	for file in DirAccess.get_files_at("res://assets/audio"):
		if file.ends_with(".ogg"):
			check.call(known.has(file), "kaydı olmayan ses dosyası: " + file)
			size += FileAccess.get_file_as_bytes("res://assets/audio/" + file).size()
	check.call(size < 11 * 1024 * 1024, "sesler 11 MB'ı aştı: %d KB" % (size / 1024))

## Kodda geçen her olay adı dosyada yazılıdır; kırılan her süsün sesi vardır.
func _names_exist() -> void:
	var rules: Dictionary = _rules()["olaylar"]
	var find := RegEx.create_from_string('(?:audio\\.event|heard\\.emit)\\("([a-zA-Z_]+)"\\s*[,)]')
	for folder: String in ["fx", "wreck", "core"]:
		for file in DirAccess.get_files_at("res://game/scripts/" + folder):
			if file.ends_with(".gd"):
				for hit in find.search_all(FileAccess.get_file_as_string("res://game/scripts/%s/%s" % [folder, file])):
					check.call(rules.has(hit.get_string(1)), "%s: olay yok: %s" % [file, hit.get_string(1)])
	for kind: String in JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["yikim"]["can"]:
		check.call(rules.has("kirilir_" + kind), "kırılış sesi yok: " + kind)

func _audio() -> Node:
	var a: Node = load("res://game/scripts/core/audio.gd").new()
	a.config = _rules()
	a.rules = a.config["olaylar"]
	a.listener = Node3D.new()
	a.add_child(a.listener)
	return a

## Uzaklık, yön, çeşit ve eski çağrının susması.
func _player() -> void:
	var a := _audio()
	var near: Dictionary = a.locate(Vector3(1, 0, 0), 16.0)
	var far: Dictionary = a.locate(Vector3(-12, 0, 0), 16.0)
	check.call(near["db"] == 0.0 and near["yan"] > 0.0, "yakındaki ses tam güçte ve sağda olmalı")
	check.call(far["db"] < -8.0 and far["yan"] < -0.5, "uzaktaki ses kısık ve solda olmalı: %s" % far)
	check.call(a.locate(Vector3(20, 0, 0), 16.0).is_empty(), "menzil dışı ses çalmamalı")
	var last := ""
	for n in 30:
		var now: String = a._pick("SFX_013")
		check.call(now != last, "aynı adım sesi üst üste geldi")
		last = now
	a.cover("SFX_005")
	var before: int = a._last["SFX_005"]
	a.play("SFX_005")
	check.call(not a._last.has("eski:SFX_005") and a._last["SFX_005"] == before, "olayın çaldığı anı eski çağrı da çaldı")
	a.music_box.free()
	a.ambience.free()
	a.free()

## Üst üste çalınan katmanlar aynı uzunluktadır; döngü kapanışı korunur.
func _music_sets() -> void:
	var regions: Dictionary = _rules()["bolgeler"]
	for look: String in regions:
		var length := 0.0
		for list: Array in regions[look]["muzik"].values():
			for id: String in list:
				var now: float = (load(_files(id)[0]) as AudioStream).get_length()
				check.call(length == 0.0 or absf(now - length) < 0.001, "%s: katman uzunlukları farklı: %s" % [look, id])
				length = now
