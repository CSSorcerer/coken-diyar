extends MultiMeshInstance3D
## Saatçi'nin geçmişi, görünür hâli: son üç saniyenin pozu ve yeri yazılır. Yankı'da bir önceki hâli yanında dövüşür (0,38 sn geriden),
## Geri Al'da yolunun üstündeki hâlleri birer birer söner. Atılma hayaliyle aynı ağ ve gölgelendirici (fx/dash_fx.gd); boşken çizilmez.

const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const MOST := 14
const RATE := 1.0 / 30.0
const LAG := 0.38

var past: Array[Dictionary] = [] ## {"yer", "poz"}: saniyede otuz.
var stills: Array[Dictionary] = [] ## Yolda kalanlar: {"yer", "poz", "t", "life", "ton", "bekle"}.
var echo := 0.0 ## Yankı sürüyor mu (0-1).
var beat := 0.0 ## Yankı vurdu: bir an parlar.
var _clips := {}
var _rig: Node3D
var _wait := 0.0

func setup(rig: Node3D) -> void:
	_rig = rig
	var bank := PoseBank.of(rig.model_id)
	_clips = bank["clips"]
	var mesh := PoseBank.body(rig.model_id, 1).duplicate() as ArrayMesh
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/hayal.gdshader")
	mat.set_shader_parameter("pozlar", bank["texture"])
	mat.set_shader_parameter("gurultu", load("res://game/scripts/map/air.gd").noise)
	for n in mesh.get_surface_count():
		mesh.surface_set_material(n, mat)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	visible = false

func clear() -> void:
	past.clear()
	stills.clear()

func _frame() -> Dictionary:
	var clip: String = _rig.anim.current_animation if _clips.has(_rig.anim.current_animation) else "idle"
	var frame: float = _clips[clip]["row"] + minf(_rig.anim.current_animation_position, _clips[clip]["length"]) * PoseBank.FPS
	return {"yer": _rig.global_transform, "poz": Color(frame, frame, 1.0, 1.0)}

## Olduğu yerde bir hâlini bırakır.
func leave(life: float, tone: Color) -> void:
	stills.append(_frame().merged({"t": 0.0, "life": life, "ton": tone, "bekle": 0.0}))

## Son üç saniyenin yolunu geriye doğru gösterir.
func road(tone: Color) -> void:
	var count := mini(9, past.size() / 6)
	for k in count:
		var at: Dictionary = past[past.size() - 1 - k * (past.size() / maxi(count, 1))]
		stills.append(at.merged({"t": 0.0, "life": 0.55, "ton": tone, "bekle": 0.05 * k}))

func draw(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait += RATE
		_wait = maxf(_wait, -RATE)
		past.append(_frame())
		if past.size() > 90:
			past.pop_front()
	beat = move_toward(beat, 0.0, delta * 4.0)
	var n := 0
	if echo > 0.01 and past.size() > int(LAG / RATE):
		var then: Dictionary = past[past.size() - 1 - int(LAG / RATE)]
		var where: Transform3D = then["yer"]
		where.origin += where.basis.x.normalized() * 0.75 - where.basis.z.normalized() * 0.3 # Bir adım yanında durur: üst üste binmez.
		n = _put(n, where, then["poz"], Color(0.72, 0.50, 1.0), echo * (0.36 + 0.5 * beat))
	for k in range(stills.size() - 1, -1, -1):
		var g := stills[k]
		g["bekle"] -= delta
		if g["bekle"] > 0.0:
			continue
		g["t"] += delta
		if g["t"] >= g["life"]:
			stills.remove_at(k)
			continue
		n = _put(n, g["yer"], g["poz"], g["ton"], (1.0 - g["t"] / g["life"]) * 0.85)
	multimesh.visible_instance_count = n
	visible = n > 0

func _put(n: int, where: Transform3D, pose: Color, tone: Color, alpha: float) -> int:
	if n >= MOST:
		return n
	multimesh.set_instance_transform(n, where)
	multimesh.set_instance_custom_data(n, pose)
	multimesh.set_instance_color(n, Color(tone, alpha))
	return n + 1
