extends Node3D
## Tehlike uyarıları (turuncu, tek çizim): boss küreğinin ineceği yer, hücum yolu; benzersizlerin adı. Göz ateşini fx/bolts.gd çizer.

const Brain := preload("res://game/scripts/enemies/brain.gd")
const Air := preload("res://game/scripts/map/air.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
const MOST := 96
const SLAM := 4.0 ## leke.gdshader türleri
const RUSH := 5.0

var swarm: RefCounted
var _signs: MultiMesh
var _names: Array[Label3D] = []

const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
static var _tall := {} ## Model -> ağının boyu.

## Adın duracağı yükseklik: iri canavarda başının üstü, küçükte en az 2,6 m.
static func head(swarm: RefCounted, i: int) -> float:
	var model: String = swarm.defs[swarm.kind[i]].get("model", "")
	if not _tall.has(model):
		_tall[model] = PoseBank.body(model, 0).get_aabb().end.y if model != "" else 0.0
	return clampf(float(_tall[model]) * float(swarm.look[i].get("size", 1.0)) + 0.35, 2.6, 7.0)

func setup(source: RefCounted) -> void:
	swarm = source
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	quad.material = Legible.ground(Air.shader("leke"))
	_signs = MultiMesh.new()
	_signs.transform_format = MultiMesh.TRANSFORM_3D
	_signs.use_colors = true
	_signs.use_custom_data = true
	_signs.mesh = quad
	_signs.instance_count = MOST
	_signs.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _signs
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	add_child(node)
	for n in 3:
		var label := Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 60
		label.outline_size = 18
		label.pixel_size = 0.007
		Legible.plate(label)
		label.modulate = Color(1.0, 0.82, 0.35)
		add_child(label)
		_names.append(label)

func _sign(n: int, type: float, at: Vector3, area: Vector2, yaw: float, done: float, seed_value: float, tone := Color.WHITE) -> void:
	_signs.set_instance_transform(n, Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(area.x, 1, area.y)), Vector3(at.x, 0.12, at.z)))
	_signs.set_instance_color(n, tone)
	_signs.set_instance_custom_data(n, Color(type, clampf(done, 0.0, 1.0), seed_value, 1.0))

## Dairenin altında basılacak yer var mı? Boşluğa düşecek vuruşun işareti havada asılı görünmesin.
func _over_ground(at: Vector3, radius: float) -> bool:
	return swarm.ground == null or swarm.ground.is_walkable(at) or [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK].any(func(way: Vector3) -> bool: return swarm.ground.is_walkable(at + way * radius * 0.8))

func _process(_delta: float) -> void:
	if swarm == null:
		return
	var used := 0
	for slam: Dictionary in swarm.slams:
		if used >= MOST:
			break
		if not slam.has("tam"):
			slam["tam"] = maxf(slam["left"], 0.05) # Dolma oranı için uyarının bütün süresi.
		if not _over_ground(slam["pos"], float(slam["radius"])):
			continue
		_sign(used, SLAM, slam["pos"], Vector2.ONE * float(slam["radius"]) * 2.0, 0.0, 1.0 - float(slam["left"]) / float(slam["tam"]), fmod(absf(slam["pos"].x + slam["pos"].z), 1.0))
		used += 1
	for sign: Dictionary in swarm.signs: # Hamle motorunun ve kütüğün uyarıları.
		if used >= MOST:
			break
		if sign["tur"] == SLAM and not _over_ground(sign["pos"], float(sign["alan"].x) * 0.5):
			continue
		_sign(used, sign["tur"], sign["pos"], sign["alan"], sign["yon"], 1.0 - float(sign["left"]) / float(sign["tam"]), sign["tohum"], sign["ton"])
		used += 1
	var named := 0
	for i: int in swarm.count():
		var data: Dictionary = swarm.defs[swarm.kind[i]]
		if swarm.phase[i] == Brain.HAZIRLIK and data.has("hucum_hizi") and not data.has("sekme") and used < MOST:
			var reach := float(data["hucum_hizi"]) * float(data["hucum_sure"])
			var aim: Vector3 = swarm.aim[i]
			_sign(used, RUSH, swarm.pos[i] + aim * reach * 0.5, Vector2(1.15, reach), atan2(-aim.x, -aim.z), 1.0 - swarm.timer[i] / float(data["hazirlik"]), float(i) * 0.37)
			used += 1
		var lurks: bool = swarm.mind[i].has("gizli") and not swarm.mind[i].has("dokunulmaz") # Toprakta ya da tavanda bekleyen pususunu adıyla ele vermez.
		if swarm.title[i] != "" and not lurks and named < _names.size():
			_names[named].visible = true
			_names[named].position = swarm.pos[i] + Vector3(0, head(swarm, i), 0)
			var covered: bool = swarm.Late.hidden(swarm, i) # Karartılmış: adının yerinde siyah şerit.
			_names[named].text = "_".repeat(swarm.title[i].length()) if covered else swarm.title[i]
			_names[named].outline_modulate = Color.BLACK
			_names[named].outline_size = 60 if covered else 18
			_names[named].modulate = Color(0.05, 0.04, 0.06) if covered else Color(1.0, 0.82, 0.35)
			named += 1
	_signs.visible_instance_count = used
	for n in range(named, _names.size()):
		_names[n].visible = false
