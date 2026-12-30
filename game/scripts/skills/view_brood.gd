extends Node3D
## MDL_114: yandaşlar (civciv, Old Redcomb) ve yumurta, kabuk, telek, toprak. Yandaşın pozu dokudan okunur (enemies/pose_bank.gd'nin yöntemi),
## her parça tek MultiMesh: ekranda yokken çizim harcamaz.

const Models := preload("res://game/scripts/map/models.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const ID := "MDL_114"
const UNITS := {"civciv": 16, "horoz": 2}
const PARTS := {"yumurta": 24, "kabuk": 32, "tuy": 16, "kazik": 4}

var clips := {}
var _sets := {}
var _used := {}

func _ready() -> void:
	build(ID, UNITS, PARTS, {"horoz": 0.9}) # Ruhun kor yelesi ışır.

## `units`: iskeletli yandaş -> en çok sayısı, `parts`: eşya -> en çok sayısı, `glow`: yandaş -> kendi ışığı.
func build(id: String, units: Dictionary, parts: Dictionary, glow: Dictionary) -> void:
	var scene := Models.instance(id)
	var bones: Skeleton3D = scene.find_children("*", "Skeleton3D", true, false)[0]
	var anim: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
	var skin: Skin
	for body: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if String(body.name) in units:
			skin = body.skin
	var rows: Array[PackedFloat32Array] = []
	for clip: String in anim.get_animation_list():
		var a := anim.get_animation(clip)
		var frames := maxi(roundi(a.length * PoseBank.FPS), 1)
		clips[clip] = {"row": rows.size(), "length": a.length}
		for f in frames + 2:
			rows.append(PoseBank._row(bones, skin, a, minf(f / PoseBank.FPS, a.length)))
	var data := PackedFloat32Array()
	for row in rows:
		data.append_array(row)
	var poses := ImageTexture.create_from_image(Image.create_from_data(skin.get_bind_count() * 3, rows.size(), false, Image.FORMAT_RGBAF, data.to_byte_array()))
	for body: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var part := String(body.name)
		if part in units:
			var mesh := PoseBank._mesh(body.mesh, poses, PoseBank.KEEP[Settings.quality()])
			(mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("nur", glow.get(part, 0.0))
			_add(part, mesh, units[part], true)
		elif part in parts:
			_add(part, body.mesh, parts[part], false)
	scene.free()

func _add(part: String, mesh: Mesh, most: int, posed: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = posed
	mm.mesh = mesh
	mm.instance_count = most
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	add_child(node)
	_sets[part] = mm
	_used[part] = 0

func begin() -> void:
	for part: String in _sets:
		_used[part] = 0

func flush() -> void:
	for part: String in _sets:
		(_sets[part] as MultiMesh).visible_instance_count = _used[part]

func _slot(part: String, where: Transform3D, tint: Color) -> int:
	var n: int = _used[part]
	if n >= (_sets[part] as MultiMesh).instance_count:
		return -1
	_used[part] = n + 1
	(_sets[part] as MultiMesh).set_instance_transform(n, where)
	(_sets[part] as MultiMesh).set_instance_color(n, tint)
	return n

func put(part: String, where: Transform3D, tint := Color.WHITE) -> void:
	_slot(part, where, tint)

func _frame(clip: String, time: float, loop: bool) -> float:
	var c: Dictionary = clips[clip]
	return float(c["row"]) + (fmod(time, c["length"]) if loop else minf(time, c["length"])) * PoseBank.FPS

## Yandaş: `clip` içinde `time`; `last` klibinden `mix` (0-1) kadar geçilmiş. `glow`: kendi ışığının gücü.
func unit(part: String, where: Transform3D, clip: String, time: float, last: String, last_time: float, mix: float, tint: Color, glow := 1.0) -> void:
	var n := _slot(part, where, tint)
	if n >= 0:
		(_sets[part] as MultiMesh).set_instance_custom_data(n, Color(_frame(last, last_time, last in ["idle", "run"]), _frame(clip, time, clip in ["idle", "run"]), mix, glow))
