extends Node3D
## Tecrübe taşları: yaklaşınca oyuncuya çekilir.

signal collected(amount: float)

const PICK := 0.6
const PULL_SPEED := 12.0
const MAX_GEMS := 300

var player: Node3D
var stats: RefCounted
var radius := 2.0
var gems: Array[Dictionary] = []
var _mm: MultiMesh

func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.24, 0.24, 0.24)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.4, 0.85, 1.0)
	mesh.material = mat
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = mesh
	_mm.instance_count = MAX_GEMS
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	add_child(node)

## Yer dolunca değer en eski taşa eklenir; tecrübe kaybolmaz.
func drop(at: Vector3, amount: float) -> void:
	if gems.size() >= MAX_GEMS:
		gems[0]["amount"] += amount
		return
	gems.append({"pos": at, "amount": amount, "pulled": false})

func _process(delta: float) -> void:
	if player == null:
		return
	update(delta)
	_mm.visible_instance_count = gems.size()
	for i in gems.size():
		var basis := Basis.from_euler(Vector3(0.6, Time.get_ticks_msec() * 0.003 + i, 0.6))
		_mm.set_instance_transform(i, Transform3D(basis, gems[i]["pos"] + Vector3(0, 0.3, 0)))

func update(delta: float) -> void:
	var reach: float = stats.value("toplama", radius)
	var i := gems.size() - 1
	while i >= 0:
		var g := gems[i]
		var to := player.position - (g["pos"] as Vector3)
		to.y = 0.0
		if to.length() <= reach:
			g["pulled"] = true
		if g["pulled"]:
			g["pos"] += to.limit_length(PULL_SPEED * delta)
			if to.length() <= PICK:
				collected.emit(g["amount"])
				gems.remove_at(i)
		i -= 1
