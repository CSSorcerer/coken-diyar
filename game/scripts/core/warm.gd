extends RefCounted
## Perde arkası ısıtma (boot.gd): ekran kartı bir gölgelendiriciyi ilk çizimde derler, oyun o anda takılırdı.
## Sahnede kurulu her ayrı çizim türünden (saklı ya da boş olanlar dahil: yetenek, toz, leke, hayalet, ganimet) bir tane,
## bir kez kahramanın ışığında, bir kez ışıksız yerde çizdirilir. Yeni efekt sahnede kuruluysa kendiliğinden ısınır.

const SMALL := 0.2
const LAYER := 1 << 19 ## Yalnız ısınanların katmanı.
const DARK := Vector3(-9, 0, -6) ## Işıkların erişmediği, kameranın gördüğü yer: ışıksız çeşit ayrıca derlenir.

static func run(main: Node, tell := Callable()) -> void:
	var tree := main.get_tree()
	var hero: Node3D = main.get("player")
	var kinds := {} ## Anahtar -> [kaynak, ağ].
	var known := {} ## Yüzey yüzey: parçaları zaten ısınan model yeniden çizilmez.
	for source: Node in main.find_children("*", "GeometryInstance3D", true, false):
		var mesh := _mesh_of(source)
		if mesh and mesh.get_surface_count() > 0 and source.layers & 1:
			var key := _key(source, mesh)
			var parts := Array(key.split("|")).slice(1).map(func(part: String) -> String: return key.get_slice("|", 0) + part)
			if not known.has_all(parts):
				kinds[key] = [source, mesh]
				for part: String in parts:
					known[part] = true
	# Kamera bu sırada yalnız ısınanları görür: sahnenin kendisi derlemeyi tek kareye yığmaz.
	var camera := main.get_viewport().get_camera_3d()
	var lamps := main.find_children("*", "OmniLight3D", true, false) + main.find_children("*", "SpotLight3D", true, false)
	for lamp: Light3D in lamps:
		lamp.layers |= LAYER
	var sight := camera.cull_mask
	camera.cull_mask = LAYER
	for n in kinds.size():
		var source: Node = kinds.values()[n][0]
		var pair: Array[Node3D] = []
		for offset: Vector3 in [Vector3.ZERO, DARK]:
			var node := _copy(source, kinds.values()[n][1], Transform3D(Basis.from_scale(Vector3.ONE * SMALL), hero.global_position + offset))
			node.layers = LAYER
			main.add_child(node)
			pair.append(node)
		await tree.process_frame
		for node in pair:
			node.queue_free()
		if tell.is_valid():
			tell.call(float(n + 1) / kinds.size())
	camera.cull_mask = sight
	for lamp: Light3D in lamps:
		if is_instance_valid(lamp):
			lamp.layers &= ~LAYER
	# Yavaş aygıtta çözünürlük kendiliğinden iner (fx/auto_quality.gd): küçük görüntünün büyütülmesi de ilk kez burada olsun.
	var view := main.get_viewport()
	var size := view.scaling_3d_scale
	view.scaling_3d_scale = size * 0.85
	await tree.process_frame
	await tree.process_frame
	view.scaling_3d_scale = size
	await tree.process_frame

static func _mesh_of(source: Node) -> Mesh:
	if source is MultiMeshInstance3D:
		return source.multimesh.mesh if source.multimesh else null
	return source.mesh if source is MeshInstance3D and source.skin == null else null

## Aynı anahtar aynı derlemedir: çizim yolu + yüzeylerin gölgelendiricisi (hazır malzemede kendisi).
static func _key(source: Node, mesh: Mesh) -> String:
	var out := "m"
	if source is MultiMeshInstance3D:
		out = "c%d%d" % [int(source.multimesh.use_colors), int(source.multimesh.use_custom_data)]
	for s in mesh.get_surface_count():
		var mat: Material = source.material_override if source.material_override else (source.get_surface_override_material(s) if source is MeshInstance3D and source.get_surface_override_material(s) else mesh.surface_get_material(s))
		if mat is ShaderMaterial and mat.shader:
			out += "|" + str(mat.shader.get_rid().get_id())
		elif mat is BaseMaterial3D:
			out += "|%d.%d.%d.%d.%d" % [mat.transparency, mat.blend_mode, mat.shading_mode, int(mat.vertex_color_use_as_albedo), mat.billboard_mode]
	return out if out.contains("|") else ""

static func _copy(source: Node, mesh: Mesh, at: Transform3D) -> Node3D:
	var node: GeometryInstance3D
	if source is MultiMeshInstance3D:
		var one := MultiMesh.new()
		one.transform_format = source.multimesh.transform_format
		one.use_colors = source.multimesh.use_colors
		one.use_custom_data = source.multimesh.use_custom_data
		one.mesh = mesh
		one.instance_count = 1
		one.set_instance_transform(0, at)
		if one.use_colors:
			one.set_instance_color(0, Color.WHITE)
		node = MultiMeshInstance3D.new()
		node.multimesh = one
	else:
		node = MeshInstance3D.new()
		node.mesh = mesh
		node.transform = at
	node.material_override = source.material_override
	node.cast_shadow = source.cast_shadow
	return node
