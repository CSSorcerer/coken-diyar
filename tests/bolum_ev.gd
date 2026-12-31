extends RefCounted
## Adressiz Ev (BOS_006, GDD 17 "Ek bosslar"): davetin ışıkları, kapının zayıflığı, sersemleme, sokağın çöküşü, görev, taş ve ganimet.
## Oyun içi dövüş: tests/boss6_oyun.gd.

const House := preload("res://game/scripts/enemies/stray_house.gd")
const Invite := preload("res://game/scripts/enemies/moves/davet.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const STEP := 1.0 / 60.0
const SLOWEST := 5.2 ## En ağır kahraman (CHR_003).

var t: SceneTree ## tests/run.gd
var said: Array = []

## Sokağın kendi haritası, sürü ve mekanik; çizim yok.
func _street() -> Dictionary:
	var db: Node = t._db()
	var map: Dictionary = db.get_data("MAP_031")
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	room.build(map["izgara"], t._karo_cfg(), 0.0, 1, "")
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.defs.merge(db.all("BOS_"))
	s.ground = room
	s.rng.seed = 4
	var traps: Node3D = load("res://game/scripts/map/traps.gd").new()
	traps.defs = {}
	traps.room = room
	traps.swarm = s
	traps.player = load("res://game/scripts/player/player.gd").new()
	traps.player.setup(db.get_data("CHR_001"), 100.0)
	traps.build(map["izgara"], [], 5)
	traps.land.build(null, map, map["izgara"], 9)
	said = []
	s.did.connect(func(what: String, _at: Vector3, d: Dictionary) -> void: said.append([what, d]))
	db.free()
	return {"room": room, "traps": traps, "player": traps.player, "s": s, "land": traps.land}

func _free(w: Dictionary) -> void:
	for key: String in ["room", "traps", "player"]:
		w[key].free()

func _heard(what: String) -> int:
	return said.filter(func(x: Array) -> bool: return x[0] == what).size()

func _house(s: RefCounted, at := Vector3(0, 0, -4), awake := true) -> void:
	s.spawn("BOS_006", at, 0.0, 0)
	s.wake(0)
	if awake:
		s.mind[0]["kalkti"] = true

func _begin(s: RefCounted, kind: String, hero: Vector3) -> Dictionary:
	for move: Dictionary in s.defs["BOS_006"]["hamleler"]:
		if move["tur"] == kind:
			s.Moves.begin(s, 0, move, hero)
			return s.mind[0]["hamle"]
	return {}

## Davetten ayrı yazılmış yol ölçüsü: yarım metrelik ızgarada kahramandan ışığın kenarına en kısa yürüyüş.
func _walk(w: Dictionary, from: Vector3, goal: Vector3, wide: float) -> float:
	var s: RefCounted = w["s"]
	var best := {Vector2i.ZERO: 0.0}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var found := INF
	var n := 0
	while n < queue.size():
		var cell := queue[n]
		n += 1
		var here := from + Vector3(cell.x, 0, cell.y) * 0.5
		if here.distance_to(goal) <= wide:
			found = minf(found, best[cell])
			continue
		for x in [-1, 0, 1]:
			for y in [-1, 0, 1]:
				var next := cell + Vector2i(x, y)
				var at := from + Vector3(next.x, 0, next.y) * 0.5
				var way: float = best[cell] + Vector2(x, y).length() * 0.5
				if way > 14.0 or way >= float(best.get(next, INF)) - 0.001 or not w["room"].is_solid(at) or w["room"].is_blocked(at) or at.distance_to(s.pos[0]) < s.girth(0) + s.TOUCH:
					continue
				best[next] = way
				queue.append(next)
	return found

func test_davetin_isiklarina_yuruyerek_yetisilir() -> void:
	for stage in [2, 3]:
		var w := _street()
		var s: RefCounted = w["s"]
		var dice := RandomNumberGenerator.new()
		dice.seed = 11 + stage
		_house(s)
		if stage == 3:
			w["land"].by["sokak"].turn("halka") # Çöküş daha sürerken: gidecek karoya ışık düşmemeli.
		var room: Node3D = w["room"]
		var move: Dictionary = (s.defs["BOS_006"]["hamleler"] as Array).filter(func(m: Dictionary) -> bool: return m["tur"] == "davet" and int(m["evre"]) == stage)[0]
		var wide := float(move["yaricap"])
		var fewest := 9
		var longest := 0.0
		for n in 60:
			var spots: Array = range(room.grid.state.size()).filter(func(i: int) -> bool: return room.grid.state[i] == 0 and not room.grid.gone.has(i))
			s.pos[0] = room.tile_center(spots[dice.randi_range(0, spots.size() - 1)])
			var hero: Vector3 = room.tile_center(spots[dice.randi_range(0, spots.size() - 1)]) + Vector3(dice.randf_range(-0.9, 0.9), 0, dice.randf_range(-0.9, 0.9))
			if hero.distance_to(s.pos[0]) < s.girth(0) + s.TOUCH + 0.2:
				continue
			var lights: Array[Vector3] = Invite.lights(s, 0, hero, int(move["adet"]), wide, float(move["uyari"]))
			fewest = mini(fewest, lights.size())
			for spot in lights:
				longest = maxf(longest, _walk(w, hero, spot, wide))
				t.check(range(8).all(func(k: int) -> bool: return room.is_solid(spot + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0) * wide * 0.85)), "%d. evre: ışık boşluğa taşıyor: %s" % [stage, spot])
				t.check(not room.grid.gone.has(room.tile_at(spot)), "ışık düşecek karoda")
		t.check(fewest >= 1, "her davette en az bir ışık olmalı")
		t.check(longest / SLOWEST + 0.5 <= float(move["uyari"]), "%d. evre: en uzak ışığa %.1f m, en ağır kahraman yetişemez" % [stage, longest])
		t.check(longest <= float(move["uyari"]) * 4.0, "yürüme kuralı (4 m/sn): %.1f m" % longest)
		_free(w)

