extends RefCounted
## Adressiz Ev iş başında (vitrin.gd): `bash tools/vitrin.sh MAP_031 ek6:<sahne> resim.png 60,120`.
## Sahneler: sokak (ev uyur) | uyanis | hamle:<tür> | evre:<2|3> | carp (çite çarpar) | ol | sandalye. OYUN=1: oyunun kendi kamerası, YON=1: kahraman arkada.

const HOME := Vector3(0, 0, -3.6)

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	main.town._place(Vector3(0.8, 0, 2.6))
	if scene == "sandalye":
		for k in 3:
			swarm.spawn("ENM_045", Vector3(-2.0 + k * 2.0, 0, -1.6), 0.0, 0)
		return
	swarm.spawn("BOS_006", HOME, 0.0, 0)
	swarm.home[0] = HOME
	if not scene in ["sokak", "uyanis"]:
		swarm.mind[0]["kalkti"] = true

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	if scene == "sokak":
		for i: int in swarm.count():
			swarm.awake[i] = 0
			swarm.packs[0]["uyuyan"] = 0
		return
	if n == 6:
		swarm.wake(0)
	if scene == "sandalye":
		if n == 70:
			swarm.hit(0, 1e6)
		return
	if swarm.boss_index() != 0 or scene == "uyanis":
		return
	var m: Dictionary = swarm.mind[0]
	if not m.has("hamle"):
		swarm.pos[0] = HOME if scene != "carp" else Vector3(-6.4, 0, -4.0)
	m["dinlen"] = 99.0
	if n != 14:
		return
	match scene.get_slice(":", 0):
		"hamle", "carp":
			var kind := "hamle" if scene == "carp" else scene.get_slice(":", 1)
			for move: Dictionary in swarm.defs["BOS_006"]["hamleler"]:
				if move["tur"] == kind:
					swarm.Moves.begin(swarm, 0, move, main.player.position if scene != "carp" else Vector3(-10.0, 0, -5.4))
					break
		"evre":
			swarm.phase[0] = int(scene.get_slice(":", 1)) - 1
			swarm.hp[0] = m["tam"] * (0.69 if scene.ends_with("2") else 0.34)
		"ol":
			swarm.hit(0, 1e9)

static func look(main: Node, scene: String) -> void:
	if OS.has_environment("OYUN"):
		return
	var cam: Camera3D = main.camera
	cam.set_process(false)
	var wide := 32.0 if scene.begins_with("evre") else (23.0 if scene != "sandalye" else 13.0)
	var middle := Vector3(0, 0.9, -1.2)
	cam.global_position = middle + Vector3(0, 0.62, 0.78).normalized() * wide
	cam.look_at(middle)
