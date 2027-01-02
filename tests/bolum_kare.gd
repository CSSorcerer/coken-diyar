extends RefCounted
## Kare hızına bağlı kalmaması gerekenler (0.25.5): su perdesi, hücum, silah hızı. Baştan sona testte ölçüldü.

const Moves := preload("res://game/scripts/enemies/boss_moves.gd")
const Brain := preload("res://game/scripts/enemies/brain.gd")
const SPEEDS := [144.0, 60.0, 30.0, 20.0, 15.0]

var t: SceneTree

func _room(rows: Array, db: Node) -> Node3D:
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	room.build(rows, db.read_json("res://data/denge.json")["karo"], 0.0, 1)
	return room

func test_su_perdesi_her_karede_tutar() -> void:
	seed(11)
	var db: Node = t._db()
	var rows := []
	for n in 24:
		rows.append("........................")
	var room := _room(rows, db)
	var traps: Node3D = load("res://game/scripts/map/traps.gd").new()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.ground = room
	traps.defs = db.all("TRP_")
	traps.room = room
	traps.swarm = s
	traps.player = load("res://game/scripts/player/player.gd").new()
	traps.player.setup(db.get_data("CHR_001"), 100.0)
	traps.player.ground = room
	traps.player.is_blocked = room.is_blocked
	traps.build(rows, [], 5)
	var land: Node3D = traps.land
	land.build(null, {"mekanik": [{"tur": "su_perdesi", "sayi": 3}]}, rows, 9)
	var wall: RefCounted = land.by["su_perdesi"]
	var c: Dictionary = wall.sites[0]
	traps.player.position = c["at"] + c["dik"] * 3.0
	for speed: float in [6.0, 15.0]:
		for fps: float in SPEEDS:
			var held := 0
			for n in 60:
				s.shots.clear()
				c["saplanan"].clear()
				var shot := {"pos": c["at"] + c["dik"] * randf_range(2.0, 4.0) + Vector3(0, 0.8, 0), "dir": -c["dik"], "nasil": {}, "speed": speed, "damage": 9.0, "left": 3.0, "cizim": ""}
				s.shots.append(shot)
				for k in int(0.9 * fps):
					if s.shots.is_empty():
						break
					shot["pos"] += shot["dir"] * speed / fps
					land.tick(1.0 / fps)
				held += int(s.shots.is_empty())
			t.check(held == 60, "%d karede %.0f m/sn mermilerin %d/60'ı tutuldu" % [fps, speed, held])
	# İki donuk perde: biri çözülünce öbürü yolu ağırlaştırmaya devam eder.
	s.shots.clear()
	land.chill(wall.sites[0]["at"], 1.5)
	var one: int = room.costly.size()
	land.chill(wall.sites[1]["at"], 1.5)
	t.check(one > 0 and room.costly.size() == one * 2, "iki donuk perdenin yol ağırlığı: %d, %d" % [one, room.costly.size()])
	land.heat(wall.sites[0]["at"], 1.0)
	t.check(room.costly.size() == one, "çözülmeyen perdenin yolu hafifledi: %d" % room.costly.size())
	traps.player.free()
	traps.free()
	room.free()
	db.free()

func test_hucum_sutundan_gecmez() -> void:
	seed(7)
	var db: Node = t._db()
	var rows := []
	for y in 15:
		rows.append("".join(range(15).map(func(x: int) -> String: return "#" if x == 7 and y == 7 else ".")))
	var room := _room(rows, db)
	for id: String in ["ENM_003", "ENM_014", "ENM_023"]:
		for fps: float in [60.0, 15.0]:
			var worst := 0.0
			for n in 300:
				var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
				s.defs = db.all("ENM_")
				s.ground = room
				var from := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(2.5, 4.0)
				s.spawn(id, from, 0.0)
				s.aim[0] = Moves.flat_way(from, Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)))
				s.awake[0] = 1
				s.phase[0] = Brain.HUCUM
				s.timer[0] = 1.0
				s.mind[0].merge({"hizli": 1.0, "tekrar": 0, "kalan": 0}, true)
				for k in int(fps):
					var was: Vector3 = s.pos[0]
					match id:
						"ENM_003": Brain._charger(s, 0, 1.0 / fps, Vector3(99, 0, 0), s.defs[id])
						"ENM_014": load("res://game/scripts/enemies/act2_log.gd").roll(s, 0, 1.0 / fps, Vector3(99, 0, 0), s.defs[id])
						"ENM_023": load("res://game/scripts/enemies/act3_beast.gd").tub(s, 0, 1.0 / fps, Vector3(99, 0, 0), s.defs[id])
					var cut := 0.0
					for q in 40:
						var at := was.lerp(s.pos[0], (q + 0.5) / 40.0)
						cut += was.distance_to(s.pos[0]) / 40.0 * float(absf(at.x) < 1.0 and absf(at.z) < 1.0)
					worst = maxf(worst, cut)
					if s.phase[0] != Brain.HUCUM:
						break
			t.check(worst < 0.36, "%s %d karede sütunun %.2f m'sinden geçti" % [id, fps, worst])
	room.free()
	db.free()

