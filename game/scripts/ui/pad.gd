extends Control
## Oyun kolu: ekranlarda düğmeden düğmeye gezinme, oyunda duruma göre A ve X (GDD 01).

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const DIRECTIONS := {JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT, JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN}
const REACH := 2.5 ## Yerdeki eşyaya uzanma.
const FIRST_REPEAT := 0.38
const REPEAT := 0.13

static var active := false ## En son kol mu kullanıldı?

var main: Node
var focus: Button
var _rect := Rect2() ## Ekran yeniden kurulunca aynı yere dönmek için.
var _screen: Node
var _armed := -1 ## Ekran açıkken basılan düğme; bırakılınca çalışır.
var _pending := -1 ## Sonraki karede yapılacak ekran işi.
var _pending_frame := 0
var _held := "" ## Oyunda A ile basılan eylem.
var _wait := 0.0
var _repeating := false
var _stick := Vector2.ZERO

func setup(main_node: Node) -> void:
	main = main_node
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		_use(true)
		if get_tree().paused:
			_menu_button(event)
			get_viewport().set_input_as_handled()
		else:
			_game_button(event)
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.4:
			_use(true)
		if event.axis == JOY_AXIS_LEFT_X:
			_stick.x = event.axis_value
		elif event.axis == JOY_AXIS_LEFT_Y:
			_stick.y = event.axis_value
	elif event is InputEventKey or event is InputEventScreenTouch or (event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION):
		_use(false)

func _use(pad: bool) -> void:
	if pad == active:
		return
	active = pad
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE
	if pad:
		main.touch.visible = false
	else:
		_leave()

## A: yakında bir şey varsa al / konuş, yoksa atıl. X: köyde görev. Start: menü.
func _game_button(event: InputEventJoypadButton) -> void:
	if not event.pressed:
		if event.button_index == JOY_BUTTON_A and _held != "":
			Input.action_release(_held)
			_held = ""
		return
	match event.button_index:
		JOY_BUTTON_START:
			main.menu.back()
		JOY_BUTTON_A:
			var close: bool = main.town.near != "" or (not main.town.inside and main.ground_loot.nearest_item(REACH) >= 0)
			_held = "interact" if close else "dash"
			Input.action_press(_held)
		JOY_BUTTON_X:
			if main.town.inside and main.town.quest_button.visible:
				main.town.quest_button.pressed.emit()

## Bırakınca çalışır: ekran kapanınca aynı basış oyunda atılma ya da yetenek olmasın.
func _menu_button(event: InputEventJoypadButton) -> void:
	if DIRECTIONS.has(event.button_index):
		if event.pressed:
			move(DIRECTIONS[event.button_index])
		return
	if event.pressed:
		_armed = event.button_index
		return
	if _held != "":
		Input.action_release(_held)
		_held = ""
	if _armed != event.button_index:
		return
	_armed = -1
	# Sonraki karede: basış ve bırakış aynı karedeyse de oyuna sızmasın.
	_pending = event.button_index
	_pending_frame = Engine.get_process_frames()

func _menu_act(button: int) -> void:
	if not get_tree().paused:
		return
	match button:
		JOY_BUTTON_A:
			if _valid():
				focus.pressed.emit()
		JOY_BUTTON_X:
			if _valid():
				# Çantada sağ tık: kuşan, tanımla, çıkar.
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_RIGHT
				click.pressed = true
				focus.gui_input.emit(click)
		JOY_BUTTON_B, JOY_BUTTON_START:
			main.menu.back()

func _valid() -> bool:
	return is_instance_valid(focus) and not focus.is_queued_for_deletion() and focus.is_visible_in_tree() and not focus.disabled

## Açık ekranın basılabilir düğmeleri.
func buttons() -> Array[Button]:
	var out: Array[Button] = []
	var root: Node = null
	for screen in get_parent().get_children():
		if screen.get("_panel") != null:
			root = screen.get("_panel")
	if root == null and main.get_node("Ui/Son").visible:
		root = main.get_node("Ui/Son")
	_screen = root.get_parent() if root else null
	if root:
		for b: Button in root.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion():
				out.append(b)
	return out

func _process(delta: float) -> void:
	queue_redraw()
	if _pending >= 0 and Engine.get_process_frames() > _pending_frame:
		var button := _pending
		_pending = -1
		_menu_act(button)
	if not active or main == null or not get_tree().paused:
		if focus:
			_leave()
			_rect = Rect2()
		return
	var before := _screen
	if not _valid():
		_pick(before)
	_wait -= delta
	if _stick.length() < 0.5:
		_wait = 0.0
		_repeating = false
	elif _wait <= 0.0:
		_wait = REPEAT if _repeating else FIRST_REPEAT
		_repeating = true
		move(Vector2(signf(_stick.x), 0) if absf(_stick.x) > absf(_stick.y) else Vector2(0, signf(_stick.y)))

## Odak yoksa: aynı ekranda en yakın düğme, yeni ekranda ilk işe yarar düğme.
func _pick(before: Node) -> void:
	var list := buttons()
	if list.is_empty():
		focus = null
		return
	var best := list[0]
	if _screen == before and _rect.has_area():
		for b in list:
			if b.get_global_rect().get_center().distance_to(_rect.get_center()) < best.get_global_rect().get_center().distance_to(_rect.get_center()):
				best = b
	elif list.size() > 1 and best.has_meta("kapat"):
		best = list[1]
	_enter(best)

func move(way: Vector2) -> void:
	if not _valid():
		_pick(_screen)
		return
	var next := neighbor(focus, way, buttons())
	if next:
		_enter(next)

static func neighbor(from: Button, way: Vector2, list: Array[Button]) -> Button:
	var a := from.get_global_rect()
	var best: Button = null
	var best_score := INF
	for b in list:
		var r := b.get_global_rect()
		var gap := r.get_center() - a.get_center()
		if b == from or gap.dot(way) <= 4.0:
			continue
		# Aynı sıradakiler öne geçer: yandaki boşluk, uzaklıktan çok sayılır.
		var side := absf(gap.dot(way.orthogonal()))
		var overlap := (a.size + r.size).dot(way.orthogonal().abs()) * 0.5
		# Alakasız sütuna atlamasın.
		if way.y != 0.0 and side - overlap > gap.dot(way) * 2.0:
			continue
		var score := gap.dot(way) + maxf(side - overlap, 0.0) * 4.0 + side * 0.4
		if score < best_score:
			best_score = score
			best = b
	return best

func _enter(b: Button) -> void:
	_leave()
	focus = b
	_rect = b.get_global_rect()
	ItemTip.enabled = true
	ItemTip.point = _rect.end - Vector2(12, 12)
	b.mouse_entered.emit()

func _leave() -> void:
	if is_instance_valid(focus) and not focus.is_queued_for_deletion():
		focus.mouse_exited.emit()
	focus = null

func _draw() -> void:
	if active and get_tree().paused and _valid():
		var beat := 4.0 + sin(Time.get_ticks_msec() * 0.006) * 2.0
		Kit.nine(self, "odak", focus.get_global_rect().grow(beat))
		Kit.write(self, Vector2(24, size.y - 6), tr("UI_PAD_HELP"), -1, 16, Kit.FADED, HORIZONTAL_ALIGNMENT_LEFT)
