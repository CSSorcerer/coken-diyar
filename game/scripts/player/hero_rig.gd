extends Node3D
## Kurye modeli ve iskelet animasyonları: idle, run, attack, run_attack, cast, hit, die (klipler Blender'dan gelir).
## Fener ve asa kemiklerinin yeri olaylara verilir: ışık ve mermi oradan doğar (fx/).

const Models := preload("res://game/scripts/map/models.gd")
const Save := preload("res://game/scripts/core/save.gd")
const LOOPS := ["idle", "run", "attack", "run_attack"]
const BLEND := 0.12

@export var model_id := "" ## Boşsa seçili kahramanın modeli.

var anim: AnimationPlayer
var _bones: Skeleton3D
var _lantern := -1
var _parcel := -1
var _last := Vector3.ZERO
var _hold := 0.0 ## Tek seferlik animasyon sürerken başkasına geçilmez.
var _swoosh := 0.0 ## Atılmada gövde öne yatar.
var _empty := 0.0 ## Koli fırlatıldı: sırtına yenisi binene kadar yok.

func _ready() -> void:
	if model_id == "":
		model_id = Db.get_data(Save.active_class())["model"]
	var model := Models.instance(model_id)
	add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	_bones = model.find_children("*", "Skeleton3D", true, false)[0]
	_lantern = _bones.find_bone("fener")
	_parcel = _bones.find_bone("koli")
	for id: String in LOOPS:
		anim.get_animation(id).loop_mode = Animation.LOOP_LINEAR
	anim.play("idle")

## Fenerin camı, dünyada.
func lantern_at() -> Vector3:
	if _lantern < 0 or not is_inside_tree():
		return position + Vector3(0, 1.4, 0)
	return _bones.global_transform * (_bones.get_bone_global_pose(_lantern) * (_bones.get_bone_global_rest(_lantern).affine_inverse() * Vector3(-0.5, 1.485, 0.3)))

func _once(id: String, speed := 1.0) -> void:
	_hold = anim.get_animation(id).length / speed
	anim.stop(true)
	anim.play(id, 0.06, speed)

func cast(_behavior := "") -> void:
	_once("cast")

## Değerli bir şey bulundu: feneri kaldırıp başını eğer. Vuruşu ya da yeteneği bölmez.
func salute() -> void:
	if _hold <= 0.0 and not Input.is_action_pressed("attack"):
		_once("cast", 0.6)

func hit(_amount := 0.0) -> void:
	if _hold <= 0.0:
		_once("hit")

func swoosh() -> void:
	_swoosh = 1.0

func drop_parcel(time: float) -> void:
	_empty = time

func die() -> void:
	# Oyun duraklasa da yere yıkılsın.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_once("die")
	_hold = INF

## Kasabada uyanınca yerden doğrulur (core/fall.gd).
func rise() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_hold = 1.5
	anim.stop(true)
	anim.play("die", 0.0, -0.75, true)

func _process(delta: float) -> void:
	_swoosh = move_toward(_swoosh, 0.0, delta * 4.5)
	rotation.x = 0.38 * _swoosh
	if _empty > 0.0:
		_empty -= delta
		_bones.set_bone_pose_scale(_parcel, Vector3.ONE * clampf(1.0 - _empty * 4.0, 0.01, 1.0))
	_hold -= delta
	var moved := Vector2(global_position.x - _last.x, global_position.z - _last.z).length()
	_last = global_position
	if _hold > 0.0:
		return
	var running := moved > 0.5 * delta
	var wanted := "run" if running else "idle"
	if Input.is_action_pressed("attack"):
		wanted = "run_attack" if running else "attack"
	if anim.current_animation != wanted:
		anim.play(wanted, BLEND)
