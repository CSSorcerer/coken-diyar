extends RefCounted
## Bölge mekaniği ve veri güdümlü tuzaklar (GDD 07, 17): her tür için kural, güvenlik ve adalet sınaması.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const PathFinder := preload("res://game/scripts/map/path_finder.gd")
const STEP := 1.0 / 60.0

var t: SceneTree ## tests/run.gd
var db: Node

## Küçük deneme alanı: karolar, kahraman, sürü, tuzaklar ve istenen mekanik. `look` boşsa çizim kurulmaz.
func _world(rows: Array, list: Array, look := "", collapse := 0.0, types: Array = []) -> Dictionary:
	db = t._db()
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	room.build(rows, t._karo_cfg(), collapse, 1, look)
	var traps: Node3D = load("res://game/scripts/map/traps.gd").new()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.ground = room
	s.rng.seed = 3
	traps.defs = db.all("TRP_")
	traps.room = room
	traps.swarm = s
	traps.player = load("res://game/scripts/player/player.gd").new()
	traps.player.setup(db.get_data("CHR_001"), 100.0)
	traps.player.ground = room
	traps.player.is_blocked = room.is_blocked
	traps.build(rows, types, 5)
	traps.land.build(null, {"mekanik": list, "cokme_gorunum": "buz" if collapse > 0.0 else ""}, rows, 9)
	return {"room": room, "traps": traps, "swarm": s, "player": traps.player, "land": traps.land}

func _free(w: Dictionary) -> void:
	for key: String in ["room", "traps", "player"]:
		w[key].free()
	db.free()

func _tick(w: Dictionary, seconds: float, way := Vector2.ZERO, each := Callable()) -> void:
	for n in roundi(seconds / STEP):
		w["player"].step(STEP, way, false)
		w["land"].tick(STEP)
		w["swarm"].tick(STEP, w["player"].position, 0.0)
		if each.is_valid():
			each.call()

func test_mekanik_yerlesir() -> void:
	# Aynı tohum aynı yer; T, giriş ve çıkış boş kalır; yol hiçbir türde kopmaz.
	var base: Node = t._db()
	var all: Array = []
	for kind: String in load("res://game/scripts/map/mechanics/mechanics.gd").KINDS:
		all.append({"tur": kind})
	for id: String in ["MAP_012", "MAP_016"]:
		for s in 4:
			var a: Dictionary = t._furnished(base, id, s)
			var spots: Array = []
			for again in 2:
				var w := _world(a["rows"], all + [{"tur": "bilinmeyen"}])
				var land: Node3D = w["land"]
				spots.append(str(land.by["spor_bulutu"].sites.map(func(c: Dictionary) -> Vector3: return c["at"])) + str(land.by["ziplatan_sapka"].caps.size()) + str(land.by["kaygan_buz"].tiles.keys()))
				t.check(land.by.size() == all.size(), "%s: tür eksik: %s" % [id, str(land.by.keys())])
				t.check(land.by["spor_bulutu"].sites.size() >= 8 and land.by["ziplatan_sapka"].caps.size() >= 8 and land.by["parlak_mantar"].list.size() >= 14, "%s: mekanik az yerleşti" % id)
				for tile: int in w["room"].grid.reserved:
					var row: String = a["rows"][tile / w["room"].grid.width]
					t.check(row[tile % w["room"].grid.width] == ".", "%s: mekanik tuzakta ya da dolu karoda" % id)
				t.check(w["room"].grid.is_connected_without([] as Array[int]), id + ": yol koptu")
				_free(w)
			t.check(spots[0] == spots[1], id + ": aynı tohum aynı yer olmalı")
			a["room"].free()
	base.free()

