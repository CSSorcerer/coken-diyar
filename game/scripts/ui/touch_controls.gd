extends Control
## Sol yarıda yüzen çubuk, sağ altta saldırı ve atılma düğmeleri. Yalnız dokunmatik ekranda görünür.

const STICK_RADIUS := 110.0
const BUTTON_RADIUS := 84.0
const DASH_RADIUS := 56.0
const DASH_OFFSET := Vector2(-190.0, 40.0)
const SKILL_RADIUS := 52.0
const SKILL_OFFSETS := [Vector2(-150.0, -96.0), Vector2(-4.0, -166.0), Vector2(-122.0, -222.0), Vector2(-268.0, -64.0)]
const BUTTON_MARGIN := Vector2(150.0, 140.0)
const MOVES := ["move_left", "move_right", "move_up", "move_down"]

var player: Node3D
var inventory: RefCounted
const POTIONS := ["potion_hp", "potion_mp"]
const POTION_RADIUS := 40.0
var _potion_fingers := [-1, -1]

## Kürelerin üstünde.
func potion_center(k: int) -> Vector2:
	return Vector2(size.x * 0.5 + (-130.0 if k == 0 else 130.0), size.y - 170.0)
var book: RefCounted
var _skill_fingers := [-1, -1, -1, -1]
var _last_touch := -100000
var _stick_finger := -1
var _dash_finger := -1
var _attack_finger := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = DisplayServer.is_touchscreen_available()

func button_center() -> Vector2:
	return size - BUTTON_MARGIN

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		visible = true
		_last_touch = Time.get_ticks_msec()
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and Time.get_ticks_msec() - _last_touch > 800:
		visible = false
	elif event is InputEventScreenDrag and event.index == _stick_finger:
		_drag(event.position)

func _press(finger: int, pos: Vector2) -> void:
	for k in 2:
		if pos.distance_to(potion_center(k)) <= POTION_RADIUS * 1.2:
			_potion_fingers[k] = finger
			Input.action_press(POTIONS[k])
			return
	for slot: int in SKILL_OFFSETS.size():
		if book and book.slots[slot] != "" and pos.distance_to(button_center() + SKILL_OFFSETS[slot]) <= SKILL_RADIUS * 1.1:
			_skill_fingers[slot] = finger
			Input.action_press("skill_%d" % (slot + 1))
			return
	if pos.distance_to(button_center()) <= BUTTON_RADIUS * 1.2:
		_attack_finger = finger
		Input.action_press("attack")
	elif pos.distance_to(button_center() + DASH_OFFSET) <= DASH_RADIUS * 1.3:
		_dash_finger = finger
		Input.action_press("dash")
	elif pos.x < size.x * 0.5 and _stick_finger == -1:
		_stick_finger = finger
		_origin = pos
		_knob = pos

func _drag(pos: Vector2) -> void:
	var offset := (pos - _origin).limit_length(STICK_RADIUS)
	_knob = _origin + offset
	var v := offset / STICK_RADIUS
	_set_move(MOVES[0], -v.x)
	_set_move(MOVES[1], v.x)
	_set_move(MOVES[2], -v.y)
	_set_move(MOVES[3], v.y)

func _set_move(action: String, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _release(finger: int) -> void:
	if finger == _stick_finger:
		_stick_finger = -1
		for action: String in MOVES:
			Input.action_release(action)
	if finger == _dash_finger:
		_dash_finger = -1
		Input.action_release("dash")
	if finger == _attack_finger:
		_attack_finger = -1
		Input.action_release("attack")
	for k in 2:
		if finger == _potion_fingers[k]:
			_potion_fingers[k] = -1
			Input.action_release(POTIONS[k])
	for slot: int in SKILL_OFFSETS.size():
		if finger == _skill_fingers[slot]:
			_skill_fingers[slot] = -1
			Input.action_release("skill_%d" % (slot + 1))

## Uygulama arkaya atılırsa parmak bırakma olayı gelmeyebilir.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		_release(_stick_finger)
		_release(_dash_finger)
		_release(_attack_finger)
		for finger: int in _skill_fingers:
			_release(finger)
		_release(_potion_fingers[0])
		_release(_potion_fingers[1])

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if _stick_finger != -1:
		draw_circle(_origin, STICK_RADIUS, Color(1, 1, 1, 0.12))
		draw_circle(_knob, STICK_RADIUS * 0.4, Color(1, 1, 1, 0.45))
	var a := button_center()
	draw_circle(a, BUTTON_RADIUS, Color(1.0, 0.75, 0.4, 0.75 if _attack_finger != -1 else 0.45))
	# Kılıç simgesi.
	draw_line(a + Vector2(-30, 30), a + Vector2(32, -32), Color(1, 1, 1, 0.9), 10.0)
	draw_line(a + Vector2(-30, 2), a + Vector2(-2, 30), Color(1, 1, 1, 0.9), 9.0)
	var c := a + DASH_OFFSET
	var ready: bool = player == null or player.cooldown_left <= 0.0
	draw_circle(c, DASH_RADIUS, Color(0.6, 0.7, 1.0, 0.55 if ready else 0.2))
	if not ready:
		var done: float = 1.0 - player.cooldown_left / player.dash_cooldown
		draw_arc(c, DASH_RADIUS, -PI / 2, -PI / 2 + TAU * done, 48, Color(0.8, 0.85, 1, 0.9), 7.0)
	for x: float in [-14.0, 10.0]:
		var tip := c + Vector2(x + 14.0, 0)
		draw_polyline([tip + Vector2(-17, -19), tip, tip + Vector2(-17, 19)], Color(1, 1, 1, 0.9), 7.0)
	for slot: int in SKILL_OFFSETS.size():
		if book == null or book.slots[slot] == "":
			continue
		var id: String = book.slots[slot]
		var at: Vector2 = a + SKILL_OFFSETS[slot]
		var left: float = book.cooldowns.get(id, 0.0)
		var usable: bool = left <= 0.0 and book.vitals.mana >= book.mana_of(id)
		draw_circle(at, SKILL_RADIUS, Color(0.95, 0.5, 0.25, 0.65 if usable else 0.2))
		if left > 0.0:
			draw_arc(at, SKILL_RADIUS, -PI / 2, -PI / 2 + TAU * (1.0 - left / book.wait_of(id)), 40, Color(1, 0.8, 0.5, 0.9), 6.0)
		var label := tr(id + "_NAME").get_slice(" ", 0)
		draw_string(ThemeDB.fallback_font, at + Vector2(-SKILL_RADIUS, 7), label, HORIZONTAL_ALIGNMENT_CENTER, SKILL_RADIUS * 2, 20)
	for k in 2:
		if inventory == null:
			break
		var kind := "can" if k == 0 else "mana"
		var held: int = inventory.potions(kind)
		var tint := Color(0.8, 0.2, 0.25) if k == 0 else Color(0.25, 0.4, 0.9)
		draw_circle(potion_center(k), POTION_RADIUS, Color(tint, 0.75 if held > 0 else 0.2))
		draw_string(ThemeDB.fallback_font, potion_center(k) + Vector2(-POTION_RADIUS, 9), "x%d" % held, HORIZONTAL_ALIGNMENT_CENTER, POTION_RADIUS * 2, 24)
