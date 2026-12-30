extends SceneTree
## Görev nesnelerine ve çıkışa yürünebiliyor mu: her tohumda bütün görevler alınır, kahraman farenin yürüyüşüyle her nesneye ve çıkışa gider (canavarsız).
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --script tools/nesne_dene.gd -- [tohum sayısı] [harita...]`

const REACH := {"topla": 1.35, "etkiles": 1.9, "tasi": 1.9}
var main: Node
var n := 0

func _process(_delta: float) -> bool:
	if main == null:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 1)
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 3:
		return false
	var args := Array(OS.get_cmdline_user_args())
	var seeds := int(args.pop_front()) if not args.is_empty() else 5
	var total := 0
	var bad := 0
	for map: String in args if not args.is_empty() else ["MAP_009", "MAP_001", "MAP_012", "MAP_002", "MAP_013", "MAP_003", "MAP_017", "MAP_004", "MAP_006", "MAP_005"]:
		for k in seeds:
			var out := _try(map)
			total += out[0]
			bad += out[1]
	print("NESNE: %d yol, %d varılamayan" % [total, bad])
	quit(1 if bad else 0)
	return true

func _try(map: String) -> Array:
	main.town.return_at = Vector3.INF
	main.load_map(map)
	main.town._set_zone(false)
	main.swarm_view.swarm.clear()
	main.quests.place = map
	main.quests.state.clear()
	var things: Node = main.get_node("Emanetler")
	things.clear()
	for child: Node in things.get_children():
		child.free()
	for id: String in main.quests.defs:
		if main.quests.maps_of(id).has(map) and main.quests.defs[id].has("nesne") and not main.quests.defs[id].has("dusurur"):
			main.quests.accept(id)
	var wanted: Dictionary = main.quests.wanted(map)
	things._sync()
	var total := 0
	var bad := 0
	for id: String in wanted:
		var got: int = things.things.filter(func(t: Dictionary) -> bool: return t["id"] == id).size()
		if got < int(wanted[id]):
			bad += 1
			print("  %s #%d %s: %d nesneden %d kondu" % [map, main.map_seed, id, wanted[id], got])
	var goals: Array = things.things.map(func(t: Dictionary) -> Array: return [t["id"], t["at"], REACH[main.quests.kind(t["id"])]])
	if main.exit_at != Vector3.INF:
		goals.append(["çıkış", main.exit_at, 1.9])
	main.town._place(main.start_at)
	for goal: Array in goals:
		total += 1
		var left := _walk(goal[1], goal[2])
		if left > goal[2]:
			bad += 1
			var solids: RefCounted = main.room.solids
			print("  %s #%d %s: %s uzakta %.2f (kahraman %s) süs %s" % [map, main.map_seed, goal[0], goal[1], left, main.player.position, str(solids.hit(goal[1], 0.4).get("prop", {}).get("tur", "yok"))])
			main.town._place(main.room.nearest_safe(goal[1]))
	return [total, bad]

func _walk(to: Vector3, near: float) -> float:
	var p: Node3D = main.player
	main.mouse.goal = to
	main.mouse._held = true
	main.mouse._path_wait = 0.0
	for k in 60 * 80:
		var gap := Vector2(p.position.x - to.x, p.position.z - to.z).length()
		if gap <= near - 0.05:
			return gap
		p.steer = Vector2.ZERO
		main.mouse._walk(1.0 / 60.0, 0.05)
		p.step(1.0 / 60.0, p.steer, false)
	return Vector2(p.position.x - to.x, p.position.z - to.z).length()
