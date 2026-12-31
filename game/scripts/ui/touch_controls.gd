extends Control
## Sol yarıda yüzen çubuk, sağ altta saldırı ve atılma düğmeleri. Yalnız dokunmatik ekranda görünür.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const RankMark := preload("res://game/scripts/ui/rank_mark.gd")
const STICK_RADIUS := 110.0
const BUTTON_RADIUS := 84.0
const DASH_RADIUS := 56.0
const DASH_OFFSET := Vector2(-190.0, 40.0)
const SKILL_RADIUS := 52.0
const SKILL_OFFSETS := [Vector2(-150.0, -96.0), Vector2(-4.0, -166.0), Vector2(-122.0, -222.0), Vector2(-268.0, -64.0)] ## Dört yetenek, saldırının çevresinde yay çizer.
const BUTTON_MARGIN := Vector2(150.0, 140.0)
const MOVES := ["move_left", "move_right", "move_up", "move_down"]

const POTIONS := ["potion_hp", "potion_mp"]
const POTION_RADIUS := 44.0
const GONE := [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_PREDELETE]

var player: Node3D
var inventory: RefCounted
var book: RefCounted
var _fingers := {} ## Parmak -> bastığı eylem ("move": çubuk). Aynı düğmeye iki parmak basabilir; sonuncusu kalkınca bırakılır.
var _asleep := false ## Bir ekran açık: parmaklar unutulmaz ama hiçbir eylem basılı kalmaz.
var _last_touch := -100000
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # Parmak, ekran açıkken kalkarsa da duyulsun: yoksa kahraman kendi başına yürür.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(func() -> void:
		Kit.phone = visible
		if not visible:
			let_go())
	visible = DisplayServer.is_touchscreen_available()
	Kit.phone = visible

func button_center() -> Vector2:
	return size - BUTTON_MARGIN

## Kürelerin üstünde.
func potion_center(k: int) -> Vector2:
	return Vector2(size.x * 0.5 + (-130.0 if k == 0 else 130.0), size.y - 170.0)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		visible = true
		_last_touch = Time.get_ticks_msec()
		if not event.pressed:
			_release(event.index)
		elif not get_tree().paused:
			_press(event.index, event.position)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and Time.get_ticks_msec() - _last_touch > 800:
		visible = false
	elif event is InputEventScreenDrag and _fingers.get(event.index, "") == "move":
		_drag(event.position)

## Parmağın altındaki eylem; hiçbiri değilse "". En yakın düğme kazanır: komşu düğmelerin payları birbirine biner.
func action_at(pos: Vector2) -> String:
	var best := ""
	var gap := 1.0
	var spots := [["attack", button_center(), BUTTON_RADIUS * 1.2], ["dash", button_center() + DASH_OFFSET, DASH_RADIUS * 1.3]]
	for k in 2:
		spots.append([POTIONS[k], potion_center(k), POTION_RADIUS * 1.2])
	for slot: int in SKILL_OFFSETS.size():
		if book and book.slots[slot] != "":
			spots.append(["skill_%d" % (slot + 1), button_center() + SKILL_OFFSETS[slot], SKILL_RADIUS * 1.15])
	for row: Array in spots:
		var far: float = pos.distance_to(row[1]) / float(row[2])
		if far <= gap:
			gap = far
			best = row[0]
	return best

func _press(finger: int, pos: Vector2) -> void:
	_release(finger) # Bırakması kaybolmuş eski parmak.
	var action := action_at(pos)
	if action != "":
		_fingers[finger] = action
		Input.action_press(action)
	elif pos.x < size.x * 0.5 and not _busy("move") and not _on_button(pos):
		_fingers[finger] = "move"
		_origin = pos
		_knob = pos

## Köşe ve konuşma düğmesine basan parmak çubuk açmaz.
func _on_button(pos: Vector2) -> bool:
	for b in get_parent().get_children():
		if b is Button and b.is_visible_in_tree() and b.get_global_rect().has_point(pos):
			return true
		if b is Control and b.get("open_button") != null and b.open_button.is_visible_in_tree() and b.open_button.get_global_rect().has_point(pos):
			return true
	return false

func _busy(action: String) -> bool:
	return _fingers.values().has(action)

func _drag(pos: Vector2) -> void:
	var offset := (pos - _origin).limit_length(STICK_RADIUS)
	_knob = _origin + offset
	if _asleep:
		return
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
	if not _fingers.has(finger):
		return
	var action: String = _fingers[finger]
	_fingers.erase(finger)
	if not _busy(action):
		_lift(action)

func _lift(action: String) -> void:
	for name_: String in MOVES if action == "move" else [action]:
		Input.action_release(name_)

## Bütün parmakları unutur: uygulama arkaya atılınca bırakma olayı gelmeyebilir.
func let_go() -> void:
	for finger: int in _fingers.keys():
		_release(finger)

func _notification(what: int) -> void:
	if what in GONE:
		let_go()

## Ekran açılınca eylemler bırakılır; kapanınca hâlâ basan çubuk ve saldırı parmağı sürer, tek basışlık düğmeler yeniden basmaz.
func _sleep(on: bool) -> void:
	_asleep = on
	for finger: int in _fingers.keys():
		var action: String = _fingers[finger]
		if on:
			_lift(action)
			if action not in ["move", "attack"]:
				_fingers.erase(finger)
		elif action == "move":
			_drag(_knob)
		else:
			Input.action_press(action)

func _process(_delta: float) -> void:
	if _asleep != get_tree().paused:
		_sleep(not _asleep)
	queue_redraw()

func _draw() -> void:
	if modulate.a <= 0.0:
		return
	var a := button_center()
	var c := a + DASH_OFFSET
	var arcs := []
	if _busy("move"):
		_disc("halka", _origin, STICK_RADIUS, Color(1, 1, 1, 0.4))
		_disc("kose_normal", _knob, STICK_RADIUS * 0.42, Color(1, 1, 1, 0.9))
	_disc("halka_bas" if _busy("attack") else "halka", a, BUTTON_RADIUS)
	var ready: bool = player == null or player.cooldown_left <= 0.0
	_disc("halka_bas" if _busy("dash") else "halka", c, DASH_RADIUS)
	for slot: int in SKILL_OFFSETS.size():
		if book:
			_disc("halka_bas" if _busy("skill_%d" % (slot + 1)) else "halka", a + SKILL_OFFSETS[slot], SKILL_RADIUS, Color.WHITE if book.slots[slot] != "" else Color(1, 1, 1, 0.45))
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
			_disc("halka_bas" if _busy(POTIONS[k]) else "halka", potion_center(k), POTION_RADIUS)
			Kit.draw_fit(self, ("iksir_can" if k == 0 else "iksir_mana") if held > 0 else "iksir_bos", Rect2(potion_center(k) - Vector2(24, 30), Vector2(48, 60)))
			RankMark.vital(self, "can" if k == 0 else "mana", potion_center(k) + Vector2(0, 6), 18.0)
		for k in 2:
			Kit.write(self, potion_center(k) + Vector2(4, 32), str(inventory.potions("can" if k == 0 else "mana")), 40, 20)
	# Dolan ışık halkası: bekleme bitince kapanır.
	for row: Array in arcs:
		draw_arc(row[0], row[1] * 0.92, -PI / 2, -PI / 2 + TAU * clampf(row[2], 0.0, 1.0), 40, Color(1, 0.78, 0.36, 0.95), 6.0)

func _disc(name: String, at: Vector2, radius: float, tint := Color.WHITE) -> void:
	Kit.draw(self, name, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), tint)
