extends Control
## Sol yarıda yüzen çubuk, sağ altta saldırı ve atılma düğmeleri. Yalnız dokunmatik ekranda görünür.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const STICK_RADIUS := 110.0
const BUTTON_RADIUS := 84.0
const DASH_RADIUS := 56.0
const DASH_OFFSET := Vector2(-190.0, 40.0)
const SKILL_RADIUS := 52.0
const SKILL_OFFSETS := [Vector2(-150.0, -96.0), Vector2(-4.0, -166.0), Vector2(-122.0, -222.0), Vector2(-268.0, -64.0)] ## Dört yetenek, saldırının çevresinde yay çizer.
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
	if modulate.a <= 0.0:
		return
	var a := button_center()
	var c := a + DASH_OFFSET
	var arcs := []
	if _stick_finger != -1:
		_disc("halka", _origin, STICK_RADIUS, Color(1, 1, 1, 0.4))
		_disc("kose_normal", _knob, STICK_RADIUS * 0.42, Color(1, 1, 1, 0.9))
	_disc("halka_bas" if _attack_finger != -1 else "halka", a, BUTTON_RADIUS)
	var ready: bool = player == null or player.cooldown_left <= 0.0
	_disc("halka_bas" if _dash_finger != -1 else "halka", c, DASH_RADIUS)
	for slot: int in SKILL_OFFSETS.size():
		if book:
			_disc("halka_bas" if _skill_fingers[slot] != -1 else "halka", a + SKILL_OFFSETS[slot], SKILL_RADIUS, Color.WHITE if book.slots[slot] != "" else Color(1, 1, 1, 0.45))
	_disc("saldiri", a, BUTTON_RADIUS * 0.66)
	_disc("atilma", c, DASH_RADIUS * 0.66, Color.WHITE if ready else Color(0.45, 0.45, 0.55))
	if not ready:
		arcs.append([c, DASH_RADIUS, 1.0 - player.cooldown_left / player.dash_cooldown])
	for slot: int in SKILL_OFFSETS.size():
		if book == null or book.slots[slot] == "":
			continue
		var id: String = book.slots[slot]
		var left: float = book.cooldowns.get(id, 0.0)
		var usable: bool = left <= 0.0 and book.vitals.mana + book.vitals.debt >= book.mana_of(id)
		_disc(Kit.skill_icon(id), a + SKILL_OFFSETS[slot], SKILL_RADIUS * 0.76, Color.WHITE if usable else Color(0.4, 0.42, 0.6))
		if left > 0.0:
			arcs.append([a + SKILL_OFFSETS[slot], SKILL_RADIUS, 1.0 - left / book.wait_of(id)])
	if inventory:
		for k in 2:
			var held: int = inventory.potions("can" if k == 0 else "mana")
			_disc("halka_bas" if _potion_fingers[k] != -1 else "halka", potion_center(k), POTION_RADIUS)
			Kit.draw_fit(self, ("iksir_can" if k == 0 else "iksir_mana") if held > 0 else "iksir_bos", Rect2(potion_center(k) - Vector2(24, 30), Vector2(48, 60)))
		for k in 2:
			Kit.write(self, potion_center(k) + Vector2(4, 32), str(inventory.potions("can" if k == 0 else "mana")), 40, 20)
	# Dolan ışık halkası: bekleme bitince kapanır.
	for row: Array in arcs:
		draw_arc(row[0], row[1] * 0.92, -PI / 2, -PI / 2 + TAU * clampf(row[2], 0.0, 1.0), 40, Color(1, 0.78, 0.36, 0.95), 6.0)

func _disc(name: String, at: Vector2, radius: float, tint := Color.WHITE) -> void:
	Kit.draw(self, name, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), tint)
