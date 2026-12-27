extends RefCounted
## T-F09 ve T-F10 sınamaları: çarpma, ölüm, kayıt, görev, eşya, savaş. `t`: tests/run.gd (check ve kurucular).

var t: Object

func test_carpma_yolu_kapatmaz() -> void:
	var db: Node = t._db()
	var finder: GDScript = load("res://game/scripts/map/path_finder.gd")
	for id: String in ["MAP_001", "MAP_007", "MAP_009"]:
		for s in 6:
			var a: Dictionary = t._furnished(db, id, s)
			var room: Node3D = a["room"]
			room.build(a["rows"], t._karo_cfg(), 0.0, 1, db.get_data(id)["gorunum"])
			room.painted.furnish(a["sus"])
			var bad := 0
			for tile: int in room.grid.state.size():
				if room.solids._floor(tile) and not room.solids.passable(tile):
					bad += 1
			t.check(bad == 0, "%s tohum %d: %d karo kapandı" % [id, s, bad])
			t.check(room.solids.count() > 10, "%s tohum %d: çarpan süs yok" % [id, s])
			# Fareyle yürüyen kahraman girişten çıkışa takılmadan varır.
			var p: Node = t._player()
			p.half_extent = 100.0
			p.half_depth = 100.0
			p.ground = room
			p.is_blocked = room.is_blocked
			p.solids = room.solids
			p.position = room.tile_center(a["start"])
			var goal: Vector3 = room.tile_center(a["exit"])
			var deepest := 0.0
			var frames := 0
			while p.position.distance_to(goal) > 0.4 and frames < 60 * 90:
				frames += 1
				var next: Vector3 = finder.next_point(room, p.position, goal)
				var way := Vector2(next.x - p.position.x, next.z - p.position.z)
				p.step(1.0 / 60.0, way.normalized() if way.length() > 0.05 else Vector2.ZERO, false)
				var inside: Dictionary = room.solids.hit(p.position, -0.12)
				if not inside.is_empty():
					deepest += 1.0
			t.check(p.position.distance_to(goal) <= 0.4, "%s tohum %d: çıkışa varamadı (%s, hedef %s)" % [id, s, p.position, goal])
			t.check(p.health.hp == p.health.max_hp, "%s tohum %d: süs boşluğa itti" % [id, s])
			t.check(deepest < 4, "%s tohum %d: süsün içinden geçti (%d kare)" % [id, s, deepest])
			p.free()
			room.free()
	db.free()
