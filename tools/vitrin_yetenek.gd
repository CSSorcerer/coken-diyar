extends SceneTree
## Yetenek, yeni canavar ve tuzak resimleri: `tools/vitrin_yetenek.sh <harita> <sahne> <resim> <kareler>`.
## Sahne: yetenek:<SKL kimliği>[:seviye] | canavar:<ENM kimliği>[:rütbe] | sira | tuzak:<TRP kimliği> | ekran:<SKL kimliği> | yakin (öne `yakin+` eklenir; ONDEN=1 ile kahramanın yüzünden).

var main: Node
var n := 0
var done := 0

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var near := args[1].begins_with("yakin+")
	var scene := args[1].trim_prefix("yakin+")
	var what := scene.get_slice(":", 0)
	var id := scene.get_slice(":", 1)
	var level := int(scene.get_slice(":", 2)) if scene.get_slice_count(":") > 2 else 0
	var shots := args[3].split(",")
	var next := int(shots[done])
	RenderingServer.render_loop_enabled = n >= next - 2
	var swarm: RefCounted = main.swarm_view.swarm
	var hero: Node3D = main.player
	if n == 3:
		main.load_map(args[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		hero.health.setup(100000.0)
		hero.health.setup_mana(9999.0, 0.0)
		swarm.clear()
		if what != "ekran":
			for layer in main.find_children("*", "CanvasLayer", true, false):
				(layer as CanvasLayer).visible = false
		if what == "yetenek":
			main.skill_view.book.raise(id, maxi(level, 1))
			main.skill_view.book.slots[0] = id
			for k in 9:
				var at: Vector3 = main.room.nearest_safe(hero.position + Vector3(0, 0, -4.6) + Vector3(1.5, 0, 0).rotated(Vector3.UP, k * 0.7) * (0.5 + k * 0.22))
				swarm.spawn(["ENM_001", "ENM_004", "ENM_001"][k % 3], at, 0.0)
				swarm.phase[k] = 2 if k % 3 == 1 else 0
				swarm.hp[k] = 400.0
			main.skill_view.book.aim = hero.position + Vector3(0, 0, -4.6)
			hero.face(Vector2(0, -1))
		elif what == "canavar":
			for k in 1 if near else 3:
				swarm.spawn(id, main.room.nearest_safe(hero.position + Vector3(k * 2.0 - 1.0, 0, -2.6 - k)), 0.0, 0, level if k == 0 else 0)
				if id == "ENM_004":
					swarm.Mind.pack_of(swarm, 0)
					load("res://game/scripts/enemies/act1.gd").bury(swarm, k)
					swarm.pos[k] = main.room.nearest_safe(hero.position + Vector3(k * 2.0 - 1.0, 0, -2.6 - k))
				swarm.awake[k] = 1
		elif what == "sira":
			for k in 3:
				swarm.spawn("ENM_00%d" % (4 + k), hero.position + Vector3(k * 2.1 - 2.1, 0, -1.7), 0.0)
				swarm.phase[k] = 2
		elif what == "tuzak":
			main.traps.build([], [], 1)
			main.traps.add(id, main.room.tile_at(hero.position + Vector3(2.4, 0, -2.0)), false, 0.0)
			main.traps.list[0]["time"] = 3.2
	if n < 4:
		return false
	hero.health.invulnerable = 0.0
	hero.visible = true
	if what != "ekran": # Perde açılış yazısı oyunu durdurmasın.
		main.road._cues.clear()
		main.road.act_screen.visible = false
		paused = false
	if what == "yetenek":
		for i in swarm.count():
			swarm.timer[i] = 5.0
			if (swarm.fx[i] as Dictionary).is_empty():
				swarm.pos[i] = swarm.home[i]
		if n == 30:
			main.skill_view.use(0)
	if what == "sira":
		for i in swarm.count():
			swarm.pos[i] = swarm.home[i]
			swarm.timer[i] = 5.0
	if what == "tuzak" and id == "TRP_004" and n == 40:
		swarm.spawn("ENM_001", main.traps.list[0]["node"].position, 0.0)
	if what == "ekran" and n == 6:
		main.hero.level = 20
		main.hero.skill_points = 9
		for k: String in ["SKL_019", "SKL_030", "SKL_032", id]:
			main.skill_view.book.raise(k, 3)
		main.skill_view.book.slots[0] = "SKL_030"
		main.get_node("Ui/Agac").toggle()
		main.get_node("Ui/Agac").select(id)
	if near:
		var cam: Camera3D = main.camera
		cam.set_process(false)
		var front := OS.get_environment("ONDEN") != "" # Kahramanın yüzünden bakar.
		cam.global_position = hero.position + (Vector3(3.6, 4.2, -5.4) if front else Vector3(0, 5.2, 4.6))
		cam.look_at(hero.position + (Vector3(0, 0.8, -0.8) if front else Vector3(0, 0.6, -1.8)))
	if n < next:
		return false
	done += 1
	var path := args[2] if shots.size() == 1 else args[2].replace(".png", "_%d.png" % done)
	root.get_texture().get_image().save_png(path)
	print("VITRIN " + path)
	if done < shots.size():
		return false
	quit()
	return true
