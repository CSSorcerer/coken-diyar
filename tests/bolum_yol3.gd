extends RefCounted
## 3. perde (T-F13 S6): çorba taşıma, plaka düşürme, makaslar, yedek listeler, sade takım. Baştan sona yürüyüş: tests/yol3_oyun.gd (buradan ayrı süreçte koşar).

const Acts := preload("res://game/scripts/core/acts.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")

var t: SceneTree ## tests/run.gd

func _quests(db: Node, has: Callable) -> RefCounted:
	var all := {}
	for id: String in db.registry:
		if id.begins_with("QST_") and db.has_id(id):
			all[id] = db.get_data(id)
	var q := Quests.new()
	q.defs = q.ready(all, has)
	return q

func test_corba_tasinir() -> void:
	var db: Node = t._db()
	var q := _quests(db, db.has_id)
	var spilled := [0]
	q.spoiled.connect(func(_id: String) -> void: spilled[0] += 1)
	q.accept("QST_018")
	q.place = "MAP_016"
	q.on_reach("NPC_008")
	q.tick(400.0)
	t.check(q.status("QST_018") == "aktif" and q.carried() == "QST_018" and spilled[0] == 0, "çorba yolda soğumaz, verene dönünce teslim olmaz")
	q.place = "MAP_017"
	q.tick(400.0, true)
	t.check(spilled[0] == 0 and q.wanted("MAP_017") == {"QST_018": 1}, "konakta soğumaz; sofra Durgun Damar'dadır")
	q.tick(100.0)
	t.check(q.carried() != "", "süre dolmadan soğumaz")
	q.tick(51.0)
	t.check(spilled[0] == 1 and q.status("QST_018") == "aktif" and q.carried() == "" and q.wanted("MAP_017").is_empty(), "soğuyan çorba görevi düşürmez, tas boşalır")
	var again := _quests(db, db.has_id)
	again.restore(JSON.parse_string(JSON.stringify(q.state)))
	t.check(again.carried() == "" and again.status("QST_018") == "aktif", "boş tas kayıttan boş döner")
	again.refill("QST_018")
	t.check(again.carried() == "QST_018" and again.state["QST_018"]["kalan"] == 150.0, "ocak tası doldurur")
	again.place = "MAP_017"
	again.on_found("QST_018")
	t.check(again.status("QST_018") == "hazir" and again.offer_of("NPC_008") == "QST_018", "sofraya konan çorba")
	db.free()

## Canavar verisi gelmeden de her görev biter; gelince asıl hedef kendiliğinden geçer.
func test_yedekler() -> void:
	var db: Node = t._db()
	var none := func(id: String) -> bool: return not (id.begins_with("ENM_02") or id == "BOS_003")
	var all := func(_id: String) -> bool: return true
	var early := _quests(db, none)
	var late := _quests(db, all)
	t.check(late.defs["QST_015"]["dusurur"] == "ENM_020" and late.defs["QST_017"]["hedef"] == "ENM_022", "asıl hedefler")
	for id: String in ["MAP_016", "MAP_003", "MAP_017", "MAP_018"]:
		var map: Dictionary = db.get_data(id)
		t.check(not map.has("deneme") and (map["dusmanlar"] as Array).all(func(e: String) -> bool: return db.registry.has(e)), id + " asıl listesi")
		t.check((map["yedek"]["dusmanlar"] as Array).all(func(e: String) -> bool: return db.has_id(e)), id + " yedek listesi")
	for goal: String in [early.defs["QST_015"]["dusurur"], early.defs["QST_017"]["hedef"]]:
		t.check(["MAP_003", "MAP_017"].any(func(id: String) -> bool: return (db.get_data(id)["yedek"]["dusmanlar"] as Array).has(goal)), goal + " yedekte yok")
	for goal: String in [late.defs["QST_015"]["dusurur"], late.defs["QST_017"]["hedef"]]:
		t.check(["MAP_016", "MAP_003", "MAP_017"].any(func(id: String) -> bool: return (db.get_data(id)["dusmanlar"] as Array).has(goal)), goal + " asıl listede yok")
	db.free()

func test_perde3_sozleri() -> void:
	for npc: String in ["NPC_007", "NPC_008", "NPC_011"]:
		for what: String in ["ACT_3", "BOS_003", "HI_CHR_001", "HI_CHR_002", "HI_CHR_003"]:
			t.check(SayLines.exists("%s_%s" % [npc, what]), "%s_%s" % [npc, what])
	for n in range(15, 20):
		for what: String in ["NAME", "DESC", "TALK", "WAIT", "BACK"]:
			t.check(SayLines.exists("QST_0%d_%s" % [n, what]), "QST_0%d_%s" % [n, what])
	for key: String in ["START", "HURRY", "SPILL", "COLD", "REFILL", "FIND"]:
		t.check(SayLines.exists("QST_018_" + key), "QST_018_" + key)
	for n in range(1, 8):
		t.check(SayLines.exists("QST_015_FOUND_%d" % n), "plaka %d" % n)

## Sade takım: her karosu, duvarı ve kulesi vardır, boyu asılıyla aynıdır, üçgeni belirgin azdır (tools/blender/sade.py).
func test_sade_takim() -> void:
	for kit: String in ["MDL_070", "MDL_080"]:
		var all := 0
		var few := 0
		for part: String in Models._open(kit):
			var id := kit + ":" + part
			if part.get_slice("_", 0) in ["zemin", "duvar", "kule"]:
				t.check(Models.lean(id) != Models.mesh(id), id + " sadesi yok")
				all += Models.mesh(id).get_faces().size()
				few += Models.lean(id).get_faces().size()
			var a := Models.mesh(id).get_aabb()
			var b := Models.lean(id).get_aabb()
			t.check((a.size - b.size).abs().length() < 0.12 * a.size.length() + 0.05, "%s boyu değişmiş: %s, %s" % [id, a.size, b.size])
			t.check(Models.lean(id).surface_get_material(0) == Models.mesh(id).surface_get_material(0), id + " boyası başka")
		t.check(few < all * 0.45, "%s sadesi ağır: %d / %d" % [kit, few / 3, all / 3])
	t.check(Models.lean("MDL_031:ev_0") == Models.mesh("MDL_031:ev_0"), "sadesi olmayan parça olduğu gibi döner")

## Bütün oyunla yürüyüş ayrı süreçte: 2. boss'tan 3. perdenin sonuna. Kaydı geçici klasördedir.
func test_perde3_yuruyusu() -> void:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_temp_dir().path_join("yol3_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--quit-after", "20000", "--script", "tests/yol3_oyun.gd"], out, true)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	var said := String(out[0]) if not out.is_empty() else ""
	t.check(code == 0 and said.contains("SONUC: 0 hata"), "yürüyüş: " + "\n".join(Array(said.split("\n")).filter(func(l: String) -> bool: return l.contains("  - ") or l.contains("SCRIPT ERROR") or l.contains("SONUC") or l.contains("DURAK"))))
