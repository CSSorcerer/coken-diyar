extends SceneTree
## Eski sürümlerin kaydı gerçek sahnede açılır (hata taraması): 0.12 (tek zorluk, yolculuk alanı yok, iki yuva), 0.16-0.18 (düz yolculuk), 0.19 (üç zorluk).
## Dolu bir kahraman o biçime çevrilir, oyun onunla açılır, kaydeder ve yeniden açılır; seviye, eşya, yetenek, görev, geçit ve sandık aynı kalmalıdır.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/eski_oyun.gd`

const Save := preload("res://game/scripts/core/save.gd")
const PATH := "user://save.json"
const WAYS := ["0.0.15", "0.12", "0.16", "0.19", "bozuk"]
const CLASSES := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]

var main: Node
var fails := 0
var step := 0
var turn := 0
var wait := 0
var want := {}

func _bad(what: String) -> void:
	fails += 1
	print("  - %s %s: %s" % [WAYS[turn % WAYS.size()], CLASSES[turn % CLASSES.size()], what])

func _process(_delta: float) -> bool:
	if wait > 0:
		wait -= 1
		paused = false
		return false
	match step:
		0:
			(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
			(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
			if turn >= WAYS.size() * 2:
				print("ESKİ: %d kayıt, %d hata" % [turn, fails])
				quit(1 if fails else 0)
				return true
			_write(WAYS[turn % WAYS.size()], CLASSES[turn % CLASSES.size()] if WAYS[turn % WAYS.size()] != "0.0.15" else "CHR_001")
			_boot()
			step = 1
		1:
			_same("ilk açılış")
			main.save_game()
			main.free()
			_boot()
			step = 2
		2:
			_same("ikinci açılış")
			main.free()
			turn += 1
			step = 0
	return false

func _boot() -> void:
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	main.road._cues.clear()
	wait = 12

## Bütün eşyalar ve yetenekler bir kahramana, sonra eski biçime.
func _write(way: String, who: String) -> void:
	Save.erase(PATH)
	for old: String in ["user://save_v1.json", "user://save_v2.json"]:
		DirAccess.remove_absolute(old)
	var db := root.get_node("Db")
	seed(turn + 1)
	var bag: Array = []
	var x := 0
	var y := 0
	var items: Array = db.all("ITM_").keys()
	var stash: Array = []
	var worn := {}
	for id: String in items: # Çanta 10x4, sandık 10x8: 2x3'lük gözlere sıra sıra.
		var item := {"item": id, "nadirlik": "nadir", "ekler": [["AFX_005", 0.1]], "tanimli": true, "seviye": 20, "yuvalar": ["", "ITM_082"]}
		if db.get_data(id)["yuva"] in ["tas", "run"]:
			item = {"item": id, "nadirlik": db.get_data(id)["yuva"], "ekler": [], "tanimli": true}
		if randf() < 0.3 and stash.size() < 10:
			stash.append({"esya": item, "x": (stash.size() % 5) * 2, "y": (stash.size() / 5) * 4})
		elif bag.size() < 5:
			bag.append({"esya": item, "x": bag.size() * 2, "y": 0})
		elif not worn.has(db.get_data(id)["yuva"]) and db.get_data(id)["yuva"] in ["baslik", "zirh", "eldiven", "kemer", "ayakkabi"]:
			worn[db.get_data(id)["yuva"]] = item
	var ranks := {}
	for id: String in db.all("SKL_"):
		var s: Dictionary = db.get_data(id)
		if s.get("sinif", "CHR_001") == who and s.get("tur", "") == "aktif" and db.registry[id]["status"] == "active":
			ranks[id] = 3
	want = {"sinif": who, "seviye": 24, "tecrube": 120, "puan": 7, "yetenek_puani": 4, "nitelik": {"guc": 20, "ceviklik": 40, "canlilik": 40, "enerji": 15}, "yetenekler": ranks,
		"yuvalar": [ranks.keys()[0], ranks.keys()[1]], "canta": bag, "kusanilan": worn, "altin": 54321, "tomar": 6, "kemer": ["can", "mana", "can"], "donus": 4, "sandik": stash,
		"gorevler": {"QST_001": {"durum": "bitti", "sayi": 15}, "QST_002": {"durum": "aktif", "sayi": 1}, "QST_004": {"durum": "bitti", "sayi": 1}, "QST_999": {"durum": "aktif", "sayi": 1}},
		"gecitler": ["MAP_009", "MAP_001", "MAP_007"], "sifirlandi": true}
	var hero := want.duplicate(true)
	hero.erase("sandik")
	hero.merge({"no": 3, "ad": "Maren"})
	var file := {"save_version": 2, "game_version": way, "secili": 3, "sonraki": 4, "kahramanlar": [hero], "sandik": stash}
	var road := {"boss": ["BOS_001"], "mektup": ["LETTER_01"], "soz": ["NPC_001_HI"], "ekran": ["ACT_1_OPEN", "ACT_1_CLOSE"], "konak": ""}
	match way:
		"0.0.15":
			var flat := want.duplicate(true)
			for late: String in ["donus", "sandik", "gorevler", "gecitler", "sifirlandi"]:
				flat.erase(late)
				want.erase(late)
			file = {"save_version": 1, "game_version": way, "kahraman": flat}
		"0.16":
			hero["yolculuk"] = road
		"0.19", "bozuk":
			hero.merge({"yolculuk": road.duplicate(), "zorluk": "kabus", "denemeler": ["normal", "kabus"]})
			for key: String in ["boss", "ekran", "konak"]:
				hero["yolculuk"][key] = {"normal": road[key], "kabus": road[key]}
			for key: String in ["gorevler", "gecitler", "sifirlandi"]:
				hero[key] = {"kabus": hero[key]}
			file["save_version"] = 3
	Save.Roster._cache.clear()
	var out := FileAccess.open(PATH if way != "bozuk" else PATH + ".bak", FileAccess.WRITE)
	out.store_string(JSON.stringify(file))
	out.close()
	if way == "bozuk": # Yazarken elektrik kesildi: asıl dosya yarım, yedek sağlam.
		out = FileAccess.open(PATH, FileAccess.WRITE)
		out.store_string(JSON.stringify(file).left(900))
		out.close()

func _text(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)

func _same(when: String) -> void:
	var now: Dictionary = Save.snapshot(main.hero, main.inventory, main.skill_view.book, "x", main.stash, main.quests.state)["kahraman"].duplicate(true)
	for key: String in want:
		var a: Variant = want[key]
		if key == "gorevler":
			a = a.duplicate()
			a.erase("QST_999")
		var b: Variant = now[key]
		if key == "yuvalar":
			b = b.slice(0, 2)
		if key == "gecitler":
			a.sort()
			b.sort()
		if _text(a) != _text(b):
			_bad("%s, %s: %s -> %s" % [when, key, _text(a).left(220), _text(b).left(220)])
	if main.hero.journey.bosses != ["BOS_001"] and WAYS[turn % WAYS.size()] != "0.0.15":
		_bad("%s, boss: %s" % [when, main.hero.journey.bosses])
	if main.class_id != want["sinif"] or main.player.health.max_hp <= 0.0 or not main.town.inside:
		_bad("%s: sınıf %s can %s" % [when, main.class_id, main.player.health.max_hp])
