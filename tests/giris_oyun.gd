extends SceneTree
## Bölgeye girişte kendiliğinden ölen canavar, tuzağın içinde başlama ve kapanış yazısının kaybolmaması: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/giris_oyun.gd
## Lost Property'nin çekmecesi de burada: 0.23.4-0.25.4'te hiçbir haritada konmuyordu.

var main: Node
var n := 0
var fails := 0
var _fell := 0
var _drawers := 0
const LANDS := [["MAP_004", 101], ["MAP_004", 102], ["MAP_004", 103], ["MAP_004", 104], ["MAP_004", 105], ["MAP_004", 106], ["MAP_004", 107], ["MAP_004", 108], ["MAP_004", 109], ["MAP_004", 111], ["MAP_016", 105], ["MAP_016", 106], ["MAP_016", 107], ["MAP_016", 119], ["MAP_016", 120]]

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - " + what)

func _process(_delta: float) -> bool:
	if main == null:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	paused = false
	main.road._cues.clear()
	if n < 400: # Her harita birkaç kare yaşar: hikâyeler ilk adımda kurulur, kapalı karodaki canavar o an düşer.
		var at := (n - 4) / 20
		if at >= LANDS.size():
			_check(_drawers >= 9, "Lost Property çekmecesi 10 haritanın %d'inde" % _drawers)
			n = 400
		elif (n - 4) % 20 == 0:
			if at == 0:
				main.swarm_view.swarm.removed.connect(func(_p: Vector3, _d: Dictionary, fell: bool) -> void: _fell += int(fell))
			seed(LANDS[at][1])
			main.load_map(LANDS[at][0])
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.town._place(main.start_at)
			main.player.health.invulnerable = 99.0
			_fell = 0
		elif (n - 4) % 20 == 19:
			var tag := "%s #%d" % LANDS[at]
			_check(_fell == 0, "%s: kurulunca %d canavar düştü" % [tag, _fell])
			for trap: Dictionary in main.traps.list:
				_check(trap.has("hat") or Vector2(trap["node"].position.x - main.start_at.x, trap["node"].position.z - main.start_at.z).length() > float(main.traps.defs[trap["id"]].get("yaricap", 1.0)), "%s: giriş %s tuzağının içinde" % [tag, trap["id"]])
			if LANDS[at][0] == "MAP_004":
				_drawers += int(main.traps.land.by["hikaye"].spots.any(func(one: Dictionary) -> bool: return one["ad"] == "DOLAP"))
	elif n == 401: # Sırada bekleyen kapanış, açılmadan kapanan oyunda kaybolmaz.
		var journey: RefCounted = main.hero.journey
		main.road._cue(5.0, "ACT_3_CLOSE")
		_check(journey.heard.has(main.road.WAITS + "ACT_3_CLOSE"), "bekleyen ekran kayda yazılmadı")
		main.road._cues[0][0] = 0.0
		main.road._process(0.01)
		_check(main.road.act_screen._panel != null and not journey.heard.has(main.road.WAITS + "ACT_3_CLOSE"), "açılan ekran hâlâ bekliyor görünüyor")
		main.road.act_screen.close()
	elif n == 402:
		print("SONUC: %d hata" % fails)
		quit(1 if fails > 0 else 0)
		return true
	return false
