extends RefCounted
## Batık Şehir (GDD 17, T-F14): döşeme kuralları, kırılışlar, asılı dalga, su perdesi, dönen dalga ve pres.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Models := preload("res://game/scripts/map/models.gd")
const FACING := ["ev_cephe_0", "ev_cephe_1", "pazar_tezgahi", "heykel_ulak", "cekmece_dolap"]
const FILL := ["............", "............", "............", "............", "............", "............", "............", "............", "............", "............", "............", "............"]

var t: SceneTree ## tests/run.gd

func _db() -> Node:
	var db: Node = t._db()
	if not db.has_id("MAP_004"): # Bölge henüz kapalı: taslaktan okunur.
		(load("res://tools/vitrin_mekanik.gd") as GDScript).draft("MAP_004", db)
	return db

func test_sehir_dosemesi() -> void:
	var db := _db()
	var seen := {}
	for s in 10:
		var a: Dictionary = t._furnished(db, "MAP_004", s)
		var again: Dictionary = t._furnished(db, "MAP_004", s)
		t.check(str(a["sus"]) == str(again["sus"]), "şehir tohum %d: aynı tohum aynı süs olmalı" % s)
		again["room"].free()
		var room: Node3D = a["room"]
		t.check(room.grid.is_connected_without([] as Array[int]), "şehir tohum %d: yol kopuk" % s)
		var lamps := 0
		var cats := 0
		var windows := 0
		for entry: Array in a["sus"]:
			var part: String = entry[0]
			seen[part] = true
			cats += int(part == "asili_balik_1")
			windows += int(part == "ev_cephe_1") - int(part == "isik")
			if part in FACING:
				t.check(absf(wrapf(entry[3], -180.0, 180.0)) <= 25.01, "şehir: %s arkasını dönmüş" % part)
			var x := floori(entry[1] / 2.0 + room.grid.width * 0.5)
			var y := floori(entry[2] / 2.0 + room.grid.height * 0.5)
			if part == "isik" or x < 0 or y < 0 or x >= room.grid.width or y >= room.grid.height:
				continue
			var tile: int = y * room.grid.width + x
			lamps += int(part == "fener")
			t.check(tile != a["start"] and tile != a["exit"], "şehir: girişte ya da çıkışta %s" % part)
			t.check((a["rows"][y] as String)[x] != "T", "şehir: tuzakta %s" % part)
			t.check(room.grid.state[tile] != TileGrid.BOSLUK, "şehir: boşlukta %s" % part)
			t.check((room.grid.state[tile] == TileGrid.SUTUN) == Furnisher.SOLID.has(part), "şehir: %s yanlış karoda" % part)
		t.check(lamps >= 6 and cats == 1 and windows == 0, "şehir tohum %d: %d fener, %d kedi, %d ışıksız pencere" % [s, lamps, cats, windows])
		room.free()
	var kit: Dictionary = Models._open("MDL_090")
	for part: String in kit:
		t.check(seen.has(part) or part.begins_with("zemin") or part.begins_with("kule") or part in ["asili_su", "su_perdesi", "birikinti", "balik"], "şehir: %s hiç konmadı" % part)
	for part: String in seen:
		t.check(part == "isik" or kit.has(part), "şehir: takımda %s yok" % part)
	db.free()

func test_sehir_kirilir() -> void:
	var db := _db()
	var a: Dictionary = t._furnished(db, "MAP_004", 2)
	var w: Dictionary = t._ruin(a["rows"], "batik_sehir", 0.0, a["sus"])
	var ruin: Node3D = w["ruin"]
	var kinds := {}
	for list: Array in w["room"].painted.props.values().duplicate():
		for prop: Dictionary in list:
			var kind: String = ruin.breakables.kind_of(prop)
			if kind != "" and ruin.inside(prop["at"]):
				ruin.breakables.hit(prop, 999.0, Vector3.RIGHT)
				kinds[kind] = kinds.get(kind, []) + [prop]
	t._run(ruin, 5.0)
	for kind: String in ["midye", "dolap", "sepet", "sutun", "duvar", "fener"]:
		t.check(kinds.has(kind) and kinds[kind].all(func(p: Dictionary) -> bool: return p.has("kirik")), "şehir: %s kırılmadı" % kind)
	a["room"].free()
	t._end(w)
	db.free()

func _helper() -> RefCounted:
	var made: RefCounted = (load("res://tests/bolum_mekanik.gd") as GDScript).new()
	made.t = t
	return made

