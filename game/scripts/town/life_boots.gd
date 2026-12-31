extends Node3D
## Yosunkapı'nın kapısındaki yedek çizmeler (GDD 16: 10). On ikinci ulak bulununca (QST_013) kimse kaldırmadan kalkarlar: silkinir, basamaktan iner,
## yola doğru birkaç adım atıp ışığa karışırlar. Yerlerinde duvarda boylarınca bir gölge kalır. Kapı modeli çizmeleriyle tek parçadır;
## burada ikiye ayrılır (yeni model inmez).

const Models := preload("res://game/scripts/map/models.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const DOOR := "MDL_104:konak_kapi"
const BARE := DOOR + "_bos"
const REACH := AABB(Vector3(-1.62, -0.1, 0.38), Vector3(0.62, 0.62, 0.62)) ## Çizmelerin kapı modelindeki yeri.
const SPOT := Vector3(-3.05, 0.02, -7.72) ## Duvar dibi: tezgâhın tentesi eski yerlerini örtüyordu.
const WAY := [Vector3(-3.0, 0, -6.6), Vector3(-2.2, 0, -5.4), Vector3(-1.2, 0, -3.8), Vector3(-0.4, 0, -2.0)] ## Yürüdükleri yol.
const PACE := 0.42 ## Bir adım (sn).
const QUEST := "QST_013"

static var _cut := {} ## {"kapi", "cizme"}

var home: Node3D ## settlement.gd
var gone := false
var _main: Node
var _pair: Array[MeshInstance3D] = []
var _t := -1.0 ## Yürüyüşün saati; -1 durur.
var _steps := 0

func _ready() -> void:
	_main = home.get_parent().main
	var layers: Node3D = home.floor_room.painted.layers
	if _cut.is_empty():
		_cut = split(Models.mesh(DOOR))
	for list: Array in home.floor_room.painted.props.values():
		for prop: Dictionary in list:
			if prop["tur"] == "konak_kapi":
				layers.define(BARE, _cut["kapi"], null, true)
				var pose: Transform3D = prop["parca"]["yer"]
				layers.remove(prop["parca"])
				prop["parca"] = layers.add(BARE, pose.origin, pose.basis)
	add_child(_shade())
	if _main.quests.status(QUEST) == "bitti":
		_leave_mark()
		return
	home.signs.append({"anahtar": "SIGN_BOOTS", "yer": SPOT * Vector3(1, 0, 1)})
	for side in 2:
		var boot := MeshInstance3D.new()
		boot.mesh = _cut["cizme"][side]
		boot.position = SPOT + Vector3(-0.12 + 0.24 * side, 0, 0)
		boot.rotation.y = 0.1 - 0.24 * side
		add_child(boot)
		_pair.append(boot)

func _leave_mark() -> void:
	gone = true
	home.signs = home.signs.filter(func(s: Dictionary) -> bool: return s["anahtar"] != "SIGN_BOOTS")
	home.signs.append({"anahtar": "SIGN_BOOTS_GONE", "yer": SPOT * Vector3(1, 0, 1)})

func _process(delta: float) -> void:
	if gone or _main == null or not _main.town.inside or _pair.is_empty():
		return
	if _t < 0.0:
		if _main.quests.status(QUEST) != "bitti":
			return
		_t = 0.0
		Audio.event("yosun_can", SPOT)
	_t += delta
	walk(_t)

## İlk saniye silkinirler, sonra sırayla adım atarlar; son iki adımda ışığa karışırlar.
func walk(now: float) -> void:
	var out: Node = _main.get_node("Olaylar").sprites
	if now < 1.0:
		for side in 2:
			_pair[side].position.y = SPOT.y + absf(sin(now * 19.0 + side * PI)) * 0.05 * now
		return
	var walked := now - 1.0
	var last: int = (WAY.size() - 1) * 3
	var beat := mini(int(walked / PACE), last)
	if beat > _steps:
		_steps = beat
		var foot := _track(beat - 1)
		out.mark(Sprites.SOLE, foot, 0.36, 40.0, Color(0.55, 0.85, 1.0, 0.7), PI, 0.5)
		Audio.event("adim_toprak", foot)
	for side in 2:
		var own := walked / PACE
		var step := int(own) - (int(own) + side) % 2 # Bu ayağın son kalktığı adım.
		var from := _track(step - 2) if step >= 2 else SPOT + Vector3(-0.12 + 0.24 * side, 0, 0)
		var to := _track(mini(step, last)) if step >= 0 else from
		var k := smoothstep(0.0, 1.0, clampf(own - step, 0.0, 1.0)) if step >= 0 else 0.0
		_pair[side].position = from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.16 + 0.02, 0)
		_pair[side].rotation.x = -sin(k * PI) * 0.4
		_pair[side].scale = Vector3.ONE * clampf((last + 1.5 - own) / 2.0, 0.01, 1.0)
	if walked / PACE > last + 1.5:
		var end := _track(last)
		out.burst(Sprites.SPARK, Sprites.FACE, end + Vector3(0, 0.3, 0), 10, 1.0, 1.2, 0.13, Color(0.6, 0.9, 1.0), 1.0, -0.4)
		for boot in _pair:
			boot.queue_free()
		_pair.clear()
		_main.get_node("Emanetler").tell(tr("SIGN_BOOTS_GONE"))
		_leave_mark()

