extends SceneTree
## godot --headless --script tests/run.gd  — her test_ fonksiyonu çalışır.

var fails := 0

func _init() -> void:
	for m in get_method_list():
		if str(m.name).begins_with("test_"):
			var before := fails
			call(m.name)
			print(("OK   " if fails == before else "HATA ") + str(m.name))
	print("SONUC: %d hata" % fails)
	quit(1 if fails > 0 else 0)

func check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		print("  - " + msg)

func _db() -> Node:
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db.reload()
	return db

func test_kimlikler_yuklenir() -> void:
	var db := _db()
	for id in db.registry:
		if db.registry[id]["status"] == "active":
			check(db.has_id(id), id + " yüklenemedi")
	db.free()

func test_kurye_verisi() -> void:
	var db := _db()
	check(db.get_data("CHR_001").get("can", 0) > 0, "CHR_001 canı yok")
	db.free()

func _player() -> Node:
	var db := _db()
	var p: Node = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data("CHR_001"), 100.0)
	db.free()
	return p

func test_yurume_hizi() -> void:
	var p := _player()
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
	check(absf(p.position.x - p.speed) < 0.01, "1 sn'de gidilen yol hıza eşit değil: %f" % p.position.x)
	p.free()

func test_atilma_mesafesi_ve_bekleme() -> void:
	var p := _player()
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	for i in 30:
		p.step(1.0 / 60.0, Vector2.ZERO, false)
	check(absf(p.position.z - p.dash_distance) < 0.01, "atılma mesafesi yanlış: %f" % p.position.z)
	var z: float = p.position.z
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	check(not p.is_dashing() and p.position.z == z, "bekleme dolmadan atıldı")
	p.step(p.dash_cooldown, Vector2.ZERO, false)
	p.step(1.0 / 60.0, Vector2.ZERO, true)
	check(p.is_dashing(), "bekleme dolunca atılmadı")
	p.free()

func test_zemin_disina_cikilmaz() -> void:
	var p := _player()
	p.half_extent = 2.0
	p.step(5.0, Vector2.LEFT, false)
	check(p.position.x == -2.0, "zemin dışına çıkıldı")
	p.free()

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

func _karo_cfg() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"]

func _solid(g: RefCounted) -> Array[int]:
	var out: Array[int] = []
	for i in g.state.size():
		if g.state[i] == TileGrid.SAGLAM:
			out.append(i)
	return out

func test_cokmede_zemin_tek_parca() -> void:
	var db := _db()
	var cfg := _karo_cfg()
	var rooms: Array = db.get_data("MAP_001")["odalar"]
	var collapses := 0
	var steps := 0
	var broken := 0
	var over := 0
	var no_warning := 0
	while collapses < 1000 and steps < 100000:
		var g := TileGrid.new()
		g.setup(db.get_data(rooms[steps / 500 % rooms.size()])["izgara"], cfg, steps + 1)
		for n in 500:
			steps += 1
			var solid := _solid(g)
			if g.rng.randf() < 0.3 and not g.try_collapse(solid[g.rng.randi() % solid.size()]).is_empty():
				collapses += 1
			var before: PackedByteArray = g.state.duplicate()
			g.tick(g.rng.randf_range(0.02, 1.0))
			for i in g.state.size():
				if before[i] == TileGrid.SAGLAM and g.state[i] != TileGrid.SAGLAM:
					no_warning += 1
			if not g.is_connected_without([]):
				broken += 1
			if g.active.size() > int(g.floor_count * cfg["en_cok_yok_orani"]):
				over += 1
	check(collapses >= 1000, "yeterince çökme olmadı: %d" % collapses)
	check(broken == 0, "zemin %d kez parçalandı" % broken)
	check(over == 0, "oran sınırı %d kez aşıldı" % over)
	check(no_warning == 0, "uyarısız çökme: %d" % no_warning)
	db.free()