func test_asili_dalga() -> void:
	var h := _helper()
	var w: Dictionary = h._world(FILL, [{"tur": "asili_dalga", "sayi": 1, "yaricap": 3.0}])
	var wave: RefCounted = w["land"].by["asili_dalga"]
	var c: Dictionary = wave.sites[0]
	var hero: Node3D = w["player"]
	var s: RefCounted = w["swarm"]
	var heard: Array = []
	w["land"].heard.connect(func(what: String, _at: Vector3) -> void: heard.append(what))
	s.spawn("ENM_001", c["at"] + Vector3(-1.5, 0, 0), 0.0)
	s.hp[0] = 1000.0
	hero.position = c["at"] + Vector3(4.0, 0, 0)
	h._tick(w, 1.0)
	t.check(c["hal"] == "", "dalga altına girilmeden inmemeli")
	w["land"].blow(c["at"], 0.35)
	t.check(c["hal"] == "" and c["titrer"] > 0.0, "mermi dalgayı yalnız uğuldatmalı")
	hero.position = c["at"] + Vector3(-signf(c["at"].x + 0.01), 0, 0) # İçeri doğru: kenarda boşluk var.
	hero.afflict("yanik", 1.0, 30.0)
	s.pos[0] = c["at"] + Vector3(-1.5, 0, 0)
	h._tick(w, 0.6)
	t.check(c["hal"] == "uyari" and w["land"].affects(hero.position).has("dalga"), "gölge önce koyulaşmalı")
	var life: float = hero.health.hp
	var far: float = absf(hero.position.x - c["at"].x)
	h._tick(w, 1.0)
	t.check(c["hal"] == "yerde" and hero.health.hp < life - 5.0, "dalga inip vurmalı (%s)" % c["hal"])
	h._tick(w, 0.4) # Savrulma bitsin.
	t.check(absf(hero.position.x - c["at"].x) > far + 0.8, "dalga dışarı savurmalı (%s, %s, %s)" % [far, hero.position - c["at"], hero.push])
	t.check(not hero.fx.has("yanik"), "su yanığı söndürmeli")
	t.check(s.hp[0] < 1000.0, "canavar da aynı kurala uymalı")
	t.check("dalga_gerilir" in heard and "dalga_iner" in heard and "balik_cirpinir" in heard, "dalganın sesleri eksik: %s" % str(heard))
	hero.position = c["at"] + Vector3(6.0, 0, 0)
	h._tick(w, 8.0)
	t.check(c["hal"] == "", "su yerine dönmeli")
	w["land"].blow(c["at"], 2.0)
	t.check(c["hal"] == "uyari" and c["sure"] < 0.5, "ağır darbe dalgayı erken indirmeli")
	h._free(w)

func test_su_perdesi() -> void:
	var h := _helper()
	var w: Dictionary = h._world(FILL, [{"tur": "su_perdesi", "sayi": 1}])
	var wall: RefCounted = w["land"].by["su_perdesi"]
	t.check(wall.sites.size() == 1 and w["room"].grid.is_connected_without([] as Array[int]), "perde kurulmalı")
	var c: Dictionary = wall.sites[0]
	var hero: Node3D = w["player"]
	var s: RefCounted = w["swarm"]
	var way: Vector3 = c["dik"]
	hero.position = c["at"] - way * 1.4
	var shoot := func() -> void: s.shots.append({"pos": c["at"] + way * 1.5 + Vector3(0, 0.8, 0), "dir": -way, "nasil": {}, "speed": 6.0, "damage": 9.0, "left": 3.0, "cizim": ""})
	shoot.call()
	h._tick(w, 0.6)
	t.check(s.shots.is_empty() and c["saplanan"].size() == 1, "mermi perdede kalmalı")
	h._tick(w, 3.0)
	t.check(c["saplanan"].is_empty(), "saplanan mermi sönmeli")
	h._tick(w, 0.9, Vector2(way.x, way.z))
	t.check(wall._off(c, hero.position) > 0.3, "perdeden yürüyerek geçilmeli")
	w["land"].chill(c["at"], 1.5)
	h._tick(w, 1.2, Vector2(-way.x, -way.z))
	t.check(wall.frozen(c) and wall._off(c, hero.position) > 0.3 and w["land"].affects(c["at"])["duvar"], "donmuş perde duvar olmalı")
	t.check(not w["room"].costly.is_empty(), "yol bulma donmuş perdeyi bilmeli")
	shoot.call()
	h._tick(w, 0.5, Vector2.ZERO)
	t.check(c["saplanan"].is_empty() and s.shots.is_empty(), "buz mermiyi kırmalı")
	h._tick(w, 3.0)
	t.check(not wall.frozen(c) and w["room"].costly.is_empty(), "perde dört saniyede çözülmeli")
	w["land"].chill(c["at"], 1.5)
	w["land"].heat(c["at"], 1.0)
	t.check(not wall.frozen(c), "ateş perdeyi çözmeli")
	h._free(w)

func test_donen_dalga_ve_pres() -> void:
	for id: String in ["TRP_014", "TRP_015"]:
		var h := _helper()
		var rows := FILL.duplicate()
		rows[5] = ".....T......"
		var w: Dictionary = h._world(rows, [], "", 0.0, [id])
		var traps: Node3D = w["traps"]
		var trap: Dictionary = traps.list[0]
		var at: Vector3 = trap["node"].position
		var hero: Node3D = w["player"]
		var data: Dictionary = traps.defs[id]
		var warned := [0, 0]
		traps.stirred.connect(func(_a: Vector3, _i: String, _d: Dictionary) -> void: warned[0] += 1)
		traps.fired.connect(func(_a: Vector3, _i: String, _t: int) -> void: warned[1] += 1)
		hero.position = at + Vector3(0.5, 0, 0)
		trap["time"] = 0.0
		var life: float = hero.health.hp
		var quiet: float = float(data["aralik"]) - float(data["aktif"])
		for n in int((quiet - 0.1) * 60.0):
			traps._process(1.0 / 60.0)
		t.check(warned == [1, 0] and hero.health.hp == life, "%s önce uyarmalı %s" % [id, str(warned)])
		for n in 14:
			traps._process(1.0 / 60.0)
		t.check(warned[1] == 1 and hero.health.hp < life, id + " vurmalı")
		if id == "TRP_014":
			t.check(hero.push.x > 3.0, "dönen dalga dışarı savurmalı")
		else:
			t.check(hero.fx.has("isaret"), "pres iade damgası vurmalı")
		h._free(w)