func test_spor_bulutu() -> void:
	var w := _world(t._field(11), [{"tur": "spor_bulutu", "sayi": 2}])
	var spores: RefCounted = w["land"].by["spor_bulutu"]
	var c: Dictionary = spores.sites[0]
	var p: Node3D = w["player"]
	p.position = c["at"] + Vector3(0.8, 0, 0)
	spores.sites[1]["kalan"] = 99.0
	c["kalan"] = 0.1
	_tick(w, 0.9)
	t.check(c["hal"] == "sis" and p.health.hp == p.health.max_hp, "önce şişip uyarmalı")
	_tick(w, 1.4)
	t.check(c["hal"] == "bulut" and p.fx.has("zehir"), "bulutta kalan zehirlenir")
	t.check(w["land"].affects(c["at"]).has("spor") and not w["room"].costly.is_empty(), "bulut yeri bilinmeli")
	# Ateş patlatır, zincirler; patlama uzağa vurmaz.
	var other: Dictionary = spores.sites[1]
	other["at"] = c["at"] + Vector3(3.2, 0, 0)
	other["hal"] = "bulut"
	other["r"] = 2.2
	other["kalan"] = 5.0
	p.position = c["at"] - Vector3(0, 0, 9.0 * (1.0 if c["at"].z > 0.0 else -1.0)) # Haritanın içinde kalsın.
	p.fx.clear()
	w["swarm"].spawn("ENM_001", c["at"] + Vector3(1.0, 0, 0), 0.0)
	w["swarm"].hp[0] = 500.0
	var bangs := [0]
	w["land"].did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: bangs[0] += int(what == "spor_patlar"))
	var hp: float = p.health.hp
	w["land"].heat(c["at"], 0.5)
	_tick(w, 1.0)
	t.check(bangs[0] == 2, "yanındaki bulut da patlamalı: %d" % bangs[0])
	t.check(w["swarm"].hp[0] < 475.0 and p.health.hp == hp, "patlama canavara vurmalı, uzaktakine değmemeli")
	# Yakılan fenerin çevresinde bulut oluşmaz.
	w["land"].soothe(c["at"], 6.0)
	c["hal"] = ""
	c["r"] = 0.0
	c["kalan"] = 0.0
	p.position = c["at"]
	_tick(w, 1.0)
	t.check(c["hal"] == "", "yatışan yerde kese şişmemeli")
	_free(w)

func test_canavar_buluta_girmez() -> void:
	var w := _world(t._field(13), [{"tur": "spor_bulutu", "sayi": 1}])
	var c: Dictionary = w["land"].by["spor_bulutu"].sites[0]
	c.merge({"at": Vector3.ZERO, "hal": "bulut", "r": 2.2, "kalan": 60.0, "t": 9.0}, true)
	w["player"].position = Vector3(6.5, 0, 0)
	w["swarm"].spawn("ENM_001", Vector3(-6, 0, 0.3), 0.0)
	var least := [99.0]
	_tick(w, 7.0, Vector2.ZERO, func() -> void:
		c["r"] = 2.2
		if w["swarm"].count():
			least[0] = minf(least[0], w["swarm"].pos[0].length()))
	t.check(least[0] > 1.9, "uyanık canavar buluta girdi: %.2f" % least[0])
	t.check(w["swarm"].count() == 1 and w["swarm"].pos[0].distance_to(w["player"].position) < 2.0, "bulutun çevresinden dolaşıp gelmeli")
	_free(w)

