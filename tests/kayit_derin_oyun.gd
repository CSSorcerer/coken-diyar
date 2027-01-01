extends SceneTree
## Üç zorlukta kaydın ayrılığı, ölümde/kapanışta kayıt, 500 eşya + kenar, derin çantanın dosyaya verilip geri alınması.
const Save := preload("res://game/scripts/core/save.gd")
const P := "user://save.json"
class Ear extends Logger:
	var heard: Array[String] = []
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _n: bool, type: int, _b: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING: heard.append("%s:%d %s %s" % [file.get_file(), line, code, why])
var ear := Ear.new()
var step := -1
var wait := 0
var fails := 0
var main: Node
var file := OS.get_user_data_dir() + "/disari/kayit.json"
var bags := []
func ok(good: bool, what: String) -> void:
	if not good: fails += 1
	print(("  + " if good else "  - HATA ") + "adım %d: %s" % [step, what])
func j(v: Variant) -> String: return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)
func shot() -> Dictionary: return {"g": main.quests.state, "w": main.hero.waypoints, "r": main.hero.reset_used, "b": main.hero.journey.bosses, "e": main.hero.journey.seen, "k": main.hero.journey.kat, "h": main.hero.journey.hub}
func tier(n: int) -> void:
	main.town.travel_screen.open(); main.town.travel_screen._open_tiers(); main.menu.tiers._go(n)
var kept := {}
func _initialize() -> void: OS.add_logger(ear)
func _process(_d: float) -> bool:
	if step == -1:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		DirAccess.make_dir_recursive_absolute(file.get_base_dir())
		Save.Roster.create("Ada", "CHR_002", P)
		change_scene_to_file("res://game/scenes/main.tscn"); step = 0; wait = 10
		return false
	if wait > 0:
		wait -= 1; return false
	main = current_scene
	main.road._cues.clear(); paused = false
	if main.road.act_screen._panel: main.road.act_screen.close()
	wait = 12
	match step:
		0, 1, 2: # her denemede ayrı şeyler
			var t: String = ["normal", "kabus", "cehennem"][step]
			ok(main.hero.difficulty == t, "deneme " + t)
			if step > 0: ok(main.quests.state.is_empty() and main.hero.journey.bosses.is_empty() and main.hero.waypoints == ["MAP_009"] and not main.hero.reset_used and main.hero.journey.kat == 0, "yeni deneme boş başlar: %s" % j(shot()))
			main.hero.attempts.assign(["normal", "kabus", "cehennem"])
			main.quests.accept(["QST_001", "QST_002", "QST_003"][step])
			main.hero.waypoints.append(["MAP_001", "MAP_002", "MAP_003"][step])
			main.hero.journey.bosses.append(["BOS_001", "BOS_002", "BOS_003"][step])
			main.hero.journey.seen.append("SINAMA_%d" % step)
			main.hero.journey.kat = step + 3
			main.hero.reset_used = step == 1
			main.inventory.gold += 100
			kept[t] = j(shot())
			tier((step + 1) % 3)
		3, 4, 5:
			var t: String = ["normal", "kabus", "cehennem"][step - 3]
			ok(main.hero.difficulty == t and j(shot()) == kept[t], "geri dönünce %s aynı: %s" % [t, j(shot())])
			ok(main.inventory.gold == 300, "altın ortak %d" % main.inventory.gold)
			if step < 5: tier(step - 2)
			else:
				# ölüm
				main.town.leave() if main.town.inside else null
		6:
			main.inventory.gold = 1000
			main.player.health.invulnerable = 0.0
			main.player.health.damage(1e9, 0.0)
			ok(main.player.health.hp <= 0.0, "öldü")
			var disk: Dictionary = Save.Roster.current(JSON.parse_string(FileAccess.get_file_as_string(P)))
			ok(int(disk["altin"]) == main.inventory.gold and main.inventory.gold < 1000, "ölüm diske yazıldı, altın %d" % int(disk["altin"]))
			# ölü iken kapanış
			main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			ok(Save.Roster.fault == "", "ölüyken kapanış kaydı")
			reload_current_scene()
		7:
			ok(main.player.health.hp > 0.0 and main.town.inside, "ölüyken kapatıp açınca kasabada sağ: can %.0f" % main.player.health.hp)
			# 500 eşya
			var list := []
			var ids: Array = root.get_node("Db").all("ITM_").keys()
			for n in 500: list.append({"item": ids[n % ids.size()], "nadirlik": "nadir", "ekler": [["AFX_005", 0.1]], "tanimli": true, "seviye": 20})
			main.inventory.add_all(list)
			for n in 300: main.stash.add(list[n].duplicate(true))
			main.inventory.parked = [{"esya": {"item": "ITM_999", "nadirlik": "nadir", "ekler": [], "tanimli": true}, "yer": "canta", "x": 3, "y": 2}]
			bags = [j(main.inventory.bag), j(main.stash.bag), j(main.inventory.parked)]
			var t0 := Time.get_ticks_usec()
			main.save_game()
			print("  kayıt süresi %.1f ms, %d bayt, satır %d" % [(Time.get_ticks_usec() - t0) / 1000.0, FileAccess.get_size(P), main.inventory.rows_used()])
			reload_current_scene()
		8:
			ok(j(main.inventory.bag) == bags[0], "500 eşya aynı yerde (%d)" % main.inventory.bag.size())
			ok(j(main.stash.bag) == bags[1], "300 sandık aynı (%d)" % main.stash.bag.size())
			ok(j(main.inventory.parked) == bags[2], "kenar aynı")
			var care: Control = main.menu._care
			main.menu.open(true); main.menu._toggle_letter(); main.menu._open_care()
			care._export()
			ok(care._dialog != null, "dışarı verme penceresi")
			care._write_file(file, load("res://game/scripts/core/save_transfer.gd").export_text().to_utf8_buffer())
			ok(care._note == "UI_CARE_SAVED", "dosyaya verildi: " + care._note)
			care._look_in_file(file)
			ok(not care._offer.is_empty(), "kendi verdiği dosyayı geri alabilir: '%s' (%s)" % [care._note, tr(care._note)])
			care._note = ""; care._offer = {}
			care.close()
			# sığ kayıttan alınca derin olan "kenara" konur: geri getirilebilir mi
			var small: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/kayitlar/v3.json"))
			var out := FileAccess.open(file, FileAccess.WRITE); out.store_string(JSON.stringify(small)); out.close()
			if main.menu._panel == null: main.menu.open(true)
			if not main.menu._letter: main.menu._toggle_letter()
			main.menu._open_care()
			care._look_in_file(file)
			ok(not care._offer.is_empty(), "küçük kayıt okunur " + care._note)
			if not care._offer.is_empty(): care._accept()
		9:
			ok(main.hero.title == "Maren", "küçük kayıt yüklendi: " + main.hero.title)
			main.menu.open(true); main.menu._toggle_letter(); main.menu._open_care()
			var care: Control = main.menu._care
			for one: Dictionary in care._kept: ok(one["acilir"], "saklanan derin kayıt geri getirilebilir: %s %s" % [one["neden"], care._names(one)])
			print("script hataları: ", ear.heard.size(), " ", ear.heard.slice(0, 5))
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0); return true
	step += 1
	return false
