extends RefCounted
## Blender modellerine kimlikle erişim (MDL_xxx).

static var _meshes := {}

static func mesh(id: String) -> Mesh:
	if not _meshes.has(id):
		var scene: Node = (load("res://assets/models/%s.glb" % id) as PackedScene).instantiate()
		_meshes[id] = (scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		scene.free()
		# İçe aktarıcı köşe rengini her zaman açmıyor.
		for i in _meshes[id].get_surface_count():
			var mat := _meshes[id].surface_get_material(i) as StandardMaterial3D
			if mat and mat.resource_name == "renk":
				mat.vertex_color_use_as_albedo = true
	return _meshes[id]
