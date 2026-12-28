extends RefCounted
## Canavarın kendi boyanmış gövdesinden kesilen parçalar: diken, kabuk, göz, plaka, kürek. Yeni model ve indirme gerekmez.
## Kesim kemiğe göredir; bir kez yapılır ve saklanır.

const Models := preload("res://game/scripts/map/models.gd")
## Ad -> [kemikler, seçim, saplanır mı]. Seçim: "" hepsi, "sol"/"sag" yarısı, "tane:n" ayrık n. parça, "ust" sırt, "isik" yalnız parlayan.
const CUTS := {
	"MDL_026": {"kabuk": [["govde", "sirt"], "sol"], "yuz": [["yuz", "cene"], ""], "diken": [["sirt"], "tane:0"]},
	"MDL_027": {"goz": [["goz"], "isik"], "el": [["el_sag"], ""]},
	"MDL_028": {"plaka": [["gogus"], "ust_sol"], "kuyruk": [["kuyruk", "kuyruk2"], ""]},
	"MDL_029": {"kurek": [["kurek"], ""], "fener": [["fener"], ""], "kafa": [["kafa", "cene", "uc"], ""], "etek": [["etek_on"], ""]},
}

static var _done := {}

## İleri perdenin kesimi model verisindedir (`kesim`): burada yazılsaydı modeli ana pakete girerdi (tools/paketler.py).
static func cuts(model: String) -> Dictionary:
	if CUTS.has(model):
		return CUTS[model]
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/models/%s.json" % model))
	return data.get("kesim", {}) if data is Dictionary else {}

## Parça adı -> {"ag": Mesh, "orta": modeldeki yeri}.
static func of(model: String) -> Dictionary:
	if not _done.has(model):
		_done[model] = _cut(model)
	return _done[model]

static func drop(model: String) -> void:
	_done.erase(model)

static func _cut(model: String) -> Dictionary:
	var out := {}
	var scene := Models.instance(model)
	var body := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var bones := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var list := cuts(model)
	for part: String in list:
		var rule: Array = list[part]
		out[part] = _piece(body, bones, rule[0], rule[1])
	scene.free()
	return out

static func _piece(body: MeshInstance3D, bones: Skeleton3D, wanted: Array, pick: String) -> Dictionary:
	var mesh := ArrayMesh.new()
	var bits: Array = [] ## Yüzey -> [diziler, seçilen üçgenler]
	var box := AABB()
	for s in body.mesh.get_surface_count():
		var mat := body.mesh.surface_get_material(s)
		var glows := not mat is ShaderMaterial
		if (pick == "isik") != glows and not (glows and wanted == ["fener"]):
			continue
		var arrays := body.mesh.surface_get_arrays(s)
		var tris := _select(arrays, _owners(arrays, body.skin, bones), wanted, pick)
		if tris.is_empty():
			continue
		var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for v in tris:
			box = AABB(spots[v], Vector3.ZERO) if bits.is_empty() and box.size == Vector3.ZERO and box.position == Vector3.ZERO else box.expand(spots[v])
		bits.append([arrays, tris, mat, glows])
	var middle := box.get_center()
	if pick == "isik" and bits.size() > 1: # Göz akı ve bebeği tek yüzeyde, köşe renginde.
		return {"ag": _glowing(bits, middle), "orta": middle}
	for bit: Array in bits:
		var arrays: Array = bit[0]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _compact(arrays, bit[1], middle))
		mesh.surface_set_material(mesh.get_surface_count() - 1, _ember(bit[2]) if bit[3] else bit[2])
	return {"ag": mesh, "orta": middle}

static func _glowing(bits: Array, middle: Vector3) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bit: Array in bits:
		var color := Color((bit[2] as Material).resource_name.trim_prefix("isik_").left(6)).srgb_to_linear()
		for v: int in bit[1]:
			tool.set_color(color)
			tool.set_normal(bit[0][Mesh.ARRAY_NORMAL][v])
			tool.add_vertex(bit[0][Mesh.ARRAY_VERTEX][v] - middle)
	var mat := _ember(bits[0][2])
	mat.albedo_color = Color(1.3, 1.3, 1.3)
	var mesh := tool.commit()
	mesh.surface_set_material(0, mat)
	return mesh

