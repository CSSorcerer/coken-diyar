extends RefCounted
## Dünyanın hâli (T-F15 D5, GDD 16 ve 19): her deneme ve her son için gök, göz, köy, söz, sayfa ve menü.

const World := preload("res://game/scripts/core/world.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const Journey := preload("res://game/scripts/core/journey.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")
const Marks := preload("res://game/scripts/player/parcel_marks.gd")
const Attempts := preload("res://game/scripts/core/attempts.gd")
const TALKERS := ["NPC_001", "NPC_002", "NPC_003", "NPC_005", "NPC_006", "NPC_007", "NPC_008", "NPC_009", "NPC_010", "NPC_012"]
const HEROES := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]

var t: SceneTree
var _rows := {}

class Quiet extends RefCounted: ## İş vermeyen görev defteri.
	var state := {}
	var defs := {}
	func status(_id: String) -> String: return "yok"
	func offer_of(_npc: String) -> String: return ""

func _road(done := 0, son := "", bosses: Array = []) -> RefCounted:
	var j := Journey.new()
	j.deneme = done
	j.son = son
	j.bosses = bosses
	return j

func _row(key: String) -> bool:
	if _rows.is_empty():
		var file := FileAccess.open("res://localization/metin.csv", FileAccess.READ)
		while not file.eof_reached():
			var row := file.get_csv_line()
			if row.size() >= 3:
				_rows[row[0]] = row
	return _rows.has(key) and _rows[key][1] != "" and _rows[key][2] != ""

func test_dunyanin_adi() -> void:
	for row: Array in [["normal", 0, "", ""], ["normal", 1, "", ""], ["normal", 2, "", "1"], ["kabus", 1, "", "1"], ["kabus", 2, "", "1b"], ["cehennem", 2, "", "2"], ["cehennem", 3, "teslim", "teslim"], ["normal", 3, "iade", "iade"]]:
		World.learn(row[0], _road(row[1], row[2]))
		t.check(World.mood() == row[3], "%s, %d teslim, '%s': %s" % [row[0], row[1], row[2], World.mood()])
	World.learn("cehennem", {"deneme": 3, "son": "teslim", "boss": ["BOS_001"]}) # Kayıttaki hâl de okunur.
	t.check(World.son == "teslim" and World.bosses == 1 and World.tier == 2, "kayıttaki yolculuk okunmalı")
	World.learn("normal", {})
	t.check(World.mood() == "" and World.done == 0, "boş kayıt ilk denemedir")

func test_ilk_deneme_degismez() -> void:
	World.learn("normal", _road())
	for look: String in Theme_.all():
		t.check(is_same(Theme_.dressed(look), Theme_.of(look)), "ilk denemede görünüm değişmemeli: " + look)
	t.check(World.gold() == 0.0 and World.linger() == 1.0 and World.eye().is_equal_approx(World.GREEN), "göz yeşil kalmalı")
	t.check(World.voice() == "" and World.page("ACT_1_OPEN") == "ACT_1_OPEN" and World.extras("").is_empty(), "söz ve sayfa aynı kalmalı")

func test_gok_acilir() -> void:
	var before := JSON.stringify(Theme_.all())
	var last := -1.0
	for step: Array in [["kabus", 1, ""], ["kabus", 2, ""], ["cehennem", 2, ""], ["cehennem", 3, "teslim"]]:
		World.learn(step[0], _road(step[1], step[2]))
		var sky: Dictionary = Theme_.dressed("mezarlik_yolu")["gok"]
		t.check(float(sky["tan"]) > last, "doğu her adımda biraz daha açılmalı")
		last = sky["tan"]
		t.check(is_same(Theme_.dressed("zindan"), Theme_.of("zindan")), "yeraltında gök değişmez")
	t.check(float(Theme_.dressed("orman")["gok"]["gunes"]) == 1.0, "teslimden sonra güneş doğar")
	World.learn("kabus", _road(1))
	var plain: Dictionary = Theme_.of("kasaba")["gok"]
	var now: Dictionary = Theme_.dressed("kasaba")["gok"]
	t.check(float(now["ay_yer"][1]) < float(plain["ay_yer"][1]) and float(now["ay"]) > 0.0, "Kâbus'ta ay alçalır")
	World.learn("cehennem", _road(2))
	t.check(float(Theme_.dressed("kasaba")["gok"]["ay"]) == 0.0, "Cehennem'de ay yok")
	t.check(JSON.stringify(Theme_.all()) == before, "asıl görünüm bozulmamalı")
	World.learn("normal", _road())

