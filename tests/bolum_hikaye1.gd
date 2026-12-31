extends RefCounted
## 1. perdenin çevre hikâyeleri (GDD 16, satır 1-6, 45, 46): yazıları, parçaları, pulun kuralı. Yürüyüşü: tests/hikaye1_oyun.gd.

const Models := preload("res://game/scripts/map/models.gd")
const Tales := preload("res://game/scripts/map/mechanics/tales.gd")
const Stamps := preload("res://game/scripts/wreck/stamps.gd")
const PackList := preload("res://game/scripts/core/pack_list.gd")

var t: SceneTree ## tests/run.gd

func test_hikaye1_yazi_ve_parca() -> void:
	t.check(Tales.SETS.get("mezarlik") == "tales_road" and Tales.SETS.get("zindan") == "tales_crypt", "1. perde hikâye dosyaları bağlı değil")
	var words := FileAccess.get_file_as_string("res://localization/metin.csv")
	var sounds: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	var key := RegEx.create_from_string("\"((?:TALE|SIGN)_[A-Z0-9_]*[A-Z0-9])\"")
	var said := RegEx.create_from_string("say\\(\"([a-z_]+)\"")
	var tag := RegEx.create_from_string("t\\.add\\(\"([A-Z_]+)\"")
	var part := RegEx.create_from_string("\"(MDL_15[34]:[a-z_]+)\"")
	for file: String in ["map/mechanics/tales_road", "map/mechanics/tales_yard", "map/mechanics/tales_crypt", "fx/found"]:
		var code := FileAccess.get_file_as_string("res://game/scripts/%s.gd" % file)
		for hit in key.search_all(code):
			t.check(words.contains("\n" + hit.get_string(1) + ","), hit.get_string(1) + " yazısı yok")
		for hit in tag.search_all(code):
			t.check(words.contains("\nTALE_%s_DO," % hit.get_string(1)), hit.get_string(1) + " düğme yazısı yok")
		for hit in said.search_all(code):
			t.check(sounds.has(hit.get_string(1)), hit.get_string(1) + " ses olayı yok")
		for hit in part.search_all(code):
			t.check(Models._open(hit.get_string(1).get_slice(":", 0)).has(hit.get_string(1).get_slice(":", 1)), hit.get_string(1) + " takımda yok")
	for stem: String in ["TALE_CIZME_1", "TALE_CIZME_2", "TALE_CAY_1", "TALE_CAY_2", "TALE_LAHIT_1", "TALE_LAHIT_2", "TALE_LAHIT_3", "TALE_PUL_1", "TALE_PUL_2", "TALE_PUL_3"]:
		t.check(words.contains("\n" + stem + ","), stem + " yazısı yok")
	t.check(not PackList.is_late("MDL_153") and PackList.is_late("MDL_154"), "yalnız çizme ve zarf ana pakette olmalı")
	Models.drop("MDL_153")
	Models.drop("MDL_154")

func test_pul_kurali() -> void:
	var rows: Array = []
	for n in 12:
		rows.append("............")
	var w: Dictionary = t._ruin(rows, "mezarlik", 0.0, [["sutun", 1.0, 1.0, 0.0, 1.0]])
	var ruin: Node3D = w["ruin"]
	var s: RefCounted = ruin.stamps
	var log := []
	s.bared.connect(func(_a: Vector3) -> void: log.append("cikar"))
	s.turned.connect(func(_a: Vector3) -> void: log.append("doner"))
	s.taken.connect(func(_a: Vector3) -> void: log.append("alinir"))
	s.odds = 1.0
	ruin.player.position = Vector3(-9, 0, -9)
	var column: Dictionary = {}
	for list: Array in ruin.room.painted.props.values():
		for p: Dictionary in list:
			if p["tur"] == "sutun" and ruin.inside(p["at"]):
				column = p
	ruin.breakables.hit(column, 999.0, Vector3.RIGHT)
	t._run(ruin, 4.0)
	t.check(log == ["cikar"] and s.list.size() == 1 and not s.list[0]["yuz"], "sütunun altından bir pul çıkmalı: %s" % str(log))
	ruin.breakables.strike(s.list[0]["at"], 0.6, 1.0)
	t.check(s.list[0]["don"] >= 0.0, "vurunca dönmeli")
	t._run(ruin, 1.0)
	t.check(s.list[0]["yuz"] and s.list[0]["don"] < 0.0, "yüz üstte kalmalı")
	ruin.breakables.strike(s.list[0]["at"], 0.6, 1.0)
	t._run(ruin, 1.0)
	t.check(s.list[0]["yuz"], "ikinci vuruşta da yüz üstte kalmalı")
	ruin.player.position = s.list[0]["at"]
	t._run(ruin, 0.2)
	t.check(s.list.is_empty() and log.count("alinir") == 1, "üstüne gelince bir kez toplanmalı")
	ruin.player.position = Vector3(-9, 0, -9)
	for n in 30:
		s.bare(Vector3(1, 0, 1))
	t.check(log.count("cikar") == int(ruin.cfg["pul"]["en_cok"]), "bölge başına sınır aşıldı: %d" % log.count("cikar"))
	t._end(w)
