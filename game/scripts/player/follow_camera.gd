extends Camera3D
## Sabit eğik açıyla hedefi yumuşak takip eder.

const Settings := preload("res://game/scripts/core/settings.gd")
const OFFSET := Vector3(0.0, 13.0, 10.0)
const LOW := Vector3(0.0, 11.6, 11.4) ## Boyanmış bölge: ufuk ve arka plan da görünsün.
const SMOOTH := 8.0

var target: Node3D
var offset := OFFSET
var _shake := 0.0

func shake(strength: float) -> void:
	if Settings.values["sarsinti"]:
		_shake = maxf(_shake, strength)

func follow(node: Node3D) -> void:
	target = node
	position = node.position + offset
	look_at_from_position(position, node.position)

func _process(delta: float) -> void:
	if target:
		position = position.lerp(target.position + offset, 1.0 - exp(-SMOOTH * delta))
	_shake = maxf(_shake - delta * 1.8, 0.0)
	h_offset = randf_range(-_shake, _shake)
	v_offset = randf_range(-_shake, _shake)