func test_gozdeki_altin_artar() -> void:
	var last := 0.0
	for step: Array in [["kabus", 1], ["cehennem", 2]]:
		World.learn(step[0], _road(step[1]))
		t.check(World.gold() > last and World.linger() > 1.0, "altın artmalı, daha uzun parlamalı")
		last = World.gold()
	t.check(last > 0.5, "Cehennem'de altın çoğunlukta")
	World.learn("normal", _road())

func test_nufus() -> void:
	var seen: Array = []
	for step: Array in [["normal", 0, 0], ["normal", 0, 1], ["normal", 0, 3], ["normal", 1, 4], ["kabus", 1, 0], ["kabus", 1, 2], ["kabus", 2, 4], ["cehennem", 2, 1], ["cehennem", 3, 4]]:
		World.learn(step[0], _road(step[1], "", ["BOS_001", "BOS_002", "BOS_003", "BOS_004"].slice(0, step[2])))
		seen.append(World.population())
	t.check(seen == [37, 38, 40, 41, 41, 43, 45, 46, 49], "nüfus her boss'ta bir artar, hiç azalmaz: " + str(seen))
	World.learn("normal", _road(3, "iade"))
	t.check(World.population() == 49, "eski denemeye dönünce de azalmaz")
	t.check(World.extras("").size() == 8 and World.extras("MAP_011").is_empty(), "süs yalnız köye gelir")
	var hub: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/MAP_015.json"))["sus"]
	t.check(World.furniture("MAP_015", hub).size() == hub.size() - 2, "vardiya bitince raftaki lambalar söner")
	World.learn("normal", _road(0, "", ["BOS_001"]))
	t.check(World.furniture("MAP_015", hub).size() == hub.size(), "vardiya sürerken lambalar yanar")
	World.learn("normal", _road())

func test_yer_yeniden_kurulur() -> void:
	var marks := {}
	for step: Array in [["normal", 0, "", []], ["normal", 0, "", ["BOS_001"]], ["normal", 1, "", ["BOS_001"]], ["kabus", 1, "", []], ["cehennem", 2, "", []], ["cehennem", 3, "teslim", []], ["cehennem", 3, "iade", []]]:
		World.learn(step[0], _road(step[1], step[2], step[3]))
		marks[World.mark()] = true
	t.check(marks.size() == 7, "her değişim köyü yeniden kurdurmalı")
	World.learn("normal", _road())

func test_sozler_ve_sayfalar() -> void:
	var keys: Array = ["SIGN_01_UP", "SIGN_01_END", "SIGN_SLIP_1", "SIGN_SLIP_2", "SIGN_SLIP_3", "SIGN_DOOR", "SIGN_STAMP", "SIGN_HOOK", "SLIP_TITLE_2", "SLIP_TITLE_3", "SLIP_BODY_2", "SLIP_BODY_3", "SLIP_LINE", "NPC_011_T2", "NPC_011_T3", "TRACE_LAKE", "TRACE_GRAVE", "TRACE_GRAVE_CHR_004", "SIGN_PLATE", "SIGN_GLOVE", "SIGN_LAMPS"]
	for voice: String in ["T2", "T3", "TESLIM", "IADE"]:
		keys.append("SIGN_DIARY_" + voice)
		keys += TALKERS.map(func(id: String) -> String: return "%s_%s" % [id, voice])
	for n in range(1, 5):
		keys += ["ACT_%d_OPEN_2" % n, "ACT_%d_OPEN_3" % n, "ACT_%d_CLOSE_2" % n, "ACT_%d_CLOSE_3" % n]
	for hero: String in HEROES:
		keys += ["END_ONE_" + hero, "END_TWO_" + hero, "END_HERO_" + hero, "END_HOME_" + hero]
	for key: String in keys:
		t.check(_row(key), "metin yok ya da eksik: " + key)

