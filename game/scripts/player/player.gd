extends Node3D
## Hareket ve atılma. Sayılar CHR dosyasından gelir.

var speed := 0.0
var dash_distance := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var half_extent := 0.0 ## Zeminin yarı genişliği; T-D04'te düşme ile değişecek.

var facing := Vector2.DOWN
var cooldown_left := 0.0
var _dash_left := 0.0
var _dash_direction := Vector2.DOWN

func setup(data: Dictionary, floor_half: float) -> void:
	speed = data["hiz"]
	dash_distance = data["atilma"]["mesafe"]
	dash_time = data["atilma"]["sure"]
	dash_cooldown = data["atilma"]["bekleme"]
	half_extent = floor_half

func is_dashing() -> bool:
	return _dash_left > 0.0

func _process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	step(delta, input, Input.is_action_just_pressed("dash"))

func step(delta: float, input: Vector2, dash: bool) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if input != Vector2.ZERO:
		facing = input.normalized()
	if dash and cooldown_left <= 0.0:
		_dash_left = dash_time
		cooldown_left = dash_cooldown
		_dash_direction = facing

	var move := Vector2.ZERO
	var walk_time := delta
	if _dash_left > 0.0:
		var t := minf(delta, _dash_left)
		move = _dash_direction * (dash_distance / dash_time) * t
		_dash_left -= t
		walk_time = delta - t
	move += input.limit_length(1.0) * speed * walk_time

	position.x = clampf(position.x + move.x, -half_extent, half_extent)
	position.z = clampf(position.z + move.y, -half_extent, half_extent)
	rotation.y = atan2(facing.x, facing.y)
