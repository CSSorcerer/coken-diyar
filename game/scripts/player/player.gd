extends Node3D
## Hareket, atılma, düşme. Sayılar CHR ve denge dosyalarından gelir.

const Health := preload("res://game/scripts/player/health.gd")

const Status := preload("res://game/scripts/skills/status.gd")
const Solids := preload("res://game/scripts/map/solids.gd")

signal dashed
signal afflicted(kind: String) ## Kahramana yeni bir durum etkisi bulaştı.

var health := Health.new()
var stats: RefCounted ## Seviye kartlarının artışları.
var ground: Object ## is_walkable / is_solid / nearest_safe veren zemin.
var fall_ratio := 0.0
var fall_invuln := 0.0
var last_solid := Vector3.ZERO

var speed := 0.0
var dash_distance := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var half_extent := 0.0 ## Odanın yarı genişliği.
var half_depth := 0.0 ## Odanın yarı derinliği.
var push := Vector3.ZERO ## Savrulma hızı; çabuk söner.
var is_blocked := Callable() ## Sütun denetimi: konum -> bool.

var terrain: Node3D ## Bölge mekaniği (map/mechanics/mechanics.gd): kayma, rüzgâr, durgunluk.
var solids: RefCounted ## Süslere çarpma (map/solids.gd); atılırken üstünden geçilir.

var fx := {} ## Durum etkileri (skills/status.gd).
var guard := Callable() ## (hasar, darbe) -> bool: darbeyi yetenek karşıladıysa true.
var haste := 0.0 ## Yeteneklerden gelen geçici hız artışı.
var timeless := false ## Saatçi: durgun balon onu yavaşlatamaz (CHR `zamansiz`).
var carried := false ## Yetenek kahramanı taşırken yürünmez.
var steer := Vector2.ZERO ## Farenin yürütme yönü; klavye ve çubuk önceliklidir.
var facing := Vector2.DOWN
var cooldown_left := 0.0
var _dash_left := 0.0
var _dash_direction := Vector2.DOWN

func setup(data: Dictionary, floor_half: float) -> void:
	speed = data["hiz"]
	dash_distance = data["atilma"]["mesafe"]
	dash_time = data["atilma"]["sure"]
	dash_cooldown = data["atilma"]["bekleme"]
	timeless = data.has("zamansiz")
	half_extent = floor_half
	half_depth = floor_half
	health.setup(data["can"])
	health.setup_mana(data["mana"], data["mana_dolum"])

## Vururken hedefe döner.
func face(direction: Vector2) -> void:
	if direction.length() < 0.01:
		return
	facing = direction.normalized()
	rotation.y = atan2(facing.x, facing.y)

func is_dashing() -> bool:
	return _dash_left > 0.0 or carried

func afflict(kind: String, power: float, time: float) -> void:
	var fresh := not fx.has(kind)
	if Status.apply(fx, kind, power, time, "kahraman") and fresh:
		afflicted.emit(kind)

## Süreli hasar dokunulmazlık vermez; öldürebilir.
func _suffer(delta: float, moving: bool) -> void:
	var hurt := Status.tick(fx, delta, moving)
	for kind: String in hurt:
		var safe: float = health.invulnerable
		health.invulnerable = 0.0
		health.damage(hurt[kind], 0.0, false, kind)
		health.invulnerable = maxf(health.invulnerable, safe) # Son Nefes ya da Daha Değil kaldırdıysa verdiği süre silinmez.

func _process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input == Vector2.ZERO:
		input = steer
	step(delta, input, Input.is_action_just_pressed("dash"))
	# Yanıp sönme: dokunulmazlık görünsün.
	visible = health.invulnerable <= 0.0 or fmod(health.invulnerable, 0.2) > 0.08

func step(delta: float, input: Vector2, dash: bool) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if input != Vector2.ZERO:
		facing = input.normalized()
	if not fx.is_empty():
		_suffer(delta, input != Vector2.ZERO)
	if dash and cooldown_left <= 0.0 and not Status.stopped(fx):
		fx.erase("bagli") # Atılmak tutan elden kurtarır.
		_dash_left = dash_time
		cooldown_left = dash_cooldown
		_dash_direction = facing
		dashed.emit()

	var move := Vector2.ZERO
	var walk_time := delta
	if _dash_left > 0.0:
		var t := minf(delta, _dash_left)
		move = _dash_direction * (dash_distance / dash_time) * t
		_dash_left -= t
		walk_time = delta - t
	var current_speed: float = stats.value("hiz", speed) if stats else speed
	current_speed *= maxf(1.0 + haste, 0.0) * Status.pace(fx) * (0.0 if carried else 1.0)
	move += input.limit_length(1.0) * current_speed * walk_time
	if terrain and not carried:
		move = terrain.stride(move, delta, _dash_left > 0.0)
		if timeless:
			move /= maxf(terrain.drag(position), 0.05)

	move += Vector2(push.x, push.z) * delta
	push = push.move_toward(Vector3.ZERO, delta * 18.0)
	# Eksenler ayrı denenir: sütuna sürtünürken kayılabilsin.
	# Uzun adım bölünür: düşük karede sütunun üstünden atlanmasın.
	var parts := maxi(ceili(move.length() / float(Solids.table()["adim"])), 1)
	for n in parts:
		_try_move(Vector3(move.x / parts, 0, 0))
		_try_move(Vector3(0, 0, move.y / parts))
	if solids and not is_dashing():
		position = solids.slide(position, Vector3(move.x, 0, move.y))
	rotation.y = atan2(facing.x, facing.y)
	health.tick(delta)
	_check_ground()

## Atılırken boşluğun üstünden geçilir; bitişte altında karo yoksa düşülür.
func _check_ground() -> void:
	if ground == null or is_dashing():
		return
	if ground.is_walkable(position):
		if ground.is_solid(position):
			last_solid = position
		return
	position = ground.nearest_safe(last_solid)
	last_solid = position
	# Dokunulmazlık sürerken tekrar düşmek can götürmez.
	health.damage(health.max_hp * fall_ratio, fall_invuln, true)

func _try_move(offset: Vector3) -> void:
	var next := position + offset
	next.x = clampf(next.x, -half_extent, half_extent)
	next.z = clampf(next.z, -half_depth, half_depth)
	if is_blocked.is_valid() and is_blocked.call(next):
		return
	position = next
