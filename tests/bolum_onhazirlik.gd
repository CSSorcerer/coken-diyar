extends RefCounted
## Sıradaki bölgenin ön hazırlığı (core/ahead.gd). Ekransız çizicinin ağ kimlikleri iş parçacığına güvenli değildir:
## arkada model yüklenirken ana iplik ağ kurarsa motor çöker. Bu yüzden sınamalarda dosyalar ana iplikte yüklenir.

const Ahead := preload("res://game/scripts/core/ahead.gd")

var t: SceneTree

func test_ekransizda_arkada_yukleme_yok() -> void:
	if DisplayServer.get_name() != "headless":
		return
	var db: Node = t._db()
	Ahead._plan(db, "MAP_001")
	var files: Array = Ahead._files.duplicate()
	t.check(not files.is_empty(), "hazırlanacak dosya yok")
	var behind := files.filter(func(path: String) -> bool: return ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE)
	t.check(behind.is_empty(), "ekransız çizicide arkada yükleniyor: %s" % [behind])
	Ahead._beasts = [] # Yalnız dosyalar sınanır.
	for n in files.size():
		Ahead._work()
	t.check(Ahead._files.is_empty() and Ahead._kept.size() == files.size() and not Ahead._kept.has(null), "dosyalar hazırlanmadı: %s" % [Ahead._files])
	Ahead._map = ""
	Ahead._kept.clear()
	db.free()
