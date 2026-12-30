extends RefCounted
## Köyde elle yazılan ve çivilenen her şey tek çizimde: tebeşir rakam, takvim çentiği, kara tahta, loncanın kâğıdı, ıslak pul, kapı levhası.
## Resmi tools/arayuz/koy_yazi.py'den çıkar.

const SHEET := "res://assets/arayuz/koy_yazi.webp"
const CELL := {"bes": Rect2(0, 64, 64, 48), "bir": Rect2(64, 64, 16, 48), "kagit_1": Rect2(88, 64, 64, 88), "kagit_2": Rect2(156, 64, 64, 88),
	"kagit_3": Rect2(224, 64, 64, 88), "tahta": Rect2(300, 64, 128, 92), "pul": Rect2(432, 64, 48, 48), "levha": Rect2(0, 160, 176, 52), "eldiven": Rect2(180, 156, 56, 72)}

static var _paint: StandardMaterial3D

var _st := SurfaceTool.new()
var _any := false

func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)

## `pose`: resmin ortası, +z'ye bakar. `wide`: genişliği (m).
func put(cell: String, pose: Transform3D, wide: float, tint := Color.WHITE) -> void:
	_any = true
	var from: Rect2 = Rect2(int(cell) * 48, 0, 48, 64) if cell.is_valid_int() else CELL[cell]
	var half := Vector2(wide, wide * from.size.y / from.size.x) * 0.5
	for k: int in [0, 1, 2, 0, 2, 3]:
		var side := Vector2([-1.0, 1.0, 1.0, -1.0][k], [1.0, 1.0, -1.0, -1.0][k])
		_st.set_color(tint)
		_st.set_uv((from.position + from.size * Vector2(side.x * 0.5 + 0.5, 0.5 - side.y * 0.5)) / Vector2(512, 256))
		_st.set_normal(pose.basis.z.normalized())
		_st.add_vertex(pose * Vector3(side.x * half.x, side.y * half.y, 0))

## Yan yana rakamlar, ortası `pose`.
func number(value: int, pose: Transform3D, wide: float, tint := Color.WHITE) -> void:
	var text := str(value)
	for n in text.length():
		put(text[n], pose.translated_local(Vector3((n - (text.length() - 1) * 0.5) * wide * 0.86, 0, 0)), wide, tint)

## Çentikler beşer beşer, satır satır.
func tally(count: int, pose: Transform3D, wide: float, per_row := 3) -> void:
	for n in ceili(count / 5.0):
		var at := pose.translated_local(Vector3((n % per_row - (per_row - 1) * 0.5) * wide * 1.15, -(n / per_row) * wide * 0.95, 0))
		if count - n * 5 >= 5:
			put("bes", at, wide)
		else:
			for k in count - n * 5:
				put("bir", at.translated_local(Vector3((k - 1.7) * wide * 0.21, 0, 0)), wide * 0.25)

func done() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.albedo_texture = load(SHEET)
		_paint.vertex_color_use_as_albedo = true
		_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # Gece de okunsun: ışığı köşe renginden gelir.
		_paint.cull_mode = BaseMaterial3D.CULL_BACK
	if _any:
		node.mesh = _st.commit()
		node.material_override = _paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
