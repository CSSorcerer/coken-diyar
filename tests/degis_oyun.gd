extends SceneTree
## Kahraman değiştirme gerçek sahnede (hata taraması): yeni kahraman açma, ötekine dönme, zorluk değiştirme, silme. Seçim yazılıp sahne yeniden kurulurken
## gelen son kayıt (uygulamanın arkaya atılması) hiçbir kahramanı bozmamalı; herkes kendi sınıfını, altınını, görevini, yerini bulmalı; sandık ortaktır.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/degis_oyun.gd`

const Save := preload("res://game/scripts/core/save.gd")
var step := -1
var wait := 0
var fails := 0
var main: Node

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - adım %d: %s" % [step, what])

func _hero(who: String, gold: int, name_: String) -> void:
	_check(main.class_id == who and main.inventory.gold == gold and main.hero.title == name_, "sahnede %s %s %d, beklenen %s %s %d" % [main.class_id, main.hero.title, main.inventory.gold, who, name_, gold])
	_check(main.hero.base["id"] == who, "taban verisi %s" % main.hero.base["id"])
	for id: String in main.skill_view.book.ranks:
		_check(main.skill_view.book.skills[id].get("sinif", "CHR_001") == who, "başkasının yeteneği " + id)

## Seçim yazıldı, sahne daha eskisi: pencere arkaya atılır, sayaç çalar, kahraman seviye atlar.
func _late_saves(old: Node) -> void:
	old.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	old.save_game()
	old.hero.leveled.emit()

func _process(_delta: float) -> bool:
	if step == -1:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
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
	var select: Control = main.menu._heroes
	wait = 12
	match step:
		0:
			_hero("CHR_001", 0, "Ada")
			main.inventory.gold = 1111
			main.quests.accept("QST_001")
			main.stash.add({"item": "ITM_001", "nadirlik": "siradan", "ekler": [], "tanimli": true})
			main.skill_view.book.raise("SKL_001", 1)
			main.save_game()
			select.open()
			select._class = "CHR_004"
			select._name = "Bora"
			select._create()
			_late_saves(main)
		1:
			_hero("CHR_004", 0, "Bora")
			_check(main.stash.bag.size() == 1 and main.quests.state.is_empty() and main.skill_view.book.ranks.is_empty(), "sandık %d görev %s" % [main.stash.bag.size(), main.quests.state.keys()])
			main.inventory.gold = 2222
			main.stash.take(0)
			main.save_game()
			select.open()
			select._play(1)
			_late_saves(main)
		2:
			_hero("CHR_001", 1111, "Ada")
			_check(main.stash.bag.is_empty() and main.quests.status("QST_001") == "aktif" and main.skill_view.book.rank("SKL_001") == 1, "Ada'nın görevi, yeteneği ya da ortak sandık bozuk")
			main.hero.attempts.append("kabus")
			main.town.travel_screen.open()
			main.town.travel_screen._open_tiers()
			main.menu.tiers._go(1)
			_late_saves(main)
		3:
			_hero("CHR_001", 1111, "Ada")
			_check(main.hero.difficulty == "kabus" and main.quests.state.is_empty() and main.Hero.Difficulty.now == "kabus", "Kâbus'a geçilmedi: %s %s" % [main.hero.difficulty, main.quests.state.keys()])
			main.inventory.gold = 1500
			main.save_game()
			select.open()
			select._shown = 1
			select._open_tiers((Save.Roster.open(Save.PATH)["kahramanlar"] as Array)[0])
			main.menu.tiers._go(0) if select.tiers == main.menu.tiers else select.tiers._go(0)
			_late_saves(main)
		4:
			_hero("CHR_001", 1500, "Ada")
			_check(main.hero.difficulty == "normal" and main.quests.status("QST_001") == "aktif", "Normal'e dönülmedi")
			select.open()
			select._shown = 1
			select._delete()
			select._delete()
			_check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 2, "aynı anda iki basış silmemeli")
			select._process(select.PAUSE)
			select._delete()
			_late_saves(main)
			_check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 1, "silinen kahraman geri yazıldı")
			select._play(2)
			_late_saves(main)
		5:
			_hero("CHR_004", 2222, "Bora")
			print("DEĞİŞ: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	step += 1
	return false
