extends SceneTree
## GEÇİCİ SINAMA: bölge başına N tohumla kurulum. -- <ilk tohum> <adet> <harita...>  (MAP_020:5 = 5. kat)
const STEP := 0.3
var main: Node
var n := 0
var bad := 0
var counts := {}
const QUESTS := ["QST_015","QST_016","QST_017","QST_018","QST_019","QST_020","QST_021","QST_022","QST_023","QST_024","QST_025","QST_026","QST_030","QST_031"]

func err(text: String) -> void:
	bad += 1
	print("SORUN [%s #%d tohum %d] %s" % [main.map_id, main.map_seed, k, text])

var k := 0
var reach := {}

func ok(at: Vector3) -> bool:
	var r: Node3D = main.room
	return r.is_walkable(at) and not r.is_blocked(at) and r.solids.hit(at, -0.015).is_empty()

func flood(from: Vector3) -> void:
	reach.clear()
	var a := Vector2i(roundi(from.x / STEP), roundi(from.z / STEP))
	if not ok(Vector3(a.x * STEP, 0, a.y * STEP)):
		for dx in range(-4, 5):
			for dz in range(-4, 5):
				if ok(Vector3((a.x + dx) * STEP, 0, (a.y + dz) * STEP)) and not reach.has(a):
					a += Vector2i(dx, dz)
					reach[a] = true
	var open: Array[Vector2i] = [a]
	reach.clear()
	reach[a] = true
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		for w: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			var d := c + w
			if not reach.has(d) and ok(Vector3(d.x * STEP, 0, d.y * STEP)):
				reach[d] = true
				open.append(d)

func near(at: Vector3, rad: float, extra := Callable()) -> bool:
	var m := ceili(rad / STEP)
	var c := Vector2i(roundi(at.x / STEP), roundi(at.z / STEP))
	for x in range(-m, m + 1):
		for z in range(-m, m + 1):
			var p := Vector3((c.x + x) * STEP, 0, (c.y + z) * STEP)
			if reach.has(c + Vector2i(x, z)) and Vector2(p.x - at.x, p.z - at.z).length() <= rad and (not extra.is_valid() or extra.call(p)):
				return true
	return false

func _process(_d: float) -> bool:
	if main == null:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 5: return false
	if n == 5:
		main.player.health.setup(1e7)
		main.hero.journey.bosses.append_array(["BOS_001", "BOS_002", "BOS_003", "BOS_004"])
		for id: String in QUESTS:
			main.quests.state[id] = {"durum": "aktif", "sayi": 0}
			if id == "QST_018": main.quests.state[id]["kalan"] = 1e6
		return false
	var args := OS.get_cmdline_user_args()
	var maps := args.slice(2)
	var first := int(args[0])
	var many := int(args[1])
	paused = false
	var q := (n - 6) / 3
	if n % 3 == 1:
		return false
	if n % 3 == 2:
		check(maps[q / many])
		return false
	if q >= maps.size() * many:
		for m: String in counts: print("OZET %s %s" % [m, counts[m]])
		print("SONUC %d sorun, %d kurulum" % [bad, maps.size() * many])
		quit()
		return true
	var tag: String = maps[q / many]
	var id := tag.split(":")[0]
	k = first + q % many
	seed(k * 7919 + 13)
	var office: Node = main.road.office
	if ":" in tag:
		office.next = int(tag.split(":")[1])
		office.order = []
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	return false

func add(tag: String, key: String, v: float) -> void:
	var c: Dictionary = counts.get_or_add(tag, {})
	var a: Array = c.get_or_add(key, [INF, -INF])
	a[0] = minf(a[0], v); a[1] = maxf(a[1], v)