func test_davet_isikta_korur_disarida_usutur() -> void:
	for inside in [true, false]:
		var w := _street()
		var s: RefCounted = w["s"]
		_house(s)
		s.defs["ENM_045"] = s.defs["ENM_045"].merged({"hasar": 0.0}, true) # Yalnız davetin darbesi ölçülsün.
		s.spawn("ENM_045", Vector3(8, 0, 2), 0.0)
		var hero := Vector3(0, 0, 3)
		s.tick(STEP, hero, 0.0)
		var now := _begin(s, "davet", hero)
		t.check(now["isik"].size() == 3 and House.dusk(s) == 1.0, "üç ışık düşmeli, sokak kararmalı")
		var stand: Vector3 = now["isik"][0] if inside else hero
		var worst := 0.0
		for n in 60 * 3:
			worst = maxf(worst, s.tick(STEP, stand, 0.0))
			if _heard("davet_calar") > 0:
				break
		worst = maxf(worst, s.tick(STEP, stand, 0.0))
		t.check(_heard("pencere_yanar") == 3 and _heard("davet_calar") == 1, "üç pencere yanıp zil çalmalı")
		t.check((worst == 0.0) == inside, "ışıkta %s: darbe %.1f" % [inside, worst])
		t.check(House.dusk(s) == 0.0, "zilden sonra sokak aydınlanmalı")
		t.check(s.fx[1].has("donma") or Invite.lit(now["isik"], 1.6, s.pos[1]), "ışığın dışındaki sandalye donmalı")
		_free(w)

func test_acik_kapidan_onden_vurulur() -> void:
	var w := _street()
	var s: RefCounted = w["s"]
	_house(s)
	var front := Vector3(0, 0, 2)
	s.tick(STEP, front, 0.0)
	t.check(is_equal_approx(House.open(s, 0), 1.0), "kapı kapalıyken artı hasar yok")
	_begin(s, "koni", front)
	s.tick(STEP, front, 0.0)
	t.check(is_equal_approx(House.open(s, 0), 1.3) and is_equal_approx(s.Harm.dealt(s, 0, 10.0, "fiziksel"), 13.0), "açık kapının önünden 1,3 kat: %.2f" % House.open(s, 0))
	s.packs[-9]["yer"] = Vector3(0, 0, -9)
	t.check(is_equal_approx(House.open(s, 0), 1.0), "arkadan artı hasar yok")
	for n in 60 * 3:
		s.tick(STEP, Vector3(9, 0, -4), 0.0)
	t.check(_heard("kapi_acilir") == 1 and _heard("kapi_kapanir") >= 1 and not s.packs[House.KEY]["kapi"], "kapı açılıp kapanmalı")
	_free(w)

func test_hucum_carpinca_sersemler() -> void:
	var w := _street()
	var s: RefCounted = w["s"]
	_house(s, Vector3(-7, 0, -4))
	var hero := Vector3(-13, 0, -5.4) # Çit karosunun ardında.
	s.tick(STEP, hero, 0.0)
	_begin(s, "hamle", hero)
	for n in 60 * 2:
		s.tick(STEP, hero, 0.0)
		if s.fx[0].has("sersem"):
			break
	t.check(s.fx[0].has("sersem") and _heard("sersemledi") == 1, "çite çarpan ev sersemlemeli")
	s.tick(STEP, hero, 0.0)
	t.check(s.mind[0].get("klip", "") == "daze", "sersemken yalpalamalı")
	t.check(float(s.fx[0]["sersem"]["left"]) > 2.0, "2,5 sn sersem kalmalı")
	s.fx[0].erase("sersem")
	s.tick(STEP, hero, 0.0)
	t.check(s.mind[0].get("klip", "") != "daze", "ayılınca klip bırakılmalı")
	t.check(not s.Harm.afflict(s, 0, "sersem", 1.0, 2.0), "yetenekle sersemlemez")
	_free(w)

