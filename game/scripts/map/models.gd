extends RefCounted
## Blender modellerine kimlikle erişim (MDL_xxx).

const Paint := preload("res://game/shaders/boya.gdshader")
const SETS := {"MDL_024": "mezarlik", "MDL_025": "kurye", "MDL_026": "tumsek", "MDL_027": "gozcu", "MDL_028": "toslayan", "MDL_029": "bekci",
	"MDL_030": "zindan", "MDL_031": "kasaba", "MDL_032": "satici", "MDL_033": "sifaci", "MDL_034": "bilge", "MDL_035": "esya", "MDL_036": "tuzak"} ## Boyanmış modellerin atlası.

static var _meshes := {}
static var _paints := {}

## `MDL_024:kemer` takımın tek parçasıdır.
static func mesh(id: String) -> Mesh:
	if id.contains(":") and not _meshes.has(id):
		var kit := id.get_slice(":", 0)
		var scene := instance(kit)
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			_meshes[kit + ":" + String(part.name)] = part.mesh
		scene.free()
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
			elif mat and mat.resource_name == "boya":
				part.mesh.surface_set_material(i, paint(SETS[id]))
			elif mat and mat.resource_name.begins_with("isik_"):
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.albedo_color = mat.emission * 1.6
				mat.emission_enabled = false
	return scene

## Bir atlasın ortak malzemesi: aynı takım tek malzemeyle çizilir.
static func paint(atlas: String) -> ShaderMaterial:
	if not _paints.has(atlas):
		var mat := ShaderMaterial.new()
		mat.shader = Paint
		mat.set_shader_parameter("renk", load("res://assets/textures/%s_renk.jpg" % atlas))
		mat.set_shader_parameter("kabartma", load("res://assets/textures/%s_kabartma.png" % atlas))
		mat.set_shader_parameter("kenar", 0.12 if atlas in ["mezarlik", "zindan", "kasaba"] else 0.32)
		# Kurye hep kendi fenerinin altında: boyası patlamasın.
		mat.set_shader_parameter("parlak", {"mezarlik": 1.35, "zindan": 1.35, "kasaba": 1.35, "kurye": 0.62}.get(atlas, 1.1))
		_paints[atlas] = mat
	return _paints[atlas]