func check(tag: String) -> void:
	var r: Node3D = main.room
	var s: RefCounted = main.swarm_view.swarm
	flood(main.start_at)
	var ex: Vector3 = main.exit_at
	add(tag, "alan", reach.size())
	if not ok(main.start_at): err("başlangıç engelin içinde")
	if tag.begins_with("MAP_020") or (main.map_id in ["MAP_018", "MAP_021", "MAP_030", "MAP_031"]):
		if ex == Vector3.INF:
			ex = r.farthest(main.start_at)
			if r.solids != null and main.traps.land.by.has("sokak"): ex = main.traps.land.by["sokak"].way_out(ex)
	if ex == Vector3.INF: err("çıkış yok")
	elif not near(ex, 2.0): err("çıkışa varılmaz %s" % ex)
	# görev nesneleri
	var things: Array = main.get_node("Emanetler").things
	var wanted: Dictionary = main.quests.wanted(main.map_id)
	for id: String in wanted:
		var c := things.filter(func(t: Dictionary) -> bool: return t["id"] == id).size()
		add(tag, id, c)
		if c != int(wanted[id]): err("%s: %d nesne istenir, %d kondu" % [id, wanted[id], c])
	var tales: RefCounted = main.traps.land.by.get("hikaye")
	for t: Dictionary in things:
		if not near(t["at"], 1.85 if t["kullan"] else 1.3): err("%s nesnesine varılmaz %s" % [t["id"], t["at"]])
		elif t["kullan"] and not near(t["at"], 1.85, func(p: Vector3) -> bool: return p.distance_to(ex) > 2.0 or p.distance_to(ex) > p.distance_to(t["at"])): err("%s düğmesi çıkışın altında" % t["id"])
	if tales:
		var far: float = tales.cfg["yakin"]
		for sp: Dictionary in tales.spots:
			add(tag, "hik_" + sp["ad"], tales.spots.filter(func(o: Dictionary) -> bool: return o["ad"] == sp["ad"]).size())
			if not near(sp["at"], far): err("hikâye %s varılmaz %s" % [sp["ad"], sp["at"]])
			elif not near(sp["at"], far, func(p: Vector3) -> bool:
				var g := p.distance_to(sp["at"])
				return (p.distance_to(ex) > 2.0 or p.distance_to(ex) > g) and things.all(func(t: Dictionary) -> bool: return not t["kullan"] or p.distance_to(t["at"]) > 1.9) and tales.spots.all(func(o: Dictionary) -> bool: return is_same(o, sp) or o["at"].distance_to(p) >= g)): err("hikâye %s düğmesi hep örtülü %s" % [sp["ad"], sp["at"]])
	# canavarlar
	add(tag, "canavar", s.count())
	var kinds := {}
	for i: int in s.count():
		kinds[s.kind[i]] = kinds.get(s.kind[i], 0) + 1
		var p: Vector3 = s.pos[i]
		if r.is_blocked(p) or not r.is_walkable(p): err("%s duvarda/boşlukta doğdu %s" % [s.kind[i], p])
		elif not r.solids.hit(p, -0.1).is_empty(): add(tag, "suste_dogan", 1); print("SUS [%s #%d] %s süsün içinde %s yarıçap %s" % [tag, main.map_seed, s.kind[i], p, r.solids.hit(p, -0.1)["r"]])
		if not near(p, 1.5): err("%s ulaşılmaz yerde %s" % [s.kind[i], p])
		if p.distance_to(main.start_at) < 6.0 and s.boss_index() < 0: err("%s girişe %.1f m" % [s.kind[i], p.distance_to(main.start_at)])
	for e: String in kinds: add(tag, e, kinds[e])
	for e: String in main.Acts.living(root.get_node("Db"), root.get_node("Db").get_data(main.map_id), "dusmanlar"):
		if not kinds.has(e): add(tag, e, 0)
	# tuzaklar
	var tr_ := {}
	for t: Dictionary in main.traps.list:
		tr_[t["id"]] = tr_.get(t["id"], 0) + 1
		if t["node"].position.distance_to(main.start_at) < 2.5: err("tuzak %s girişin dibinde %.1f" % [t["id"], t["node"].position.distance_to(main.start_at)])
		if t["node"].position.distance_to(ex) < 1.5: err("tuzak %s çıkışın üstünde %.1f" % [t["id"], t["node"].position.distance_to(ex)])
	for e: String in tr_: add(tag, e, tr_[e])
	for m: String in main.traps.land.by: add(tag, "mek_" + m, 1)