func test_karo_uyarir_duser_geri_gelir() -> void:
	var db := _db()
	var cfg := _karo_cfg()
	var g := TileGrid.new()
	g.setup(db.get_data("ROM_001")["izgara"], cfg, 7)
	var group: Array[int] = g.try_collapse(70)
	check(group.size() >= cfg["grup"][0] and group.size() <= cfg["grup"][1], "grup boyu: %d" % group.size())
	for expected: int in [TileGrid.UYARI, TileGrid.DUSUYOR, TileGrid.YOK, TileGrid.INIYOR]:
		check(g.state[group[0]] == expected, "beklenen durum %d, gelen %d" % [expected, g.state[group[0]]])
		g.tick(g.time_left[group[0]] + 0.001)
	for n in 100:
		g.tick(1.0)
	check(g.active.is_empty() and _solid(g).size() == g.floor_count, "karolar geri gelmedi")
	db.free()

func test_sutun_engeller() -> void:
	var p := _player()
	p.is_blocked = func(pos: Vector3) -> bool: return pos.x > 1.0
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
	check(p.position.x <= 1.0, "sütunun içinden geçildi")
	p.free()

class FakeGround:
	## x > 3 boşluk.
	func is_walkable(pos: Vector3) -> bool:
		return pos.x <= 3.0
	func is_solid(pos: Vector3) -> bool:
		return is_walkable(pos)
	func nearest_safe(pos: Vector3) -> Vector3:
		return pos

func test_dusunce_can_gider_geri_donulur() -> void:
	var p := _player()
	p.ground = FakeGround.new()
	p.fall_ratio = 0.2
	p.fall_invuln = 1.5
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
		if p.health.hp < p.health.max_hp:
			break
	check(p.health.hp == p.health.max_hp * 0.8, "düşme hasarı yanlış: %f" % p.health.hp)
	check(p.position.x <= 3.0 and p.position.x > 2.5, "güvenli yere dönülmedi: %f" % p.position.x)
	p.health.damage(10.0, 0.5)
	check(p.health.hp == p.health.max_hp * 0.8, "dokunulmazken hasar alındı")
	p.free()

func test_atilma_boslugu_asar() -> void:
	var p := _player()
	p.ground = FakeGround.new()
	p.fall_ratio = 0.2
	p.position.x = 2.9
	p.step(0.05, Vector2.RIGHT, true)
	check(p.position.x > 3.0 and p.health.hp == p.health.max_hp, "atılırken düşüldü")
	p.free()

func test_olum_sinyali() -> void:
	var h: RefCounted = load("res://game/scripts/player/health.gd").new()
	h.setup(10.0)
	var dead := [0]
	h.died.connect(func() -> void: dead[0] += 1)
	h.damage(30.0, 0.0)
	h.damage(30.0, 0.0)
	check(h.hp == 0.0 and dead[0] == 1, "ölüm bir kez bildirilmeli")

func _swarm() -> RefCounted:
	var db := _db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = {"ENM_001": db.get_data("ENM_001")}
	s.ground = SwarmGround.new()
	db.free()
	return s

class SwarmGround:
	## x > 3 boşluk.
	func is_walkable(pos: Vector3) -> bool:
		return pos.x <= 3.0
	func is_blocked(_pos: Vector3) -> bool:
		return false
	func spawn_point(_rng: RandomNumberGenerator, _from: Vector3, _d: float) -> Vector3:
		return Vector3(-5, 0, 0)

func test_dusman_yaklasir_ve_vurur() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0)
	var hit := 0.0
	for i in 120:
		hit = maxf(hit, s.tick(1.0 / 60.0, Vector3.ZERO, 0.0))
	check(hit == 8.0, "temas hasarı: %f" % hit)

func test_dusman_bosluga_duser() -> void:
	var s := _swarm()
	var fallen := [0]
	s.removed.connect(func(_p: Vector3, _d: Dictionary, fell: bool) -> void: fallen[0] += int(fell))
	for i in 5:
		s.spawn("ENM_001", Vector3(2.8, 0, i * 2.0), 0.0)
	for i in 120:
		s.tick(1.0 / 60.0, Vector3(10, 0, 4), 0.0)
	check(fallen[0] == 5 and s.count() == 0, "düşen: %d kalan: %d" % [fallen[0], s.count()])

