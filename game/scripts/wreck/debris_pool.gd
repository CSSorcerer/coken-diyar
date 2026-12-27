extends Node3D
## Küçük parçaların havuzu: diziler, MultiMesh, yer ayırma ve çizim. Hareketi debris.gd'dedir.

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
var _colors := PackedColorArray()
var guests: Node3D ## Olay resimleri (fx/sprites.gd): uçan parça bütçesi ortaktır.
var extra: Array[Mesh] = [] ## Canavardan kopanlar (fx/deaths.gd); taş saçarken seçilmezler.
var _own := 0 ## Taş çeşidi sayısı; `extra` bunların arkasında durur.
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
	_own = meshes.size()
	for mesh: Mesh in meshes + extra:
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
	for list: Variant in [state, pos, vel, axis, angle, spin, size, left, kind, slot, _colors]:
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

func _full() -> bool:
	return flying.size() + (guests.live if guests else 0) >= fly_cap

## Tek parça fırlatır; sınır doluysa false (en eski iz bekletilmez, yalnız yeni parça eksilir).
func launch(at: Vector3, speed: Vector3, scale_by := 1.0) -> bool:
	if _full() or _free.is_empty() or _sets.is_empty():
		return false
	_start(at, speed, rng.randi_range(0, _own - 1), scale_by * rng.randf_range(0.8, 1.6))
	return true

## Canavardan kopan parça: `extra` sırası, kendi boyu ve rengiyle. `sticks`: düşünce yere saplanır. Dönen sıra renk vermek içindir; -1: yer yok.
func throw(part: int, at: Vector3, speed: Vector3, scale_by: float, color := Color.WHITE, sticks := false, yaw := INF) -> int:
	if _full() or _free.is_empty() or _own + part >= _sets.size():
		return -1
	var i := _start(at, speed, _own + part, scale_by)
	left[i] = -1.0 if sticks else 0.0
	if yaw != INF:
		axis[i] = Vector3.UP
		angle[i] = yaw
	_sets[kind[i]].set_instance_color(slot[i], color)
	_colors[i] = color
	_write(i)
	return i

## Uçan ya da yatan parçanın rengi (sönen göz, soğuyan kor).
func tint(i: int, color: Color) -> void:
	_colors[i] = color
	_sets[kind[i]].set_instance_color(slot[i], color)

func _start(at: Vector3, speed: Vector3, type: int, scale_by: float) -> int:
	var i := _free[_free.size() - 1]
	_free.remove_at(_free.size() - 1)
	state[i] = FLYING
	pos[i] = at
	vel[i] = speed
	axis[i] = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.4, 0.4), rng.randf_range(-1, 1.01)).normalized()
	angle[i] = rng.randf() * TAU
	spin[i] = rng.randf_range(4.0, 14.0) * (1.0 if rng.randf() < 0.5 else -1.0)
	size[i] = scale_by
	left[i] = 0.0
	_colors[i] = Color.WHITE
	kind[i] = type
	slot[i] = _who[kind[i]].size()
	_who[kind[i]].append(i)
	_sets[kind[i]].visible_instance_count = _who[kind[i]].size()
	_sets[type].set_instance_color(slot[i], Color.WHITE)
	flying.append(i)
	_write(i)
	return i

## Karo sırası; bölgenin dışı -1.
func _index(at: Vector3) -> int:
	var x := floori(at.x / _tile + _w * 0.5)
	var y := floori(at.z / _tile + _h * 0.5)
	return y * _w + x if x >= 0 and y >= 0 and x < _w and y < _h else -1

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
		_sets[kind[last]].set_instance_color(slot[last], _colors[last])
		_write(last)

func _write(i: int) -> void:
	var grow := size[i] * (clampf(left[i] / SINK_TIME, 0.0, 1.0) if state[i] == SINKING else 1.0)
	_sets[kind[i]].set_instance_transform(slot[i], Transform3D(Basis(axis[i], angle[i]).scaled(Vector3.ONE * maxf(grow, 0.01)), pos[i]))
