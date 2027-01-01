extends RefCounted
## Kullanıcının onayladığı kararlar (K-31..K-34): bölünenin ödülü çoğalmaz, Kurye'nin iki seti, yürüyenin kanaması, zorlukta azalan öğe hasarı, adda rakam.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Status := preload("res://game/scripts/skills/status.gd")
const SkillText := preload("res://game/scripts/skills/skill_text.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const STEP := 1.0 / 30.0

var t: SceneTree
var _db: Node

func _swarm() -> RefCounted:
	var kit := Kit.new()
	kit.t = t
	if _db == null:
		_db = t._db()
	kit.db = _db
	return kit._swarm()

## Hepsi ölene dek vurur; dönen: [toplam tecrübe, ganimet veren ölümler, şampiyon ölümü].
func _slay(s: RefCounted) -> Array:
	var loot: RefCounted = t._loot()
	var out := [0.0, [], 0]
	s.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		out[0] += float(data["tecrube"])
		out[2] += int(data.has("sampiyon"))
		var given: Dictionary = loot.yield_of(data) if loot.has_method("yield_of") else data
		if not given.has("ganimetsiz"):
			out[1].append(given))
	for k in 200:
		for i in range(s.count() - 1, -1, -1):
			if i < s.count():
				s.hit(i, 1e7)
		s.tick(STEP, Vector3(-9, 0, 0), 0.0)
		if s.count() == 0:
			break
	t.check(s.count() == 0, "parçalar ölmedi")
	return out

func test_bolunen_odulu_cogaltmaz() -> void:
	for row: Array in [["ENM_001", 1, ["bolunen"], 3.0], ["ENM_001", 2, ["bolunen"], 8.0], ["ENM_034", 0, [], 1.0], ["ENM_034", 1, [], 3.0]]:
		var s := _swarm()
		s.power = 2.0
		s.spawn(row[0], Vector3(6, 0, 0), 0.0, 0, row[1])
		s.awake[0] = 1
		s.traits[0] = row[2]
		var whole: float = float(s.defs[row[0]]["tecrube"]) * float(row[3]) * 2.0
		var got := _slay(s)
		t.check(is_equal_approx(got[0], whole), "%s rütbe %d: toplam tecrübe %s, bölünmeyen %s" % [row[0], row[1], got[0], whole])
		t.check(got[1].size() == 1, "%s rütbe %d: ganimet %d kez düşüyor" % [row[0], row[1], got[1].size()])
		if got[1].size() == 1:
			var loot: Dictionary = got[1][0]
			t.check(is_equal_approx(loot["tecrube"], whole) and loot.has("sampiyon") == (row[1] > 0) and loot.get("benzersiz", false) == (row[1] == 2), "%s rütbe %d: ganimet bölünmeyeninkinden farklı" % [row[0], row[1]])
		t.check(got[2] == int(row[1] > 0), "şampiyon bir kez ölmüş sayılmalı")

## Yer dolu olduğu için parça doğamadıysa ödül kaybolmaz; boş yavrunun parçaları da boştur; çukura düşen parça payını verir.
func test_bolunenin_kenar_halleri() -> void:
	for id: String in ["ENM_001", "ENM_034"]:
		var s := _swarm()
		s.spawn(id, Vector3(6, 0, 0), 0.0, 0, 1)
		s.awake[0] = 1
		s.traits[0] = ["bolunen"] if id == "ENM_001" else []
		s.limit = 0 if id == "ENM_001" else 1
		var got := _slay(s)
		t.check(is_equal_approx(got[0], float(s.defs[id]["tecrube"]) * 3.0) and got[1].size() == 1, id + ": parçasız bölünmede ödül yok")
	var empty := _swarm()
	empty.spawn("ENM_034", Vector3(6, 0, 0), 0.0, 0)
	empty.mind[0]["bos"] = true
	var none := _slay(empty)
	t.check(none[0] == 0.0 and none[1].is_empty(), "boş yavrunun parçaları ödül verdi")
	var s := _swarm()
	s.spawn("ENM_001", Vector3(6, 0, 0), 0.0, 0, 1)
	s.traits[0] = ["bolunen"]
	var sum := [0.0]
	s.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: sum[0] += float(d["tecrube"]))
	s.hit(0, 1e7)
	while s.count() > 0:
		s._remove(0, true)
	t.check(is_equal_approx(sum[0], float(s.defs["ENM_001"]["tecrube"]) * 3.0), "düşen parçaların payı: %s" % sum[0])

