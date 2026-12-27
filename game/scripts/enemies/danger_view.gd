extends Node3D
## Tehlike rengi (turuncu): canavar mermileri, hücum çizgisi; benzersizlerin adı.

const Brain := preload("res://game/scripts/enemies/brain.gd")
const MAX_SHOTS := 120
const MAX_LINES := 40
const COLOR := Color(1.0, 0.48, 0.18)

var swarm: RefCounted
var _shots: MultiMesh
var _lines: MultiMesh
var _circles: MultiMesh
var _names: Array[Label3D] = []

func setup(source: RefCounted) -> void:
	swarm = source
	var ball := SphereMesh.new()
	ball.radius = 0.24
	ball.height = 0.48
	ball.radial_segments = 8
	ball.rings = 4
	_shots = _layer(ball, 1.0, MAX_SHOTS)
	var line := BoxMesh.new()
	line.size = Vector3(0.8, 0.04, 1.0)
	_lines = _layer(line, 0.5, MAX_LINES)
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.05
	_circles = _layer(disc, 0.45, 12)
	for n in 3:
		var label := Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 60
		label.outline_size = 18
		label.pixel_size = 0.007
		label.modulate = Color(1.0, 0.82, 0.35)
		add_child(label)
		_names.append(label)

func _layer(mesh: PrimitiveMesh, alpha: float, count: int) -> MultiMesh:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(COLOR, alpha)
	if alpha < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	return mm

func _process(_delta: float) -> void:
	if swarm == null:
		return
	var shots := mini(swarm.shots.size(), MAX_SHOTS)
	_shots.visible_instance_count = shots
	for n in shots:
		_shots.set_instance_transform(n, Transform3D(Basis.IDENTITY, swarm.shots[n]["pos"]))
	var circles := mini(swarm.slams.size(), 12)
	_circles.visible_instance_count = circles
	for n in circles:
		var slam: Dictionary = swarm.slams[n]
		# İnmeye yakın yanıp söner.
		var r: float = slam["radius"] * (1.0 if slam["left"] > 0.35 or fmod(slam["left"], 0.12) > 0.05 else 0.9)
		_circles.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(r, 1, r)), slam["pos"] + Vector3(0, 0.08, 0)))
	var lines := 0
	var named := 0
	for i: int in swarm.count():
		if swarm.phase[i] == Brain.HAZIRLIK and swarm.defs[swarm.kind[i]].has("hucum_hizi") and lines < MAX_LINES:
			var data: Dictionary = swarm.defs[swarm.kind[i]]
			var reach := float(data["hucum_hizi"]) * float(data["hucum_sure"])
			var aim: Vector3 = swarm.aim[i]
			var basis := Basis(Vector3.UP, atan2(aim.x, aim.z)) * Basis.from_scale(Vector3(1, 1, reach))
			_lines.set_instance_transform(lines, Transform3D(basis, swarm.pos[i] + aim * reach * 0.5 + Vector3(0, 0.06, 0)))
			lines += 1
		if swarm.title[i] != "" and named < _names.size():
			_names[named].visible = true
			_names[named].position = swarm.pos[i] + Vector3(0, 2.6, 0)
			_names[named].text = swarm.title[i]
			named += 1
	_lines.visible_instance_count = lines
	for n in range(named, _names.size()):
		_names[n].visible = false
