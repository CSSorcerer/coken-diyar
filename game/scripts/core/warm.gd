extends RefCounted
## Perde arkası ısıtma (boot.gd): ekran kartı bir gölgelendiriciyi ilk çizimde derler, oyun o anda takılırdı.
## Sahnede kurulu her ayrı çizim türünden (saklı ya da boş olanlar dahil: yetenek, toz, leke, hayalet, ganimet) bir tane,
## bir kez kahramanın ışığında, bir kez fenersiz çizdirilir. Yeni efekt sahnede kuruluysa kendiliğinden ısınır.
## Derleme ışığa ve çözünürlüğe göre ayrılır: ay ısınırken de yanmalı, küçültülmüş görüntü ayrıca ısınmalı (oyunda gerekenin aynısı olsun).

const SMALL := 0.2
const LAYER := 1 << 19 ## Yalnız ısınanların katmanı.
const DARK := 1 << 18 ## Fenerlerin aydınlatmadığı ısınanlar: fenersiz çeşit ayrıca derlenir.
const SHRUNK := 0.85 ## Küçültülmüş görüntünün denendiği oran.
const GAP := 0.1 ## Arka planda iki ısıtma arası (sn).

static var busy := false ## Küçültülmüş görüntü daha ısınmadı: çözünürlük inmeden bitmesi beklenir (fx/auto_quality.gd).
static var wanted := false ## Aygıt yavaş, çözünürlük inecek: kasabada oynanırken de ısıtılır.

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
	# Isınanlar küçük bir yan görüntünün içinde durur: aynı dünyadadırlar, ama asıl kamera onları yalnız şimdi görür.
	var side := SubViewport.new()
	side.size = Vector2i(64, 64)
	side.render_target_update_mode = SubViewport.UPDATE_DISABLED
	main.add_child(side)
	var all: Array[Node3D] = []
	for kind: Array in kinds.values():
		for layer: int in [LAYER, DARK]:
			var node := Node3D.new()
			var shape := _copy(kind[0], kind[1], Transform3D(Basis.from_scale(Vector3.ONE * SMALL), Vector3.ZERO))
			shape.layers = layer
			node.add_child(shape)
			node.visible = false
			side.add_child(node)
			all.append(node)
	for lamp: Light3D in main.find_children("*", "Light3D", true, false):
		lamp.layers |= LAYER
		if not lamp is DirectionalLight3D: # Ay ikisini de aydınlatır.
			lamp.light_cull_mask &= ~DARK
	# Kamera bu sırada yalnız ısınanları görür: sahnenin kendisi derlemeyi tek kareye yığmaz.
	var camera := main.get_viewport().get_camera_3d()
	var sight := camera.cull_mask & ~(LAYER | DARK)
	camera.cull_mask = LAYER | DARK
	for n in all.size():
		all[n].global_position = hero.global_position
		all[n].visible = true
		await tree.process_frame
		all[n].visible = false
		if tell.is_valid():
			tell.call(float(n + 1) / all.size())
	# Yavaş aygıtta çözünürlük kendiliğinden iner (fx/auto_quality.gd): küçük görüntünün büyütülmesi de ilk kez burada olsun.
	var view := main.get_viewport()
	var size := view.scaling_3d_scale
	view.scaling_3d_scale = size * SHRUNK
	await tree.process_frame
	await tree.process_frame
	view.scaling_3d_scale = size
	camera.cull_mask = sight
	await tree.process_frame
	var env := camera.get_world_3d().environment
	if size == 1.0 and not (env.glow_enabled or env.ssao_enabled or env.adjustment_enabled): # Üçü de görüntüyü ayrı dokuya çizdirir: derleme zaten aynıdır.
		_shrunk(main, side, all, hero)
	else:
		side.queue_free()

## Parlama kapalıyken küçültülmüş görüntü bütün çizimlerin başka derlemesidir. Açılış uzamasın diye oyun
## duruyorken (menü) yan görüntüde birer birer ısınır; oynanırken yalnız gerekiyorsa ve kasabada. Bölgede hiç.
static func _shrunk(main: Node, side: SubViewport, all: Array[Node3D], hero: Node3D) -> void:
	busy = true
	wanted = false
	var tree := main.get_tree()
	side.scaling_3d_scale = SHRUNK
	var eye := Camera3D.new()
	eye.cull_mask = LAYER | DARK
	side.add_child(eye)
	for node in all:
		await tree.create_timer(GAP).timeout
		while is_instance_valid(main) and not tree.paused and not (wanted and main.town.inside):
			await tree.process_frame
		if not is_instance_valid(side): # Sahne yeniden kuruldu.
			busy = false
			return
		eye.global_position = hero.global_position + Vector3(0, 6, 6)
		eye.look_at(hero.global_position)
		node.global_position = hero.global_position
		node.visible = true
		side.render_target_update_mode = SubViewport.UPDATE_ONCE
		await tree.process_frame
		if not is_instance_valid(side):
			busy = false
			return
		node.visible = false
	side.queue_free()
	busy = false

static func _mesh_of(source: Node) -> Mesh:
	if source is MultiMeshInstance3D:
		return source.multimesh.mesh if source.multimesh else null
	return source.mesh if source is MeshInstance3D or source is CPUParticles3D else null # İskeletli ağ da aynı derlemeyle çizilir.

## Aynı anahtar aynı derlemedir: çizim yolu + yüzeylerin gölgelendiricisi (hazır malzemede kendisi).
static func _key(source: Node, mesh: Mesh) -> String:
	var out := "m"
	if source is MultiMeshInstance3D:
		out = "c%d%d" % [int(source.multimesh.use_colors), int(source.multimesh.use_custom_data)]
	elif source is CPUParticles3D:
		out = "c11"
	for s in mesh.get_surface_count():
		var mat: Material = source.material_override if source.material_override else (source.get_surface_override_material(s) if source is MeshInstance3D and source.get_surface_override_material(s) else mesh.surface_get_material(s))
		if mat is ShaderMaterial and mat.shader:
			out += "|" + str(mat.shader.get_rid().get_id())
		elif mat is BaseMaterial3D:
			out += "|%d.%d.%d.%d.%d.%d.%d" % [mat.transparency, mat.blend_mode, mat.shading_mode, int(mat.vertex_color_use_as_albedo), mat.billboard_mode, mat.cull_mode, int(mat.disable_fog)]
	return out if out.contains("|") else ""

static func _copy(source: Node, mesh: Mesh, at: Transform3D) -> Node3D:
	var node: GeometryInstance3D
	if not source is MeshInstance3D: # Toz zerreleri de çoğul çizilir.
		var many: MultiMesh = source.multimesh if source is MultiMeshInstance3D else null
		var one := MultiMesh.new()
		one.transform_format = many.transform_format if many else MultiMesh.TRANSFORM_3D
		one.use_colors = many == null or many.use_colors
		one.use_custom_data = many == null or many.use_custom_data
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
