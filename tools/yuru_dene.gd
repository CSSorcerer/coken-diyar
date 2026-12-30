extends SceneTree
## Fareyle yürüyüş sınaması: her haritada rastgele iki nokta arası yürünür; 6 sn'de 1 m gidemeyen yazılır.
## `godot --headless --script tools/yuru_dene.gd -- [tohum sayısı] [harita...]`
const TRIPS := 14
const Path := preload("res://game/scripts/map/path_finder.gd")
const Builder := preload("res://game/scripts/map/map_builder.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Acts := preload("res://game/scripts/core/acts.gd")

func _init() -> void:
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db.reload()
	var args := Array(OS.get_cmdline_user_args())
	var seeds := int(args.pop_front()) if not args.is_empty() else 3
	for id: String in args if not args.is_empty() else db.all("MAP_").keys():
		var stuck: Array[String] = []
		for s in seeds:
			stuck.append_array(walk(db, root, id, s))
		print("YÜRÜ %s: %d yolda %d takılma\n%s" % [id, seeds * TRIPS, stuck.size(), "\n".join(stuck.slice(0, 5))])
	db.free()
	quit()

## Bir tohumda TRIPS yol yürür; takılmaları yazı olarak döndürür.
static func walk(db: Node, root: Node, id: String, s: int) -> Array[String]:
	var out: Array[String] = []
	var karo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"]
	var map: Dictionary = db.get_data(id)
	var rows: Array = map.get("izgara", [])
	if rows.is_empty():
		var rooms := {}
		for r: String in map["odalar"]:
			rooms[r] = db.get_data(r)["izgara"]
		rows = Builder.build(map, rooms, s + 1)
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	root.add_child(room)
	room.build(rows, karo, 0.0, s + 2, map["gorunum"])
	var start: Vector3 = room.nearest_safe(Vector3.ZERO)
	room.painted.furnish(Furnisher.run(rows, room.grid, room.tile_size, Acts.style(room.painted.theme), s + 3, room.tile_at(start), -1))
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data("CHR_001"), 400.0)
	p.ground = room
	p.is_blocked = room.is_blocked
	p.solids = room.solids
	p.half_extent = room.grid.width * room.tile_size * 0.5 - 0.4
	p.half_depth = room.grid.height * room.tile_size * 0.5 - 0.4
	p.position = start
	p.last_solid = start
	var open := {room.tile_at(start): true}
	var list: Array = open.keys()
	while not list.is_empty():
		for near: int in room.grid.neighbors(list.pop_back()):
			if not open.has(near) and room.is_walkable(room.tile_center(near)):
				open[near] = true
				list.append(near)
	var rng := RandomNumberGenerator.new()
	rng.seed = s * 7 + 1
	for trip in TRIPS:
		var goal: Vector3 = room.tile_center(open.keys()[rng.randi() % open.size()]) + Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))
		if trip % 3 == 2: # Yarı yolda savrulma: durak geride kalır.
			p.position = room.nearest_safe(p.position + Vector3(rng.randf_range(-5, 5), 0, rng.randf_range(-5, 5)))
		var mark: Vector3 = p.position
		var next := Vector3.ZERO
		var end: Vector3 = room.solids.rest(goal, p.position)
		for k in 60 * 60:
			if k % 6 == 0:
				next = Path.next_point(room, p.position, goal)
			var to := next - p.position
			to.y = 0.0
			if Vector2(end.x - p.position.x, end.z - p.position.z).length() < 1.0:
				break
			p.step(1.0 / 60.0, Vector2(to.x, to.z).normalized() if to.length() > 0.12 else Vector2.ZERO, false)
			if k % 240 == 239:
				if p.position.distance_to(mark) < 1.0 and p.position.distance_to(goal) > 2.5: # Taşın içindeki hedefin dibinde durmak takılma değildir.
					out.append("  %s tohum %d: %s -> %s sonraki %s" % [id, s, p.position, goal, next])
					p.position = room.nearest_safe(goal)
					break
				mark = p.position
	p.free()
	room.free()
	return out
