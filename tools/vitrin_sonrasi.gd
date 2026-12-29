extends SceneTree
## Oyun sonunun resimleri (arayüzle birlikte): bash tools/vitrin_sonrasi.sh <sahne,sahne> <klasör> [dokun] [tr]
## Sahneler: kat<n> (o katın girişi ve şerh fişi) · dovus<n> · patlama · karar<n> · secim · gecit · defter · kapanis · karakter · ip · dolap · dolap2 · kayip · raf:<ad>. Çizim çağrısını da yazar.

var main: Node
var args: PackedStringArray
var list: PackedStringArray
var n := 0
var at := -1
var wait := 0

func _process(_d: float) -> bool:
	if main == null:
		args = OS.get_cmdline_user_args()
		list = args[0].split(",")
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 3)
		TranslationServer.set_locale("tr" if args.has("tr") else "en")
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	if n == 4:
		main.touch.visible = args.has("dokun")
		main.road._cues.clear()
		main.hero.level = 28
		main.hero.journey.bosses = ["BOS_001", "BOS_002", "BOS_003", "BOS_004"]
		main.hero.journey.kat = 7
		main.hero.waypoints = ["MAP_009", "MAP_001", "MAP_007", "MAP_011", "MAP_002", "MAP_013", "MAP_015", "MAP_003", "MAP_017", "MAP_019", "MAP_004", "MAP_006", "MAP_005", "MAP_020"]
		main.player.health.setup(1e7)
	main.town._message_left = 0.0
	for banner: Node in main.get_node("Ui").get_children():
		if banner.get("_place_left") != null and not list[maxi(at, 0)].begins_with("kat"):
			banner._place_left = 0.0 # Yer adı sahneyi örtmesin.
	if wait > 0:
		wait -= 1
		return false
	if at >= 0:
		root.get_texture().get_image().save_png("%s/%s.png" % [args[1], list[at].replace(":", "_")])
		print("VITRIN %s çizim %d" % [list[at], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		for host: Node in [main.road.office.screen, main.road.letters]:
			if host._panel:
				host.close()
		if main.road.office.closing._panel:
			main.road.office.closing.close()
			main.road.letters.close()
		if main.get_node("Ui/Karakter")._panel:
			main.get_node("Ui/Karakter").toggle()
		if main.town.travel_screen._panel:
			main.town.travel_screen.close()
	at += 1
	if at >= list.size():
		quit()
		return true
	_open(list[at])
	return false

func _floor(k: int) -> void:
	var office: Node = main.road.office
	office.cfg = root.get_node("Db").get_data("MAP_020")["kademe"]
	office.order = (office.cfg["serhler"] as Dictionary).keys()
	office.next = k
	main.town.pass_to("MAP_020")

func _clear() -> void:
	main.road.office._process(0.01)
	main.swarm_view.swarm.clear()
	main.road.office.clear_floor()

func _go(id: String) -> void:
	main.town.pass_to(id)
	main.swarm_view.swarm.clear()

func _open(what: String) -> void:
	wait = 40
	var num := int(what)
	if what.begins_with("kat"):
		_floor(num)
		main.road.office._process(0.01)
		main.road.office.strip._slip = 7.0 + wait / 60.0
	elif what.begins_with("dovus"):
		_floor(num)
		var s: RefCounted = main.swarm_view.swarm
		main.town._place(main.room.nearest_safe(s.pos[0] + Vector3(0, 0, 4)))
	elif what == "patlama":
		_floor(3)
		main.road.office._process(0.01)
		main.swarm_view.swarm.clear()
		wait = 34
		var props: RefCounted = main.arsenal_view.arsenal.props
		for list_: Array in main.room.painted.props.values():
			for prop: Dictionary in list_:
				if String(prop["tur"]).begins_with("mektup_yigini") and main.room.is_walkable(prop["at"] + Vector3(-3.4, 0, 1.6)):
					main.town._place(prop["at"] + Vector3(-3.4, 0, 1.6))
					props.hit(prop, 999.0, Vector3.RIGHT)
					return
	elif what.begins_with("karar"):
		_floor(num)
		_clear()
		main.road.office.screen.floor_done()
	elif what == "secim":
		main.town.enter(Vector3.INF, "MAP_019")
		main.road.office.waiting = true
		main.town.travel("MAP_020")
	elif what == "gecit":
		main.town.enter(Vector3.INF, "MAP_019")
		main.town.travel_screen.open()
	elif what == "karakter":
		main.get_node("Ui/Karakter").toggle()
	elif what in ["defter", "kapanis"]:
		while main.road.office.missing_letter() != "":
			main.road.read_letter(main.road.office.missing_letter())
		if what == "defter":
			main.road.letters.open()
			main.road.letters.pick("LETTER_16")
		else:
			main.road.office.closing.open()
			main.road.office.closing._t = 30.0
	elif what == "sehir":
		_go("MAP_004")
		main.traps.land.tick(0.01)
	elif what in ["ip", "dolap", "dolap2"]:
		if main.map_id != "MAP_004":
			_go("MAP_004")
			main.traps.land.tick(0.01)
		var tale: RefCounted = main.traps.land.by["hikaye"]
		if what == "ip":
			tale.strike()
			main.town._place(main.room.nearest_safe(tale.tale.lines[0]["at"] + Vector3(-1.2, 0, 1.6)))
			wait = 130
		else:
			if what == "dolap2":
				main.hero.journey.mark(main.hero.journey.heard, "TALE_CORAP")
			main.town._place(main.room.nearest_safe(tale.tale.drawer.at + Vector3(-1.4, 0, 1.0)))
	elif what == "kayip" or what.begins_with("raf:"):
		if main.map_id != "MAP_022":
			main.town.pass_to("MAP_022")
			if what != "kayip":
				main.swarm_view.swarm.clear()
			main.traps.land.tick(0.01)
		if what != "kayip":
			for shelf: Dictionary in main.traps.land.by["hikaye"].tale.shelves:
				if shelf["ad"] == what.get_slice(":", 1):
					main.town._place(main.room.nearest_safe(shelf["at"] + Vector3(-1.9, 0, 0.9)))
					main.traps.land.by["hikaye"].tale._read({}, shelf)
