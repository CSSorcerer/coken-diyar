extends SceneTree
## Diske yazılamazken kahraman değiştirme, zorluk değiştirme, silme. `-- yeni|degis|zorluk|sil`
const Save := preload("res://game/scripts/core/save.gd")
const P := "user://save.json"
var step := -1
var wait := 0
var way := "yeni"
var main: Node
func say(what: String) -> void:
	var disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(P))
	print("%s: sahne %s %s %s altın %d | disk secili %s %s | fault '%s' hold %s | uyarı '%s'" % [what, main.hero.title, main.class_id, main.hero.difficulty, main.inventory.gold, disk["secili"], disk["kahramanlar"].map(func(h): return [h["ad"], h.get("altin"), h.get("zorluk"), h["sinif"], h.get("yetenekler")]), Save.Roster.fault, Save.hold, (load("res://game/scripts/ui/save_notice.gd") as GDScript).wanted()])
func _process(_d: float) -> bool:
	if step == -1:
		for a in OS.get_cmdline_user_args(): way = a
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		Save.Roster.create("Ada", "CHR_001", P)
		Save.Roster.create("Cem", "CHR_003", P)
		Save.Roster.select(1, P)
		change_scene_to_file("res://game/scenes/main.tscn"); step = 0; wait = 10
		return false
	if wait > 0:
		wait -= 1; return false
	main = current_scene
	main.road._cues.clear(); paused = false
	if main.road.act_screen._panel: main.road.act_screen.close()
	var s: Control = main.menu._heroes
	wait = 12
	match step:
		0:
			main.inventory.gold = 100
			main.hero.attempts.append("kabus")
			main.hero.skill_points = 5
			main.skill_view.book.raise("SKL_001", 2)
			main.save_game()
			say("yazılabilirken")
			DirAccess.make_dir_absolute(P + ".tmp")
			main.inventory.gold = 5000
			main.save_game()
			say("yazılamaz, altın 5000 oldu")
			match way:
				"yeni":
					s.open(); s._start_making(); s._class = "CHR_004"; s._name = "Bora"; s._create()
				"degis":
					s.open(); s._play(2)
				"zorluk":
					main.town.travel_screen.open(); main.town.travel_screen._open_tiers(); main.menu.tiers._go(1)
				"sil":
					s.open(); s._show_hero(2); s._delete(); s._process(s.PAUSE); s._delete(); print("listede: ", Save.Roster.open(P)["kahramanlar"].map(func(h): return h["ad"])); s.close()
		1:
			say("iş bittikten sonra (%s)" % way)
			DirAccess.remove_absolute(P + ".tmp")
			main.save_game()
			say("disk düzelince")
			if way == "sil": s.open(); print("listede: ", Save.Roster.open(P)["kahramanlar"].map(func(h): return h["ad"])); s.close()
			var h: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(P))["kahramanlar"][0]
			var good: bool = h["sinif"] == "CHR_001" and h["altin"] == 5000.0 and h["yetenekler"].has("SKL_001") and main.class_id == Save.active_class()
			print("SONUC: %d hata (%s: %s)" % [0 if good else 1, way, "sağlam" if good else "HATA: Ada'nın sınıfı, altını ya da yeteneği bozuldu"])
			quit(0 if good else 1); return true
	step += 1
	return false