func test_obek_uyur_ve_uyanir() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-15, 0, 0), 0.0, 0)
	s.spawn("ENM_001", Vector3(-16, 0, 0), 0.0, 0)
	for i in 60:
		s.tick(1.0 / 60.0, Vector3.ZERO, 0.0)
	check(s.awake[0] == 0 and s.pos[0].x < -14.0, "uzaktaki öbek uyandı")
	s.hit(0, 1.0)
	check(s.awake[0] == 1 and s.awake[1] == 1, "vurulan öbek uyanmadı")
	s.tick(1.0 / 60.0, Vector3(20, 0, 0), 0.0)
	check(s.awake[0] == 0, "uzaklaşınca bırakmadı")

func test_sampiyon_ve_yerlesim() -> void:
	var s := _swarm()
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0, -1, true)
	check(s.hp[0] == 30.0, "şampiyon canı: %f" % s.hp[0])
	var xp := [0.0]
	s.removed.connect(func(_p: Vector3, d: Dictionary, _f: bool) -> void: xp[0] = d["tecrube"])
	s.hit(0, 100.0)
	check(xp[0] == 3.0 and s.defs["ENM_001"]["tecrube"] == 1.0, "şampiyon tecrübesi: %f" % xp[0])
	s.populate({"sayi": 7, "boyut": [3, 8], "sampiyon_sans": 0.0, "en_az_uzaklik": 8}, ["ENM_001"], Vector3.ZERO)
	check(s.count() >= 21 and s.count() <= 56, "öbek sayısı: %d" % s.count())
	for i in 150:
		s.spawn("ENM_001", Vector3(-5, 0, 0), 0.0)
	var start := Time.get_ticks_usec()
	for i in 60:
		s.tick(1.0 / 60.0, Vector3(0, 0, 2), 0.0)
	print("  150 canavar, kare başı %.2f ms" % ((Time.get_ticks_usec() - start) / 60000.0))

func _arsenal(s: RefCounted) -> RefCounted:
	var db := _db()
	var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	a.defs = {"WPN_001": db.get_data("WPN_001")}
	a.swarm = s
	a.give("WPN_001")
	db.free()
	return a

func test_hasar_formulu() -> void:
	var st: RefCounted = load("res://game/scripts/player/stats.gd").new()
	st.add("hasar", 0.15)
	st.add("hasar", 0.15)
	check(is_equal_approx(st.value("hasar", 10.0), 13.0), "artışlar toplanıp bir kez çarpılmalı")
	st.add("bekleme", -2.0)
	check(is_equal_approx(st.value("bekleme", 1.0), 0.4), "bekleme en az %40")

func test_silah_seviyesi() -> void:
	var a := _arsenal(_swarm())
	for i in 10:
		a.give("WPN_001")
	var w: Dictionary = a.weapon("WPN_001")
	check(a.levels["WPN_001"] == 5 and w["hasar"] == 18 and w["adet"] == 3, "seviye 5: %s" % str(w))

func test_asa_dusmani_oldurur() -> void:
	var s := _swarm()
	var a := _arsenal(s)
	var deaths := [0]
	s.removed.connect(func(_p: Vector3, _d: Dictionary, fell: bool) -> void: deaths[0] += int(not fell))
	s.spawn("ENM_001", Vector3(-6, 0, 0), 0.0)
	for i in 120:
		a.tick(1.0 / 60.0, Vector3.ZERO)
	check(deaths[0] == 1 and s.count() == 0, "düşman ölmedi")
	s.spawn("ENM_001", Vector3(-20, 0, 0), 0.0)
	a.tick(1.0, Vector3.ZERO)
	check(a.shots.is_empty(), "menzil dışına ateş edildi")