func test_ziplatan_sapka_bosluk_asar() -> void:
	var rows: Array = []
	for y in 11:
		rows.append("....__....." if y != 5 else "...........")
	var w := _world(rows, [{"tur": "ziplatan_sapka", "sayi": 6}])
	var caps: RefCounted = w["land"].by["ziplatan_sapka"]
	t.check(caps.caps.any(func(c: Dictionary) -> bool: return caps._on_brink(w["room"].tile_at(c["at"]), 4) or c["at"].x < 0.0), "boşluğun yakasında şapka yok")
	# Her şapkadan her yöne iniş sağlam yere.
	for c: Dictionary in caps.caps:
		for n in 16:
			var to: Vector3 = caps.landing(c["at"], Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 16.0))
			t.check(w["room"].is_solid(to) and w["land"].inside(to), "boşluğa indiriyor: %s" % to)
	caps.clear()
	caps.put(w["room"].tile_at(Vector3(-4, 0, -4)))
	var p: Node3D = w["player"]
	p.position = Vector3(-5.6, 0, -4)
	p.last_solid = p.position
	var high := [0.0]
	_tick(w, 1.6, Vector2.RIGHT, func() -> void:
		high[0] = maxf(high[0], p.position.y)
		if p.position.y > 0.5:
			t.check(p.is_dashing(), "havada vurulmamalı"))
	t.check(high[0] > 2.0, "zıplamadı: %.2f" % high[0])
	t.check(p.position.x > 1.0 and p.position.y == 0.0 and p.health.hp == p.health.max_hp and not p.carried, "boşluğu aşıp sağlam inmeli: %s" % p.position)
	# Canavar da fırlar ve düşmez.
	p.position = Vector3(6, 0, -4)
	w["swarm"].spawn("ENM_001", Vector3(-4, 0, -4.2), 0.0)
	_tick(w, 0.5)
	t.check(w["swarm"].pos[0].y > 0.5, "canavar fırlamalı")
	_tick(w, 1.0)
	t.check(w["swarm"].count() == 1 and w["swarm"].pos[0].y == 0.0 and w["swarm"].falling[0] <= 0.0 and w["swarm"].pos[0].x > 0.0, "canavar sağlam inmeli")
	# Uçarken kasabaya geçilirse yerde kalır.
	caps._launch(caps.caps[0], Vector3.RIGHT)
	caps.left()
	t.check(not p.carried and p.position.y == 0.0, "havada asılı kaldı")
	_free(w)

func test_yol_bulma_saygili() -> void:
	var w := _world(t._field(9), [{"tur": "ziplatan_sapka", "sayi": 0}])
	var caps: RefCounted = w["land"].by["ziplatan_sapka"]
	var room: Node3D = w["room"]
	caps.put(room.tile_at(Vector3.ZERO))
	var at := Vector3(-6, 0, 0)
	for n in 400:
		var next: Vector3 = PathFinder.next_point(room, at, Vector3(6, 0, 0))
		at = at.move_toward(next, 0.08)
		t.check(at.length() > 0.62, "yol şapkanın üstünden geçti: %s" % at)
		if at.distance_to(Vector3(6, 0, 0)) < 0.1:
			break
	t.check(at.distance_to(Vector3(6, 0, 0)) < 0.2, "hedefe varmadı: %s" % at)
	t.check(PathFinder.next_point(room, Vector3(-3, 0, 0), Vector3.ZERO) == Vector3.ZERO, "tıklanan şapkaya gidilmeli")
	# Tek yol oradansa yine geçilir.
	_free(w)
	var narrow := _world(["......."], [])
	narrow["room"].costly[3] = 9.0
	t.check(PathFinder.next_point(narrow["room"], Vector3(-5, 0, 0), Vector3(5, 0, 0)).x > -5.0, "tek yolu kapatmamalı")
	_free(narrow)

func test_parlak_mantar() -> void:
	var rows: Array = t._field(10)
	rows[2] = "..#....#.."
	var w := _world(rows, [{"tur": "parlak_mantar", "sayi": 4}], "spor_patikasi")
	var glow: RefCounted = w["land"].by["parlak_mantar"]
	var one: Dictionary = glow.list[0]
	t.check(w["room"].painted.lanterns.size() == glow.list.size(), "ışığı fener listesinde olmalı")
	w["player"].position = one["at"] + Vector3(6, 0, 0)
	_tick(w, 2.0)
	t.check(one["guc"] > 0.95 and one["isik"]["acik"], "uzaktayken yanar")
	w["player"].position = one["at"] + Vector3(0.3, 0, 0)
	_tick(w, 1.0)
	t.check(one["guc"] < 0.3 and not one["isik"]["acik"], "yaklaşınca kısılır: %.2f" % one["guc"])
	var said := [0]
	w["land"].heard.connect(func(what: String, _a: Vector3) -> void: said[0] += int(what == "fisilti"))
	w["land"].blow(one["at"], 0.4)
	w["land"].blow(one["at"], 0.4)
	_tick(w, 3.0)
	t.check(one["sonuk"] and said[0] == 1 and not one["isik"]["acik"], "vurulunca söner, bir kez fısıldar")
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	for n in glow.WHISPERS:
		t.check(text.contains("WHISPER_%d," % (n + 1)), "fısıltı yazısı yok: %d" % (n + 1))
	_free(w)

