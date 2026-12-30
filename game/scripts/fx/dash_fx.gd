extends RefCounted
## Atılma (GDD 15): pelerinin savrulan hayali, toz halkası, yatan ot, eğilen mum alevi, inişte ayak kayması.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const GHOSTS := 5
const LIFE := 0.34
const CLOTH := Color(0.85, 0.2, 0.14) ## Hayalin rengi; CHR `govde.hayal` varsa o.

var s: Node3D
var _mm: MultiMesh ## Kahramanın kendi silüeti: poz dokusundan, tek çizim.
var _clips := {}
var _list: Array[Dictionary] = []
var _gap := 0.0
var _was := false
var _node: MultiMeshInstance3D
var _tone := CLOTH
var _feathers := false ## Süzülen: arkasında ağır tüyler bırakır.
var _frost := false ## Omuz atan: yerde kırağı ve buz tozu bırakır.

func start() -> void:
	var rig: Node3D = s.main.player.get_node("Model")
	if rig.body_word("hayal") != "":
		_tone = Color(rig.body_word("hayal"))
		_feathers = rig.body_word("iz") == "pence"
		_frost = not _feathers and rig.body_word("atilma") != "blink" # Saatçi soğuk değildir, yalnız geç kalır.
	var bank := PoseBank.of(rig.model_id)
	_clips = bank["clips"]
	var mesh := PoseBank.body(rig.model_id, 0).duplicate() as ArrayMesh
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/hayal.gdshader")
	mat.set_shader_parameter("pozlar", bank["texture"])
	mat.set_shader_parameter("gurultu", load("res://game/scripts/map/air.gd").noise)
	for n in mesh.get_surface_count():
		mesh.surface_set_material(n, mat)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.use_colors = true
	_mm.mesh = mesh
	_mm.instance_count = GHOSTS
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	node.visible = false # Boşken sayaca da girmez.
	_node = node
	s.add_child(node)
	s.main.player.dashed.connect(_begin)

func enter() -> void:
	_list.clear()

func _begin() -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = s.hero()
	var way := _way()
	out.mark(Sprites.PUFFRING, at, 0.7, 0.55, Color(s.dust_tone(), 0.75), 0.0, 0.0, 3.2)
	s.puff(at, 5, 1.1, 0.45, Color.TRANSPARENT, -way * 1.2)
	s.gust(at + way * 1.4, 3.4, 1.0, 0.6)
	for n in 5: # Pelerinden kopan iplik ve hava çizgisi.
		out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(s.rng.randf_range(-0.3, 0.3), s.rng.randf_range(0.4, 1.4), s.rng.randf_range(-0.3, 0.3)), way * s.rng.randf_range(5.0, 9.0), 0.32, 1.3, 0.8, Color(_tone.lightened(0.15), 0.6), 1.0, 0.0, 3.0)
	if _feathers:
		out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 6, 2.6, 5.0, 0.32, Color.WHITE, 0.0, 1.6, -way, 2.2)
	elif _frost:
		out.mark(Sprites.FROST, at + way * 1.4, 2.6, 5.0, Color(0.75, 0.9, 1.0, 0.8), s.rng.randf() * TAU)
		out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.3, 0), 8, 4.0, 0.5, 0.26, Color(0.75, 0.92, 1.0, 1.0), 1.0, 6.0, -way)
	_gap = 0.0
	s.main.player.get_node("Model").swoosh()
	s.say("atilma")

func _way() -> Vector3:
	return Vector3(s.main.player.facing.x, 0, s.main.player.facing.y)

func tick(delta: float) -> void:
	var dashing: bool = s.main.player.is_dashing()
	if dashing:
		_gap -= delta
		if _gap <= 0.0:
			_gap = 0.035
			_stamp()
	elif _was:
		_land()
	_was = dashing
	for n in range(_list.size() - 1, -1, -1):
		_list[n]["t"] += delta
		if _list[n]["t"] >= LIFE:
			_list.remove_at(n)
	_mm.visible_instance_count = _list.size()
	_node.visible = not _list.is_empty()
	for n in _list.size():
		var g := _list[n]
		var t: float = g["t"] / LIFE
		_mm.set_instance_transform(n, g["yer"])
		_mm.set_instance_custom_data(n, g["poz"])
		_mm.set_instance_color(n, Color(_tone, (1.0 - t) * 0.8))

func _stamp() -> void:
	if _list.size() >= (GHOSTS if s.Settings.quality() > 0 else 3): # Düşükte üç hayal yeter.
		_list.pop_front()
	var rig: Node3D = s.main.player.get_node("Model")
	var clip: String = rig.anim.current_animation if _clips.has(rig.anim.current_animation) else "run"
	var frame: float = _clips[clip]["row"] + minf(rig.anim.current_animation_position, _clips[clip]["length"]) * PoseBank.FPS
	_list.append({"t": 0.0, "yer": rig.global_transform, "poz": Color(frame, frame, 1.0, 1.0)})

func _land() -> void:
	var at: Vector3 = s.hero()
	if not s.standing(at):
		return
	var way := _way()
	s.puff(at + way * 0.3, 4, 0.8, 0.4, Color.TRANSPARENT, way * 1.3)
	for side: float in [-0.14, 0.14]: # Kayan iki topuk.
		s.sprites.mark(Sprites.TRAIL, at + way * 0.35 + way.cross(Vector3.UP) * side, 0.9, 5.0, Color(0.02, 0.025, 0.04, 0.6), atan2(way.z, way.x))
	if s.wreck.alive:
		s.wreck.debris.kick(at, 0.8, way * 5.0)
	s.say("atilma_iner")
