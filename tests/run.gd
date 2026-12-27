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
