extends Node3D
## Yetenek ve durum görüntüleri: halka, ışın, zincir, damga, yıldız, buz... Hepsi tek MultiMesh, tek çizim (yetenek.gdshader).
## Kısa ömürlüler `list`te yaşlanır; her karede yeniden verilenler `now` ile o kare çizilir.

const Air := preload("res://game/scripts/map/air.gd")
enum { RING, BEAM, CHAIN, STARS, STAMP, GLOW, HALO, LETTER, ICE, SLASH, FLASH, TOLL, KNOT, SUN, YOLK, QUILL, DAWN, WING, BIRD, PECK, SHADE, HEARTH, BREATH, PLATE, SNOW, PIT = 40, SALT, DIAL = 50, GEAR, HEAVY, SWEEP, REWIND }
const CAP := 160
const FLOOR := 0.13 ## Yere yatan işaretlerin yüksekliği.

var list: Array[Dictionary] = []
var _mm: MultiMesh
var _used := 0
var _face := Basis.IDENTITY ## Kameraya bakan yüz.

func _ready() -> void:
	var quad := QuadMesh.new()
	quad.material = Air.shader("yetenek")
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = quad
	_mm.instance_count = CAP
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	node.sorting_offset = 5.0
	add_child(node)

## Yere yatan, büyüyen işaret.
func ground(kind: int, at: Vector3, size: float, life: float, color: Color, alpha := 1.0) -> void:
	_push({"tur": kind, "yer": flat(at, size), "life": life, "color": color, "alpha": alpha})

## İki nokta arasında şerit.
func line(kind: int, a: Vector3, b: Vector3, width: float, life: float, color: Color) -> void:
	_push({"tur": kind, "yer": between(a, b, width), "life": life, "color": color, "alpha": 1.0})

func sprite(kind: int, at: Vector3, size: float, life: float, color: Color, alpha := 1.0) -> void:
	_push({"tur": kind, "yer": facing(at, size), "life": life, "color": color, "alpha": alpha})

func _push(item: Dictionary) -> void:
	item["t"] = 0.0
	item["seed"] = randf()
	if list.size() >= CAP - 40:
		list.pop_front()
	list.append(item)

func flat(at: Vector3, size: float, yaw := 0.0) -> Transform3D:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI / 2.0)
	return Transform3D(b.scaled_local(Vector3(size, size, 1)), Vector3(at.x, FLOOR, at.z))

func between(a: Vector3, b: Vector3, width: float) -> Transform3D:
	var along := b - a
	var side := along.cross(_face.z).normalized()
	return Transform3D(Basis(along, side * width, _face.z), (a + b) * 0.5)

func facing(at: Vector3, size: float) -> Transform3D:
	return Transform3D(_face.scaled_local(Vector3(size, size, 1)), at)

## Yalnız bu karede çizilir (canlı ışın, baş üstü işareti).
func now(kind: int, where: Transform3D, color: Color, t := 0.0, alpha := 1.0, seed_ := 0.3) -> void:
	if _used >= CAP:
		return
	_mm.set_instance_transform(_used, where)
	_mm.set_instance_color(_used, color)
	_mm.set_instance_custom_data(_used, Color(kind, t, seed_, alpha))
	_used += 1

## Karenin başı: kamera yüzü alınır, yaşlananlar yazılır. Sonra `now` ile eklenir, `flush` ile biter.
func begin(delta: float, camera: Camera3D) -> void:
	_used = 0
	if camera:
		_face = camera.global_basis.orthonormalized()
	for k in range(list.size() - 1, -1, -1):
		var item := list[k]
		item["t"] += delta
		if item["t"] >= item["life"]:
			list.remove_at(k)
	for item in list:
		now(item["tur"], item["yer"], item["color"], item["t"] / item["life"], item["alpha"], item["seed"])

func flush() -> void:
	_mm.visible_instance_count = _used
