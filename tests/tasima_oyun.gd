extends SceneTree
## Kaydı dosyaya verme ve dosyadan alma gerçek sahnede: ver -> değiştir -> al -> sahne yeniden kurulur. Eski sahnenin geç kaydı yükleneni ezmemeli;
## vazgeçmek hiçbir şeyi değiştirmemeli; kenardaki kayıt geri getirilebilmeli; kahramansız kayıttan sonra yeni kahraman açılabilmeli.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/tasima_oyun.gd`

const Save := preload("res://game/scripts/core/save.gd")
var step := -1
var wait := 0
var fails := 0
var main: Node
var file := OS.get_user_data_dir() + "/disari/kayit.json"

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - adım %d: %s" % [step, what])

## Diskteki seçili kahramanın altını; kahraman yoksa -1.
func _gold() -> int:
	return int(Save.Roster.current(JSON.parse_string(FileAccess.get_file_as_string(Save.PATH))).get("altin", -1))

func _hero(who: String, gold: int, name_: String) -> void:
	_check(main.class_id == who and main.inventory.gold == gold and main.hero.title == name_, "sahnede %s %s %d, beklenen %s %s %d" % [main.class_id, main.hero.title, main.inventory.gold, who, name_, gold])
	_check(not Save.hold, "kayıt kilitli kaldı")
	main.save_game()
	_check(Save.Roster.fault == "" and _gold() == gold, "yeni sahne kaydedemiyor")

## Kayıt yerine yazıldı, sahne daha eskisi: pencere arkaya atılır, sayaç çalar, kahraman seviye atlar.
func _late_saves(old: Node, gold: int) -> void:
	old.inventory.gold = 77
	old.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	old.save_game()
	old.hero.leveled.emit()
	_check(_gold() == gold, "geç kayıt yükleneni ezdi: %d" % _gold())

## Oyuncunun yolu: menü, ayar mektubu, satır.
func _open_care() -> void:
	if DisplayServer.get_name() != "headless" and step in [1, 2, 3, 4]:
		_check(main.menu.on_title(), "yükledikten sonra açılış menüsü gelmedi")
	main.menu.open(true) # Açıksa bir şey yapmaz.
	main.menu._toggle_letter()
	main.menu._open_care()

func _put(text: String) -> void:
	var out := FileAccess.open(file, FileAccess.WRITE)
	out.store_string(text)
	out.close()

func _process(_delta: float) -> bool:
	if step == -1:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		DirAccess.make_dir_recursive_absolute(file.get_base_dir())
		Save.Roster.create("Ada", "CHR_001", Save.PATH)
		change_scene_to_file("res://game/scenes/main.tscn")
		step = 0
		wait = 10
		return false
	if wait > 0:
		wait -= 1
		return false
	main = current_scene
	main.road._cues.clear()
	if main.road.act_screen._panel:
		main.road.act_screen.close()
	paused = false
	var care: Control = main.menu._care
	wait = 12
	match step:
		0:
			main.inventory.gold = 1111
			_open_care()
			care._write_file(file, care.Transfer.export_text().to_utf8_buffer())
			_check(care._note == "UI_CARE_SAVED" and JSON.parse_string(FileAccess.get_file_as_string(file)) == JSON.parse_string(FileAccess.get_file_as_string(Save.PATH)), "verilen dosya kayıtla aynı değil: " + care._note)
			care._write_file(OS.get_user_data_dir() + "/save.json", "x".to_utf8_buffer())
			_check(care._note == "UI_CARE_ERR_FILE" and _gold() == 1111, "oyunun kendi kaydının üstüne yazıldı")
			main.menu.back()
			_check(care._panel == null, "geri tuşu ekranı kapatmadı")
			while main.menu._panel:
				main.menu.close()
			main.inventory.gold = 5
			_open_care()
			_check(_gold() == 5, "açılırken son hâl yazılmadı")
			care._look_in_file(file)
			_check(care._offer.get("ozet", []) == [{"ad": "Ada", "sinif": "CHR_001", "seviye": 1}], "dosyadakiler: %s" % str(care._offer.get("ozet")))
			main.menu.back()
			_check(care._panel != null and care._offer.is_empty() and _gold() == 5 and not Save.hold and care.Roster.kept(Save.PATH).is_empty(), "vazgeçince bir şey değişti")
			for bad: String in ["", "{", "{\"save_version\": 99}"]:
				_put(bad)
				care._look_in_file(file)
				_check(care._offer.is_empty() and care._note.begins_with("UI_CARE_ERR") and _gold() == 5, "bozuk dosya: " + bad)
			care._look_in_file("user://yok.json")
			_check(care._note == "UI_CARE_ERR_READ", "olmayan dosya: " + care._note)
			if ResourceLoader.exists(care.REPORT):
				care._open_report()
				_check(care._panel == null and care._report._panel != null, "bildirim açılmadı")
				main.menu.back()
				_check(care._panel != null and care._report._panel == null, "bildirimden dönülmedi")
			var data: Dictionary = Save.Roster.open(Save.PATH).duplicate(true)
			data["kahramanlar"][0]["altin"] = 1111 # Aynı numara, aynı deneme: Save.bind tek başına koruyamaz.
			care._look_in(JSON.stringify(data))
			care._accept()
			_late_saves(main, 1111)
		1:
			_hero("CHR_001", 1111, "Ada")
			_open_care()
			_check(care._kept.size() == 1 and care._kept[0]["neden"] == "import" and care._kept[0]["acilir"], "önceki kayıt kenarda değil")
			care._look_in_file(care._kept[0]["dosya"])
			care._accept()
			_late_saves(main, 5)
		2:
			_hero("CHR_001", 5, "Ada")
			_open_care()
			# Yazılamayan kayıt: eskisi sürer, kilit geri açılır.
			DirAccess.make_dir_absolute(Save.PATH + ".tmp")
			care._look_in(FileAccess.get_file_as_string("res://tests/kayitlar/v2.json"))
			care._accept()
			_check(care._note == "UI_CARE_ERR_WRITE" and care._panel != null and not Save.hold and _gold() == 5, "yazılamayınca: " + care._note)
			DirAccess.remove_absolute(Save.PATH + ".tmp")
			care._look_in(FileAccess.get_file_as_string("res://tests/kayitlar/v2.json"))
			care._accept()
			_late_saves(main, 640)
		3:
			_hero("CHR_001", 640, "Maren")
			_check(main.hero.level == 9 and main.stash.bag.size() == 1, "eski sürümlü kayıt eksik geldi")
			_open_care()
			care._look_in(JSON.stringify(Save.Roster.blank()))
			care._accept()
			_late_saves(main, -1)
		4:
			main.save_game()
			_check(Save.hold and _gold() == -1, "kahramansız kayıtta kendiliğinden kahraman açıldı")
			_open_care()
			_check(care._panel != null, "kahramansızken ekran açılmadı")
			main.menu.back()
			while main.menu._panel:
				main.menu.close()
			_check(Save.hold, "kahramansızken kayıt açıldı")
			main.menu._heroes.open()
			main.menu._heroes._class = "CHR_004"
			main.menu._heroes._name = "Bora"
			main.menu._heroes._create()
		5:
			_hero("CHR_004", 0, "Bora")
			print("TAŞIMA: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	step += 1
	return false
