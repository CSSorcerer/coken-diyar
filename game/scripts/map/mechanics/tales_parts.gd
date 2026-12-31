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
