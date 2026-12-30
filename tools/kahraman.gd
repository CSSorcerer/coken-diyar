extends RefCounted
## Resim ve ölçüm araçlarında kahraman seçimi: `KAHRAMAN=CHR_002 bash tools/vitrin.sh ...`. Boşsa Kurye.
static func pick() -> void:
	var id := OS.get_environment("KAHRAMAN")
	if id != "":
		load("res://game/scripts/core/roster.gd").create("Thea", id, "user://save.json")
	world(id if id != "" else "CHR_001")

## Dünyanın hâli: `DUNYA=<0|1|1b|2|teslim|iade>[:boss sayısı]` ile o denemedeki kahraman kaydedilir (core/world.gd).
static func world(id: String) -> void:
	var mood := OS.get_environment("DUNYA")
	if mood == "":
		return
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	if OS.get_environment("KAHRAMAN") == "":
		roster.create("Thea", id, "user://save.json")
	var all: Dictionary = roster.open("user://save.json")
	var hero: Dictionary = roster.current(all)
	var what := mood.get_slice(":", 0)
	var tier: int = {"0": 0, "1": 1, "1b": 1}.get(what, 2)
	var id_: String = ["normal", "kabus", "cehennem"][tier]
	hero.erase("yeni")
	hero.merge({"seviye": 12, "tecrube": 0, "puan": 0, "yetenek_puani": 0, "nitelik": {}, "yetenekler": {}, "yuvalar": ["", "", "", ""], "canta": [], "kusanilan": {}, "altin": 100, "tomar": 1, "kemer": [],
		"gecitler": {id_: ["MAP_009", "MAP_011", "MAP_015", "MAP_019"]}, "zorluk": id_, "denemeler": ["normal", "kabus", "cehennem"].slice(0, tier + 1),
		"yolculuk": {"boss": {id_: ["BOS_001", "BOS_002", "BOS_003", "BOS_004"].slice(0, int(mood.get_slice(":", 1)) if mood.contains(":") else 0)},
			"ekran": {id_: ["ACT_1_OPEN", "ACT_1_OPEN_2", "ACT_1_OPEN_3", "ACT_4_OPEN", "ACT_4_OPEN_2", "ACT_4_OPEN_3"] if OS.get_environment("SAYFA") == "" else []},
			"deneme": {"1b": 2, "teslim": 3, "iade": 3}.get(what, tier), "son": what if what in ["teslim", "iade"] else ""}}, true)
	roster.store(all, "user://save.json")
