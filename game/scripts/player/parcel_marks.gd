extends Node3D
## Kolinin geçirdiği denemeler (GDD 19 "koli"): ikinci denemede ipi mavi ve yeni, üstünde ikinci damga; son bildirimde ip kırmızı, üç damga,
## bir köşesi ezilip bezle bağlanmış, ipin altından fenerin ışığı sızar. Koli her kahramanda başka yerde ve boydadır: kutusu modelden ölçülür.

const World := preload("res://game/scripts/core/world.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const CORD := [Color(0.32, 0.2, 0.1), Color(0.2, 0.3, 0.62), Color(0.55, 0.1, 0.07)]
const WAX := Color(0.5, 0.05, 0.035)
const CLOTH := Color(0.42, 0.36, 0.3)
const LEAK := Color(1.0, 0.62, 0.2)

var warm := 0.0 ## Koliye dokunulunca kabarır, söner (town/life_elif.gd).
var _halo: MeshInstance3D
var _clock := 0.0

## İlk denemede hiçbir şey kurulmaz.
## `known`: CHR `govde.koli_kutu` [orta x, y, z, boy x, y, z]; koli kemiğinde başka yük de varsa ölçü yerine bu kullanılır.
static func dress(bones: Skeleton3D, known: Array = []) -> Node3D:
	var bone := bones.find_bone("koli")
	if World.tier == 0 or bone < 0:
		return null
	var box := AABB()
	if known.is_empty():
		box = measure(bones, bone)
	else:
		box.size = Vector3(known[3], known[4], known[5])
		box.position = Vector3(known[0], known[1], known[2]) - box.size * 0.5
	if box.size == Vector3.ZERO:
		return null
	var held := BoneAttachment3D.new()
	bones.add_child(held)
	held.bone_idx = bone
	var marks: Node3D = (load("res://game/scripts/player/parcel_marks.gd") as GDScript).new()
	marks.transform = bones.get_bone_global_rest(bone).affine_inverse()
	marks._build(box, World.tier)
	held.add_child(marks)
	return marks

## Koli kemiğine bağlı köşelerin kutusu, duruş hâlinde. Kapağı ve ipi taşan uçlar yüzünden ortadan yüzde doksanı alınır.
static func measure(bones: Skeleton3D, bone: int) -> AABB:
	var axis: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	for node: MeshInstance3D in bones.find_children("*", "MeshInstance3D", true, false):
		if node.skin == null:
			continue
		var bind := -1
		for k in node.skin.get_bind_count():
			if node.skin.get_bind_bone(k) == bone or node.skin.get_bind_name(k) == bones.get_bone_name(bone):
				bind = k
		for s in node.mesh.get_surface_count():
			var parts := node.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = parts[Mesh.ARRAY_VERTEX]
			var owners: PackedInt32Array = parts[Mesh.ARRAY_BONES] if parts[Mesh.ARRAY_BONES] != null else PackedInt32Array()
			var step := owners.size() / maxi(points.size(), 1)
			for v in points.size() if step > 0 else 0:
				if owners[v * step] == bind:
					for k in 3:
						axis[k].append(points[v][k])
	if axis[0].is_empty():
		return AABB()
	var low := Vector3.ZERO
	var high := Vector3.ZERO
	for k in 3:
		axis[k].sort()
		low[k] = axis[k][int(axis[k].size() * 0.05)]
		high[k] = axis[k][int(axis[k].size() * 0.95)]
	return AABB(low, high - low)

func _build(box: AABB, tier: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid := box.get_center()
	var wide := minf(minf(box.size.x, box.size.y), box.size.z)
	var cord := wide * 0.075
	var skin := box.size + Vector3.ONE * wide * 0.05 # İp koliye oturur, içine gömülmez.
	for spot: Array in [[Vector3(skin.x, cord, cord), Vector3(0, 1, 0)], [Vector3(skin.x, cord, cord), Vector3(0, -1, 0)], [Vector3(cord, skin.y, cord), Vector3(1, 0, 0)], [Vector3(cord, skin.y, cord), Vector3(-1, 0, 0)],
		[Vector3(cord, cord, skin.z), Vector3(0, 1, 0)], [Vector3(cord, cord, skin.z), Vector3(0, -1, 0)], [Vector3(cord, skin.y, cord), Vector3(0, 0, 1)], [Vector3(cord, skin.y, cord), Vector3(0, 0, -1)]]:
		_block(st, mid + spot[1] * skin * 0.5, spot[0], CORD[tier])
	_block(st, mid + Vector3(0, skin.y * 0.5 + cord * 0.8, 0), Vector3(2.6, 1.6, 2.6) * cord, CORD[tier].lightened(0.12)) # Düğüm
	for n in tier + 1: # Damgalar: mum, biri ötekinin ucuna basmış. Üstte ve arkada.
		var off := Vector2(-0.24 + n * 0.23, 0.2 - (n % 2) * 0.3)
		_seal(st, mid + Vector3(off.x * box.size.x, skin.y * 0.5, off.y * box.size.z), Vector3.UP, wide * 0.17)
		_seal(st, mid + Vector3(-off.x * box.size.x, off.y * box.size.y, -skin.z * 0.5), Vector3.FORWARD, wide * 0.17)
	if tier == 2: # Ezik köşe: üstü bezle bağlı, içe çökmüş.
		var corner := mid + Vector3(0.44, 0.4, -0.44) * box.size
		_block(st, corner, box.size * Vector3(0.3, 0.32, 0.3), CLOTH, Basis.from_euler(Vector3(0.5, 0.6, 0.35)))
		_block(st, corner + Vector3(0.02, -0.02, -0.02) * wide, box.size * Vector3(0.34, 0.07, 0.34), CORD[2].darkened(0.3), Basis.from_euler(Vector3(0.5, 0.6, 0.35)))
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.6
	paint.metallic_specular = 0.3
	st.set_material(paint)
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	add_child(node)
	if tier == 2:
		_halo = Glow.disc(Color(LEAK, 0.34), wide * 4.4)
		_halo.material_override = _halo.material_override.duplicate()
		(_halo.material_override as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		(_halo.mesh as PlaneMesh).orientation = PlaneMesh.FACE_Z
		_halo.position = mid
		add_child(_halo)

## Fenerin ışığı ipin altından sızar; kolinin nabzı gibi.
func _process(delta: float) -> void:
	_clock += delta
	warm = move_toward(warm, 0.0, delta * 0.5)
	if _halo:
		(_halo.material_override as StandardMaterial3D).albedo_color.a = 0.28 + 0.07 * sin(_clock * 1.9) + 0.03 * sin(_clock * 7.0) + warm * 0.6
	elif warm <= 0.0:
		set_process(false)

func touch() -> void:
	warm = 1.0
	set_process(true)

static func _block(st: SurfaceTool, at: Vector3, size: Vector3, tint: Color, turn := Basis.IDENTITY) -> void:
	var cube := BoxMesh.new()
	cube.size = size
	_add(st, cube, Transform3D(turn, at), tint)

static func _seal(st: SurfaceTool, at: Vector3, face: Vector3, radius: float) -> void:
	var turn := Basis(Quaternion(Vector3.UP, face)) if face != Vector3.UP else Basis.IDENTITY
	for ring: Array in [[1.0, 0.16, 0.0, 0.0], [0.72, 0.1, 0.1, 0.09]]:
		var tube := CylinderMesh.new()
		tube.bottom_radius = radius * float(ring[0])
		tube.top_radius = radius * float(ring[0]) * 0.9
		tube.height = radius * float(ring[1])
		tube.radial_segments = 10
		tube.rings = 0
		_add(st, tube, Transform3D(turn, at + face * radius * float(ring[2])), WAX.lightened(ring[3]))

static func _add(st: SurfaceTool, mesh: PrimitiveMesh, at: Transform3D, tint: Color) -> void:
	var parts := mesh.get_mesh_arrays()
	var points: PackedVector3Array = parts[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = parts[Mesh.ARRAY_NORMAL]
	for i: int in parts[Mesh.ARRAY_INDEX]:
		var way := (at.basis * normals[i]).normalized()
		st.set_color(tint.darkened(clampf(0.25 - way.y * 0.3, 0.0, 0.5))) # Boyanmış ışık: üstü açık, altı koyu.
		st.set_normal(way)
		st.add_vertex(at * points[i])
