extends Node3D
## Sürüyü çizer (MultiMesh) ve her karede yöneticiyi ilerletir.

const Swarm := preload("res://game/scripts/enemies/swarm.gd")
const DangerView := preload("res://game/scripts/enemies/danger_view.gd")
const Models := preload("res://game/scripts/map/models.gd")
## Köşe rengiyle çarpılır: 1'den büyük değer parlatır.
const CHAMPION_TINT := Color(7.0, 4.5, 1.0)
const UNIQUE_TINTS := {"hizli": Color(1.5, 5.0, 9.0), "zirhli": Color(6.0, 6.0, 7.0), "atesli": Color(12.0, 3.0, 1.0)}
const FLASH_TINT := Color(14.0, 14.0, 14.0)

var swarm := Swarm.new()
var room: Node
var player: Node3D
var hurt_invuln := 0.0
var _shaded := false
var _shade: MultiMesh ## Ayak altı koyuluğu; yalnız boyanmış bölgede.
var _layers := {} ## Canavar kimliği -> MultiMesh.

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
	var danger := DangerView.new()
	add_child(danger)
	danger.setup(swarm)
	for id: String in defs:
		_layers[id] = _layer(Models.mesh(defs[id]["model"]))

## Boyanmış bölgede canavarın yeni modeli (varsa) kullanılır.
func dress(painted: bool) -> void:
	if _shade == null:
		_build_shade()
	_shade.visible_instance_count = 0
	_shaded = painted
	for id: String in _layers:
		var def: Dictionary = swarm.defs[id]
		(_layers[id] as MultiMesh).mesh = Models.mesh(def["boyali_model"] if painted and def.has("boyali_model") else def["model"])

func _build_shade() -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * 1.5
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/temas.gdshader")
	quad.material = mat
	_shade = MultiMesh.new()
	_shade.transform_format = MultiMesh.TRANSFORM_3D
	_shade.mesh = quad
	_shade.instance_count = swarm.limit + 1
	var node := MultiMeshInstance3D.new()
	node.multimesh = _shade
	add_child(node)

func _process(delta: float) -> void:
	if player == null:
		return
	var hit := swarm.tick(delta, player.position, 0.0)
	if hit > 0.0 and not player.is_dashing():
		player.health.damage(hit, hurt_invuln)
	_draw_swarm()

func _draw_swarm() -> void:
	var used := {}
	if _shaded:
		_shade.visible_instance_count = swarm.count() + 1
		_shade.set_instance_transform(swarm.count(), Transform3D(Basis.IDENTITY, player.position + Vector3(0, 0.05, 0)))
	for id: String in _layers:
		used[id] = 0
	for i in swarm.count():
		var p := swarm.pos[i]
		var to := player.position - p
		# Yürürken hafif zıplama ve ezilme.
		var bob := absf(sin(room.elapsed * 9.0 + p.x + p.z)) if swarm.falling[i] <= 0.0 else 0.0
		var size: float = swarm.defs[swarm.kind[i]].get("olcek", [1.25, 1.7, 2.2][swarm.champion[i]])
		var basis := Basis(Vector3.UP, atan2(to.x, to.z)) * Basis.from_scale(Vector3(1.06 - bob * 0.1, 0.92 + bob * 0.14, 1.06 - bob * 0.1) * size)
		if _shaded:
			_shade.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size * 0.8), p + Vector3(0, 0.05, 0)))
		var id := swarm.kind[i]
		var mm: MultiMesh = _layers[id]
		var n: int = used[id]
		used[id] = n + 1
		mm.set_instance_transform(n, Transform3D(basis, p + Vector3(0, bob * 0.12, 0)))
		var tint := CHAMPION_TINT if swarm.champion[i] == 1 else Color.WHITE
		if swarm.champion[i] == 2:
			tint = UNIQUE_TINTS[swarm.traits[i][0]]
		mm.set_instance_color(n, FLASH_TINT if swarm.flash[i] > 0.0 else tint)
	for id: String in _layers:
		(_layers[id] as MultiMesh).visible_instance_count = used[id]

func _layer(mesh: Mesh) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	# Koyu gövde koyu zeminde seçilsin.
	var body := mesh.surface_get_material(0) as StandardMaterial3D
	body.rim_enabled = true
	body.rim = 1.0
	body.rim_tint = 0.3
	# Gece karanlığında gövde seçilsin.
	body.emission_enabled = true
	body.emission = Color(0.13, 0.11, 0.17)
	mm.instance_count = swarm.limit
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	return mm
