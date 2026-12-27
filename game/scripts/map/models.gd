extends RefCounted
## Blender modellerine kimlikle erişim (MDL_xxx).

static var _meshes := {}

static func mesh(id: String) -> Mesh:
	if not _meshes.has(id):
		var scene := instance(id)
		_meshes[id] = (scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		scene.free()
	return _meshes[id]

## Parçalı modelin kopyası.
static func instance(id: String) -> Node3D:
	var scene: Node3D = (load("res://assets/models/%s.glb" % id) as PackedScene).instantiate()
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		# İçe aktarıcı köşe rengini her zaman açmıyor.
		for i in part.mesh.get_surface_count():
			var mat := part.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and mat.resource_name == "renk":
				mat.vertex_color_use_as_albedo = true
	return scene
