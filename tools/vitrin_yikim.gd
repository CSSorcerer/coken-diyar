extends RefCounted
## Yıkım sahneleri (vitrin.gd): 30. karede olay başlar, oyun kamerasıyla çekilir.

const START := 30

static func ruin(main: Node) -> Node3D:
	return main.traps.get_children().filter(func(c: Node) -> bool: return c.has_method("tile_crack"))[0]

## Türün, önü açık ilk örneği.
static func _find(main: Node, kind: String) -> Dictionary:
	var w := ruin(main)
	for cell: Vector2i in w.room.painted.props:
		for prop: Dictionary in w.room.painted.props[cell]:
			if prop["tur"] == kind and w.inside(prop["at"]) and w.standing(prop["at"] + Vector3(0, 0, 2)) and w.standing(prop["at"] + Vector3(2, 0, 0)) and w.standing(prop["at"] + Vector3(2, 0, 2)) and w.standing(prop["at"] + Vector3(4, 0, 0)):
				return prop
	push_error("sahnede yok: " + kind)
	return {}

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	match scene:
		"tavan", "karo":
			main.town._place(main.room.nearest_safe(main.start_at + Vector3(0, 0, -9)))
			swarm.spawn("ENM_001", main.player.position + Vector3(2.6, 0, -1.0), 0.0)
		"tuzak":
			for trap: Dictionary in main.traps.list:
				if trap["id"] == "TRP_001":
					main.town._place(trap["node"].position + Vector3(0, 0, 0.6))
					break
		"boss", "boss3":
			main.town._place(Vector3(0, 0, 3))
			swarm.spawn("BOS_001", Vector3(0, 0, -1.5), 0.0)
		_:
			main.town._place(_find(main, scene)["at"] + Vector3(1.6, 0, 1.9))

static func step(main: Node, scene: String, n: int) -> void:
	var w := ruin(main)
	var at: Vector3 = main.player.position
	var swarm: RefCounted = main.swarm_view.swarm
	if scene.begins_with("boss") and n == START:
		swarm.hp[0] = 1800.0 * swarm.power * (0.6 if scene == "boss" else 0.3)
	if n != START:
		return
	match scene:
		"tavan":
			for off: Vector3 in [Vector3(-2.2, 0, -1.6), Vector3(2.6, 0, -1.4), Vector3(0.2, 0, 0.3)]:
				print("DUSEN ", w.fallers.drop(at + off))
		"karo":
			main.room.interval = 5.0
			main.room.crack(at + Vector3(2, 0, -2), 3.0)
			main.room.crack(at + Vector3(-2, 0, -2), 3.0)
		"tuzak", "boss", "boss3":
			pass
		_:
			var prop := _find(main, scene)
			w.breakables.hit(prop, 999.0, Vector3(1, 0, 0.12).normalized())