func test_kaygan_buz() -> void:
	var w := _world(t._field(12), [{"tur": "kaygan_buz", "oran": 0.0}])
	var ice: RefCounted = w["land"].by["kaygan_buz"]
	var p: Node3D = w["player"]
	p.position = Vector3(-6, 0, 0)
	_tick(w, 0.5, Vector2.RIGHT)
	var dry: Vector3 = p.position
	_tick(w, 0.5)
	t.check(p.position == dry, "kuru yerde kaymamalı")
	for tile: int in w["room"].grid.state.size():
		ice.tiles[tile] = {"su": 0.0}
	p.position = Vector3(-6, 0, 0)
	_tick(w, 0.2, Vector2.RIGHT)
	var slow: float = p.position.x + 6.0
	t.check(slow > 0.0 and slow < p.speed * 0.2 * 0.8, "buzda ivmelenme yavaş olmalı: %.2f" % slow)
	_tick(w, 1.0, Vector2.RIGHT)
	var at: float = p.position.x
	_tick(w, 1.0)
	t.check(p.position.x > at + 0.35, "durunca kaymalı: %.2f" % (p.position.x - at))
	at = p.position.x
	_tick(w, 0.5)
	t.check(is_equal_approx(p.position.x, at), "sonunda durmalı")
	# Ateş eritir, sonra yeniden donar.
	w["land"].heat(p.position, 1.5)
	t.check(not w["land"].affects(p.position).has("kaygan"), "eriyen yer kaymaz")
	_tick(w, 6.2)
	t.check(w["land"].affects(p.position).has("kaygan"), "altı saniye sonra yeniden donar")
	# Kenarda bırakılan tuş boşluğa kaydırmaz.
	p.position = Vector3(8.5, 0, 0)
	_free(w)
	var rows: Array = t._field(8)
	for y in 8:
		rows[y] = ".....___"
	w = _world(rows, [{"tur": "kaygan_buz", "oran": 0.0}])
	for tile: int in w["room"].grid.state.size():
		w["land"].by["kaygan_buz"].tiles[tile] = {"su": 0.0}
	p = w["player"]
	p.position = Vector3(-6, 0, 0)
	p.last_solid = p.position
	while p.position.x < 0.6:
		_tick(w, STEP, Vector2.RIGHT)
	_tick(w, 1.5)
	t.check(p.health.hp == p.health.max_hp, "bırakınca boşluğa kaydırmamalı")
	# Kırılan sarkıtın lekesi: süreli.
	w["land"].slick(Vector3(-5, 0, -5), 1.5, 1.0)
	t.check(w["land"].affects(Vector3(-5, 0, -5.5)).has("kaygan"), "leke kaygan olmalı")
	_free(w)

func test_catlayan_buz_guvenli() -> void:
	var w := _world(t._field(9), [], "ayaz_yolu", 4.0)
	var room: Node3D = w["room"]
	var heard := {}
	w["land"].heard.connect(func(what: String, _a: Vector3) -> void: heard[what] = heard.get(what, 0) + 1)
	room.target = w["player"]
	for n in 60 * 40:
		room._process(STEP)
		w["land"].tick(STEP)
		if n % 20 == 0:
			t.check(room.grid.is_connected_without([] as Array[int]), "sağlam yol koptu")
	for what: String in ["buz_catlar_1", "buz_catlar_2", "buz_catlar_3", "buz_kirilir", "buz_donar"]:
		t.check(heard.has(what), "ses katmanı yok: " + what)
	# Suya düşen yavaşlar.
	var p: Node3D = w["player"]
	p.position = room.tile_center(4)
	p.last_solid = room.tile_center(0)
	p.fall_ratio = 0.1
	w["land"].tick(STEP)
	room.grid.state[4] = TileGrid.YOK
	p.step(STEP, Vector2.ZERO, false)
	w["land"].tick(STEP)
	t.check(p.fx.has("solgun") and p.health.hp < p.health.max_hp, "donarak çıkmalı")
	_free(w)

