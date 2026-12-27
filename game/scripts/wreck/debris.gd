extends Node3D
## Uçuşan ve yerde kalan küçük parçalar (GDD 15): tek yönetici, diziler, MultiMesh, havuz.
## Parça uçar, döner, seker, yuvarlanır; boşluğun üstündeyse düşer, zemindeyse iz olarak kalır.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const GRAVITY := 20.0
const DEEP := -9.0 ## Buraya inen parça yok olur.
const SINK_TIME := 1.4
const SPARE := 40 ## Batmakta olanlar için pay.
enum { FREE, FLYING, RESTING, SINKING }

var room: Node3D
var rng := RandomNumberGenerator.new()
var fly_cap := 150
var rest_cap := 110
var flying := PackedInt32Array()
var resting := PackedInt32Array() ## Baştaki en eskidir.
var sinking := PackedInt32Array()
var state := PackedByteArray()
var pos := PackedVector3Array()
var vel := PackedVector3Array()
var axis := PackedVector3Array()
var angle := PackedFloat32Array()
var spin := PackedFloat32Array()
var size := PackedFloat32Array()
var left := PackedFloat32Array()
var kind := PackedByteArray()
var slot := PackedInt32Array()
var on_tile := {} ## Karo -> üstünde yatan parçalar.
var _free := PackedInt32Array()
var _sets: Array[MultiMesh] = []
var _who: Array[PackedInt32Array] = [] ## Çeşit -> çizim yerindeki parça.
var _w := 0
var _h := 0
var _tile := 2.0

## `meshes`: parça çeşitleri. Sınırlar kaliteye göre gelir.
func setup(tiles: Node3D, meshes: Array[Mesh], most_flying: int, most_resting: int) -> void:
	room = tiles
	fly_cap = most_flying
	rest_cap = most_resting
	for child in get_children():
		child.free()
	_sets.clear()
	for mesh in meshes:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = fly_cap + rest_cap + SPARE
		for n in mm.instance_count:
			mm.set_instance_color(n, Color.WHITE)
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		add_child(node)
		_sets.append(mm)
	clear()

func clear() -> void:
	var total := fly_cap + rest_cap + SPARE
	for list: Variant in [state, pos, vel, axis, angle, spin, size, left, kind, slot]:
		list.resize(total)
	state.fill(FREE)
	flying.clear()
	resting.clear()
	sinking.clear()
	on_tile.clear()
	_free.clear()
	for n in total:
		_free.append(total - 1 - n)
	_who.clear()
	for mm in _sets:
		mm.visible_instance_count = 0
		_who.append(PackedInt32Array())
	_w = room.grid.width
	_h = room.grid.height
	_tile = room.tile_size

## Tek parça fırlatır; sınır doluysa false (en eski iz bekletilmez, yalnız yeni parça eksilir).
func launch(at: Vector3, speed: Vector3, scale_by := 1.0) -> bool:
	if flying.size() >= fly_cap or _free.is_empty() or _sets.is_empty():
		return false
	var i := _free[_free.size() - 1]
	_free.remove_at(_free.size() - 1)
	state[i] = FLYING
	pos[i] = at
	vel[i] = speed
	axis[i] = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.4, 0.4), rng.randf_range(-1, 1.01)).normalized()
	angle[i] = rng.randf() * TAU
	spin[i] = rng.randf_range(4.0, 14.0) * (1.0 if rng.randf() < 0.5 else -1.0)
	size[i] = scale_by * rng.randf_range(0.8, 1.6)
	kind[i] = rng.randi_range(0, _sets.size() - 1)
	slot[i] = _who[kind[i]].size()
	_who[kind[i]].append(i)
	_sets[kind[i]].visible_instance_count = _who[kind[i]].size()
	flying.append(i)
	_write(i)
	return true

## Patlama gibi saçar: `way` yönüne ağırlıklı, sıfırsa her yöne.
func scatter(at: Vector3, count: int, power: float, way := Vector3.ZERO, scale_by := 1.0, spread := 0.35) -> void:
	for n in count:
		var turn := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU)
		var out := (turn + way * 1.4).normalized() if way != Vector3.ZERO else turn
		var from := at + turn * rng.randf_range(0.0, spread) + Vector3(0, rng.randf_range(0.0, spread), 0)
		launch(from, out * power * rng.randf_range(0.35, 1.0) + Vector3(0, power * rng.randf_range(0.45, 1.1), 0), scale_by)

## Oyuncunun ve ağır canavarın ayağı yatan taşı iter.
func kick(at: Vector3, radius: float, way: Vector3) -> void:
	var tile := _index(at)
	if tile < 0 or not on_tile.has(tile):
		return
	for i: int in (on_tile[tile] as Array).duplicate():
		var gap := Vector3(pos[i].x - at.x, 0, pos[i].z - at.z)
		if gap.length() < radius:
			_wake(i, way * rng.randf_range(0.25, 0.5) + gap.normalized() * 1.2 + Vector3(0, rng.randf_range(0.6, 1.6), 0))

