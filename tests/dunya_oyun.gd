extends SceneTree
## Dünyanın hâli, oyunun içinde (ayrı süreç, temiz kayıt): `DUNYA=<1|1b|2|teslim|iade>[:boss] (yoksa 1) godot --headless --fixed-fps 60 --script tests/dunya_oyun.gd`.
## Köy, dört konak, deneme sayfası, menü manzarası, Elif'in dokunuşu, boss sonrası nüfus ve arenadaki iz gerçek sahnede denenir.

var main: Node
var n := 0
var fails := 0
var pages: Array = []

func check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		print("  - " + msg)

func _signs() -> Array:
	return main.town.settlement.signs.map(func(s: Dictionary) -> String: return s["anahtar"])

func _people() -> Array:
	return main.town.people.map(func(p: Dictionary) -> String: return p["veri"]["id"])

func _process(_d: float) -> bool:
	if main == null:
		if OS.get_environment("DUNYA") == "":
			OS.set_environment("DUNYA", "1") # Seçilmemişse ikinci deneme: ilkinde kurtarılan yoktur, köyün tabelası haklı olarak eskisidir.
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var world: GDScript = main.Hero.World
	var mood := OS.get_environment("DUNYA").get_slice(":", 0)
	var ended := mood in ["teslim", "iade"]
	var page: Control = main.road.act_screen
	if page._panel:
		if not pages.has(page._key):
			pages.append(page._key)
		page.close()
	match n:
		5:
			check(world.mood() == mood, "dünya: " + world.mood())
			check(is_equal_approx(float(ProjectSettings.get_setting("shader_globals/goz_altin")["value"]), 0.0), "ayar değişmemeli")
			check(_signs().has("SIGN_01_END" if ended else "SIGN_01_UP") and _signs().has("SIGN_DIARY_" + world.voice()), "köyün yazıları: " + str(_signs()))
			check(_signs().has("SIGN_DOOR") == (mood == "iade"), "kapı levhası")
			check((main.player.get_node("Model").marks != null) == (world.tier > 0), "koli damgaları")
		10:
			main.menu.open(true)
		20:
			check(main.menu._scene.is_processing(), "menü manzarası çalışmalı")
			check(main.menu._scene._look != Vector3(-3.4, 1.55, 0.0) or not ended, "sondan sonra başka yere bakar")
			main.menu.close()
			check(main.menu._scene._air.is_empty() and main.menu._scene._old.is_empty(), "menünün havası geri alınmalı")
		60:
			check(pages.any(func(k: String) -> bool: return k.begins_with("ACT_1_OPEN_")) or OS.get_environment("SAYFA") == "" , "denemenin sayfası açılmalı: " + str(pages))
			main.town.enter(Vector3.INF, "MAP_019")
		64:
			check(_people().has("NPC_011") != ended, "Elif: " + str(_people()))
			check(_signs().has("SIGN_STAMP") == ended, "ıslak pul")
			check(_signs().has("SIGN_HOOK") == (mood == "2"), "boş askı")
			check(_people().has("NPC_012"), "memur hep bulunur")
			if mood == "2":
				for p: Dictionary in main.town.people:
					if p["veri"]["id"] == "NPC_011":
						main.town._place(p["konum"] + Vector3(1.3, 0, 0.6))
		260:
			if mood == "2":
				var touch: Node = main.town.settlement._loose.filter(func(x: Node) -> bool: return is_instance_valid(x) and x.get("girl") != null)[0]
				check(touch._rest > 0.0, "Elif koliye dokunmalı")
			for hub: String in ["MAP_011", "MAP_015", ""]:
				main.town.enter(Vector3.INF, hub)
		270:
			main.load_map("MAP_018")
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.swarm_view.swarm.clear()
		274:
			var trace: Node = main.road.get_children().filter(func(x: Node) -> bool: return x.get("_print") != null)[0]
			check(trace._print != Vector3.INF, "gölde fener izi bulunmalı")
			main.town._place(trace._print)
			main.get_node("Emanetler").tell("A line that is still being read.")
			main.get_node("Emanetler")._told = 60.0
		322:
			check(not main.hero.journey.heard.has("TRACE_LAKE"), "izin sözü okunan sözün üstüne yazdı")
			main.get_node("Emanetler")._told = 0.0
		330:
			check(main.hero.journey.heard.has("TRACE_LAKE"), "izin üstünde koli ısınmalı")
			main.hero.journey.bosses = []
			world.learn(main.hero.difficulty, main.hero.journey)
			var before: int = world.population()
			main.load_map("MAP_008")
			main.town._set_zone(false)
			set_meta("once", before)
		334:
			main.get_node("Emanetler")._told = 0.0 # Gölün sözü bitmiş olsun.
			main.swarm_view.swarm.hit(main.swarm_view.swarm.boss_index(), 1e12)
		800:
			check(world.bosses == 1, "yenilen boss dünyaya sayılmalı")
			check(world.population() == int(get_meta("once")) + (0 if world.done > world.tier else 1), "nüfus bir artmalı")
			check(main.hero.journey.heard.has("TRACE_GRAVE"), "mezara ışık inmeli")
			check(pages.has("ACT_1_CLOSE" + ("_%d" % (world.tier + 1) if world.tier > 0 else "")), "kapanış sayfası: " + str(pages))
			main.town.enter(Vector3.INF, "")
		806:
			check(main.town.settlement._mark == world.mark(), "köy yeni hâliyle kurulmalı")
			print("DUNYA %s nüfus %d sayfalar %s" % [mood, world.population(), str(pages)])
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
	return false
