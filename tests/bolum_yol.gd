extends RefCounted
## Perde yolu, konak, görev türleri, sözler ve mektuplar (GDD 16, 17; T-F12 K1, S6, S7).

const Acts := preload("res://game/scripts/core/acts.gd")
const Journey := preload("res://game/scripts/core/journey.gd")
const Models := preload("res://game/scripts/map/models.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")

var t: SceneTree ## tests/run.gd

func _quests(db: Node) -> RefCounted:
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	for id: String in db.registry:
		if id.begins_with("QST_") and db.has_id(id):
			q.defs[id] = db.get_data(id)
	return q

func test_perde_yolu() -> void:
	var db: Node = t._db()
	t.check(Acts.is_open(db, 1) and Acts.is_open(db, 2) and Acts.is_open(db, 3) and Acts.is_open(db, 4), "dört perde açık olmalı")
	t.check(Acts.stops(db, 1) == ["", "MAP_009", "MAP_001", "MAP_007"] and Acts.stops(db, 2) == ["MAP_011", "MAP_002", "MAP_013"] and Acts.stops(db, 3) == ["MAP_015", "MAP_003", "MAP_017"], "duraklar")
	for plan: Dictionary in Acts.all():
		var n := int(plan["perde"])
		if not Acts.is_open(db, n):
			continue
		var at: String = plan["ilk"]
		var walked: Array = []
		while db.has_id(at) and db.get_data(at).has("cikis") and walked.size() < 9: # Çıkışlar arenaya kadar kopmadan gider.
			walked.append(at)
			t.check(Acts.of_map(db, at) == n, at + " başka perdede")
			at = db.get_data(at)["cikis"]
		t.check(at == plan["arena"], "%d. perdenin yolu arenaya varmıyor: %s" % [n, at])
		for stone: String in plan["gecitler"]:
			t.check(walked.has(stone) and not db.get_data(stone).has("gecitsiz"), stone + " geçidi")
		var built: bool = db.has_id(at) # 4. perdenin arenası gelene dek yol kulede biter (acts.gd leads).
		for id: String in walked + ([at] if built else []):
			t.check(not Acts.living(db, db.get_data(id), "dusmanlar").is_empty(), id + " canavarsız")
			t.check(id == at or db.get_data(id).has("gecitsiz") or (plan["gecitler"] as Array).has(id), id + " geçit listesinde yok")
		if at == plan["arena"] and built:
			t.check(db.has_id(Acts.boss_of(db, db.get_data(at))), at + " boss'u yok")
		for side: String in ["OPEN", "CLOSE"]:
			t.check(not built or SayLines.exists("ACT_%d_%s" % [n, side]), "perde sözü")
	db.free()

## 1. perdenin hasarı değişmez; 2. perdede güç^0,66.
func test_hasar_gucu() -> void:
	var db: Node = t._db()
	for id: String in ["MAP_009", "MAP_001", "MAP_008"]:
		t.check(Acts.damage_power(db.get_data(id)) == float(db.get_data(id)["guc"]), id + " hasarı değişmiş")
	t.check(absf(Acts.damage_power(db.get_data("MAP_002")) - pow(2.2, 0.66)) < 0.001, "MAP_002 hasar gücü")
	t.check(absf(Acts.damage_power(db.get_data("MAP_007")) - pow(1.6, 0.66)) < 0.001, "mahzen hasar gücü")
	db.free()

func test_eski_kayit_yolu_bulur() -> void:
	var j := Journey.new()
	j.unpack({})
	t.check(j.reach(Acts.all()) == 1 and j.letters.is_empty(), "eski kayıt boş yolculukla açılır")
	j.mark(j.bosses, "BOS_001")
	t.check(j.reach(Acts.all()) == 2 and not j.mark(j.bosses, "BOS_001"), "boss yenilince 2. perde")
	j.letters = ["LETTER_03"]
	j.hub = "MAP_011"
	var copy := Journey.new()
	copy.unpack(JSON.parse_string(JSON.stringify(j.pack())))
	t.check(copy.pack() == j.pack(), "yolculuk kaydı")
	t.check(FileAccess.get_file_as_string("res://game/scripts/core/road.gd").contains("\"QST_004\": \"BOS_001\""), "görevden anlaşılan boss")

func test_konak_duzeni() -> void:
	var db: Node = t._db()
	var finder: GDScript = load("res://game/scripts/map/path_finder.gd")
	for act: Dictionary in Acts.all():
		if act["konak"] == "" or not db.has_id(act["konak"]):
			continue
		var plan: Dictionary = db.get_data(act["konak"])
		var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
		room.build(plan["izgara"], t._karo_cfg(), 0.0, 1, plan["gorunum"])
		room.painted.furnish(plan["sus"])
		t.check(room.grid.is_connected_without([] as Array[int]), "konak yolu kopuk")
		var people: Array = Acts.residents(db, act["konak"])
		t.check(people.size() == (plan["kisiler"] as Array).size(), "konak kişileri: %d" % people.size())
		var spots := [plan["gecit"], plan["kapi"]]
		for person: Dictionary in people:
			spots.append(person["konum"])
			if person.has("parca"):
				var model := Models.instance(person["model"])
				t.check(model.find_child(person["parca"], true, false) != null, person["id"] + " gövdesi yok")
				var anim: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
				for clip: String in ["idle", "talk", "work"]:
					t.check(anim.has_animation(person["parca"] + "_" + clip), "%s: %s klibi yok" % [person["id"], clip])
				model.free()
				for n in range(1, 4):
					t.check(SayLines.exists("%s_IDLE_%d" % [person["id"], n]), person["id"] + " sözü eksik")
		for row: Array in spots:
			var goal := Vector3(row[0], 0, row[1])
			t.check(room.is_solid(goal) and room.solids.hit(goal, 0.1).is_empty(), "%s dolu" % goal)
			var p: Node = t._player()
			p.half_extent = 11.5
			p.half_depth = 11.5
			p.ground = room
			p.is_blocked = room.is_blocked
			p.solids = room.solids
			var frames := 0
			while p.position.distance_to(goal) > 1.4 and frames < 600:
				frames += 1
				var next: Vector3 = finder.next_point(room, p.position, goal)
				p.step(1.0 / 60.0, Vector2(next.x - p.position.x, next.z - p.position.z).normalized(), false)
			t.check(frames < 600, "%s yanına varılamadı: %s" % [goal, p.position])
			p.free()
		room.free()
	db.free()

