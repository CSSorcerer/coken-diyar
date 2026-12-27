extends Node3D
## Ölüm patlaması: küçük küpler saçılır.

const MAX_BITS := 240
const LIFE := 0.45

var bits: Array[Dictionary] = []
var _mm: MultiMesh

func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.18, 0.18, 0.18)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.45, 1.0, 0.4)
	mesh.material = mat
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = mesh
	_mm.instance_count = MAX_BITS
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	add_child(node)

func burst(at: Vector3) -> void:
	for i in 6:
		if bits.size() >= MAX_BITS:
			return
		var angle := TAU * i / 6.0 + randf()
		bits.append({"pos": at + Vector3(0, 0.5, 0), "vel": Vector3(cos(angle) * 4.0, randf_range(2.0, 5.0), sin(angle) * 4.0), "left": LIFE})

func _process(delta: float) -> void:
	var i := bits.size() - 1
	while i >= 0:
		var b := bits[i]
		b["left"] -= delta
		b["vel"] += Vector3(0, -18.0 * delta, 0)
		b["pos"] += b["vel"] * delta
		if b["left"] <= 0.0:
			bits.remove_at(i)
		i -= 1
	_mm.visible_instance_count = bits.size()
	for n in bits.size():
		var size: float = bits[n]["left"] / LIFE
		_mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * size), bits[n]["pos"]))
