extends RefCounted
## İskeletli modeli MultiMesh'e hazırlar: bütün kliplerin kemik pozları tek küçük dokuya yazılır.
## Böylece yüzlerce canavar tek çizimle, her biri kendi pozunda durur (GDD 11).

const Models := preload("res://game/scripts/map/models.gd")
const FPS := 30.0
const KEEP := 0.45 ## Sade modelde kalacak en az üçgen oranı.
const PACK := 32 ## UV2.x = ilk kemik * PACK + ikinci kemik.

static var _sets := {}

## {"mesh": Mesh, "lean": zayıf aygıt için az üçgenli hâli, "clips": {ad: {"row": ilk satır, "frames": kare, "length": sn}}, "texture": poz dokusu}
static func of(id: String) -> Dictionary:
	if not _sets.has(id):
		_sets[id] = _bake(id)
	return _sets[id]

static func _bake(id: String) -> Dictionary:
	var scene := Models.instance(id)
	var body := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var bones := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var anim := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clips := {}
	var rows: Array[PackedFloat32Array] = []
	for clip: String in anim.get_animation_list():
		var a := anim.get_animation(clip)
		var frames := maxi(roundi(a.length * FPS), 1)
		clips[clip] = {"row": rows.size(), "frames": frames, "length": a.length}
		# Son kare iki kez yazılır: gölgelendirici hep bir sonraki satırı da okur.
		for f in frames + 2:
			rows.append(_row(bones, body.skin, a, minf(f / FPS, a.length)))
	var data := PackedFloat32Array()
	for row in rows:
		data.append_array(row)
	var image := Image.create_from_data(body.skin.get_bind_count() * 3, rows.size(), false, Image.FORMAT_RGBAF, data.to_byte_array())
	var texture := ImageTexture.create_from_image(image)
	var mesh := _mesh(body.mesh, texture)
	var lean := _mesh(body.mesh, texture, true)
	scene.free()
	return {"mesh": mesh, "lean": lean, "clips": clips, "texture": texture}

## Bir andaki bütün kemik matrisleri; kemik başına üç satır.
static func _row(bones: Skeleton3D, skin: Skin, a: Animation, time: float) -> PackedFloat32Array:
	bones.reset_bone_poses()
	for t in a.get_track_count():
		var bone := bones.find_bone(a.track_get_path(t).get_concatenated_subnames())
		if bone < 0:
			continue
		match a.track_get_type(t):
			Animation.TYPE_POSITION_3D:
				bones.set_bone_pose_position(bone, a.position_track_interpolate(t, time))
			Animation.TYPE_ROTATION_3D:
				bones.set_bone_pose_rotation(bone, a.rotation_track_interpolate(t, time))
			Animation.TYPE_SCALE_3D:
				bones.set_bone_pose_scale(bone, a.scale_track_interpolate(t, time))
	# Sahne ağacı dışında get_bone_global_pose güncellenmiyor; zincir elle çarpılır (üst kemik hep önce gelir).
	var world: Array[Transform3D] = []
	for bone in bones.get_bone_count():
		var parent := bones.get_bone_parent(bone)
		world.append(bones.get_bone_pose(bone) if parent < 0 else world[parent] * bones.get_bone_pose(bone))
	var out := PackedFloat32Array()
	for n in skin.get_bind_count():
		var bone := skin.get_bind_bone(n)
		if bone < 0:
			bone = bones.find_bone(skin.get_bind_name(n))
		var m := world[bone] * skin.get_bind_pose(n)
		for axis in 3:
			out.append_array([m.basis.x[axis], m.basis.y[axis], m.basis.z[axis], m.origin[axis]])
	return out

## Kemik bilgisini UV2'ye taşır; malzemeleri poz okuyanlarla değiştirir.
static func _mesh(source: Mesh, texture: Texture2D, lean := false) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var all := [] ## Bütün yüzeyler tek yüzeyde: canavar türü başına tek çizim.
	all.resize(Mesh.ARRAY_MAX)
	var paint: Material = null
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var bone: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weight: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		@warning_ignore("integer_division")
		var step := bone.size() / count
		var packed := PackedVector2Array()
		packed.resize(count)
		for v in count:
			# Ağırlıklar büyükten küçüğe sıralı olmayabilir.
			var a := v * step
			var b := v * step + 1
			for k in range(v * step, v * step + step):
				if weight[k] > weight[a]:
					a = k
			b = a
			for k in range(v * step, v * step + step):
				if k != a and (b == a or weight[k] > weight[b]):
					b = k
			var total := weight[a] + weight[b]
			packed[v] = Vector2(bone[a] * PACK + bone[b], weight[a] / total if total > 0.0 else 1.0)
		if lean:
			arrays[Mesh.ARRAY_INDEX] = _fewer(source, s, arrays[Mesh.ARRAY_INDEX])
		arrays[Mesh.ARRAY_TEX_UV2] = packed
		arrays[Mesh.ARRAY_BONES] = null
		arrays[Mesh.ARRAY_WEIGHTS] = null
		var mat := source.surface_get_material(s)
		if mat is ShaderMaterial:
			paint = mat
		else: # Parlayan yüzey rengini UV'de taşır (boya.gdshaderinc, POZLU).
			var color := Color(mat.resource_name.trim_prefix("isik_").left(6))
			var glow := PackedVector2Array()
			glow.resize(count)
			glow.fill(Vector2(2.0 + color.r * 0.9, floorf(color.g * 255.0) + 0.05 + color.b * 0.9))
			arrays[Mesh.ARRAY_TEX_UV] = glow
		_join(all, arrays, count)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	mesh.surface_set_material(0, _posed(paint, texture))
	mesh.custom_aabb = source.get_aabb().grow(1.0)
	return mesh

static func _join(all: Array, more: Array, count: int) -> void:
	var start: int = (all[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if all[Mesh.ARRAY_VERTEX] else 0
	for kind: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_INDEX]:
		var part: Variant = more[kind]
		if kind == Mesh.ARRAY_TANGENT and part == null: # Parlayan yüzeyde kabartma yok.
			part = PackedFloat32Array()
			part.resize(count * 4)
			part.fill(1.0)
		if kind == Mesh.ARRAY_INDEX:
			for n in part.size():
				part[n] += start
		if all[kind] == null:
			all[kind] = part
		else:
			all[kind].append_array(part)

## İçe aktarırken hazırlanan sade üçgen listelerinden, en az yarısını koruyan en küçüğü.
static func _fewer(source: Mesh, s: int, full: PackedInt32Array) -> PackedInt32Array:
	var best := full
	var info := RenderingServer.mesh_get_surface(source.get_rid(), s)
	for lod: Dictionary in info.get("lods", []):
		var bytes: PackedByteArray = lod["index_data"]
		var wide := int(info["vertex_count"]) > 65536
		var list := PackedInt32Array()
		@warning_ignore("integer_division")
		list.resize(bytes.size() / (4 if wide else 2))
		for n in list.size():
			list[n] = bytes.decode_u32(n * 4) if wide else bytes.decode_u16(n * 2)
		if list.size() >= full.size() * KEEP and list.size() < best.size():
			best = list
	return best

static func _posed(mat: Material, texture: Texture2D) -> ShaderMaterial:
	var out := ShaderMaterial.new()
	out.shader = load("res://game/shaders/boya_poz.gdshader")
	for key: String in ["renk", "kabartma", "kenar", "parlak"]:
		out.set_shader_parameter(key, (mat as ShaderMaterial).get_shader_parameter(key))
	out.set_shader_parameter("pozlar", texture)
	return out
