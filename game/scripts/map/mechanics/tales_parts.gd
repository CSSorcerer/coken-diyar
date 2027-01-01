extends RefCounted
## 3. perdenin küçük hikâyelerinin ölçüleri ve ağ ayırma (tales_mine.gd, tales_vein.gd). Sesten ve sahneden bağımsızdır: tests/bolum_hikaye3.gd doğrudan sınar.

const PIVOT := Vector3(0.92, 2.5, 0) ## Lambanın asıldığı yer; alevi FLAME kadar altında.
const FLAME := Vector3(0.6, -0.92, 0.12)
const SPOON := Vector3(0.15, 0.895, 0.4) ## Kıpırdayan kaşık: yirmi üçün biri, oyuncunun durduğu yanda.
const SPOON_BOX := AABB(SPOON + Vector3(-0.08, -0.011, -0.12), Vector3(0.16, 0.1, 0.27))

## [kutunun dışında kalan üçgenler, bütün köşeleri kutuda olanlar]; köşeler ortaktır.
static func split(mesh: Mesh, box: AABB) -> Array:
	var arrays := mesh.surface_get_arrays(0)
	var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var lists: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
	for n in range(0, index.size(), 3):
		var inside: bool = box.has_point(spots[index[n]]) and box.has_point(spots[index[n + 1]]) and box.has_point(spots[index[n + 2]])
		lists[int(inside)].append_array(index.slice(n, n + 3))
	var out: Array = []
	for list in lists:
		var made := ArrayMesh.new()
		if not list.is_empty():
			arrays[Mesh.ARRAY_INDEX] = list
			made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_format(0) & (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT))
			made.surface_set_material(0, mesh.surface_get_material(0))
		out.append(made)
	return out

# --- Yer seçimi ---

## Girişten yürünerek varılan karolar: hikâye yalnız bunların yanına kurulur.
static func reachable(land: Node3D) -> Dictionary:
	var room: Node3D = land.room
	var first: int = room.tile_at(room.nearest_safe(land.main.start_at))
	var seen := {first: true}
	var open: Array[int] = [first]
	for tile: int in open: # Liste gezilirken büyür.
		for next: int in room.grid.neighbors(tile):
			if not seen.has(next) and room.is_walkable(room.tile_center(next)) and not room.is_blocked(room.tile_center(next)):
				seen[next] = true
				open.append(next)
	return seen

## `at` çevresinde, `gap` uzağında durulabilen ve varılan bir yer; yoksa INF.
static func stand_by(land: Node3D, ways: Dictionary, at: Vector3, gap: float) -> Vector3:
	for n in 8: # Önce kameraya yakın yan.
		var spot := at + Vector3(0, 0, gap).rotated(Vector3.UP, TAU * [0, 1, 7, 2, 6, 3, 5, 4][n] / 8.0)
		if land.ground(spot) and ways.has(land.room.tile_at(spot)) and land.room.solids.hit(spot, 0.36).is_empty() \
				and [Vector3(0.45, 0, 0), Vector3(-0.45, 0, 0), Vector3(0, 0, 0.45), Vector3(0, 0, -0.45)].all(func(off_: Vector3) -> bool: return land.ground(spot + off_) and not land.room.is_blocked(spot + off_)): # Duvarın köşesine, uçurumun kıyısına değil.
			return spot
	return Vector3.INF

## Başka bir düğmeden uzak mı: geçit, çıkış, görev nesnesi, ray makası (görevi sonra gelebilir), öteki hikâye.
static func clear_of(host: RefCounted, at: Vector3) -> bool:
	var land: Node3D = host.land
	return land.flat(at, land.main.start_at) > 5.0 and land.flat(at, land.main.exit_at) > 5.0 \
		and land.traps.list.all(func(trap: Dictionary) -> bool: return not trap.has("hat") or land.flat(trap["node"].position, at) > 3.6) \
		and host.spots.all(func(s: Dictionary) -> bool: return land.flat(s["at"], at) > 3.6) \
		and land.main.get_node("Emanetler").things.all(func(thing: Dictionary) -> bool: return land.flat(thing["at"], at) > 3.6)

static func off(land: Node3D, way: Array, at: Vector3) -> float:
	return way.reduce(func(best: float, spot: Vector3) -> float: return minf(best, land.flat(spot, at)), INF)

## Karoya çarpma daireleri [yer farkı, yarıçap] koyar; kendisi ya da komşusu geçilmez olursa geri alır ve false döner. `shut`: karo sütun gibi kapanır.
## Yol bulucu her açık karonun içinden geçilebildiğine güvenir (solids.gd _open_ways): tıkanan köşede fareyle yürüyen takılırdı.
static func seat(land: Node3D, tile: int, rounds: Array, shut := false) -> bool:
	var grid: RefCounted = land.room.grid
	var solids: RefCounted = land.room.solids
	var at: Vector3 = land.room.tile_center(tile)
	var before: int = grid.state[tile]
	var made: Array = rounds.map(func(one: Array) -> Dictionary: return solids.add(at + one[0], one[1]))
	if shut:
		grid.state[tile] = land.TileGrid.SUTUN
	for y in [-1, 0, 1]:
		for x in [-1, 0, 1]:
			var near: int = tile + x + y * grid.width
			if near >= 0 and near < grid.state.size() and solids._floor(near) and not solids.passable(near):
				grid.state[tile] = before
				for circle: Dictionary in made:
					solids._erase(circle)
				return false
	if shut: # Karo kapandı: üstünde duran canavar boşlukta sayılıp ölmesin.
		var swarm: RefCounted = land.swarm
		for i: int in swarm.count() if swarm else 0:
			if land.room.tile_at(swarm.pos[i]) == tile:
				swarm.pos[i] = land.room.nearest_safe(swarm.pos[i])
	return true