func test_karanlik_fener_yakilir() -> void:
	db = t._db()
	var a: Dictionary = t._furnished(db, "MAP_016", 3)
	db.free()
	var w := _world(a["rows"], [{"tur": "karanlik", "fener_oran": 0.5}], "ayaz_yolu")
	w["room"].painted.furnish(a["sus"])
	w["land"].tick(STEP)
	var dark: RefCounted = w["land"].by["karanlik"]
	var out: Array = dark.lamps.filter(func(l: Dictionary) -> bool: return l["sus"].has("sonuk"))
	t.check(absi(out.size() * 2 - dark.lamps.size()) <= 1, "yarısı sönük olmalı: %d / %d" % [out.size(), dark.lamps.size()])
	var one: Dictionary = out[0]
	w["player"].position = one["sus"]["at"] + Vector3(0.9, 0, 0)
	_tick(w, 0.4)
	t.check(one["sus"].has("sonuk"), "hemen yanmamalı")
	for n in 60:
		w["land"].tick(STEP)
	t.check(not one["sus"].has("sonuk") and one["sus"]["lamba"]["acik"] and one["sus"].has("hale"), "yanında durunca yanmalı")
	a["room"].free()
	_free(w)

func test_ruzgar_iter_ama_dusurmez() -> void:
	var rows: Array = t._field(9)
	for y in 9:
		rows[y] = "......___"
	rows[2] = ".#....___"
	var w := _world(rows, [{"tur": "ruzgar"}])
	var wind: RefCounted = w["land"].by["ruzgar"]
	var p: Node3D = w["player"]
	p.position = Vector3(-6, 0, 2)
	p.last_solid = p.position
	wind.way = Vector3.RIGHT
	wind._warned = true
	wind._wait = 0.0
	_tick(w, 2.4)
	t.check(p.position.x > -4.0, "itmeli: %.2f" % p.position.x)
	p.position = Vector3(2.4, 0, 2)
	p.last_solid = p.position
	wind._warned = true
	wind._wait = 0.0
	wind._left = 0.0
	_tick(w, 3.0)
	t.check(p.health.hp == p.health.max_hp and w["room"].is_solid(p.position), "boşluğa itmemeli")
	t.check(wind.sheltered(Vector3(-3.4, 0, -4)) and not wind.sheltered(Vector3(-3.4, 0, 2)), "sütunun arkası siper olmalı")
	_free(w)

func test_durgun_balon() -> void:
	var w := _world(t._field(12), [{"tur": "durgun_balon", "sayi": 1, "yaricap": 4.0}])
	var ball: Dictionary = w["land"].by["durgun_balon"].balls[0]
	ball["at"] = Vector3.ZERO
	var p: Node3D = w["player"]
	p.position = Vector3(-1, 0, 0)
	_tick(w, 0.3, Vector2.RIGHT)
	t.check(absf(p.position.x + 1.0 - p.speed * 0.3 * 0.55) < 0.05, "içinde 0,55 hız: %.2f" % (p.position.x + 1.0))
	p.position = Vector3(0, 0, 11)
	w["swarm"].shots.append({"pos": Vector3(-1, 0.8, 0), "dir": Vector3.RIGHT, "speed": 6.0, "damage": 1.0, "left": 3.0})
	_tick(w, 0.5)
	t.check(absf(w["swarm"].shots[0]["pos"].x + 1.0 - 0.75) < 0.05, "mermi çeyrek hızda: %.2f" % w["swarm"].shots[0]["pos"].x)
	t.check(is_equal_approx(w["land"].drag(Vector3.ZERO), 0.55) and w["land"].drag(Vector3(9, 0, 9)) == 1.0, "hücum da yavaşlar")
	_free(w)

func test_ayaz_oldurmez() -> void:
	var w := _world(t._field(8), [{"tur": "soguk", "dolum": 2.0}], "ayaz_yolu")
	var chill: RefCounted = w["land"].by["soguk"]
	var p: Node3D = w["player"]
	p.position = Vector3.ZERO
	_tick(w, 3.0)
	t.check(chill.cold == 1.0 and p.fx.has("solgun") and p.health.hp == p.health.max_hp, "dolunca yavaşlatır, öldürmez")
	w["room"].painted._light(Vector3(1, 2, 0), 1.0, Vector2i(4, 4))
	_tick(w, 4.2)
	t.check(chill.cold < 0.02 and not p.fx.has("solgun"), "ışık ısıtmalı: %.2f" % chill.cold)
	w["room"].painted.lanterns.clear()
	chill.soup = true
	_tick(w, 2.0)
	t.check(chill.cold < 0.02, "çorba taşırken dolmaz")
	_free(w)

