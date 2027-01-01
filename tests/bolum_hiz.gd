extends RefCounted
## Hız işlerinin sınamaları: saklanan yol ağı her an yenisiyle aynı yolu verir; ekran dışında uyuyanlar seyrek işlenince davranış değişmez.

const PathFinder := preload("res://game/scripts/map/path_finder.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const STEP := 1.0 / 60.0

var t: SceneTree

func _room(rows: Array) -> Node3D:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(rows, t._karo_cfg(), 0.0, 1)
	return room

## Ağı sıfırdan kuran arama: saklananın doğrusu.
func _fresh(room: Node3D, from: Vector3, to: Vector3) -> Array[Vector2i]:
	var grid: RefCounted = room.grid
	var star := AStarGrid2D.new()
	star.region = Rect2i(0, 0, grid.width, grid.height)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	star.update()
	for i: int in grid.state.size():
		if not room.is_walkable(room.tile_center(i)):
			star.set_point_solid(Vector2i(i % grid.width, i / grid.width))
	for tile: int in room.costly:
		star.set_point_weight_scale(Vector2i(tile % grid.width, tile / grid.width), 1.0 + float(room.costly[tile]))
	var a: int = room.tile_at(from)
	var b: int = room.tile_at(to)
	star.set_point_solid(Vector2i(a % grid.width, a / grid.width), false)
	return star.get_id_path(Vector2i(a % grid.width, a / grid.width), Vector2i(b % grid.width, b / grid.width), true)

## Karolar rastgele çöker, döner, pahalanır; arada başka zemine (kasaba) geçilir.
func test_saklanan_yol_agi_dogru() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var rooms: Array[Node3D] = []
	for size: Vector2i in [Vector2i(14, 14), Vector2i(14, 14), Vector2i(9, 17)]:
		var rows: Array = []
		for y in size.y:
			var row := ""
			for x in size.x:
				row += "...._.#."[rng.randi_range(0, 7)]
			rows.append(row)
		rooms.append(_room(rows))
	var wrong := 0
	for n in 400:
		var room := rooms[n / 7 % rooms.size()]
		var cells: int = room.grid.state.size()
		for k in rng.randi_range(0, 3):
			room.grid.state[rng.randi_range(0, cells - 1)] = rng.randi_range(0, TileGrid.SUTUN)
		if n % 5 == 0:
			room.costly.clear()
		elif n % 5 == 2:
			room.costly[rng.randi_range(0, cells - 1)] = rng.randf_range(1.0, 9.0)
		var from: Vector3 = room.tile_center(rng.randi_range(0, cells - 1)) # Kimi zaman çökmüş karoda durur.
		var to: Vector3 = room.tile_center(rng.randi_range(0, cells - 1))
		wrong += int(PathFinder._cells(room, from, to) != _fresh(room, from, to))
	t.check(wrong == 0, "saklanan yol ağı %d aramada yenisinden ayrıldı" % wrong)
	for room in rooms:
		room.free()

## Gerçek çökme döngüsü: karo düşünce yol onu bırakır, geri gelince yine kullanır.
func test_karo_cokunce_yol_degisir() -> void:
	var room := _room([".....", ".###.", "....."])
	var from: Vector3 = room.tile_center(5)
	var to: Vector3 = room.tile_center(9)
	var gate := Vector2i(2, 0)
	room.costly[12] = 5.0 # Alt yol pahalı: önce üstten gidilir.
	t.check(PathFinder._cells(room, from, to).has(gate), "ucuz yol seçilmeli")
	t.check(not room.grid.crack([2] as Array[int]).is_empty(), "karo çatlamalı")
	t.check(PathFinder._cells(room, from, to).has(gate), "çatlayan karoda hâlâ yürünür")
	var fell := false
	var back := false
	for n in 60 * 30:
		room.grid.tick(STEP)
		var open: bool = room.is_walkable(room.tile_center(2))
		if PathFinder._cells(room, from, to).has(gate) != open:
			t.check(false, "yol karonun durumuna uymadı (durum %d)" % room.grid.state[2])
			break
		fell = fell or not open
		back = back or fell and open
	t.check(fell and back, "karo düşüp geri gelmeliydi")
	room.free()

## Ekran dışındaki (`gorunmez`) uyuyan ile görünen uyuyan: aynı karede uyanır, evine döner, rahat durur.
func test_seyrek_uyuyan_ayni_davranir() -> void:
	var woke: Array[int] = []
	var rest: Array[float] = []
	for hidden: bool in [false, true]:
		var s: RefCounted = t._swarm()
		s.rng.seed = 3
		s.spawn("ENM_001", Vector3(-20, 0, 0), 0.0, 0)
		s.home[0] = Vector3(-23, 0, 0) # Peşinden dönmüş: evi üç metre ötede.
		for n in 4:
			s.spawn("ENM_001", Vector3(-23.0 + n * 0.3, 0, 0.2), 0.0, 0)
		for look: Dictionary in s.look:
			look["gorunmez"] = hidden
		for n in 60 * 6:
			s.tick(STEP, Vector3.ZERO, 0.0)
		t.check(s.pos[0].distance_to(s.home[0]) < 1.6, "uyuyan evine dönmeli: %s" % s.pos[0])
		var least := INF
		for a in s.count():
			for b in a:
				least = minf(least, s.pos[a].distance_to(s.pos[b]))
		rest.append(least)
		var hero := Vector3.ZERO
		var n := 0
		while s.awake[0] == 0 and n < 900:
			hero.x -= 0.05
			s.tick(STEP, hero, 0.0)
			n += 1
		woke.append(n)
		t.check(s.awake.count(1) == s.count(), "öbek birlikte uyanmalı")
	t.check(absi(woke[0] - woke[1]) <= 3, "uyanma anı kaydı: %s" % str(woke))
	t.check(rest[1] > 0.5 and absf(rest[0] - rest[1]) < 0.15, "uyuyanların aralığı değişti: %s" % str(rest))

## Süs engellerinin yol sınaması nokta nokta (passable): bitlerle çalışan hızlısının doğrusu.
class SlowSolids extends "res://game/scripts/map/solids.gd":
	func _open_ways() -> void:
		for tile: int in _room.grid.state.size():
			if not _floor(tile):
				continue
			for guard in 12:
				var touching := touching_tile(tile)
				if touching.is_empty() or passable(tile):
					break
				var worst: Dictionary = touching[0]
				for circle in touching:
					if circle["r"] > worst["r"]:
						worst = circle
				_erase(worst)

func _rounds(solids: RefCounted) -> Dictionary:
	var out := {}
	for cell: Vector2i in solids._near:
		out[cell] = (solids._near[cell] as Array).map(func(c: Dictionary) -> Array: return [c["x"], c["z"], c["r"]])
	return out

func _same_ways(room: Node3D, props: Dictionary, what: String) -> int:
	var slow := SlowSolids.new()
	slow.build(room, props)
	room.solids.build(room, props)
	t.check(room.solids.dropped == slow.dropped and room.solids.count() == slow.count() and _rounds(room.solids) == _rounds(slow), "%s: hızlı yol sınaması başka daireleri kaldırdı (%d, doğrusu %d)" % [what, room.solids.dropped, slow.dropped])
	return slow.dropped

## Kurulu bölgeye sonradan konan süs: her karo yine geçilir, yalnız yenisi eklenir, elle konan engel silinmez, ortalaması baştan kurmanın yarısından ucuzdur.
func test_sonradan_konan_sus_yolu_kapatmaz() -> void:
	var db: Node = t._db()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for id: String in ["MAP_009", "MAP_001"]:
		var a: Dictionary = t._furnished(db, id, 3)
		var room: Node3D = a["room"]
		var props := {}
		var put := func(tur: String, at: Vector3, basis: Basis) -> void:
			var place := Vector2i(roundi(at.x), roundi(at.z))
			props[place] = props.get(place, []) + [{"tur": tur, "at": at, "durus": basis}]
		for row: Array in a["sus"]:
			put.call((row[0] as String).get_slice(":", (row[0] as String).get_slice_count(":") - 1), Vector3(row[1], 0.0, row[2]), Basis(Vector3.UP, deg_to_rad(row[3])).scaled(Vector3.ONE * float(row[4] if row.size() > 4 else 1.0)))
		var t0 := Time.get_ticks_usec()
		room.solids.build(room, props)
		var whole := Time.get_ticks_usec() - t0
		var spent := 0
		var grown := 0
		var gone := 0
		for n in 40:
			var tile: int = rng.randi_range(0, room.grid.state.size() - 1)
			if not room.solids._floor(tile):
				continue
			var own: Dictionary = room.solids.add(room.tile_center(tile) + Vector3(0.9, 0, 0.9), 0.05)
			var before: int = room.solids.dropped
			put.call(["tezgah", "kuyu", "mezar_3", "sandik"][n % 4], room.tile_center(tile) + Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8)), Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * 1.4))
			t0 = Time.get_ticks_usec()
			room.solids.grow(room, props)
			spent += Time.get_ticks_usec() - t0
			grown += 1
			gone += room.solids.dropped - before
			t.check(own.has("yok") or not room.solids.hit(Vector3(own["x"], 0, own["z"])).is_empty(), id + ": elle konan engel silindi")
			if n % 8 == 0 or n > 36:
				for i in room.grid.state.size():
					if room.solids._floor(i) and not room.solids.passable(i) and not room.solids.touching_tile(i).is_empty():
						t.check(false, "%s: %d. süsten sonra %d. karo geçilmiyor" % [id, n, i])
		t.check(gone > 3, "%s: hiçbir süs yolu kapatmadı (%d), sınama boş" % [id, gone])
		t.check(spent * 2 < whole * grown, "%s: sonradan konan süs %d us, bütün bölge %d us" % [id, spent / grown, whole])
		room.free()
	db.free()

