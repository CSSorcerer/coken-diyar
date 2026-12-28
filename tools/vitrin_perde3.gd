extends RefCounted
## 3. bölüm canavarları ve Ustabaşı iş başında (vitrin.gd): `perde3:<sahne>`; canavar kendi aklıyla oynar, kareler sırayla çekilir.
## Sahneler: vardiya | heykel | yutan | kanarya | vagon | at | sarkit | ol:<ENM kimliği> | usta:<hamle türü> | usta_evre:<2|3> | usta_ol.
## Boss için harita MAP_018 yazılır (taslaktan okunur). Modeli henüz olmayan canavar 2. perdenin gövdesiyle görünür (`stand_in`).

const Act2 := preload("res://tools/vitrin_perde2.gd")
const WHO := {"vardiya": ["ENM_020", 5], "heykel": ["ENM_020", 4], "yutan": ["ENM_021", 2], "kanarya": ["ENM_022", 1], "vagon": ["ENM_023", 1], "at": ["ENM_024", 2], "sarkit": ["ENM_025", 1]}
const BODIES := {"MDL_083": "MDL_073", "MDL_084": "MDL_075", "MDL_085": "MDL_074", "MDL_086": "MDL_077", "MDL_087": "MDL_077", "MDL_088": "MDL_075", "MDL_089": "MDL_079"}

## Yalnız deneme aracı içindir: oyun verisi değişmez, bu oturumun sözlüğü değişir.
static func stand_in(defs: Dictionary) -> void:
	for id: String in defs:
		var model: String = defs[id]["model"]
		if BODIES.has(model) and not ResourceLoader.exists("res://assets/models/%s.glb" % model):
			defs[id]["model"] = BODIES[model]

static func lend(id: String) -> void:
	Act2.lend(id)

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	stand_in(swarm.defs)
	var what := scene.get_slice(":", 0)
	var at: Vector3 = main.room.nearest_safe(main.start_at + Vector3(0, 0, -6))
	if what.begins_with("usta"):
		main.town._place(Vector3(0.6, 0, 4.2))
		swarm.spawn("BOS_003", Vector3(0, 0, -1.6), 0.0, 0)
		return
	main.town._place(at)
	if what == "ol":
		swarm.spawn(scene.get_slice(":", 1), main.room.nearest_safe(at + Vector3(1.6, 0, -1.4)), 0.0)
		return
	for k in int(WHO[what][1]):
		var spot: Vector3 = at + Vector3(cos(k * 1.9), 0, sin(k * 1.9)) * (1.1 if k else 0.0) + Vector3(2.4, 0, -3.0)
		swarm.spawn(WHO[what][0], main.room.nearest_safe(spot) if not main.room.is_walkable(spot) else spot, 0.0, 0)
		swarm.Act2.settle(swarm, swarm.count() - 1)
	if what == "kanarya":
		swarm.spawn("ENM_020", at + Vector3(4.0, 0, -5.0), 0.0, 3)

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	if n == 12:
		main.get_node("Olaylar").sprites.clear()
	if what == "ol":
		if swarm.count() > 0:
			swarm.pos[0] = swarm.home[0]
			swarm.defs["ENM_020"]["yeniden_kalk"]["sans"] = 0.0
		if n == 40:
			swarm.hit(0, 1e6)
	elif n == 6:
		swarm.wake(0)
	if what == "heykel":
		swarm.defs["ENM_020"]["yeniden_kalk"]["sans"] = 1.0
		if n == 40:
			for k in range(swarm.count() - 1, -1, -1):
				swarm.hit(k, 1e6)
		if n == 110:
			swarm.hit(0, 1e6)
	if not what.begins_with("usta") or swarm.boss_index() != 0:
		return
	var m: Dictionary = swarm.mind[0]
	if not m.has("hamle") or m["hamle"]["veri"]["tur"] != "hamle":
		swarm.pos[0] = swarm.home[0]
	if n == 14:
		match what:
			"usta":
				m["dinlen"] = 99.0
				for move: Dictionary in swarm.defs["BOS_003"]["hamleler"]:
					if move["tur"] == scene.get_slice(":", 1):
						swarm.Moves.begin(swarm, 0, move, main.player.position)
			"usta_evre":
				swarm.phase[0] = int(scene.get_slice(":", 1)) - 1
				swarm.hp[0] = m["tam"] * (0.69 if scene.ends_with("2") else 0.39)
			"usta_ol":
				swarm.hit(0, 1e9)

static func look(main: Node, scene: String) -> void:
	Act2.look(main, "ana" if scene.begins_with("usta") else "")
