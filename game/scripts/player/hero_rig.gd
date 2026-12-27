extends Node3D
## Kurye modeli ve iskelet animasyonları: idle, run, attack, run_attack, cast, hit, die (klipler Blender'dan gelir).

const Models := preload("res://game/scripts/map/models.gd")
const Save := preload("res://game/scripts/core/save.gd")
const LOOPS := ["idle", "run", "attack", "run_attack"]
const BLEND := 0.12

@export var model_id := "" ## Boşsa seçili kahramanın modeli.

var anim: AnimationPlayer
var _last := Vector3.ZERO
var _hold := 0.0 ## Tek seferlik animasyon sürerken başkasına geçilmez.

func _ready() -> void:
	if model_id == "":
		model_id = Db.get_data(Save.active_class())["model"]
	var model := Models.instance(model_id)
	add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	for id: String in LOOPS:
		anim.get_animation(id).loop_mode = Animation.LOOP_LINEAR
	anim.play("idle")

func _once(id: String) -> void:
	_hold = anim.get_animation(id).length
	anim.stop(true)
	anim.play(id, 0.06)

func cast(_behavior := "") -> void:
	_once("cast")

func hit(_amount := 0.0) -> void:
	if _hold <= 0.0:
		_once("hit")

func die() -> void:
	# Oyun duraklasa da yere yıkılsın.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_once("die")
	_hold = INF

## Kasabada uyanınca ayağa kalkar.
func revive() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_hold = 0.0
	anim.stop()
	anim.play("idle")

func _process(delta: float) -> void:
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
