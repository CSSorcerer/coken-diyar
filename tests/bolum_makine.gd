extends RefCounted
## Ayıklama Makinesi (BOS_005, GDD 17 "Ek bosslar"): şerit deseni, altın şeride yürünerek yetişme, sıkışma, dış şeritlerin çöküşü, dairenin
## beşinci katı, görev ve ganimet. Dövüşün bütünü tests/boss5_oyun.gd (ayrı süreç). Alanı bolum_mekanik.gd kurar.

const Field := preload("res://tests/bolum_mekanik.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Engine_ := preload("res://game/scripts/enemies/sorting_engine.gd")
const Hall := preload("res://game/scripts/endgame/office_hall.gd")
const Floor := preload("res://game/scripts/endgame/office_floor.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const Loot := preload("res://game/scripts/items/loot.gd")
const Journey := preload("res://game/scripts/core/journey.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const WALK := 4.0 ## Sözleşme: güvenli yere bu hızla (m/sn) yetişilir.
const STEP := 1.0 / 60.0

var t: SceneTree ## tests/run.gd
var _field := Field.new()

func _hall(boss := true) -> Dictionary:
	var data: Node = t._db()
	var map: Dictionary = data.get_data("MAP_030")
	_field.t = t
	var w := _field._world(map["izgara"], map["mekanik"])
	w["swarm"].defs = data.all("ENM_")
	w["swarm"].defs.merge(data.all("BOS_"))
	w["swarm"].land = w["land"]
	data.free()
	if boss:
		w["swarm"].spawn("BOS_005", Vector3(0, 0, -4), 0.0, 0)
		w["swarm"].wake(0)
		Engine_.tick(w["swarm"], 0.01)
		Engine_.tick(w["swarm"], 9.0) # Uyanış biter.
	return w

func _move(w: Dictionary, kind: String, stage := 1) -> Dictionary:
	for move: Dictionary in w["swarm"].defs["BOS_005"]["hamleler"]:
		if move["tur"] == kind and int(move["evre"]) <= stage and int(move.get("son_evre", 9)) >= stage:
			return move
	return {}

func test_desen_hep_yetisilir() -> void:
	for count: int in [7, 5]:
		var all := Engine_.patterns(count)
		t.check(all.size() >= 6, "%d şeritte %d desen" % [count, all.size()])
		for row: Array in all:
			for flip in 2: # Tersi de okunur.
				for n in count:
					var gold: bool = row[n] != flip
					var near: bool = (n > 0 and (row[n - 1] != flip)) or (n < count - 1 and (row[n + 1] != flip))
					t.check(gold or near, "altın komşusu olmayan şerit: %s" % str(row))
	var need := Engine_.WIDE / WALK
	var data: Node = t._db()
	for move: Dictionary in data.get_data("BOS_005")["hamleler"]:
		if move["tur"] == "tasnif":
			t.check(float(move["uyari"]) >= need + 0.25, "uyarı bir şerit eni yürümeye ve görmeye yetmeli")
		if move.has("ardindan"): # Yutulan, halkadan yürüyerek çıkar.
			t.check((float(move["ardindan"]["yaricap"]) - 1.7) / WALK < float(move["ardindan"]["uyari"]) - 0.2, "halkadan çıkılamaz")
	data.free()

## Her şeridin her yerinden, 0,2 sn geç kalkıp 4 m/sn ile yürüyen altın şeride varır; bant yürürken de.
func test_altin_serit_kurtarir() -> void:
	for belt: bool in [false, true]:
		var w := _hall()
		var s: RefCounted = w["swarm"]
		if belt:
			Engine_.book(s)["bant"] = {"bek": 0.0, "sol": 99.0, "yon": 1.0, "hiz": 2.0}
		for start in range(-13, 14, 3):
			s.Moves.cancel(s, 0)
			s.omens.clear()
			var hero := Vector3(start, 0, 3.0)
			s.Moves.begin(s, 0, _move(w, "tasnif", 3), hero)
			var late := 0.2
			for k in 400:
				if not s.mind[0].has("hamle") or s.mind[0]["hamle"]["sira"] >= 3:
					break
				var gold: Array = Engine_.book(s)["altin"]
				var now: Dictionary = s.mind[0]["hamle"]
				late = 0.2 if float(now["ara"]) > 0.0 else late - STEP
				if late <= 0.0 and not gold.is_empty() and not gold.has(Engine_.lane_of(hero.x)):
					var best := 99.0
					for lane: int in gold:
						var off := Engine_.middle(lane) - hero.x
						best = off if absf(off) < absf(best) else best
					hero.x += signf(best) * WALK * STEP
				hero += w["land"].by["tasnif"]._push(hero, STEP)
				s.Moves.step(s, 0, STEP, hero)
				t.check(s.omens.is_empty(), "x=%d, bant %s: %d. baskı yakaladı" % [start, belt, int(now["sira"])])
				s.omens.clear()
				t.check(w["room"].is_walkable(hero), "bant boşluğa itti")
		_field._free(w)

func test_baski_turuncuya_iner() -> void:
	var w := _hall()
	var s: RefCounted = w["swarm"]
	var hits: Array = []
	s.did.connect(func(what: String, _a: Vector3, d: Dictionary) -> void:
		if what == "serit_iner":
			hits.append(d["serit"]))
	s.spawn("ENM_037", Vector3(-12, 0, 6), 0.0)
	s.spawn("ENM_037", Vector3(-8, 0, 6), 0.0)
	s.Moves.begin(s, 0, _move(w, "tasnif"), Vector3.ZERO)
	var gold: Array = s.mind[0]["hamle"]["altin"]
	var hot: int = range(7).filter(func(n: int) -> bool: return not gold.has(n))[0]
	s.Moves.step(s, 0, 1.31, Vector3(Engine_.middle(hot), 0, 0))
	t.check(hits.size() == 7 - gold.size() and hits.all(func(n: int) -> bool: return not gold.has(n)), "baskı yalnız turuncuya iner")
	t.check(s.omens.size() == 1, "turuncudaki kahraman vurulmalı")
	Engine_.tick(s, STEP)
	t.check(range(s.count()).all(func(j: int) -> bool: return s.kind[j] == "BOS_005" or gold.has(Engine_.lane_of(s.pos[j].x))), "baskı kendi memurunu da ezmeli")
	t.check(not (0 in gold and 1 in gold) and s.count() < 3, "yan yana iki uç şeritten biri hep turuncudur")
	s.Moves.step(s, 0, 0.4, Vector3.ZERO)
	var turned: Array = s.mind[0]["hamle"]["altin"]
	t.check(range(7).all(func(n: int) -> bool: return gold.has(n) != turned.has(n)), "ardından tersi okunmalı")
	_field._free(w)

func test_bant_durunca_sikisir() -> void:
	var w := _hall()
	var s: RefCounted = w["swarm"]
	var seen: Array = []
	s.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: seen.append(what))
	s.Moves.begin(s, 0, _move(w, "bant_akit", 2), Vector3(20, 0, 0))
	t.check(Engine_.flow(s, Vector3(0, 0, 3)) == Vector3.ZERO, "uyarıda bant durur")
	Engine_.tick(s, 1.05)
	var a := Engine_.flow(s, Vector3(0, 0, 3))
	var b := Engine_.flow(s, Vector3(4, 0, 3))
	t.check(is_equal_approx(a.length(), 2.0) and a.is_equal_approx(-b), "komşu şerit ters yöne akmalı")
	var before: float = s.hp[0]
	s.hit(0, 10.0)
	var plain: float = before - s.hp[0]
	s.mind[0]["hamle"] = {"veri": {"tur": "cekme"}}
	Engine_.tick(s, 0.1)
	t.check(Engine_.flow(s, Vector3(0, 0, 3)) == Vector3.ZERO, "yutarken bant durmalı")
	s.mind[0].erase("hamle")
	for k in 362:
		Engine_.tick(s, STEP)
	t.check(s.mind[0].has("sikis") and seen.has("bant_uyanir") and seen.has("bant_durur") and seen.has("sikisti"), "bant durunca sıkışmalı: %s" % str(seen))
	before = s.hp[0]
	s.hit(0, 10.0)
	t.check(absf((before - s.hp[0]) / plain - 1.3) < 0.01, "sıkışınca 1,3 kat hasar")
	t.check(Engine_.holds(s, 0, STEP), "sıkışan hamle yapmaz")
	Engine_.tick(s, 2.6)
	t.check(not s.mind[0].has("sikis") and seen.has("sikisma_biter") and not Engine_.holds(s, 0, STEP), "iki buçuk saniye sonra çözülmeli")
	_field._free(w)

func test_dis_seritler_coker() -> void:
	for early: bool in [false, true]:
		var w := _hall()
		var s: RefCounted = w["swarm"]
		var room: Node3D = w["room"]
		s.did.emit("arena", Vector3.ZERO, {"id": "BOS_005", "tur": "tasnif", "an": "coker", "yerler": []})
		w["land"]._sprout({"tur": "tasnif", "an": "coker", "yerler": []})
		t.check(Engine_.lanes(s) == [1, 2, 3, 4, 5], "beş şerit kalmalı")
		for k in 900:
			w["land"].tick(STEP)
			room.grid.tick(STEP)
			t.check(room.grid.is_connected_without([] as Array[int]), "zemin tek parça kalmalı")
			if early and k == 60:
				s.hit(0, 1e12)
		for lane in 7:
			for z in range(-9, 12, 2):
				var stands: bool = room.is_walkable(Vector3(Engine_.middle(lane) + 1.0, 0, z))
				t.check(stands == (early or lane in [1, 2, 3, 4, 5]), "erken %s: şerit %d, z %d ayakta: %s" % [early, lane, z, stands])
		if early: # Ganimetin ve merdivenin yolu kapanmaz.
			t.check(range(room.grid.state.size()).all(func(n: int) -> bool: return room.grid.state[n] != TileGrid.SAGLAM or room.grid.protected.has(n)), "makine susunca hiçbir karo çökmemeli")
		_field._free(w)

# --- Daire ---

func _office() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/MAP_020.json"))

func test_besinci_kat_salondur() -> void:
	var data: Node = t._db()
	var map := _office()
	var cfg: Dictionary = map["kademe"]
	t.check(range(1, 21).filter(func(n: int) -> bool: return Hall.due(n, cfg)) == [5, 10, 15, 20], "her beşinci kat")
	var before := 0.0
	for n: int in [5, 10, 15]:
		var plan := Hall.plan(map, data.get_data("MAP_030"), n)
		t.check(plan["boss"] == "BOS_005" and not plan.has("obek") and not plan.has("cikis") and float(plan["cokme_aralik"]) == 0.0, "salonda öbek, merdiven ve rastgele çökme olmaz")
		t.check(is_equal_approx(Difficulty.power(plan), 7.0 * Floor.strength(n, cfg)) and Difficulty.power(plan) > before, "kat gücü")
		before = Difficulty.power(plan)
	t.check(not data.get_data("MAP_030").has("kat"), "salonun verisi bozulmamalı")
	var hall := Hall.new()
	hall.enter(5, cfg, {"boss": "BOS_005"})
	t.check(not hall.counts({"id": "ENM_037"}) and hall.counts({"id": "BOS_005"}), "yalnız makine sayılır")
	t.check(hall.working(["SERH_GECIKME", "SERH_TAKSA", "SERH_YAK"], cfg) == ["SERH_TAKSA"], "karo düşüren ve gören şerh kenara konur")
	hall.enter(6, cfg, {})
	t.check(hall.counts({"id": "ENM_015"}) and hall.working(["SERH_YAK"], cfg) == ["SERH_YAK"], "sonraki kat olağandır")
	data.free()

func test_gorev() -> void:
	var data: Node = t._db()
	var q := Quests.new()
	for id: String in ["QST_026", "QST_030"]:
		q.defs[id] = data.get_data(id)
	q.beaten = ["BOS_004"]
	t.check(q.offer_of("NPC_012") == "QST_026", "önce bir kat")
	q.depth = Journey.new().kat
	t.check(q.offer_of("NPC_012") == "QST_026", "eski kayıt: kat 0")
	q.depth = 1
	t.check(q.offer_of("NPC_012") == "QST_030", "bir kat bitince makine")
	q.accept("QST_030")
	t.check(q.offer_of("NPC_012") == "QST_026", "yinelenen görev arkada bekler")
	q.on_boss("BOS_005")
	t.check(q.status("QST_030") == "hazir" and q.offer_of("NPC_012") == "QST_030", "makine durunca hazır")
	var late := Quests.new()
	late.defs = q.defs
	late.beaten = ["BOS_004", "BOS_005"]
	late.accept("QST_030")
	t.check(late.status("QST_030") == "hazir", "makineyi görevden önce durduran beklemez")
	data.free()

func test_kendi_ganimeti() -> void:
	var data: Node = t._db()
	var loot := Loot.new()
	loot.items = data.all("ITM_")
	loot.affixes = data.all("AFX_")
	loot.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	loot.class_id = "CHR_001"
	loot.level = 40
	t.check(loot.own_items("BOS_005") == ["ITM_230", "ITM_231", "ITM_232"], "üç eşyası: %s" % str(loot.own_items("BOS_005")))
	var beast: Dictionary = data.get_data("BOS_005").duplicate()
	var share := [0, 0]
	for k in 2:
		loot.boss_sure = [1.0, 0.35][k]
		loot.rng.seed = 5
		for turn in 200:
			share[k] += loot.drops(beast, 0.0).filter(func(e: Dictionary) -> bool: return e["tur"] == "esya" and loot.items[e["esya"]["item"]].get("yalniz_boss", "") == "BOS_005").size()
	t.check(share[0] == 200 and share[1] > 40 and share[1] < 100, "ilk kesişte hep, yeniden kesişte üçte bir: %s" % str(share))
	data.free()

## Asıl hamlesi dövüş boyunca tükenmez: `dalga` bir ayıklamadaki baskı sayısıdır, `kez` motorda bütün dövüşün hakkıdır.
func test_ayiklama_tukenmez() -> void:
	var data: Node = t._db()
	var moves: Array = data.get_data("BOS_005")["hamleler"]
	data.free()
	var choose: Callable = (load("res://game/scripts/enemies/boss_moves.gd") as GDScript).choose
	for stage: int in [1, 3]:
		var at := -1
		for k in moves.size():
			if moves[k]["tur"] == "tasnif" and stage >= int(moves[k]["evre"]) and stage <= int(moves[k].get("son_evre", 9)):
				at = k
		var m := {"son": -1, "bek": moves.map(func(_v: Dictionary) -> float: return 1.0), "kez_%d" % at: 12}
		m["bek"][at] = -5.0
		t.check(choose.call(m, moves, stage, 5.0) == at, "%d. evrede ayıklama on ikinci kezden sonra da gelmeli" % stage)
	t.check(moves.filter(func(v: Dictionary) -> bool: return v["tur"] == "tasnif").map(func(v: Dictionary) -> int: return int(v.get("dalga", 0))) == [2, 3], "baskı sayısı 2, son evrede 3")

## Gövdeye değmenin uyarısı yoktur ve yutma kahramanı oraya çeker: işaretli darbe kadar yakmamalı.
func test_govdeye_degmek_hafif() -> void:
	var w := _hall()
	var s: RefCounted = w["swarm"]
	var touch: float = s.Harm.touch(s, 0, 0.0)
	t.check(touch > 0.0 and touch <= s.damage_of(0) * 0.31, "değme %.1f, darbe %.1f" % [touch, s.damage_of(0)])
	_field._free(w)
