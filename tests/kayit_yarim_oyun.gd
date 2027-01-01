extends SceneTree
## Alanı eksik kayıtla gerçek açılış: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/kayit_yarim_oyun.gd
## Kahraman yarım kurulsa da dosya saklanır, ortak sandık silinmez, oyuncuya söylenir.

const Save := preload("res://game/scripts/core/save.gd")
const PATH := Save.PATH

var fails := 0
var cases := ["seviye", "puan", "nitelik", "kusanilan"]
var at := -1
var wait := 0
var text := ""

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - %s yok: %s" % [cases[at], what])

func _process(_delta: float) -> bool:
	if wait > 0:
		wait -= 1
		return false
	if at >= 0:
		var main: Node = current_scene
		for k in 2: # İki kayıt: yedek de yeni dosya olur.
			main.save_game()
		var kept: Array = Save.Roster.kept(PATH)
		_check(kept.size() == 1 and FileAccess.get_file_as_string(kept[0]["dosya"]) == text, "dosya olduğu gibi saklanmadı")
		_check((JSON.parse_string(FileAccess.get_file_as_string(PATH))["sandik"] as Array).size() == 1, "ortak sandık silindi")
		_check((load("res://game/scripts/ui/save_notice.gd") as GDScript).wanted() == "UI_SAVE_PARTIAL UI_SAVE_KEPT", "oyuncuya söylenmedi: " + (load("res://game/scripts/ui/save_notice.gd") as GDScript).wanted())
		(load("res://game/scripts/ui/save_notice.gd") as GDScript)._queue.clear()
		DirAccess.remove_absolute(kept[0]["dosya"])
		Save.erase(PATH)
	at += 1
	if at >= cases.size():
		print("SONUC: %d hata" % fails)
		quit(1 if fails > 0 else 0)
		return true
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/kayitlar/v3.json"))
	data["kahramanlar"][0].erase(cases[at])
	data["sandik"] = [{"esya": {"item": "ITM_001", "nadirlik": "nadir", "ekler": [], "tanimli": true, "seviye": 20}, "x": 0, "y": 0}]
	text = JSON.stringify(data)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	paused = false
	change_scene_to_file("res://game/scenes/main.tscn")
	wait = 50
	return false
