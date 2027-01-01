extends SceneTree
## 3. ve 4. perdenin küçük hikâyelerinin resimleri (tales_mine, tales_vein, tales_wave, tales_desk): bash tools/vitrin_hikaye3.sh kartopu,lamba /tmp/x
## Sahneler: SHOTS'takiler. Her biri önce olduğu gibi, sonra dokunulduktan sonra çekilir: <ad>_1.png, <ad>_2.png... OYUN=1: yakın bakış yerine oyunun kendi kamerası.

const SHOTS := {"kartopu": ["MAP_016", [30, 58, 130]], "eller": ["MAP_016", [30, 90, 230]], "lamba": ["MAP_003", [30, 90, 640]], "kafes": ["MAP_003", [30, 60, 190]],
	"vagon": ["MAP_003", [30, 72, 150]], "safak": ["MAP_017", [30, 62, 200]], "sofra": ["MAP_017", [30, 150, 460]], "dalga": ["MAP_004", [30, 100, 330]], "kurek": ["MAP_006", [30, 82, 290]], "zarf": ["MAP_021", [30, 62, 400]]}

var main: Node
var out := ""
var at := Vector3.ZERO

func _initialize() -> void:
	_run()

func wait(count: int) -> void:
	for n in count:
		await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[1]
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	await process_frame
	seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 3)
	RenderingServer.render_loop_enabled = false
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await wait(4)
	main.player.health.setup(1e7)
	for what: String in args[0].split(","):
		await _shoot(what)
	quit()

func _shoot(what: String) -> void:
	main.quests.state.clear()
	main.load_map(SHOTS[what][0])
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.swarm_view.swarm.clear()
	if what == "sofra":
		main.quests.accept("QST_018")
	await wait(3)
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	var go := Callable()
	var stand := Vector3(1.6, 0, 1.0)
	var land: Node3D = main.traps.land
	match what:
		"kartopu":
			at = tale.balls[0]["at"] * Vector3(1, 0, 1)
			stand = Vector3(1.5, 0, 1.2)
			go = func() -> void: tale._drop(tale.balls[0])
		"eller":
			at = tale.hands[0]["at"]
			stand = Vector3(1.6, 0, 1.5)
			go = func() -> void:
				tale._knock(tale.hands[0])
				await wait(60)
				tale._knock(tale.hands[0])
		"lamba":
			at = tale.lamps[0]["sus"]["at"]
			go = func() -> void: tale._release(tale.lamps[0])
		"kafes":
			at = tale.cages[0]["at"] * Vector3(1, 0, 1)
			stand = Vector3(2.0, 0, 1.0)
			go = func() -> void:
				await wait(40)
				tale._break(tale.cages[0])
		"vagon":
			at = tale.carts[0]["sus"]["at"]
			stand = Vector3(-1.8, 0, 1.6)
			go = func() -> void: tale._tip(tale.carts[0])
		"safak":
			at = tale.dawn["at"]
			go = func() -> void: tale._rise(1.0)
		"sofra":
			at = tale.table["at"]
			stand = Vector3(2.4, 0, 1.3)
			go = func() -> void: main.get_node("Emanetler").use()
		"dalga":
			at = tale.wave.waves[0]["sus"]["at"]
			stand = Vector3(-1.6, 0, 2.6)
			go = func() -> void:
				tale.wave.blow(at, 1.0)
				await wait(130)
				tale.wave.blow(at, 1.0)
		"kurek":
			at = tale.shovels.pair["at"] + Vector3(0, 0, 2.6)
			stand = Vector3(1.9, 0, -0.4)
			go = func() -> void: tale.shovels.take()
		"zarf":
			at = Vector3(0, 0, -10.1)
			stand = Vector3(1.6, 0, 2.0)
			go = func() -> void:
				land.blow(at, 3.0)
				await wait(120)
				for node: Node in main.find_children("*", "", true, false):
					if node.get_script() and node.get_script().resource_path.ends_with("last_post.gd"):
						node.state = node.OVER
	var spot: Vector3 = main.room.nearest_safe(at + stand)
	if what == "sofra":
		spot = at + Vector3(0.9, 0, 1.4)
	main.town._place(spot)
	await wait(12)
	main.get_node("Olaylar").sprites.clear()
	main.get_node("Ui").visible = false
	if not OS.has_environment("OYUN"):
		var cam: Camera3D = main.camera
		cam.set_process(false)
		var high := 1.6 if what in ["lamba", "sofra", "dalga", "kafes"] else 0.6
		cam.global_position = at + Vector3(0.12, 0.72, 0.72).normalized() * (8.2 if what in ["dalga", "sofra", "lamba"] else 5.6) + Vector3(0, high, 0)
		cam.look_at(at + Vector3(0, high, 0))
	else:
		main.camera.set_process(true)
	var n := 0
	for k: int in SHOTS[what][1]:
		RenderingServer.render_loop_enabled = false # Aradaki kareler çizilmez: yazılımla çizen makinede dakikalar sürer.
		await wait(k - n - 3)
		RenderingServer.render_loop_enabled = true
		await wait(3)
		n = k
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%d.png" % [out, what, SHOTS[what][1].find(k) + 1])
		if k == 30:
			go.call()
	print("VITRIN ", what, " ", at)