# --- Tuzaklar

func test_tuzak_verisi() -> void:
	db = t._db()
	var defs: Dictionary = db.all("TRP_")
	for id: String in defs:
		if db.registry[id]["status"] != "active":
			continue
		var d: Dictionary = defs[id]
		t.check(d["davranis"] in ["basinca", "dongu", "salinim", "ray"] and (d["parca"] as Array).size() == 2 and d.has("oynama"), id + ": veri eksik")
		t.check(load("res://game/scripts/map/models.gd")._open(d["model"]).has_all(d["parca"]), id + ": parçası takımda yok")
	db.free()

func test_patlak_mantar_ve_kok() -> void:
	var rows: Array = t._field(7)
	var w := _world(rows, [])
	var trap: Dictionary = w["traps"].add("TRP_010", 24, false, 0.0)
	var at: Vector3 = w["room"].tile_center(24)
	var p: Node3D = w["player"]
	p.position = at + Vector3(0.5, 0, 0)
	for n in 38:
		w["traps"]._process(STEP)
	t.check(trap["phase"] == "kuruldu" and p.health.hp == p.health.max_hp, "0,7 sn şişmeli")
	p.position = at + Vector3(1.8, 0, 0)
	for n in 8:
		w["traps"]._process(STEP)
	t.check(p.health.hp < p.health.max_hp and p.fx.has("zehir"), "2,2 m içindekini zehirler")
	for n in 420:
		w["traps"]._process(STEP)
	t.check(trap["phase"] == "", "yeniden dolmalı: " + trap["phase"])
	p.position = at + Vector3(5, 0, 0)
	p.health.hp = p.health.max_hp
	p.fx.clear()
	w["traps"].poke(at + Vector3(0.4, 0, 0), 0.3)
	for n in 20:
		w["traps"]._process(STEP)
	t.check(trap["phase"] != "" and p.health.hp == p.health.max_hp, "vurulunca boşa patlar")
	var root: Dictionary = w["traps"].add("TRP_011", 8, false, 0.0)
	var spot: Vector3 = w["room"].tile_center(8)
	w["swarm"].spawn("ENM_001", spot, 0.0)
	w["swarm"].hp[0] = 100.0
	p.position = spot
	p.health.invulnerable = 0.0
	for n in 34:
		w["traps"]._process(STEP)
	t.check(p.fx.has("bagli") and w["swarm"].fx[0].has("bagli"), "kök ikisini de tutar")
	p.cooldown_left = 0.0
	p.step(STEP, Vector2.RIGHT, true)
	t.check(not p.fx.has("bagli"), "atılma koparır")
	t.check(root["part"].position.y > -0.8, "kök çıkmalı")
	_free(w)

func test_sarkit_rafi_dondurur() -> void:
	var w := _world(t._field(7), [])
	var trap: Dictionary = w["traps"].add("TRP_012", 24, false, 0.0)
	var at: Vector3 = w["room"].tile_center(24)
	t.check(trap["part"].position.y > 1.2, "boştayken yukarıda asılı")
	w["swarm"].spawn("ENM_001", at, 0.0)
	w["swarm"].hp[0] = 200.0
	w["player"].position = at + Vector3(9, 0, 0)
	for n in 60:
		w["traps"]._process(STEP)
	t.check(w["swarm"].hp[0] < 200.0 and w["swarm"].fx[0].has("donma"), "ineni dondurur")
	t.check(trap["part"].position.y < 0.05 and w["land"].affects(at + Vector3(1, 0, 0)).has("kaygan"), "kırık buz kaygan kalır")
	for n in 300:
		w["land"].tick(STEP)
	t.check(not w["land"].affects(at).has("kaygan"), "4 sn sonra kurur")
	_free(w)

