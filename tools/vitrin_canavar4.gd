extends RefCounted
## 4. bölüm canavarları iş başında (vitrin.gd): `perde4:<sahne>`; canavar kendi aklıyla oynar, kareler sırayla çekilir. İlk 12 kare yerleşmedir.
## Sahneler: memur | fener | hamal | kabuk | katip | curuf | bol | tazi | uclu | saniye | savustur | imzasiz | ol:<ENM kimliği>.

const WHO := {"memur": ["ENM_030", 4], "fener": ["ENM_031", 2], "hamal": ["ENM_032", 1], "kabuk": ["ENM_032", 1], "katip": ["ENM_033", 2], "curuf": ["ENM_034", 1], "bol": ["ENM_034", 1],
	"tazi": ["ENM_035", 4], "uclu": ["ENM_035", 1], "saniye": ["ENM_036", 1], "savustur": ["ENM_036", 1], "imzasiz": ["ENM_037", 3]}

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new() # Yolun üçte biri: bölgenin kendi sokağı.
	f.grid = main.room.grid
	f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.room.farthest(main.start_at)))
	var at: Vector3 = main.room.nearest_safe(f.center(f.walk[int(f.walk.size() * 0.3)]))
	main.town._place(at)
	swarm.defs["ENM_031"]["sahte_ganimet"] = 1.0
	var who: Array = [scene.get_slice(":", 1), 1] if what == "ol" else WHO[what]
	for k in int(who[1]):
		var spot: Vector3 = at + Vector3(cos(k * 1.9), 0, sin(k * 1.9)) * (1.2 if k else 0.0) + (Vector3(1.6, 0, -1.4) if what == "ol" else Vector3(2.0, 0, -2.6))
		if what == "curuf":
			spot = at + Vector3(4.6, 0, -3.4)
		if what == "fener":
			spot = at + [Vector3(1.6, 0, -2.0), Vector3(3.6, 0, 0.4)][k]
		swarm.spawn(who[0], main.room.nearest_safe(spot), 0.0, 0, 2 if what in ["uclu", "memur"] and k == 0 else 0)
		swarm.Act2.settle(swarm, swarm.count() - 1)
		if what == "fener":
			swarm.pos[k] = main.room.nearest_safe(spot)
			swarm.home[k] = swarm.pos[k]
			swarm.mind[k]["sahte"] = swarm.pos[k] + Vector3(0.3, 0, 0.9)
	swarm.defs["ENM_036"]["savustur"]["sans"] = 1.0 if what == "savustur" else 0.0

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	if n == 12:
		main.get_node("Olaylar").sprites.clear()
	if swarm.count() == 0:
		return
	var m: Dictionary = swarm.mind[0]
	if what == "ol":
		if n < 40:
			swarm.pos[0] = swarm.home[0]
			m["nesil"] = 1
		elif n == 40:
			swarm.hit(0, 1e6)
		return
	if what == "fener": # Üç saniye sokak, sonra yaklaşılır.
		if n < 60:
			swarm.awake[0] = 0
			swarm.awake[1] = 0
			swarm.defs["ENM_031"]["uyanma_m"] = 0.5
		else:
			swarm.defs["ENM_031"]["uyanma_m"] = 3.4
		return
	if n == 6:
		swarm.wake(0)
		for k: int in swarm.count():
			swarm.mind[k].merge({"damga": 0.1 + k * 0.4, "okur_sn": 0.1 + k * 0.2, "sandik": 0.2, "atil": 0.1 + k * 0.3, "uclu": 0.5}, true)
	if what == "kabuk" and n in [30, 45]:
		swarm.hit(0, float(m["tam"]) * (0.1 if n == 30 else 0.5))
	if what == "bol" and n == 40:
		swarm.hit(0, 1e6)
	if what == "savustur" and n == 30:
		m["hal_sn"] = 0.0
	if what == "savustur" and m.get("hal", "") == "durus" and float(m["hal_sn"]) < 0.5:
		swarm.hit(0, 50.0)