## Köşe -> en ağır kemiğin adı.
static func _owners(arrays: Array, skin: Skin, bones: Skeleton3D) -> PackedStringArray:
	var bone: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weight: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	@warning_ignore("integer_division")
	var step := bone.size() / count
	var names := PackedStringArray()
	for n in skin.get_bind_count():
		names.append(skin.get_bind_name(n) if skin.get_bind_name(n) != &"" else StringName(bones.get_bone_name(skin.get_bind_bone(n))))
	var out := PackedStringArray()
	for v in count:
		var best := v * step
		for k in range(v * step, v * step + step):
			if weight[k] > weight[best]:
				best = k
		out.append(names[bone[best]])
	return out

static func _select(arrays: Array, owner: PackedStringArray, wanted: Array, pick: String) -> PackedInt32Array:
	var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var out := PackedInt32Array()
	for t in range(0, index.size(), 3):
		if not wanted.has(owner[index[t]]):
			continue
		var middle := (spots[index[t]] + spots[index[t + 1]] + spots[index[t + 2]]) / 3.0
		if pick.ends_with("sol") and middle.x < 0.0 or pick.ends_with("sag") and middle.x >= 0.0:
			continue
		if pick.begins_with("ust") and normals[index[t]].y < 0.1:
			continue
		out.append_array([index[t], index[t + 1], index[t + 2]])
	return _island(spots, out, int(pick.get_slice(":", 1))) if pick.begins_with("tane") else out

## Birbirine değmeyen adaların en uzunlarından `n`incisi: tek bir diken.
static func _island(spots: PackedVector3Array, tris: PackedInt32Array, n: int) -> PackedInt32Array:
	var root := {}
	var find := func(key: Vector3i) -> Vector3i:
		while root[key] != key:
			key = root[key]
		return key
	var name_of := func(v: int) -> Vector3i: return Vector3i((spots[v] * 2000.0).round())
	for v in tris:
		root[name_of.call(v)] = name_of.call(v)
	for t in range(0, tris.size(), 3):
		var a: Vector3i = find.call(name_of.call(tris[t]))
		for k in [1, 2]:
			root[find.call(name_of.call(tris[t + k]))] = a
	var groups := {}
	for t in range(0, tris.size(), 3):
		var key: Vector3i = find.call(name_of.call(tris[t]))
		if not groups.has(key):
			groups[key] = PackedInt32Array()
		var list: PackedInt32Array = groups[key]
		list.append_array([tris[t], tris[t + 1], tris[t + 2]])
		groups[key] = list
	var sorted: Array = groups.values()
	var tall := func(list: PackedInt32Array) -> float:
		var box := AABB(spots[list[0]], Vector3.ZERO)
		for v in list:
			box = box.expand(spots[v])
		return box.get_longest_axis_size()
	sorted.sort_custom(func(a: PackedInt32Array, b: PackedInt32Array) -> bool: return tall.call(a) > tall.call(b))
	return sorted[mini(n, sorted.size() - 1)]

## Yalnız kullanılan köşeler; iki yüzü de görünsün diye ters üçgenler de eklenir (kabuğun içi).
static func _compact(arrays: Array, tris: PackedInt32Array, middle: Vector3) -> Array:
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	var map := {}
	var order := PackedInt32Array()
	var index := PackedInt32Array()
	for v in tris:
		if not map.has(v):
			map[v] = order.size()
			order.append(v)
		index.append(map[v])
	var spots := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var tangents := PackedFloat32Array()
	var has_tangent: bool = arrays[Mesh.ARRAY_TANGENT] != null
	for v in order:
		spots.append(arrays[Mesh.ARRAY_VERTEX][v] - middle)
		normals.append(arrays[Mesh.ARRAY_NORMAL][v])
		uvs.append(arrays[Mesh.ARRAY_TEX_UV][v] if arrays[Mesh.ARRAY_TEX_UV] != null else Vector2.ZERO)
		if has_tangent:
			tangents.append_array((arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).slice(v * 4, v * 4 + 4))
	var front := index.size()
	for t in range(0, front, 3):
		index.append_array([index[t], index[t + 2], index[t + 1]])
	out[Mesh.ARRAY_VERTEX] = spots
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	if has_tangent:
		out[Mesh.ARRAY_TANGENT] = tangents
	out[Mesh.ARRAY_INDEX] = index
	return out

## Parlayan yüzey, parçanın rengiyle söner.
static func _ember(mat: Material) -> StandardMaterial3D:
	var out := StandardMaterial3D.new()
	out.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	out.vertex_color_use_as_albedo = true
	out.albedo_color = Color(mat.resource_name.trim_prefix("isik_").left(6)) * 1.3
	return out