func test_silah_hizi_her_karede_ayni() -> void:
	var db: Node = t._db()
	var count := {}
	for fps: float in SPEEDS:
		var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
		s.defs = db.all("ENM_")
		s.ground = (load("res://tests/bolum_yetenek.gd") as GDScript).Yard.new()
		var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
		a.defs = db.all("WPN_")
		a.swarm = s
		a.stats = load("res://game/scripts/player/stats.gd").new()
		a.stats.add("bekleme", -0.5)
		a.levels = {"WPN_001": 1}
		for k in int(20.0 * fps):
			a.tick(1.0 / fps, Vector3.ZERO, true, Vector3.RIGHT)
		count[fps] = a.fired
	t.check(absi(count[144.0] - count[15.0]) <= 2 and count[60.0] > 10, "20 sn'de atış sayısı: %s" % count)
	db.free()

## 0.95'i aşan parlaklığı gölgelendirici "darbe" sayıp gövdeyi düz beyaza boyar: kalıcı renkler bunun altında kalmalı.
func test_kalici_renk_govdeyi_beyaz_yapmaz() -> void:
	var view: GDScript = load("res://game/scripts/enemies/swarm_view.gd")
	var paint := FileAccess.get_file_as_string("res://game/shaders/boya.gdshaderinc")
	t.check("(top - 1.0) / 13.0" in paint and "step(0.95, event)" in paint, "gölgelendiricinin darbe eşiği değişti, bu sınama da değişmeli")
	var all := {"heykel": view.STATUE_TINT, "sampiyon": view.CHAMPION_TINT}
	all.merge(view.FX_TINTS)
	all.merge(view.UNIQUE_TINTS)
	for kind: String in all:
		var c: Color = all[kind]
		t.check((maxf(c.r, maxf(c.g, c.b)) - 1.0) / 13.0 < 0.95, "%s rengi gövdeyi bembeyaz yapıyor: %s" % [kind, c])

## Toprakta bekleyen adlı canavar pususunu adıyla ele vermez; çıkınca adı görünür.
func test_gomulu_canavarin_adi_gorunmez() -> void:
	var db: Node = t._db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.ground = (load("res://tests/bolum_yetenek.gd") as GDScript).Yard.new()
	s.limit = 9
	s.spawn("ENM_001", Vector3.ZERO, 0.0)
	s.title[0] = "Stone Eater"
	var view: Node3D = load("res://game/scripts/enemies/danger_view.gd").new()
	view.setup(s)
	s.mind[0]["gizli"] = true
	view._process(0.016)
	t.check(not view._names[0].visible, "gömülü canavarın adı toprağın üstünde yazıyor")
	s.mind[0].erase("gizli")
	view._process(0.016)
	t.check(view._names[0].visible and view._names[0].text == "Stone Eater", "çıkan canavarın adı görünmüyor")
	view.free()
	db.free()

## Süreli hasar: artan süre sonraki vuruşa taşınır, toplam kare hızına bağlı değildir.
func test_sureli_hasar_her_karede_esit() -> void:
	var Status := preload("res://game/scripts/skills/status.gd")
	for kind: String in ["yanik", "zehir", "kanama"]:
		for time: float in [0.7, 1.5, 3.0]:
			for fps: float in SPEEDS + [45.0, 24.0, 7.0, 1.5]:
				var bag := {}
				Status.apply(bag, kind, 10.0, time)
				var due: float = 10.0 * float(bag[kind]["left"])
				var total := 0.0
				for k in int(fps * 6.0) + 2:
					for n: float in Status.tick(bag, 1.0 / fps).values():
						total += n
				t.check(absf(total - due) < 0.05 and bag.is_empty(), "%s %.1f sn, %d kare: %.2f olmalı, %.2f" % [kind, time, fps, due, total])
	# Borç (SKL_034) her karede tam ödenir.
	for fps: float in SPEEDS + [45.0, 7.0]:
		var bag := {}
		Status.apply(bag, "yanik", 0.0, 3.0, "canavar", 0.0, 30.0)
		var total := 0.0
		for k in int(fps * 6.0) + 2:
			for n: float in Status.tick(bag, 1.0 / fps).values():
				total += n
		t.check(absf(total - 30.0) < 0.01 and bag.is_empty(), "borç %d kare: %.2f" % [fps, total])
