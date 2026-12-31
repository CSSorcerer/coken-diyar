extends RefCounted
## Ek bosslar iş başında (vitrin.gd): `bash tools/vitrin.sh MAP_030 ek5:<sahne> resim.png 60,120`. Sahneler: bos | dur | hamle:<sıra>:<evre>
## (data/bosses `hamleler` sırası) | evre:<2|3> | bant | sikis | olum | uyan. HUD=1: arayüz görünür; GENIS=<m>: uzaktan.

const Engine_ := preload("res://game/scripts/enemies/sorting_engine.gd")

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	main.town._place(Vector3(0.6, 0, 4.6))
	if OS.has_environment("HUD"):
		for layer in main.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = true
	if scene != "bos":
		swarm.spawn(Engine_.ID, Vector3(0, 0, -3.4), 0.0, 0)
		main.traps.land.tick(0.01)

static func _stage(main: Node, stage: int, slow := false) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	for n in range(2, stage + 1):
		for change: Dictionary in swarm.defs[Engine_.ID]["arena"]:
			if int(change["evre"]) == n:
				swarm.did.emit("arena", swarm.pos[0], change.merged({"id": Engine_.ID, "yerler": []}))
				for k in 0 if slow else 90:
					main.traps.land.by["tasnif"].tick(0.05)
					main.room.grid.tick(0.05)

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var cam: Camera3D = main.camera
	if OS.has_environment("GENIS"):
		cam.set_process(false)
		var middle := Vector3(0, 0, -1.0) if float(OS.get_environment("GENIS")) > 14.0 else Vector3(0, 1.4, -3.0)
		cam.global_position = middle + Vector3(0, 0.72, 0.70).normalized() * float(OS.get_environment("GENIS"))
		cam.look_at(middle)
	if swarm.boss_index() != 0:
		return
	var m: Dictionary = swarm.mind[0]
	if n == 6:
		swarm.wake(0)
	if n == 8 and scene != "uyan":
		m["uyanis"] = 0.001
	if n < 14 or scene.get_slice(":", 0) in ["hamle", "dur", "bant", "sikis"]:
		m["dinlen"] = 99.0
	if n != 14:
		return
	match scene.get_slice(":", 0):
		"hamle":
			_at(main, int(scene.get_slice(":", 2)))
			swarm.Moves.begin(swarm, 0, swarm.defs[Engine_.ID]["hamleler"][int(scene.get_slice(":", 1))], main.player.position)
		"evre":
			_at(main, int(scene.get_slice(":", 1)) - 1)
			swarm.hp[0] = float(m["tam"]) * [0.69, 0.34][int(scene.get_slice(":", 1)) - 2]
		"bant":
			_at(main, 2)
			Engine_.book(swarm)["bant"] = {"bek": 0.05, "sol": 60.0, "yon": 1.0, "hiz": 2.0}
		"sikis":
			_at(main, 2)
			Engine_._jam(swarm, 0)
		"olum":
			_at(main, 3)
			swarm.hit(0, 1e9)

static func _at(main: Node, stage: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	_stage(main, stage)
	swarm.phase[0] = stage
	swarm.hp[0] = float(swarm.mind[0]["tam"]) * [1.0, 0.6, 0.3][stage - 1]