func test_kacak_vagon() -> void:
	var rows: Array = t._field(12)
	rows[1] = ".#........#."
	var w := _world(rows, [{"tur": "ray", "yatay": 1, "dikey": 0}], "", 0.0, ["TRP_013"])
	t.check(w["traps"].list.size() == 1 and w["land"].by["ray"].lines.size() == 1, "hat ve vagon kurulmalı")
	var trap: Dictionary = w["traps"].list[0]
	var line: Dictionary = trap["hat"]
	t.check(line["karo"].size() == 12 and line["karo"].all(func(tile: int) -> bool: return w["room"].grid.protected.has(tile)), "hat boydan boya ve çökmez olmalı")
	t.check(w["land"].affects(line["a"] + line["yon"] * 5.0).has("ray"), "ray yeri bilinmeli")
	var p: Node3D = w["player"]
	var middle: Vector3 = ((line["a"] as Vector3) + line["b"]) * 0.5
	p.position = middle
	var warned := [0]
	w["traps"].stirred.connect(func(_a: Vector3, id: String, _d: Dictionary) -> void: warned[0] += int(id == "TRP_013"))
	var hurt := -1.0
	var warned_at := -1.0
	for n in 60 * 10:
		w["traps"]._process(STEP)
		if warned[0] and warned_at < 0.0:
			warned_at = n * STEP
		if p.health.hp < p.health.max_hp and hurt < 0.0:
			hurt = n * STEP
			break
	t.check(hurt - warned_at > 1.2 and warned_at >= 0.0, "çarpmadan en az 1,2 sn uyarmalı: %.2f" % (hurt - warned_at))
	t.check(p.push.length() > 3.0, "savurmalı")
	# Makas çevrilince durur.
	w["traps"].close("TRP_013")
	for n in 60 * 6:
		w["traps"]._process(STEP)
	p.health.hp = p.health.max_hp
	for n in 60 * 12:
		w["traps"]._process(STEP)
	t.check(p.health.hp == p.health.max_hp and trap["phase"] == "", "makas çevrilince durmalı")
	_free(w)

## Taslaktaki bütün 2. ve 3. perde haritaları kendi görünümüyle döşenir: her parça takımda var, köprü yol olur, hiçbir şey boşlukta durmaz.
func test_ileri_bolgeler_dosenir() -> void:
	db = t._db()
	var Models := load("res://game/scripts/map/models.gd") as GDScript
	var seen := {}
	for id: String in ["MAP_002", "MAP_003", "MAP_013", "MAP_014", "MAP_017", "MAP_018"]:
		if not db.has_id(id):
			db._items[id] = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/maps/%s.json" % id))
		var look: Dictionary = load("res://game/scripts/map/theme.gd").of(db.get_data(id)["gorunum"])
		for s in 5:
			var a: Dictionary = t._furnished(db, id, s)
			t.check(a["room"].grid.is_connected_without([] as Array[int]), "%s tohum %d: yol kopuk" % [id, s])
			for entry: Array in a["sus"]:
				var part: String = look["mekanik"].get(entry[0], entry[0])
				seen[part] = true
				var kit: String = part.get_slice(":", 0) if part.contains(":") else look["takim"]
				t.check(part == "isik" or Models._open(kit).has(part.get_slice(":", 1) if part.contains(":") else part), "%s: takımda %s yok" % [id, part])
				var at := Vector3(entry[1], 0, entry[2])
				if part != "isik" and entry[5] == 0.0 and absf(at.x) < a["room"].grid.width and absf(at.z) < a["room"].grid.height:
					t.check(a["room"].grid.state[a["room"].tile_at(at)] != TileGrid.BOSLUK, "%s: boşlukta %s" % [id, part])
			if id in ["MAP_014", "MAP_018"]:
				t.check(a["sus"].filter(func(e: Array) -> bool: return e[0] == "fener").size() == 8, id + ": arenada sekiz lamba olmalı")
			a["room"].free()
	for part: String in ["kopru", "buz_koprusu", "kutsal_buz", "ray_viraj", "MDL_072:kovuk_agzi"]:
		t.check(seen.has(part), part + " hiçbir bölgede yok")
	db.free()
