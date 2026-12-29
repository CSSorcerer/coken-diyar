extends RefCounted
## Son Posta Müdürü ve iki son (T-F14 S5, T-F15 D5): kurallar sahnesiz sınanır. Dövüşün bütünü tests/boss4_oyun.gd, teslim akışı tests/son_oyun.gd (ayrı süreç).

const Last := preload("res://game/scripts/enemies/last_master.gd")
const SCREEN := "res://game/scripts/ui/ending_screen.gd" ## Ses düğümünü isteyen betikler burada derlenmez: metin olarak okunur.
const POST := "res://game/scripts/core/last_post.gd"
const Journey := preload("res://game/scripts/core/journey.gd")
const Swarm := preload("res://game/scripts/enemies/swarm.gd")
const Acts := preload("res://game/scripts/core/acts.gd")

var t: SceneTree ## tests/run.gd

class Floor extends RefCounted: ## Uçsuz düz zemin.
	func is_walkable(_p: Vector3) -> bool: return true
	func is_solid(_p: Vector3) -> bool: return true
	func is_blocked(_p: Vector3) -> bool: return false
	func nearest_safe(p: Vector3) -> Vector3: return p

func _swarm() -> RefCounted:
	var db: Node = t._db()
	var s := Swarm.new()
	s.defs = db.all("ENM_")
	s.defs.merge(db.all("BOS_"))
	db.free()
	s.ground = Floor.new()
	s.spawn("BOS_004", Vector3(0, 0, -3), 0.0, 0)
	return s

func test_mudur_olmez_diz_coker() -> void:
	var s := _swarm()
	var went := [0]
	var letters := [-1]
	s.removed.connect(func(_a: Vector3, _d: Dictionary, _f: bool) -> void: went[0] += 1)
	s.did.connect(func(what: String, _a: Vector3, d: Dictionary) -> void:
		if what == "diz_coker":
			letters[0] = d["zarflar"].size())
	s.spawn("ENM_001", Vector3(4, 0, 0), 0.0)
	Last.book(s)["kol"].append({"ad": "akrep"})
	s.shots.append({"pos": Vector3.ONE})
	s.hit(0, 1e9)
	t.check(s.boss_index() == 0 and s.mind[0].has("diz") and went[0] == 0, "Müdür ölmemeli, diz çökmeli")
	t.check(s.shots.is_empty() and s.omens.is_empty() and letters[0] == 1, "havadaki mermi zarf olup inmeli")
	t.check(not s.packs.has(Last.KEY), "kollar durmalı")
	t.check(s.mind[1].get("sil", false), "memurları da gitmeli")
	s.hit(0, 1e9)
	t.check(s.boss_index() == 0, "diz çökene bir daha vurulmaz")
	for k in 100:
		Last.tick(s, 0.05)
	t.check(is_equal_approx(s.hp[0], 1.0) and s.mind[0]["klip"] == "wait" and float(s.mind[0]["diz"]) > 4.0, "bekleyişi işlemeli")
	s.mind[0]["teslim"] = true
	s._remove(0, false)
	t.check(went[0] == 1, "teslimden sonra gitmeli")

func test_ibre_dokunur() -> void:
	var hand := {"aci": PI * 0.5, "boy": 9.0} # Üçü gösterir.
	t.check(Last.touches(hand, Vector3(5, 0, 0)) and Last.touches(hand, Vector3(8.5, 0, 0.5)), "kolun altındaki vurulmalı")
	t.check(not Last.touches(hand, Vector3(-5, 0, 0)) and not Last.touches(hand, Vector3(5, 0, 1.5)), "arkası ve yanı boş")
	t.check(not Last.touches(hand, Vector3(1.0, 0, 0)), "göbekte durana değmez")
	t.check(Last.way(0.0).is_equal_approx(Vector3(0, 0, -1)) and is_equal_approx(Last.angle_of(Vector3(3, 0, 0)), PI * 0.5), "açı on ikiden saat yönüne artar")

func test_hamlelerin_kodu_var() -> void:
	var db: Node = t._db()
	var boss: Dictionary = db.get_data("BOS_004")
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))
	for move: Dictionary in boss["hamleler"]:
		t.check(FileAccess.file_exists("res://game/scripts/enemies/moves/%s.gd" % move["tur"]) or move["tur"] == "yelpaze", "hamle kodu yok: " + move["tur"])
	t.check(boss["son"]["tur"] == "teslim" and boss["dusmez"], "teslimle biter, boşluğa düşmez")
	var text := JSON.stringify(words)
	var find := RegEx.create_from_string("\"((?:SFX|MUS)_[0-9]+)\"")
	for hit in find.search_all(text):
		t.check(db.has_id(hit.get_string(1)), "ses olayında olmayan kimlik: " + hit.get_string(1))
	db.free()

func test_sayfalar() -> void:
	var rows := {}
	var file := FileAccess.open("res://localization/metin.csv", FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() >= 3:
			rows[row[0]] = row
	var keys: Array = ["END_CHOICE_DELIVER", "END_CHOICE_RETURN", "END_SLIP_1", "END_SLIP_SORRY", "END_DOOR_TITLE", "ACT_4_CLOSE", "ACT_4_CLOSE_2", "ACT_4_CLOSE_3", "ACT_4_CLOSE_4", "MAP_021_NAME", "LETTER_DELIVER", "LETTER_DELIVER_DO"]
	for hero: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		keys.append("END_HERO_" + hero)
	var code := FileAccess.get_file_as_string(SCREEN)
	var sheets := RegEx.create_from_string("\\[\"(son_[a-z]+)\", \"(END_[A-Z0-9_]+)\"\\]").search_all(code)
	t.check(sheets.size() == 13, "sayfa sayısı: %d" % sheets.size())
	for sheet in sheets:
		keys.append(sheet.get_string(2))
		t.check(ResourceLoader.exists("res://assets/arayuz/%s.webp" % sheet.get_string(1)), "resim yok: " + sheet.get_string(1))
		t.check(code.contains("\"%s\": [[" % sheet.get_string(1)), "alevi yok: " + sheet.get_string(1))
	for key: String in keys:
		t.check(rows.has(key) and rows[key][1] != "" and rows[key][2] != "", "metni eksik: " + key)

func test_kapanis_teslimi_kesmez() -> void:
	var act: Dictionary = Acts.act(4)
	t.check(act["arena"] == "MAP_021" and act["boss"] == "BOS_004", "4. perde arenası")
	var ring := 0.8 + _number(POST, "STRIKE") * 2.0 # Üçüncü vuruş.
	t.check(float(act["sessizlik_sn"]) > maxf(ring, _number("res://game/scripts/fx/last_scene.gd", "LEAVE")) + 1.5, "perde kapanışı sahneyi keser")

## Betikteki sabit sayı.
func _number(path: String, name: String) -> float:
	var hit := RegEx.create_from_string("const %s := ([0-9.]+)" % name).search(FileAccess.get_file_as_string(path))
	t.check(hit != null, "%s sabiti yok: %s" % [name, path])
	return float(hit.get_string(1)) if hit else INF

func test_son_kayitta() -> void:
	var a := Journey.new()
	t.check(a.son == "" and a.deneme == 0, "eski kayıtta son yok")
	a.son = "iade"
	a.deneme = 3
	var b := Journey.new()
	b.unpack(JSON.parse_string(JSON.stringify(a.pack())))
	t.check(b.son == "iade" and b.deneme == 3, "son kayıttan dönmeli")
	b.unpack({})
	t.check(b.son == "" and b.deneme == 0, "alanı olmayan kayıt açılmalı")
