extends Node3D
## Sürüyü çizer (MultiMesh) ve her karede yöneticiyi ilerletir.

const Swarm := preload("res://game/scripts/enemies/swarm.gd")
const COLORS := {"ENM_001": Color(0.13, 0.1, 0.19), "ENM_002": Color(0.1, 0.2, 0.22), "ENM_003": Color(0.24, 0.09, 0.12)}

const CHAMPION_COLOR := Color(0.55, 0.4, 0.08)

var swarm := Swarm.new()
var room: Node
var player: Node3D
var hurt_invuln := 0.0
var _bodies: MultiMesh
var _eyes: MultiMesh

func setup(defs: Dictionary, denge: Dictionary, tiles: Node, target: Node3D) -> void:
	swarm.defs = defs
	swarm.limit = denge["en_cok_dusman"]
	swarm.hp_per_minute = denge["dusman_can_dakika"]
	swarm.damage_per_minute = denge["dusman_hasar_dakika"]
	swarm.ground = tiles
	swarm.rng.randomize()
	hurt_invuln = denge["dokunulmazlik_sn"]
	room = tiles
	player = target
	_bodies = _layer(_body_mesh(), true)
	_eyes = _layer(_eye_mesh(), false)

func _process(delta: float) -> void:
	if player == null:
		return
	var hit := swarm.tick(delta, player.position, 0.0)
	if hit > 0.0 and not player.is_dashing():
		player.health.damage(hit, hurt_invuln)
	_draw_swarm()

func _draw_swarm() -> void:
	_bodies.visible_instance_count = swarm.count()
	_eyes.visible_instance_count = swarm.count()
	for i in swarm.count():
		var p := swarm.pos[i]
		var to := player.position - p
		var basis := Basis(Vector3.UP, atan2(to.x, to.z))
		# Yürürken hafif zıplama.
		var bob := absf(sin(room.elapsed * 9.0 + p.x + p.z)) * 0.12 if swarm.falling[i] <= 0.0 else 0.0
		var size := 1.4 if swarm.champion[i] else 1.0
		var t := Transform3D(basis.scaled(Vector3.ONE * size), p + Vector3(0, 0.4 * size + bob, 0))
		_bodies.set_instance_transform(i, t)
		_eyes.set_instance_transform(i, t)
		var color: Color = COLORS.get(swarm.kind[i], Color(0.15, 0.12, 0.2))
		if swarm.champion[i]:
			color = CHAMPION_COLOR
		_bodies.set_instance_color(i, Color.WHITE if swarm.flash[i] > 0.0 else color)

func _layer(mesh: Mesh, colored: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colored
	mm.mesh = mesh
	mm.instance_count = swarm.limit
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	return mm

func _body_mesh() -> Mesh:
	var mesh := SphereMesh.new()
	mesh.radius = 0.45
	mesh.height = 0.75
	mesh.radial_segments = 10
	mesh.rings = 5
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.rim_enabled = true
	mesh.material = mat
	return mesh

func _eye_mesh() -> Mesh:
	var eye := BoxMesh.new()
	eye.size = Vector3(0.13, 0.13, 0.06)
	var tool := SurfaceTool.new()
	for x: float in [-0.15, 0.15]:
		tool.append_from(eye, 0, Transform3D(Basis.IDENTITY, Vector3(x, 0.08, 0.42)))
	var mesh := tool.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.45, 1.0, 0.4)
	mesh.surface_set_material(0, mat)
	return mesh
