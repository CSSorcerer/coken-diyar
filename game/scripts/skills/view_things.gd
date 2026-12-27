extends Node3D
## Yetenek eşyaları (MDL_064): koli, patlayan koli, iade kolisi, güvercin, nöbetçi fener, bariyer, ok levhası.
## Her parça bir MultiMesh; ekranda yokken çizim harcamaz.

const Models := preload("res://game/scripts/map/models.gd")
const PARTS := {"koli": 24, "kirilgan": 6, "iade": 12, "kus": 6, "kanat": 12, "nobet": 4, "tabela": 6, "yon": 3}

var _sets := {}
var _used := {}

func _ready() -> void:
	for part: String in PARTS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = Models.mesh("MDL_064:" + part)
		mm.instance_count = PARTS[part]
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		add_child(node)
		_sets[part] = mm

func begin() -> void:
	for part: String in PARTS:
		_used[part] = 0

func put(part: String, where: Transform3D, tint := Color.WHITE) -> void:
	var n: int = _used[part]
	if n >= int(PARTS[part]):
		return
	_used[part] = n + 1
	(_sets[part] as MultiMesh).set_instance_transform(n, where)
	(_sets[part] as MultiMesh).set_instance_color(n, tint)

func flush() -> void:
	for part: String in PARTS:
		(_sets[part] as MultiMesh).visible_instance_count = _used[part]

## Güvercin: gövde uçtuğu yöne bakar, iki kanat karşılıklı çırpar.
func bird(at: Vector3, speed: Vector3, beat: float) -> void:
	var yaw := atan2(speed.x, speed.z)
	var body := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, clampf(-speed.y * 0.09, -0.9, 0.9))
	body = body.scaled(Vector3.ONE * 1.35)
	put("kus", Transform3D(body, at))
	for side: float in [1.0, -1.0]:
		var wing := body * Basis(Vector3.BACK, side * (0.15 + 0.85 * sin(beat)))
		wing = wing * (Basis.IDENTITY if side > 0.0 else Basis.from_scale(Vector3(-1, 1, 1)))
		put("kanat", Transform3D(wing, at + body * Vector3(side * 0.05, 0.05, 0.0)))
