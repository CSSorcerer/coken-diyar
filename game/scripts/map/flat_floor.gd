extends MultiMeshInstance3D
## Geçici düz zemin. T-D03'te çöken karo ızgarası gelecek.

const COUNT := 12

func build(tile_size: float) -> float:
	var box := BoxMesh.new()
	box.size = Vector3(tile_size * 0.96, 0.4, tile_size * 0.96)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	box.material = mat

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = box
	mm.instance_count = COUNT * COUNT
	var half := COUNT * tile_size * 0.5
	for i in COUNT * COUNT:
		var x := i % COUNT
		var z := i / COUNT
		var pos := Vector3((x + 0.5) * tile_size - half, -0.2, (z + 0.5) * tile_size - half)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))
		var light := (x + z) % 2 == 0
		mm.set_instance_color(i, Color(0.42, 0.46, 0.65) if light else Color(0.34, 0.38, 0.55))
	multimesh = mm
	return half