## `n`. adımın yeri: yol boyunca, sağlı sollu.
func _track(n: int) -> Vector3:
	var at := clampf(n / 3.0, 0.0, WAY.size() - 1.001)
	var from: Vector3 = WAY[int(at)]
	var to: Vector3 = WAY[int(at) + 1]
	return from.lerp(to, at - int(at)) + (to - from).normalized().cross(Vector3.UP) * (0.13 if n % 2 == 0 else -0.13)

## Duvardaki gölge: yıllarca önünde duran çizmelerin tozdan ve yosundan sakladığı yer; çevresi koyu, içi temiz.
func _shade() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shape := [Vector2(-0.1, 0.0), Vector2(0.17, 0.0), Vector2(0.18, 0.09), Vector2(0.07, 0.15), Vector2(0.07, 0.44), Vector2(-0.1, 0.44)]
	for side in 2:
		for layer: Array in [[1.22, Color(0.05, 0.07, 0.04, 0.7), 0.0], [1.0, Color(0.95, 0.86, 0.68, 0.95), 0.006]]:
			var ring := PackedVector2Array()
			for p: Vector2 in shape:
				ring.append((p - Vector2(0.02, 0.2)) * float(layer[0]) * 1.15 + Vector2(-0.24 + 0.36 * side, 0.3))
			for n: int in Geometry2D.triangulate_polygon(ring):
				st.set_color(layer[1])
				st.set_normal(Vector3.BACK)
				st.add_vertex(Vector3(ring[n].x, ring[n].y, layer[2]))
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = Vector3(SPOT.x, 0.02, -8.17)
	return node

## Kapıyı çizmesiz kapı ve iki çizme diye ayırır: birbirine değen üçgenler bir parçadır; bütünüyle REACH'in içinde kalan ve eşik taşı olmayan parça çizmedir.
static func split(source: Mesh) -> Dictionary:
	var bare := ArrayMesh.new()
	var boots := [SurfaceTool.new(), SurfaceTool.new()]
	var paint: Material
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var root := {} # Aynı yerdeki köşeler tek düğüm.
		var up: PackedInt32Array = range(spots.size())
		for i in spots.size():
			var key := Vector3i((spots[i] * 2000.0).round())
			up[i] = root.get_or_add(key, i)
		var find := func(i: int) -> int:
			while up[i] != i:
				up[i] = up[up[i]]
				i = up[i]
			return i
		for n in range(0, index.size(), 3):
			var a: int = find.call(index[n])
			up[find.call(index[n + 1])] = a
			up[find.call(index[n + 2])] = a
		var box := {}
		for i in spots.size():
			var r: int = find.call(i)
			box[r] = (box[r] as AABB).expand(spots[i]) if box.has(r) else AABB(spots[i], Vector3.ZERO)
		var keep := PackedInt32Array()
		var moved: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
		for n in range(0, index.size(), 3):
			var body: AABB = box[find.call(index[n])]
			if REACH.encloses(body) and body.end.y > 0.1:
				moved[0 if body.get_center().x < -1.31 else 1].append_array(index.slice(n, n + 3))
			else:
				keep.append_array(index.slice(n, n + 3))
		arrays[Mesh.ARRAY_INDEX] = keep
		bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		bare.surface_set_material(s, source.surface_get_material(s))
		for side in 2:
			if moved[side].is_empty():
				continue
			var part := arrays.duplicate()
			var shifted := spots.duplicate()
			for i in shifted.size():
				shifted[i] -= Vector3(-1.42 + 0.22 * side, 0.01, 0.68)
			part[Mesh.ARRAY_VERTEX] = shifted
			part[Mesh.ARRAY_INDEX] = moved[side]
			var one := ArrayMesh.new()
			one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part)
			paint = source.surface_get_material(s)
			boots[side].create_from(one, 0) # Kullanılmayan köşeler atılır.
			boots[side].optimize_indices_for_cache()
	return {"kapi": bare, "cizme": boots.map(func(st: SurfaceTool) -> Mesh:
		st.set_material(paint)
		return st.commit())}