func test_gorev_turleri() -> void:
	var db: Node = t._db()
	var q := _quests(db)
	q.accept("QST_010")
	q.on_pick("QST_010")
	t.check(q.progress("QST_010") == 0 and q.wanted("MAP_012") == {"QST_010": 5} and q.wanted("MAP_002").is_empty(), "etkileşim alınarak sayılmaz")
	for n in 5:
		q.on_use("QST_010")
	t.check(q.status("QST_010") == "hazir" and q.offer_of("NPC_005") == "QST_010" and q.mark_of("NPC_005") == "?", "hazır görev önce teslim edilir")
	# Pul: her bölgede bir tane.
	q.accept("QST_025")
	t.check(q.wanted("MAP_002") == {"QST_025": 1}, "ormandaki pul")
	q.place = "MAP_002"
	q.on_pick("QST_025")
	var again := _quests(db)
	again.restore(JSON.parse_string(JSON.stringify(q.state)))
	t.check(again.wanted("MAP_002").is_empty() and again.wanted("MAP_001") == {"QST_025": 1} and again.progress("QST_025") == 1, "alınan pul kayıttan dönünce geri gelmez")
	# Boss görevi: yenilmiş boss için sonradan alınırsa hazır; yedek boss da sayılır.
	q.accept("QST_014")
	q.on_boss("BOS_002")
	t.check(q.status("QST_014") == "hazir", "boss görevi")
	q.beaten = ["BOS_001"]
	q.accept("QST_004")
	t.check(q.status("QST_004") == "hazir", "önceden yenilen boss")
	# Taşıma ve temizleme: 3. perdede kullanılacak türler.
	q.defs["X"] = {"tur": "tasi", "hedef": "NPC_009", "veren": "NPC_008", "sayi": 1, "sure": 10}
	q.defs["Y"] = {"tur": "bitir", "hedef": "", "veren": "NPC_008", "sayi": 1, "harita": "MAP_003"}
	q.accept("X")
	q.accept("Y")
	q.tick(4.0)
	q.on_reach("NPC_001")
	q.on_clear("MAP_001")
	t.check(q.status("X") == "aktif" and q.status("Y") == "aktif", "yanlış yer sayılmaz")
	q.tick(7.0)
	t.check(q.status("X") == "yok", "süre dolunca görev düşer")
	q.accept("X")
	q.on_reach("NPC_009")
	q.on_clear("MAP_003")
	t.check(q.status("X") == "hazir" and q.status("Y") == "hazir", "taşıma ve temizleme")
	for id: String in q.defs:
		if not id.begins_with("QST"):
			continue
		var def: Dictionary = q.defs[id]
		if q.kind(id) in ["topla", "etkiles"]:
			t.check(def.has("nesne") and (def.has("dusurur") or not q.maps_of(id).is_empty()), id + " nesnesiz")
		if q.kind(id) == "etkiles" or (q.kind(id) == "tasi" and def.has("nesne")):
			t.check(SayLines.exists(id + "_DO"), id + " düğme yazısı")
		t.check(SayLines.exists(id + "_TALK") or SayLines.exists(id + "_TOLD"), id + " veriş sözü")
	db.free()

func test_sozler() -> void:
	var db: Node = t._db()
	var q := _quests(db)
	db.free()
	var lines := SayLines.new()
	var j := Journey.new()
	var got: Array = []
	for n in 7:
		got.append(lines.next("NPC_001", "CHR_001", j, q))
	t.check(got[0] == "NPC_001_HI_CHR_001" and got[1] == "QST_002_TALK" and got[2] == "NPC_001_IDLE_1" and got[5] == "NPC_001_IDLE_1", "köy sözleri: %s" % str(got))
	j.bosses = ["BOS_001"]
	t.check(lines.next("NPC_001", "CHR_001", j, q) == "NPC_001_BOS_001" and lines.next("NPC_001", "CHR_001", j, q) == "NPC_001_ACT_2", "yeni perde sözü")
	q.accept("QST_002")
	got.clear()
	for n in 5:
		got.append(lines.next("NPC_001", "CHR_001", j, q))
	t.check(got.has("QST_002_WAIT"), "süren iş sorulur: %s" % str(got))
	t.check(lines.next("NPC_001", "CHR_004", j, q) == "NPC_001_HI_CHR_004", "her kahramanı ayrı tanır")

func test_mektuplar() -> void:
	var seen := {}
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/mektuplar.json"))["perde"]
	for act: String in plan:
		for id: String in plan[act]:
			t.check(SayLines.exists(id) and not seen.has(id), id)
			seen[id] = true
	t.check(seen.size() == 24, "mektup sayısı")
