extends RefCounted
## Boyanmış bölgenin otları: karo aralarında öbekler, tek çizim.

const COUNT := 260

static func build(room: Node3D, mat: Material, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _tuft()
	mm.instance_count = COUNT
	var solid: Array[int] = []
	for i: int in room.grid.state.size():
		if room.grid.state[i] == room.TileGrid.SAGLAM or room.grid.state[i] == room.TileGrid.SUTUN:
			solid.append(i)
	for n in COUNT:
		# Ot karo aralarında ve öbek öbek biter.
		var tile := solid[(n / 9 * 37 + n % 3) % solid.size()]
		var side := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.82, 1.0)
		var along := rng.randf_range(-1.0, 1.0)
		var at: Vector3 = room.tile_center(tile) + (Vector3(side, -0.04, along) if rng.randf() < 0.5 else Vector3(along, -0.04, side))
		mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.25)), at))
		mm.set_instance_color(n, Color(0.30, 0.52, 0.42).lerp(Color(0.62, 0.58, 0.36), rng.randf() * rng.randf()))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

## Yedi yapraklı ot öbeği.
static func _tuft() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in 7:
		var a := n * 0.9 + 0.3
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * 0.022
		var root := out * 0.05
		var high := 0.2 + (n * 5 % 7) * 0.035
		var points: Array = [[root - side, 0.0], [root + side, 0.0], [root + out * 0.05 + Vector3(0, high * 0.6, 0) + side * 0.7, 0.6], [root + out * 0.05 + Vector3(0, high * 0.6, 0) - side * 0.7, 0.6], [root + out * 0.16 + Vector3(0, high, 0), 1.0]]
		for k: int in [0, 1, 2, 0, 2, 3, 3, 2, 4]:
			tool.set_uv(Vector2(0, points[k][1]))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(points[k][0])
	return tool.commit()