## Karo düşüyor: üstündeki her şey onunla gider.
func drop_tile(tile: int) -> void:
	for i: int in (on_tile.get(tile, []) as Array).duplicate():
		_wake(i, Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(0.2, 1.4), rng.randf_range(-0.5, 0.5)))

## Titreyen karoda taşlar zıplar: çökmenin ilk habercisi.
func rattle(tile: int) -> void:
	for i: int in (on_tile.get(tile, []) as Array).duplicate():
		if rng.randf() < 0.35:
			_wake(i, Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.7, 1.5), rng.randf_range(-0.4, 0.4)))

func _wake(i: int, speed: Vector3) -> void:
	if flying.size() >= fly_cap:
		return
	resting.remove_at(resting.find(i))
	_leave_tile(i)
	state[i] = FLYING
	vel[i] = speed
	spin[i] = rng.randf_range(-7.0, 7.0)
	flying.append(i)

func _leave_tile(i: int) -> void:
	var tile := _index(pos[i])
	(on_tile.get(tile, []) as Array).erase(i)

## Karo sırası; bölgenin dışı -1.
func _index(at: Vector3) -> int:
	var x := floori(at.x / _tile + _w * 0.5)
	var y := floori(at.z / _tile + _h * 0.5)
	return y * _w + x if x >= 0 and y >= 0 and x < _w and y < _h else -1

func tick(delta: float) -> void:
	var ground: PackedByteArray = room.grid.state
	for k in range(flying.size() - 1, -1, -1):
		var i := flying[k]
		var v := vel[i]
		v.y -= GRAVITY * delta
		var was := _index(pos[i])
		var next := pos[i] + v * delta
		var tile := _index(next)
		var s: int = ground[tile] if tile >= 0 else TileGrid.BOSLUK
		if s == TileGrid.SUTUN and next.y < 1.1 and (was < 0 or ground[was] != TileGrid.SUTUN):
			# Duvara, sütuna çarpan geri seker.
			v.x *= -0.35
			v.z *= -0.35
			next = pos[i] + v * delta
			tile = _index(next)
			s = ground[tile] if tile >= 0 else TileGrid.BOSLUK
		var low := 0.03 + 0.06 * size[i]
		if next.y <= low and next.y > low - 0.8 and (s == TileGrid.SAGLAM or s == TileGrid.UYARI or s == TileGrid.SUTUN):
			next.y = low
			if v.y < -2.2:
				v = Vector3(v.x * 0.62, v.y * -0.36, v.z * 0.62)
				spin[i] *= 0.7
			else:
				# Yuvarlanır, sürtünür, durur.
				v.y = 0.0
				var flat := v.length()
				v = v * maxf(1.0 - 4.5 * delta, 0.0)
				spin[i] = signf(spin[i]) * flat * 5.0
				if flat < 0.25:
					pos[i] = next
					flying.remove_at(k)
					_rest(i, tile)
					continue
		pos[i] = next
		vel[i] = v
		angle[i] += spin[i] * delta
		if next.y < DEEP:
			flying.remove_at(k)
			_release(i)
			continue
		_write(i)
	for k in range(sinking.size() - 1, -1, -1):
		var i := sinking[k]
		left[i] -= delta
		if left[i] <= 0.0:
			sinking.remove_at(k)
			_release(i)
		else:
			pos[i].y -= delta * 0.12
			_write(i)

func _rest(i: int, tile: int) -> void:
	state[i] = RESTING
	resting.append(i)
	if not on_tile.has(tile):
		on_tile[tile] = []
	on_tile[tile].append(i)
	_write(i)
	while resting.size() > rest_cap:
		var old := resting[0]
		resting.remove_at(0)
		_leave_tile(old)
		state[old] = SINKING
		left[old] = SINK_TIME
		sinking.append(old)

func _release(i: int) -> void:
	state[i] = FREE
	_free.append(i)
	var list := _who[kind[i]]
	var last := list[list.size() - 1]
	list[slot[i]] = last
	slot[last] = slot[i]
	list.remove_at(list.size() - 1)
	_who[kind[i]] = list
	_sets[kind[i]].visible_instance_count = list.size()
	if last != i:
		_write(last)

func _write(i: int) -> void:
	var grow := size[i] * (clampf(left[i] / SINK_TIME, 0.0, 1.0) if state[i] == SINKING else 1.0)
	_sets[kind[i]].set_instance_transform(slot[i], Transform3D(Basis(axis[i], angle[i]).scaled(Vector3.ONE * maxf(grow, 0.01)), pos[i]))
