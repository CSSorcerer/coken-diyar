extends RefCounted
## Gelgit Konağı ve 4. perdenin görevleri (T-F14 S6): plan, kişiler, sözler, sesler, sarkaç kuralları. Baştan sona oynanışı: tests/yol4_oyun.gd (buradan ayrı süreçte koşar).

const Models := preload("res://game/scripts/map/models.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")
const Settlement := preload("res://game/scripts/town/settlement.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const QUESTS := ["QST_020", "QST_021", "QST_022", "QST_023", "QST_024"]

var t: SceneTree ## tests/run.gd

func test_konak4_plani() -> void:
	var db: Node = t._db()
	var plan: Dictionary = db.get_data("MAP_019")
	t.check(plan["cikis"] == Acts.act(4)["ilk"] and Acts.act(4)["konak"] == "MAP_019", "konağın yolu perdenin ilk bölgesine çıkar")
	t.check(ResourceLoader.exists("res://game/scripts/town/life_%s.gd" % plan["canli"]), "konağın canlı ayrıntıları yok")
	for prop: Array in plan["sus"]:
		var id: String = prop[0]
		if id != "isik":
			var kit: String = id.get_slice(":", 0) if id.contains(":") else "MDL_090"
			t.check(Models._open(kit).has(id.get_slice(":", id.get_slice_count(":") - 1)), "parça yok: " + id)
	var people: Array = Acts.residents(db, "MAP_019")
	t.check(people.size() == 5, "beş kişi/eşya: %d" % people.size())
	for person: Dictionary in people:
		if person["model"] == "MDL_103":
			t.check(Models._open("MDL_103").has(person["parca"]), person["id"] + " gövdesi yok")
	db.free()

func test_konak4_sozleri() -> void:
	for npc: String in ["NPC_009", "NPC_010", "NPC_012", "NPC_011"]:
		for what: String in ["NAME", "IDLE_1", "IDLE_2", "IDLE_3", "ACT_4", "BOS_004", "HI_CHR_001", "HI_CHR_002", "HI_CHR_003", "HI_CHR_004", "HI_CHR_005"]:
			t.check(SayLines.exists("%s_%s" % [npc, what]), "%s_%s" % [npc, what])
	var db: Node = t._db()
	for id: String in QUESTS:
		for what: String in ["NAME", "DESC", "TALK", "WAIT", "BACK"]:
			t.check(SayLines.exists("%s_%s" % [id, what]), "%s_%s" % [id, what])
		var def: Dictionary = db.get_data(id)
		if def.has("nesne"):
			for n in int(def["sayi"]):
				t.check(SayLines.exists("%s_FOUND_%d" % [id, n + 1]), "%s_FOUND_%d" % [id, n + 1])
			for key: String in ["parca", "sonra"]:
				if def["nesne"].has(key):
					t.check(Models._open(def["nesne"][key][0]).has(def["nesne"][key][1]), "%s: %s yok" % [id, str(def["nesne"][key])])
	for tag: String in ["KEDI", "HEYKEL", "RESIM", "NUMARA", "ZIL"]:
		t.check(SayLines.exists("TALE_%s_DO" % tag), "TALE_%s_DO" % tag)
	for n in range(1, 5):
		t.check(SayLines.exists("CHR_00%d_CHIME" % n), "CHR_00%d_CHIME" % n)
	db.free()

## Hikâyelerin ve konağın istediği her ses olayı yazılıdır.
func test_konak4_sesleri() -> void:
	var events: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	var seek := RegEx.create_from_string("(?:event|say)\\(\"(\\w+)\"")
	for path: String in ["map/mechanics/tales.gd", "map/mechanics/tales_city.gd", "map/mechanics/tales_brass.gd", "town/life_gelgit.gd", "quests/keepsake_spots.gd"]:
		for hit: RegExMatch in seek.search_all(FileAccess.get_file_as_string("res://game/scripts/" + path)):
			t.check(events.has(hit.get_string(1)), "%s: %s olayı yok" % [path, hit.get_string(1)])
	for n in range(1, 6):
		t.check(events.has("can_%d" % n), "can_%d" % n)
	var regions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["bolgeler"]
	for look: String in ["konak_gelgit", "batik_sehir", "kul_ocagi", "saat_kulesi"]:
		t.check(regions.has(look) and regions[look]["muzik"]["sakin"][0] >= "MUS_017", look + " kendi müziğini çalmıyor")

## Baştan sona oynanış ayrı süreçte; kaydı geçici klasördedir.
func test_konak4_yuruyusu() -> void:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_temp_dir().path_join("yol4_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--quit-after", "20000", "--script", "tests/yol4_oyun.gd"], out, true)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	var said := String(out[0]) if not out.is_empty() else ""
	t.check(code == 0 and said.contains("SONUC: 0 hata"), "yürüyüş: " + "\n".join(Array(said.split("\n")).filter(func(l: String) -> bool: return l.contains("  - ") or l.contains("SCRIPT ERROR") or l.contains("SONUC"))))