func test_iki_set_yalniz_kuryenin() -> void:
	var l: RefCounted = t._loot()
	var all := ["ITM_131", "ITM_132", "ITM_133", "ITM_134", "ITM_135", "ITM_136"]
	for who: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		l.class_id = who
		var falls: Array = l.fixed_items("set").filter(func(id: String) -> bool: return id in all)
		t.check(falls.size() == (6 if who == "CHR_001" else 0), "%s: düşen parçalar %s" % [who, falls])
	# Eldeki eski parça başka kahramanda da takılır ve sayılır.
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = l.items
	bag.affixes = l.affixes
	bag.sets = t._db().all("SET_")
	bag.class_id = "CHR_003"
	for id: String in ["ITM_132", "ITM_133"]:
		var item := {"item": id, "nadirlik": "set", "ekler": [], "tanimli": true, "seviye": 10}
		bag.equipped[bag.slot_for(item)] = item
	t.check(bag.worn_pieces("SET_002") == 2, "eski parçalar sayılmıyor")

## Kanama yürüyeni 1,5 kat yorar; duran, yavaşlatılmamış olsa da düz kanar.
func test_duran_az_kanar() -> void:
	var lost := {}
	var dt := 1.0 / 32.0
	for how: String in ["duran", "yuruyen", "yavas"]:
		var s := _swarm()
		s.defs["KUKLA"] = {"id": "KUKLA", "can": 10, "hiz": 2.0, "hasar": 0.0, "tecrube": 1}
		s.spawn("KUKLA", Vector3.ZERO, 0.0)
		s.hp[0] = 1000.0
		Status.apply(s.fx[0], "kanama", 10.0, 3.0)
		for k in 100:
			s.Harm.tick(s, 0, dt)
			if how != "duran":
				s.pos[0].x += (2.0 if how == "yuruyen" else 0.7) * dt
		lost[how] = 1000.0 - s.hp[0]
	t.check(is_equal_approx(lost["duran"], 30.0), "duran %s kaybetti, 30 olmalı" % lost["duran"])
	t.check(lost["yuruyen"] > 40.0 and lost["yuruyen"] <= 45.01 and is_equal_approx(lost["yavas"], lost["yuruyen"]), "yürüyen %s, ağır yürüyen %s" % [lost["yuruyen"], lost["yavas"]])

func test_zorlugun_kirdigi_hasar_yazar() -> void:
	var db: Node = t._db()
	var told := 0
	for id: String in db.all("SKL_"):
		if db.registry[id]["status"] != "active":
			continue
		var s: Dictionary = db.get_data(id)
		var said: String = SkillText.turned_aside(s)
		if s.get("hasar_turu", "fiziksel") == "fiziksel":
			t.check(said == "", id + ": fiziksel yetenekte yazmamalı")
		else:
			told += 1
			t.check(said.contains("10%") and said.contains("20%") and not said.contains("UI_") and not said.contains("%s"), id + ": " + said)
	t.check(told > 20, "%d yetenekte yazıyor" % told)
	db.free()

func test_adda_rakam() -> void:
	t.check(Roster.clean_name("Maren 2") == "Maren 2" and Roster.clean_name("R2D2") == "R2D2", "rakam atılıyor: " + Roster.clean_name("Maren 2"))
	t.check(Roster.clean_name("M4aren!! O'Dell uzun ad") == "M4aren O'Dell", "'%s'" % Roster.clean_name("M4aren!! O'Dell uzun ad"))

# --- Okunan sözün üstüne yazılmaz (bölgedeki izlerin sözü: dunya_oyun.gd)

class Line extends Node: ## keepsakes.gd yerine.
	var left := 0.0
	var said: Array = []
	func busy() -> bool: return left > 0.0
	func tell(text: String) -> void:
		said.append(text)
		left = 1.0

class Stage extends Node:
	var hero := {"journey": preload("res://game/scripts/core/journey.gd").new()}
	var class_id := "CHR_001"
	var read: Array = []
	var road: Node = self
	func read_letter(id: String) -> void: read.append(id)

func _stage() -> Stage:
	var main := Stage.new()
	var line := Line.new()
	line.name = "Emanetler"
	main.add_child(line)
	line.left = 1.0
	return main

func test_yanan_emir_sozu_bekler() -> void:
	var source := FileAccess.get_file_as_string("res://game/scripts/map/mechanics/tales_brass.gd")
	t.check(source.contains("t.tell(\"LETTER_20\", true)"), "yanan emrin sözü okunan sözü siliyor")
	var main := _stage()
	var line: Node = main.get_node("Emanetler")
	var tales: RefCounted = load("res://game/scripts/map/mechanics/tales.gd").new()
	var land: Node = load("res://game/scripts/map/mechanics/mechanics.gd").new()
	land.main = main
	tales.land = land
	tales.tell("LETTER_20", true)
	t.check(line.said.is_empty() and tales._later == ["LETTER_20"], "emir beklemedi")
	line.left = 0.0
	tales.tell(tales._later.pop_front(), true)
	t.check(line.said.size() == 1, "emir hiç söylenmedi")
	tales.land = null
	land.free()
	main.free()
