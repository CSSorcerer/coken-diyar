extends Node3D
## Mermileri çizer ve silahları ilerletir.

const Arsenal := preload("res://game/scripts/weapons/arsenal.gd")
const MAX_SHOTS := 200

var arsenal := Arsenal.new()
var player: Node3D
var mouse_attack := false
var _mm: MultiMesh

func setup(defs: Dictionary, swarm: RefCounted, target: Node3D, first: String) -> void:
	arsenal.defs = defs
	arsenal.swarm = swarm
	arsenal.give(first)
	player = target
	var mesh := SphereMesh.new()
	mesh.radius = 0.2
	mesh.height = 0.4
	mesh.radial_segments = 8
	mesh.rings = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.45)
	mesh.material = mat
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = mesh
	_mm.instance_count = MAX_SHOTS
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	add_child(node)

func _process(delta: float) -> void:
	if player == null:
		return
	var facing := Vector3(player.facing.x, 0, player.facing.y)
	var aimed := arsenal.tick(delta, player.position, mouse_attack or Input.is_action_pressed("attack"), facing)
	if aimed != Vector3.ZERO:
		player.face(Vector2(aimed.x, aimed.z))
	var n := mini(arsenal.shots.size(), MAX_SHOTS)
	_mm.visible_instance_count = n
	for i in n:
		_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, arsenal.shots[i]["pos"]))
