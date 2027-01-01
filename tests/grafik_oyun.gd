extends SceneTree
## Grafik seçenekleri bütün sahnede: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/grafik_oyun.gd
## Her seçeneğin her hâli bölgede ve kasabada açılıp kapatılır; kahraman yürüyünce kabartmalı iz kalır, karosuyla düşer.
## Gölgelendiriciler ekransız derlenmez: `xvfb-run godot --rendering-driver opengl3 …` ile de koşulur.

const Settings := preload("res://game/scripts/core/settings.gd")
const Graphics := preload("res://game/scripts/core/graphics.gd")

var main: Node
var fails := 0
var seen := 0

func check(ok: bool, text: String) -> void:
	seen += 1
	if not ok:
		fails += 1
		print("  - " + text)

func _init() -> void:
	_run.call_deferred()

func wait(frames: int) -> void:
	for k in frames:
		await process_frame

func renew() -> void:
	call_group("goruntu", "apply_quality")

func _run() -> void:
	seed(3)
	Settings.values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	await wait(6)
	main.player.health.setup(1e6)
	var view: Node = main.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n.get_script() and n.get_script().resource_path.ends_with("graphics_view.gd"))[0]
	check(view._mist == null and view._wet == null and view._post == null and view._count == null, "Low'da bedelli katman kurulu")
	for place: String in ["kasaba", "MAP_009"]:
		if place != "kasaba":
			main.load_map(place)
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.town._place(main.start_at)
			main.swarm_view.swarm.clear()
			await wait(4)
		for key: String in Graphics.data()["secenek"]:
			if key in ["pencere", "dikey"]:
				continue
			for n: int in Graphics.row(key)["secim"].size():
				Graphics.choose(key, n)
				renew()
				await wait(1)
			Graphics.reset()
			Settings.values["kalite"] = 0.0
		Settings.values["cozunurluk"] = 1.0
		for preset in [3, 1, 2, 0]:
			Graphics.take_preset(preset)
			renew()
			await wait(3)
			var env: Environment = main.get_node("Ortam").environment
			check(env.ssao_enabled == (preset > 0) and env.glow_enabled == (preset > 0), "%s, hazır ayar %d: ortam" % [place, preset])
			check((view._mist != null) == (preset > 1) and (view._wet != null) == (preset > 1), "%s, hazır ayar %d: hacim ve yansıma" % [place, preset])
			check(is_equal_approx(main.get_node("Isik").light_energy, Graphics.moon_share() * float(main.town.current_floor().painted.theme["ay"]["guc"])), "%s, hazır ayar %d: ayın gücü" % [place, preset])
	await _grass()
	await _walk()
	await _page()
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails > 0 else 0)

func _grass() -> void:
	var layers: Node = main.room.painted.layers
	var counts := []
	for n in 5:
		Graphics.choose("ot", n)
		renew()
		counts.append(int(layers._sets["ot"]["var"]))
		await wait(2)
	check(counts[0] == 0 and counts[1] > 0 and counts[1] < counts[2] and counts[2] < counts[3] and counts[3] < counts[4], "ot sıklığı sırayla artmalı: %s" % str(counts))

func _walk() -> void:
	var prints: Node = get_first_node_in_group("olay_sahnesi").sprites.prints
	for n in [1, 2, 3]:
		Graphics.choose("iz", n)
		renew()
		main.town._place(main.start_at)
		await wait(3)
		prints.clear()
		for way: String in ["move_right", "move_left", "move_up", "move_down"]: # Duvara denk gelse de bir yön açıktır.
			Input.action_press(way)
			await wait(45)
			Input.action_release(way)
		check(prints.count() == 0 if n == 1 else prints.count() >= 4, "iz ayarı %d: %d iz" % [n, prints.count()])

func _page() -> void:
	var page: Node = main.menu._graphics
	page.open()
	await wait(3)
	check(paused and main.camera.h_offset < 0.0, "sayfa oyunu durdurmalı, kamerayı kaydırmalı")
	for n in 5:
		page._tab = n
		page._rebuild()
		for key: String in page._keys():
			if not key in ["pencere", "dikey"]:
				page._step(1, key)
				page._step(-1, key)
	Graphics.take_preset(0) # Elle seçilen bırakılır.
	for k in 5:
		page._step_preset(1)
	check(Settings.values["kalite"] == 0.0 and not Graphics.custom(), "hazır ayar beş adımda başa dönmeli: %s" % Settings.values["kalite"])
	page._step_scale(-1)
	check(is_equal_approx(Settings.values["cozunurluk"], 0.9), "çizim ölçeği")
	page.close()
	await wait(20)
	check(not paused and main.camera.h_offset == 0.0, "sayfa kapanınca oyun sürmeli")
