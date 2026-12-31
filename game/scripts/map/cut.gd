extends RefCounted
## Tek ağ olarak pişmiş süsten bir parçayı ayırır (kapının önündeki çizme, arabanın tekeri): oynasın diye yeni model indirilmez.
## Birbirine değen üçgenler bir gövdedir; bütünüyle `box` içinde kalan gövdeler ayrılır, yeni ağın sıfırı `pivot` olur.

const BOOTS := [AABB(Vector3(-1.66, -0.05, 0.36), Vector3(0.4, 0.62, 0.66)), AABB(Vector3(-1.37, -0.05, 0.36), Vector3(0.4, 0.62, 0.66))] ## MDL_104 kapısındaki sol ve sağ çizme; eşik taşı ikisinden de geniştir, kalır.

static func out(source: Mesh, box: AABB, pivot: Vector3) -> Dictionary:
	var rest := ArrayMesh.new()
	var piece := ArrayMesh.new()
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var up := _bodies(spots, index)
		var size := {}
		for i in spots.size():
			size[up[i]] = (size[up[i]] as AABB).expand(spots[i]) if size.has(up[i]) else AABB(spots[i], Vector3.ZERO)
		var keep := PackedInt32Array()
		var moved := PackedInt32Array()
		for n in range(0, index.size(), 3):
			(moved if box.encloses(size[up[index[n]]]) else keep).append_array(index.slice(n, n + 3))
		_add(rest, arrays, keep, Vector3.ZERO, source.surface_get_material(s))
		_add(piece, arrays, moved, pivot, source.surface_get_material(s))
	return {"kalan": rest, "parca": piece}

## Köşe -> gövdesinin baş köşesi. Aynı yerdeki köşeler (boya dikişi) tek sayılır.
static func _bodies(spots: PackedVector3Array, index: PackedInt32Array) -> PackedInt32Array:
	var up := PackedInt32Array(range(spots.size()))
	var first := {}
	for i in spots.size():
		up[i] = first.get_or_add(Vector3i((spots[i] * 2000.0).round()), i)
	for n in index.size():
		if n % 3 == 0:
			continue
		var a := _root(up, index[n])
		var b := _root(up, index[n - 1])
		up[maxi(a, b)] = mini(a, b)
	for i in up.size():
		up[i] = _root(up, i)
	return up

static func _root(up: PackedInt32Array, i: int) -> int:
	while up[i] != i:
		i = up[i]
	return i

## Yalnız kullanılan köşeler taşınır.
static func _add(to: ArrayMesh, arrays: Array, index: PackedInt32Array, pivot: Vector3, paint: Material) -> void:
	if index.is_empty():
		return
	var at := {} # Eski köşe -> yeni sırası.
	var list := index.duplicate()
	for n in list.size():
		list[n] = at.get_or_add(index[n], at.size())
	var total: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var part: Array = []
	part.resize(Mesh.ARRAY_MAX)
	for kind in Mesh.ARRAY_INDEX:
		if arrays[kind] == null or arrays[kind].is_empty():
			continue
		var from: Variant = arrays[kind]
		var wide: int = from.size() / total
		var own: Variant = from.duplicate()
		own.resize(at.size() * wide)
		for old: int in at:
			for k in wide:
				own[int(at[old]) * wide + k] = from[old * wide + k] - pivot if kind == Mesh.ARRAY_VERTEX else from[old * wide + k]
		part[kind] = own
	part[Mesh.ARRAY_INDEX] = list
	to.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part)
	to.surface_set_material(to.get_surface_count() - 1, paint)
