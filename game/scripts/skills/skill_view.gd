extends Node3D
## Yetenek tuşları, iz çizimi ve patlama halkası.

const SkillBook := preload("res://game/scripts/skills/skill_book.gd")
const MAX_POINTS := 80

var book := SkillBook.new()
var player: Node3D
var _trail: MultiMesh
var _ring: MeshInstance3D
var _ring_left := 0.0

func _ready() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.6
	mesh.bottom_radius = 0.6
	mesh.height = 0.06
	mesh.material = _glow(Color(1.0, 0.48, 0.18, 0.75))
	_trail = MultiMesh.new()
	_trail.transform_format = MultiMesh.TRANSFORM_3D
	_trail.mesh = mesh
	_trail.instance_count = MAX_POINTS
	_trail.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _trail
	add_child(node)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.85
	ring.outer_radius = 1.0
	ring.material = _glow(Color(1.0, 0.85, 0.45, 0.8))
	_ring = MeshInstance3D.new()
	_ring.mesh = ring
	_ring.visible = false
	add_child(_ring)

func _glow(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	return mat

func use(slot: int) -> void:
	var id: String = book.slots[slot]
	if book.use(slot, player.position, Vector3(player.facing.x, 0, player.facing.y)) and book.skills[id]["davranis"] == "patlama":
		_ring.position = player.position + Vector3(0, 0.3, 0)
		_ring_left = 0.3

func _process(delta: float) -> void:
	if player == null:
		return
	for slot in 2:
		if Input.is_action_just_pressed("skill_%d" % (slot + 1)):
			use(slot)
	book.tick(delta, player.position)
	var n := mini(book.trail.size(), MAX_POINTS)
	_trail.visible_instance_count = n
	for i in n:
		_trail.set_instance_transform(i, Transform3D(Basis.IDENTITY, book.trail[i]["pos"] + Vector3(0, 0.05, 0)))
	_ring_left = maxf(_ring_left - delta, 0.0)
	_ring.visible = _ring_left > 0.0
	if _ring.visible:
		_ring.scale = Vector3.ONE * lerpf(3.5, 0.5, _ring_left / 0.3)