## Gerçek bölgelerde ve rastgele sık engelli odalarda aynı daireler kalkar.
func test_hizli_yol_acma_ayni() -> void:
	var db: Node = t._db()
	var kinds: Array = (load("res://game/scripts/map/solids.gd") as GDScript).table()["parca"].keys()
	for id: String in ["MAP_009", "MAP_001", "MAP_007", "MAP_012", "MAP_016"]:
		var a: Dictionary = t._furnished(db, id, 3)
		var props := {}
		for row: Array in a["sus"]: # painted.furnish'in kurduğu kayıtlar.
			var size: float = row[4] if row.size() > 4 else 1.0
			var at := Vector3(row[1], 0.0, row[2])
			var place := Vector2i(roundi(at.x), roundi(at.z))
			props[place] = props.get(place, []) + [{"tur": (row[0] as String).get_slice(":", (row[0] as String).get_slice_count(":") - 1), "at": at, "durus": Basis(Vector3.UP, deg_to_rad(row[3])).scaled(Vector3.ONE * size)}]
		_same_ways(a["room"], props, id)
		a["room"].free()
	db.free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var gone := 0
	for n in 12:
		var rows: Array = []
		for y in 9 + n % 3:
			var row := ""
			for x in 12:
				row += "......_#"[rng.randi_range(0, 7)]
			rows.append(row)
		var room := _room(rows)
		var props := {}
		for k in 30 + n * 6: # Kırık ve haritanın kenarından taşan da olsun.
			var prop := {"tur": kinds[rng.randi_range(0, kinds.size() - 1)], "at": Vector3(rng.randf_range(-13, 13), 0, rng.randf_range(-11, 11)), "durus": Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.5))}
			if k % 9 == 0:
				prop["kirik"] = true
			props[Vector2i(k, 0)] = [prop]
		gone += _same_ways(room, props, "rastgele %d" % n)
		room.free()
	t.check(gone > 50, "rastgele odalar yol kapatmadı (%d), sınama boş" % gone)