func test_uyanis_vurmadan_kalkar() -> void:
	var w := _street()
	var s: RefCounted = w["s"]
	_house(s, Vector3(0, 0, -4), false)
	for n in 60 * 2:
		s.tick(STEP, Vector3(0, 0, 4), 0.0)
	t.check(s.boss_moves == 0 and s.pos[0].distance_to(Vector3(0, 0, -4)) < 0.01 and _heard("uyanis") == 1 and _heard("boss_sozu") == 0, "kalkarken yerinde durmalı")
	for n in 60 * 3:
		s.tick(STEP, Vector3(0, 0, 4), 0.0)
	t.check(_heard("boss_sozu") == 1 and s.boss_moves >= 1, "kalkınca konuşup başlamalı")
	_free(w)

func test_sokak_parsel_parsel_duser_yol_kopmaz() -> void:
	var w := _street()
	var street: RefCounted = w["land"].by["sokak"]
	var grid: RefCounted = w["room"].grid
	street.turn("fener") # Çizimsiz de çökertmemeli.
	street.turn("halka")
	for n in 60 * 14:
		w["land"].tick(STEP)
		grid.tick(STEP)
		if n % 30 == 0:
			t.check(grid.is_connected_without([] as Array[int]), "sokak ikiye bölündü")
	var left := 0
	for tile: int in grid.state.size():
		if grid.state[tile] != grid.BOSLUK and grid.state[tile] != grid.SUTUN:
			left += int(street.rim(tile))
	t.check(left == 0 and street.plots >= 6, "dış halka düşmeli: %d karo kaldı, %d parsel" % [left, street.plots])
	t.check(Array(grid.state).count(grid.SAGLAM) >= 90, "orta sokak kalmalı")
	t.check(w["room"].is_solid(Vector3(0, 0, 8)), "geçit taşının karosu sağlam kalmalı")
	_free(w)

func test_gorev_ve_tas() -> void:
	var db: Node = t._db()
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	q.defs = q.ready(db.all("QST_"), db.has_id)
	for id: String in q.defs:
		if q.defs[id]["veren"] == "NPC_005" and id != "QST_031":
			q.state[id] = {"durum": "bitti", "sayi": 1}
	q.beaten = ["BOS_001", "BOS_002"]
	t.check(q.offer_of("NPC_005") == "", "Normal'de görevin izi olmamalı")
	q.tier = 1
	q.beaten = ["BOS_001"]
	t.check(q.offer_of("NPC_005") == "", "Parşömen Ana yenilmeden verilmemeli")
	q.beaten = ["BOS_001", "BOS_002"]
	t.check(q.offer_of("NPC_005") == "QST_031", "Kâbus'ta verilmeli")
	q.accept("QST_031")
	q.on_boss("BOS_006")
	t.check(q.status("QST_031") == "hazir", "ev yenilince hazır olmalı")
	t.check(not db.get_data("MAP_031").has("gecitsiz"), "taşla gidilen yerin taşı olmalı")
	for key: String in ["BOS_006_NAME", "BOS_006_SAY_1", "BOS_006_SAY_2", "BOS_006_SAY_3", "BOS_006_DIE", "NPC_005_BOS_006", "CHR_005_BOS_006_1", "CHR_005_BOS_006_2", "CHR_005_BOS_006_3",
			"QST_031_NAME", "QST_031_DESC", "QST_031_TALK", "QST_031_BACK", "QST_031_WAIT"] + range(1, 6).map(func(n: int) -> String: return "BOS_006_CHR_00%d" % n):
		t.check(SayLines.exists(key), key + " yazılmamış")
	var journey: RefCounted = load("res://game/scripts/core/journey.gd").new()
	journey.bosses.assign(["BOS_006"])
	var lines := SayLines.new()
	t.check(lines._once("NPC_005", "CHR_001", journey, q).has("NPC_005_BOS_006"), "Edric evi duymalı")
	db.free()

func test_ganimet_ve_zorluk() -> void:
	var db: Node = t._db()
	var loot: RefCounted = load("res://game/scripts/items/loot.gd").new()
	loot.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	loot.items = db.all("ITM_")
	loot.affixes = db.all("AFX_")
	t.check(loot.own_items("BOS_006").size() == 3, "evin üç eşyası olmalı")
	for id: String in ["ITM_233", "ITM_234", "ITM_235"]:
		t.check(not loot.fixed_items("benzersiz").has(id), id + " başkasından düşmemeli")
	Difficulty.now = "kabus"
	var hard: Dictionary = Difficulty.quicken(db.all("BOS_"))
	t.check(not is_equal_approx(hard["BOS_006"]["can"], db.get_data("BOS_006")["can"]) and Difficulty.rules()["cehennem"]["boss_perde"].has("BOS_006"), "Kâbus ve Cehennem ayarı olmalı")
	Difficulty.now = "normal"
	db.free()