func _progress() -> RefCounted:
	var db := _db()
	var p: RefCounted = load("res://game/scripts/core/progress.gd").new()
	for id: String in db.registry:
		if id.begins_with("UPG_") and db.has_id(id):
			p.upgrades[id] = db.get_data(id)
	p.arsenal = _arsenal(_swarm())
	p.health = load("res://game/scripts/player/health.gd").new()
	p.health.setup(100.0)
	db.free()
	return p

func test_seviye_atlama() -> void:
	var p := _progress()
	p.gain(9.0)
	check(p.level == 1 and p.pending == 0, "erken seviye")
	p.gain(16.0)
	check(p.level == 3 and p.pending == 2, "seviye %d, bekleyen %d" % [p.level, p.pending])

func test_kart_gucu_degistirir() -> void:
	var p := _progress()
	p.choose("UPG_001")
	check(is_equal_approx(p.arsenal.stats.value("hasar", 10.0), 11.5), "hasar kartı")
	p.choose("UPG_003")
	check(is_equal_approx(p.health.max_hp, 115.0) and is_equal_approx(p.health.hp, 115.0), "can kartı: %f" % p.health.max_hp)
	p.choose("UPG_009")
	check(p.arsenal.levels["WPN_001"] == 2, "silah kartı")

func test_kart_secenekleri() -> void:
	var p := _progress()
	for n in 50:
		var o: Array[String] = p.options()
		check(o.size() == 3 and o[0] != o[1] and o[1] != o[2] and o[0] != o[2], "3 farklı kart: %s" % str(o))
		check(not o.has("UPG_007") and not o.has("UPG_008"), "yazılmamış silah sunuldu")
	for id: String in p.upgrades:
		p.taken[id] = 99
	check(p.options() == ["heal"], "kart kalmayınca iyileşme gelmeli")

func test_tas_cekilir() -> void:
	var g: Node3D = load("res://game/scripts/enemies/gems.gd").new()
	g.player = Node3D.new()
	g.stats = load("res://game/scripts/player/stats.gd").new()
	var got := [0.0]
	g.collected.connect(func(a: float) -> void: got[0] += a)
	g.drop(Vector3(1.5, 0, 0), 2.0)
	g.drop(Vector3(6, 0, 0), 5.0)
	for i in 60:
		g.update(1.0 / 60.0)
	check(got[0] == 2.0 and g.gems.size() == 1, "toplanan: %f" % got[0])
	g.player.free()
	g.free()

func test_gecici_sesler() -> void:
	var audio: GDScript = load("res://game/scripts/core/audio.gd")
	for id: String in audio.TEMP:
		var wav: AudioStreamWAV = audio.synth(audio.TEMP[id])
		check(wav.data.size() > 0, id + " sesi boş")

func test_boslukta_israr_hemen_oldurmez() -> void:
	var p := _player()
	p.ground = FakeGround.new()
	p.fall_ratio = 0.2
	p.fall_invuln = 1.5
	p.position.x = 2.9
	p.last_solid = p.position
	for i in 60:
		p.step(1.0 / 60.0, Vector2.RIGHT, false)
	check(is_equal_approx(p.health.hp, p.health.max_hp * 0.8), "1 sn'de birden çok düşme hasarı: %f" % p.health.hp)
	p.free()

func test_saldiri_dugmesiz_ates_yok() -> void:
	var s := _swarm()
	var a := _arsenal(s)
	s.spawn("ENM_001", Vector3(-3, 0, 0), 0.0)
	a.tick(1.0, Vector3.ZERO, false, Vector3.FORWARD)
	check(a.shots.is_empty(), "düğme basılı değilken ateş edildi")
	var aimed: Vector3 = a.tick(0.01, Vector3.ZERO, true, Vector3.FORWARD)
	check(aimed.x < -0.9, "en yakına nişan alınmadı: %s" % str(aimed))

func test_mana() -> void:
	var p := _player()
	var h: RefCounted = p.health
	check(h.spend(30.0) and not h.spend(30.0), "mana harcama")
	h.tick(5.0)
	check(is_equal_approx(h.mana, 30.0), "mana dolumu: %f" % h.mana)
	p.free()
