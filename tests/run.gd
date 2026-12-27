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
