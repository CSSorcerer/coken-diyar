extends RefCounted
## On Üçüncü Emir (WPN_018) her kahramanın elindedir ama hiçbirinin modelinde yoktur: başı burada kurulur, silah başı kemiğinin yerine oturur.
## Demir gövde, pirinç bilezikler, vurduğu yüzde mum kırmızısı damga. Tek yüzey, tek çizim; yalnız kuşanılınca kurulur.

const ID := "WPN_018"
const IRON := Color(0.11, 0.11, 0.14)
const EDGE := Color(0.2, 0.2, 0.24)
const BRASS := Color(0.42, 0.28, 0.11)
const WAX := Color(0.34, 0.045, 0.035)
const BLACK := Color(0.03, 0.025, 0.04)
const PAPER := Color(0.6, 0.55, 0.45)
const LAST := "ITM_240" ## Son İhtar: kara mum, kâğıt rengi tarih çarkı.
const WOOD := Color(0.17, 0.095, 0.05)

var _held: BoneAttachment3D
var _black := false

## `bone`: başın yerine geçtiği kemik. Ölçekle gizlenebildiği için onun ebeveynine asılır.
func show(bones: Skeleton3D, bone: int, on: bool, black := false) -> void:
	if _held and on and black != _black: # Başka damga kuşanıldı.
		_held.free()
		_held = null
	_black = black
	if _held == null:
		if not on or bone < 0:
			return
		var hand := bones.get_bone_parent(bone)
		_held = BoneAttachment3D.new()
		bones.add_child(_held)
		_held.bone_idx = hand
		var mesh := MeshInstance3D.new()
		mesh.mesh = _build(black)
		mesh.transform = bones.get_bone_global_rest(hand).affine_inverse() * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.86), bones.get_bone_global_rest(bone).origin)
		_held.add_child(mesh)
	_held.visible = on

static func _build(black := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lay := Basis(Vector3.RIGHT, PI * 0.5) # Baş öne bakar: vuran yüz +z.
	var wax := BLACK if black else WAX
	var band := PAPER if black else BRASS
	for row: Array in ([[0.19, 0.045, 0.06, PAPER, 10], [0.19, 0.045, -0.06, PAPER, 10], [0.178, 0.09, 0.0, BLACK, 10]] if black else []) + [ # [yarıçap, boy, z, renk, köşe]
		[0.15, 0.36, 0.0, IRON, 8], [0.165, 0.05, 0.15, EDGE, 8], [0.165, 0.05, -0.15, EDGE, 8], [0.158, 0.035, 0.0, band, 8],
		[0.135, 0.05, 0.2, wax, 14], [0.09, 0.03, 0.225, wax.lightened(0.06), 10], [0.09, 0.05, -0.2, BRASS, 8]]:
		_add(st, row[0], row[0], row[1], row[4], Transform3D(lay, Vector3(0, 0.1, row[2])), row[3])
	_add(st, 0.05, 0.045, 0.3, 8, Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)), WOOD) # Sapın başa giren ucu.
	_add(st, 0.075, 0.06, 0.05, 8, Transform3D(Basis.IDENTITY, Vector3(0, 0.27, 0)), BRASS)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.65
	paint.metallic_specular = 0.35
	st.set_material(paint)
	return st.commit()

static func _add(st: SurfaceTool, low: float, high: float, tall: float, sides: int, at: Transform3D, tint: Color) -> void:
	var tube := CylinderMesh.new()
	tube.bottom_radius = low
	tube.top_radius = high
	tube.height = tall
	tube.radial_segments = sides
	tube.rings = 0
	var parts := tube.get_mesh_arrays()
	var points: PackedVector3Array = parts[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = parts[Mesh.ARRAY_NORMAL]
	for i: int in parts[Mesh.ARRAY_INDEX]:
		var p := at * points[i]
		st.set_color(tint.darkened(clampf(0.3 - p.y * 1.1, 0.0, 0.35))) # Altı gölgede: boyanmış ışık.
		st.set_normal((at.basis * normals[i]).normalized())
		st.add_vertex(p)
