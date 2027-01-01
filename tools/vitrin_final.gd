extends SceneTree
## Final Notice eşyalarının resimleri (GDD 19): `bash tools/vitrin_final.sh <sahne,sahne> <klasör>`.
## Sahne: canta | ihtar | imza | adressiz | kapi | iade | sefer | yer (yerdeki ışık) | el (damga elde).

const POWER := {"ihtar": "ITM_240", "imza": "ITM_241", "adressiz": "ITM_242", "kapi": "ITM_243", "iade": "ITM_244", "sefer": "ITM_245", "el": "ITM_240"}
const AT := {"canta": [40], "ihtar": [50, 165, 192], "imza": [40, 90, 108], "adressiz": [30, 75, 100], "kapi": [60, 100, 142], "iade": [40, 90, 110], "sefer": [372, 800, 1150], "yer": [110], "el": [40]}

var main: Node
var n := 0
var scenes: Array
var scene := ""
var home := Vector3.ZERO

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		scenes = Array(args[0].split(","))
		scene = scenes.pop_front()
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	RenderingServer.render_loop_enabled = (AT[scene] as Array).any(func(k: int) -> bool: return n - 5 <= k and n - 5 >= k - 2)
	if n == 3:
		main.hero.difficulty = "cehennem"
		main.Hero.Difficulty.now = "cehennem"
		main.hero.level = 55
		main.hero.spent["guc"] = 60
		main.load_map(OS.get_environment("HARITA") if OS.has_environment("HARITA") else "MAP_007")
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		main.mouse.process_mode = Node.PROCESS_MODE_DISABLED
		main.road._cues.clear()
	if n == 5:
		_start()
	if n > 5:
		main.road.act_screen.visible = false
		if scene != "canta":
			paused = false
			_step(n - 5)
		if (AT[scene] as Array).has(n - 5):
			var path := "%s/%s_%d.png" % [args[1], scene, AT[scene].find(n - 5) + 1]
			root.get_texture().get_image().save_png(path)
			print("VITRIN %s çizim %d" % [path, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		if n - 5 > AT[scene][-1]:
			quit()
			return true
	return false

func _item(id: String) -> Dictionary:
	return {"item": id, "nadirlik": "benzersiz", "ekler": [], "tanimli": true, "seviye": 55}

func _start() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	swarm.clear()
	main.player.health.setup(9000.0)
	if scene == "canta":
		main.inventory.bag.clear()
		main.inventory.equipped.clear()
		for id: String in ["ITM_240", "ITM_241", "ITM_242", "ITM_243", "ITM_244", "ITM_245"]:
			main.inventory.add(_item(id))
		main.get_node("Ui/Envanter").toggle()
		var tip := OS.get_environment("SECILI") if OS.has_environment("SECILI") else "ITM_241"
		main.get_node("Ui/Envanter").select({"sira": main.inventory.bag.find_custom(func(e: Dictionary) -> bool: return e["esya"]["item"] == tip)})
		return
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	main.town._place(main.room.nearest_safe(main.player.position + Vector3(0, 0, -6)))
	home = main.player.position
	if scene == "yer":
		main.ground_loot.radius = 0.0
		for k in 2:
			main.ground_loot.drop({"tur": "esya", "esya": _item(["ITM_185", "ITM_245"][k])}, home + Vector3(-1.6 + k * 3.4, 0, -1.2))
		return
	main.inventory.equipped[main.inventory.slot_for(_item(POWER[scene]))] = _item(POWER[scene])
	main.inventory.changed.emit()
	main.player.health.setup(9000.0)
	if scene != "el":
		for k in 4:
			swarm.spawn("ENM_001", main.room.nearest_safe(home + Vector3(1.6 + k * 0.9, 0, -1.6 + (k % 2) * 1.5)), 0.0, 3, 0)
			swarm.hp[k] = 4000.0
			swarm.mind[k]["tam"] = 4000.0
			swarm.awake[k] = 1

func _step(k: int) -> void:
	var p: Node3D = main.player
	var swarm: RefCounted = main.swarm_view.swarm
	var powers: RefCounted = main.arsenal_view.get_node("Savas").powers
	if not scene in ["adressiz", "iade"]:
		for i: int in mini(swarm.count(), 4): # Yerlerinde dursunlar: yalnız güç görünsün.
			swarm.pos[i] = swarm.home[i]
	match scene:
		"ihtar":
			p.face(Vector2(1, -0.4))
			main.arsenal_view.mouse_attack = k > 5 and k < 150
			if k > 5 and k % 25 == 0:
				p.health.invulnerable = 1.0
				for i: int in mini(swarm.count(), 3):
					swarm.wound(i, 300.0)
					powers.final.on_blow(i)
		"imza":
			if k in [10, 24, 38]:
				p.health.invulnerable = 0.0
				p.health.damage(2200.0, 0.4)
			else:
				p.health.invulnerable = 1.0
			p.steer = Vector2(-1.0 if k % 40 < 20 else 1.0, 0) if k < 46 else Vector2.ZERO
		"adressiz":
			if k == 14:
				p.face(Vector2(-1, 0.2))
				p.step(0.0, Vector2.ZERO, true)
			if k == 88:
				p.face(Vector2(1, -0.3))
			main.arsenal_view.mouse_attack = k > 88
		"kapi":
			if k in [30, 80, 130]:
				p.cooldown_left = 0.0
				p.face(Vector2(1, -0.35) if k != 80 else Vector2(-1, 0.35))
				p.step(0.0, Vector2.ZERO, true)
		"iade":
			if k == 5:
				powers.final.back = 11
			if k == 12:
				swarm.wound(0, 1e6)
			for i: int in swarm.count():
				swarm.pos[i] = swarm.pos[i].move_toward(swarm.home[i], 1.0)
		"sefer":
			p.face(Vector2(1, -0.4))
			main.arsenal_view.mouse_attack = true
		"yer": pass
	if scene == "el":
		var cam: Camera3D = main.camera
		p.rotation.y = 0.5
		cam.set_process(false)
		cam.global_position = p.position + Vector3(0, 0.62, 0.78).normalized() * 4.4 + Vector3(0, 0.7, -0.6)
		cam.look_at(p.position + Vector3(0, 1.0, -0.6))
