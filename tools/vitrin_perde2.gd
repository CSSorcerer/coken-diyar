extends RefCounted
## 2. bölüm canavarları ve Parşömen Ana iş başında (vitrin.gd): `perde2:<sahne>`; canavar kendi aklıyla oynar, kareler sırayla çekilir.
## Sahneler: sapkacik | can | kokayak | guvercin | kutuk | ses | bulut | ol:<ENM kimliği> | ana:<hamle türü> | ana_evre:<2|3> | ana_ol. Boss için harita MAP_014 yazılır (taslaktan okunur).

const WHO := {"sapkacik": ["ENM_010", 6], "can": ["ENM_011", 1], "kokayak": ["ENM_012", 2], "guvercin": ["ENM_013", 3], "kutuk": ["ENM_014", 1], "ses": ["ENM_015", 1], "bulut": ["ENM_010", 3]}

## Açılmamış arena: taslak haritayı bu oturumun verisine katar.
static func lend(id: String) -> void:
	var db: Node = Engine.get_main_loop().root.get_node("Db")
	if db.has_id(id) or not FileAccess.file_exists("res://data_taslak/maps/%s.json" % id):
		return
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/maps/%s.json" % id))
	if not JSON.parse_string(FileAccess.get_file_as_string("res://data/gorunum.json")).has(map["gorunum"]):
		map["gorunum"] = "spor_patikasi"
	db._items[id] = map

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	var at: Vector3 = main.room.nearest_safe(main.start_at + Vector3(0, 0, -6))
	if what.begins_with("ana"):
		main.town._place(Vector3(0.6, 0, 4.2))
		swarm.spawn("BOS_002", Vector3(0, 0, -1.6), 0.0, 0)
		return
	main.town._place(at)
	if what == "ol":
		swarm.spawn(scene.get_slice(":", 1), main.room.nearest_safe(at + Vector3(1.6, 0, -1.4)), 0.0)
		return
	for k in int(WHO[what][1]):
		var spot: Vector3 = at + Vector3(cos(k * 1.9), 0, sin(k * 1.9)) * (0.9 if k else 0.0) + Vector3(2.4, 0, -3.0)
		swarm.spawn(WHO[what][0], main.room.nearest_safe(spot) if not main.room.is_walkable(spot) else spot, 0.0, 0)
		swarm.Act2.settle(swarm, swarm.count() - 1)
	if what == "can":
		for k in 3:
			swarm.spawn("ENM_010", at + Vector3(1.0 + k, 0, -1.8), 0.0, 0)
			swarm.hp[swarm.count() - 1] *= 0.4
	if what == "bulut":
		swarm.Clouds.add(swarm, at + Vector3(2.4, 0, -2.6), 2.2, 20.0, {"etki": {"zehir": [3.0, 2.0]}})
		swarm.Clouds.add(swarm, at + Vector3(-1.6, 0, -3.4), 2.2, 20.0, {"sifa": 0.1})

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var what := scene.get_slice(":", 0)
	if n == 12:
		main.get_node("Olaylar").sprites.clear()
	if what == "ol":
		if swarm.count() > 0:
			swarm.pos[0] = swarm.home[0]
		if n == 40:
			swarm.hit(0, 1e6)
	elif what == "bulut" and n == 60:
		swarm.Clouds.ignite(swarm, main.player.position + Vector3(2.4, 0, -2.6), 0.0)
	elif n == 6:
		swarm.wake(0)
	if not what.begins_with("ana") or swarm.boss_index() != 0:
		return
	swarm.pos[0] = swarm.home[0]
	var m: Dictionary = swarm.mind[0]
	if n == 14:
		match what:
			"ana":
				m["dinlen"] = 99.0
				for move: Dictionary in swarm.defs["BOS_002"]["hamleler"]:
					if move["tur"] == scene.get_slice(":", 1):
						swarm.Moves.begin(swarm, 0, move, main.player.position)
			"ana_evre":
				swarm.phase[0] = int(scene.get_slice(":", 1)) - 1
				swarm.hp[0] = m["tam"] * (0.69 if scene.ends_with("2") else 0.39)
			"ana_ol":
				swarm.hit(0, 1e9)

static func look(main: Node, scene: String) -> void:
	var cam: Camera3D = main.camera
	cam.set_process(false)
	var boss := scene.begins_with("ana")
	var middle: Vector3 = Vector3(0, 0.6, 0.4) if boss else main.player.position + Vector3(1.1, 0.4, -1.4)
	cam.global_position = middle + Vector3(0, 0.62, 0.78).normalized() * (15.0 if boss else 9.0)
	cam.look_at(middle)
