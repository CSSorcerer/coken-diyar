extends RefCounted
## Son Posta Müdürü iş başında (vitrin.gd): `bash tools/vitrin.sh MAP_021 son:<sahne> resim.png 60,120`.
## Sahneler: bos | hamle:<tür>:<evre> | evre:<2|3|4> | diz | yan | ver | bitti | ekran:<0|1|teslim|iade|secim>:<sayfa>. HUD=1: arayüz görünür; GENIS=1: uzaktan.

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	main.town._place(Vector3(0.6, 0, 4.2))
	if OS.has_environment("HUD") or scene.begins_with("ekran"):
		for layer in main.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = true
	if scene.begins_with("ekran"):
		main.town.near = ""
		return
	if scene != "bos":
		swarm.spawn("BOS_004", Vector3(0, 0, -3.0), 0.0, 0)

static func _stage(main: Node, stage: int, slow := false) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	for n in range(2, stage + 1):
		for change: Dictionary in swarm.defs["BOS_004"]["arena"]:
			if int(change["evre"]) == n:
				swarm.did.emit("arena", swarm.pos[0], change.merged({"id": "BOS_004", "yerler": []}))
				if not slow:
					for k in 220:
						main.traps.land.by["kadran"].tick(0.05)
						main.room.grid.tick(0.05)

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	var cam: Camera3D = main.camera
	if OS.has_environment("GENIS"):
		cam.set_process(false)
		var middle := Vector3(0, 0, -1.5)
		cam.global_position = middle + Vector3(0, 0.72, 0.70).normalized() * float(OS.get_environment("GENIS"))
		cam.look_at(middle)
	if what == "ekran":
		if n == 6:
			var screen: Control = main.road.last_post.screen
			var tale := scene.get_slice(":", 1)
			if tale == "secim":
				screen.choose()
			else:
				screen.tell(2 if tale in ["teslim", "iade"] else int(tale), tale, main.class_id)
			for k in int(scene.get_slice(":", 2)):
				screen._next()
		return
	if swarm.boss_index() != 0:
		return
	var m: Dictionary = swarm.mind[0]
	if n == 6:
		swarm.wake(0)
	if n < 14 or what == "hamle":
		m["dinlen"] = 99.0
	if n == 14:
		match what:
			"hamle":
				var stage := int(scene.get_slice(":", 2))
				_stage(main, stage)
				swarm.phase[0] = stage
				swarm.hp[0] = float(m["tam"]) * [1.0, 0.7, 0.45, 0.2][stage - 1]
				for move: Dictionary in swarm.defs["BOS_004"]["hamleler"]:
					if move["tur"] == scene.get_slice(":", 1) and int(move["evre"]) <= stage and int(move.get("son_evre", 9)) >= stage:
						swarm.Moves.begin(swarm, 0, move, main.player.position)
						break
			"evre":
				_stage(main, int(scene.get_slice(":", 1)) - 1)
				swarm.phase[0] = int(scene.get_slice(":", 1)) - 1
				swarm.hp[0] = float(m["tam"]) * [0.74, 0.49, 0.24][int(scene.get_slice(":", 1)) - 2]
			"diz", "yan", "ver", "bitti":
				_stage(main, 4)
				swarm.phase[0] = 4
				swarm.hit(0, 1e9)
	if n == 215 and what == "yan": # Teslim düğmesi.
		main.town._place(swarm.pos[0] + Vector3(0.4, 0, 1.5))
	if n == 230 and what in ["ver", "bitti"]:
		main.road.last_post.deliver()
	if what == "bitti" and main.road.last_post.screen._panel:
		main.road.last_post.screen._t = 99.0
		main.road.last_post.screen.skip()