func test_kisi_once_dunyayi_soyler() -> void:
	var lines := SayLines.new()
	World.learn("kabus", _road(1))
	var j := _road(1)
	t.check(lines.next("NPC_001", "CHR_001", j, Quiet.new()) == "NPC_001_HI_CHR_001", "önce kahramanı tanır")
	t.check(lines.next("NPC_001", "CHR_001", j, Quiet.new()) == "NPC_001_T2", "sonra ikinci denemeyi söyler")
	World.learn("cehennem", _road(3, "iade"))
	t.check(lines.next("NPC_001", "CHR_001", j, Quiet.new()) == "NPC_001_IADE", "son her şeyin önündedir")
	World.learn("normal", _road())
	t.check(not lines.next("NPC_001", "CHR_001", j, Quiet.new()).contains("_T"), "ilk denemede eski sözler")

func test_elif_gider() -> void:
	World.learn("cehennem", _road(2))
	t.check(not World.girl_gone("yok"), "sondan önce oradadır")
	World.learn("cehennem", _road(3, "teslim"))
	t.check(World.girl_gone("bitti") and World.girl_gone("yok"), "sondan sonra evindedir")
	t.check(not World.girl_gone("aktif") and not World.girl_gone("hazir"), "verdiği iş sürerken bekler")
	World.learn("normal", _road())

func test_menu_manzarasi() -> void:
	var plans: Dictionary = World.data()["menu"]
	for id: String in ["1", "2", "3", "4", "teslim", "iade"]:
		t.check(plans.has(id) and plans[id]["goz"].size() == 3 and plans[id]["bak"].size() == 3, "menünün bakışı yok: " + id)
	var code := FileAccess.get_file_as_string("res://game/scripts/ui/menu_scene.gd")
	t.check(code.contains("return son if son != \"\" else str(act)"), "son, varılan perdenin önünde olmalı")

func test_koli_damgalanir() -> void:
	for hero: String in HEROES:
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % hero))
		var model: Node = (load("res://assets/models/%s.glb" % data["model"]) as PackedScene).instantiate()
		var bones: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
		var known: Array = data.get("govde", {}).get("koli_kutu", [])
		World.learn("normal", _road())
		t.check(Marks.dress(bones, known) == null, "ilk denemede koli yalındır: " + hero)
		var size := 0.0
		for tier: String in ["kabus", "cehennem"]:
			World.learn(tier, _road(1))
			var marks: Node3D = Marks.dress(bones, known)
			t.check(marks != null, "koli damgalanmalı: " + hero)
			if marks:
				var mesh: MeshInstance3D = marks.get_child(0)
				var count := float(mesh.mesh.surface_get_array_len(0))
				t.check(count > size and count < 6000.0, "her deneme bir iz ekler: %s %d" % [hero, count])
				t.check(mesh.mesh.get_aabb().get_longest_axis_size() < 1.0, "damgalar koliden büyük: " + hero)
				size = count
		model.free()
	World.learn("normal", _road())

func test_deneme_sayfalari_ayri() -> void:
	# Görülen sayfa denemeye özeldir; teslim sayısı ve son ortaktır.
	var kept := Attempts.fold({"zorluk": "normal", "yolculuk": {"boss": ["BOS_004"], "ekran": ["ACT_1_OPEN"], "deneme": 1, "son": ""}}, {})
	kept["zorluk"] = "kabus"
	var now := Attempts.unfold(kept)
	t.check(not now["yolculuk"].has("ekran") and int(now["yolculuk"]["deneme"]) == 1, "yeni denemede sayfalar baştan okunur")
	World.learn("kabus", now["yolculuk"])
	t.check(World.people_saved() == 4 and World.done == 1, "köy kazandığını yitirmez")
	World.learn("normal", _road())
