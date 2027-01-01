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

## Bölgenin betikleri girişte değil, oyuncu kasabadayken birer birer derlenir.
func test_bolge_betikleri_onceden_acilir() -> void:
	var db: Node = t._db()
	for id: String in ["MAP_009", "MAP_001", "MAP_004", "MAP_016"]:
		var all: Array = Ahead.scripts_of(db.get_data(id))
		t.check(all.size() >= 2 and all.all(func(path: String) -> bool: return ResourceLoader.exists(path)), "%s: betikleri %s" % [id, all])
		if id in ["MAP_004", "MAP_016"]: # Bu betikler sesi adıyla çağırır, sahnesiz sınamada derlenmez.
			continue
		Ahead._learned.clear()
		var turns := 0
		while Ahead._learn([db.get_data(id)]) and turns < 20:
			turns += 1
			t.check(Ahead._learned.size() == turns, id + ": her adımda bir betik")
		t.check(Ahead._learned.has_all(all) and not Ahead._learned.values().has(null), id + ": betiği açılmadı")
	t.check(Ahead.scripts_of(db.get_data("MAP_001")).has("res://game/scripts/map/mechanics/tales_yard.gd"), "sonradan açılan hikâye betiği de hazırlanır")
	db.free()

## Hikâye betiğinin istediği her model, perdenin arkasında yüklenenler arasında olmalı; yoksa kurulum karesinde yüklenir ve takılma geri gelir.
func test_gecis_hikaye_takimlarini_bilir() -> void:
	var db: Node = t._db()
	var find := RegEx.create_from_string("MDL_[0-9]{3}")
	for id: String in ["MAP_009", "MAP_001", "MAP_007", "MAP_012", "MAP_013", "MAP_002", "MAP_003", "MAP_016", "MAP_004", "MAP_005", "MAP_006", "MAP_017", "MAP_014", "MAP_018", "MAP_021"]:
		var map: Dictionary = db.get_data(id)
		var kits: Array = Ahead.kits_of(db, map)
		for path: String in Ahead.scripts_of(map):
			if path.contains("tales_") and not path.ends_with("tales_drawer.gd"):
				for hit in find.search_all(FileAccess.get_file_as_string(path)):
					t.check(hit.get_string() in kits, "%s: %s, %s istiyor" % [id, path.get_file(), hit.get_string()])
	db.free()
