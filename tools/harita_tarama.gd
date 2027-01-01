extends SceneTree
## Çok tohumlu harita taraması. -- <tohum sayısı> <ilk> <harita...>
const PF := preload("res://game/scripts/map/path_finder.gd")
const QM := {"MAP_009": ["QST_005", "QST_007"], "MAP_001": ["QST_006", "QST_025"], "MAP_012": ["QST_010"], "MAP_002": ["QST_011", "QST_025"], "MAP_013": ["QST_013"]}
var main: Node
var n := 0
var bad := {}
var tot := {}
func say(w: String, d: String) -> void:
	var k: String = main.map_id + " " + w
	bad[k] = bad.get(k, 0) + 1
	if bad[k] <= 3: print("SORUN %s #%d %s" % [k, main.map_seed, d])
func add(k: String, v: float) -> void:
	k = main.map_id + " " + k
	tot[k] = tot.get(k, 0.0) + v
func flood(start: Vector3) -> Dictionary:
	var room: Node3D = main.room
	var G := 0.4
	var s := Vector2i(roundi(start.x / G), roundi(start.z / G))
	var seen := {s: true}
	var st: Array = [s]
	while not st.is_empty():
		var c: Vector2i = st.pop_back()
		for d: Vector2i in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var q := c + d
			if seen.has(q): continue
			var p := Vector3(q.x * G, 0, q.y * G)
			if room.is_walkable(p) and not room.is_blocked(p) and room.solids.hit(p, -0.015).is_empty():
				seen[q] = true
				st.append(q)
	return seen
func near(seen: Dictionary, at: Vector3, r: float) -> bool:
	var G := 0.4
	var k := ceili(r / G)
	var c: Vector2i = Vector2i(roundi(at.x / G), roundi(at.z / G))
	for x in range(-k, k + 1):
		for y in range(-k, k + 1):
			var q := c + Vector2i(x, y)
			if seen.has(q) and Vector2(q.x * G - at.x, q.y * G - at.z).length() <= r: return true
	return false
func open(id: String) -> void:
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
func one(id: String) -> void:
	main.quests.state.clear()
	open(id)
	var em: Node = main.get_node("Emanetler")
	for q: String in QM.get(id, []): main.quests.accept(q)
	em._process(0.01)
	main.traps.land.tick(0.01)
	em._process(0.01)
	var room: Node3D = main.room
	if not room.grid.is_connected_without([] as Array[int]): say("zemin parcali", "")
	var seen := flood(main.start_at)
	if not room.is_walkable(main.start_at) or not room.solids.hit(main.start_at).is_empty(): say("baslangic kapali", str(main.start_at))
	if main.exit_at != Vector3.INF:
		if not near(seen, main.exit_at, 1.9): say("cikis ulasilmaz", str(main.exit_at))
		add("cikis mesafe", main.exit_at.distance_to(main.start_at))
	for q: String in QM.get(id, []):
		var things: Array = em.things.filter(func(t: Dictionary) -> bool: return t["id"] == q)
		var want: int = main.quests.wanted(id)[q]
		if things.size() != want: say("nesne eksik " + q, "%d/%d" % [things.size(), want])
		for t: Dictionary in things:
			add("nesne " + q, 1)
			if not near(seen, t["at"], 1.9 if t["kullan"] else 1.35): say("nesne ulasilmaz " + q, str(t["at"]))
			for tr: Dictionary in main.traps.list:
				if room.tile_at(tr["node"].position) == room.tile_at(t["at"]): say("nesne tuzak ustunde " + q, "%s %s" % [tr["id"], t["at"]])
			for o: Dictionary in em.things:
				if not is_same(o, t) and o["at"].distance_to(t["at"]) < 3.0: say("nesneler dip dibe", "%s %s" % [q, o["id"]])
			main.player.position = t["at"]
			main.traps.land.tick(0.001)
			if t["kullan"]:
				em._process(0.0)
				main.town._process(0.0)
				if main.town.near != "nesne": say("nesne dugmesi cikmiyor " + q, "%s yerine %s" % [t["at"], main.town.near])
			main.player.position = main.start_at
	var tales: RefCounted = main.traps.land.by.get("hikaye")
	if tales:
		for sp: Dictionary in tales.spots:
			add("hikaye " + sp["ad"], 1)
			if not near(seen, sp["at"], 1.7): say("hikaye ulasilmaz " + sp["ad"], str(sp["at"]))
			if sp["at"].distance_to(main.start_at) < 1.6: say("hikaye geciti orter " + sp["ad"], "")
	var s: RefCounted = main.swarm_view.swarm
	add("canavar", s.count())
	for i: int in s.count():
		add("tur " + s.kind[i], 1)
		if s.champion[i]: add("sampiyon%d" % s.champion[i], 1)
		if not room.is_walkable(s.pos[i]) or room.is_blocked(s.pos[i]): say("canavar zeminde degil", "%s %s" % [s.kind[i], s.pos[i]])
		elif not room.solids.hit(s.pos[i], -0.25).is_empty(): say("canavar sus icinde", "%s %s" % [s.kind[i], s.pos[i]])
		if not near(seen, s.pos[i], 2.0): say("canavar ulasilmaz", "%s %s" % [s.kind[i], s.pos[i]])
		if s.pos[i].distance_to(main.start_at) < 7.0 and not s.kind[i].begins_with("BOS"): say("canavar giris dibinde", "%s %.1f m" % [s.kind[i], s.pos[i].distance_to(main.start_at)])
	for tr: Dictionary in main.traps.list:
		add("tuzak " + tr["id"], 1)
		var at: Vector3 = tr["node"].position
		if at.distance_to(main.start_at) < 2.1: say("tuzak giris dibinde", "%s %.1f" % [tr["id"], at.distance_to(main.start_at)])
		if main.exit_at != Vector3.INF and at.distance_to(main.exit_at) < 2.1: say("tuzak cikis dibinde", "%s %.1f" % [tr["id"], at.distance_to(main.exit_at)])
	# cokme: 90 sn, kahraman gezerken
	if room.interval > 0.0:
		var keys := seen.keys()
		for k in 900:
			if k % 30 == 0:
				var c: Vector2i = keys[randi() % keys.size()]
				main.player.position = Vector3(c.x * 0.4, 0, c.y * 0.4)
			room._process(0.1)
			if k % 100 == 99:
				if not room.grid.is_connected_without([] as Array[int]): say("cokme zemini boldu", str(k))
				var f := flood(room.nearest_safe(main.start_at))
				if main.exit_at != Vector3.INF and not near(f, main.exit_at, 1.9): say("cokme cikisi kapatti", str(k))
				for t: Dictionary in em.things:
					if not near(f, t["at"], 1.9): say("cokme nesneyi kapatti", "%s %s" % [t["id"], t["at"]])
					if not room.is_solid(t["at"]): say("nesnenin karosu coktu", "%s" % t["id"])
		main.player.position = main.start_at
func _process(_d: float) -> bool:
	if main == null:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 3: return false
	paused = false
	main.road._cues.clear()
	var a := OS.get_cmdline_user_args()
	var per := int(a[0])
	var maps := a.slice(2)
	var k := n - 3
	if k >= per * maps.size():
		var ks := tot.keys(); ks.sort()
		for q: String in ks: print("  %-34s ort %.2f" % [q, tot[q] / per])
		print("SORUNLAR ", bad)
		quit()
		return true
	seed(int(a[1]) + k)
	one(maps[k / per])
	return false
