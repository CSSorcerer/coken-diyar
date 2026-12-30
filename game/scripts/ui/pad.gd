extends "res://game/scripts/ui/menu_focus.gd"
## Oyun kolu: ekranlarda düğmeden düğmeye gezinme, oyunda duruma göre A ve X (GDD 01). Sağ çubuk uzun yazıyı kaydırır.
## Klavye de aynı çerçeveyi gezdirir (menu_keys.gd). Çerçeve menu_focus.gd'de, komşular focus_map.gd'de, kaydırma menu_scroll.gd'dedir.

const DIRECTIONS := {JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT, JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN}
const REACH := 2.5 ## Yerdeki eşyaya uzanma.
const FIRST_REPEAT := 0.38
const REPEAT := 0.13

var _armed := -1 ## Ekran açıkken basılan düğme; bırakılınca çalışır.
var _pending := -1 ## Sonraki karede yapılacak ekran işi.
var _pending_frame := 0
var _pending_step := 0
var _mouse := Vector2.INF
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
	add_to_group("odak")

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		_use(true)
		if not get_tree().paused:
			_game_button(event)
		elif not (controls().is_empty() and _screen and _screen.has_method("_input")): # Düğmesiz hikâye sayfasını kendisi çevirir.
			_menu_button(event)
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.4:
			_use(true)
		if event.axis == JOY_AXIS_LEFT_X:
			_stick.x = event.axis_value
		elif event.axis == JOY_AXIS_LEFT_Y:
			_stick.y = event.axis_value
		elif event.axis == JOY_AXIS_RIGHT_Y:
			scroll.stick = event.axis_value
	elif event is InputEventKey:
		_use(false)
		if get_tree().paused and keys.take(event):
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch or (event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION):
		_use(false)
		# Yerinden kıpırdamayan farenin olayı (pencere, ekran değişimi) klavyenin çerçevesini silmez.
		if not event is InputEventMouseMotion or (_mouse != Vector2.INF and _mouse.distance_to(event.position) > 1.0):
			keys.on = false
		if event is InputEventMouse:
			_mouse = event.position

func _use(pad: bool) -> void:
	if pad == active:
		return
	active = pad
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE
	if pad:
		keys.on = false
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
	arm(event.button_index, event.pressed)

func arm(button: int, pressed: bool) -> void:
	if pressed:
		_armed = button
		return
	if _held != "":
		Input.action_release(_held)
		_held = ""
	if _armed != button:
		return
	_armed = -1
	# Sonraki karede: basış ve bırakış aynı karedeyse de oyuna sızmasın.
	_pending = button
	_pending_frame = Engine.get_process_frames()
	_pending_step = Engine.get_physics_frames() # Hızlı ekranda bir fizik adımı bitmeden birkaç kare geçer: atılma o adımda okunur.

func _menu_act(button: int) -> void:
	if not get_tree().paused:
		return
	match button:
		JOY_BUTTON_A:
			if valid() and not Map.seen(focus).has_area():
				enter(focus) # Kayıp gitmişse önce görünür.
			elif valid() and focus is LineEdit:
				focus.grab_focus()
				focus.edit()
			elif valid():
				(focus as Button).pressed.emit()
		JOY_BUTTON_X:
			if valid() and Map.seen(focus).has_area():
				# Çantada sağ tık: kuşan, tanımla, çıkar.
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_RIGHT
				click.pressed = true
				focus.gui_input.emit(click)
		JOY_BUTTON_B, JOY_BUTTON_START:
			main.menu.back()

func _process(delta: float) -> void:
	queue_redraw()
	if _pending >= 0 and Engine.get_process_frames() > _pending_frame and Engine.get_physics_frames() > _pending_step:
		var button := _pending
		_pending = -1
		_menu_act(button)
		if not is_inside_tree(): # Kahraman seçildi: sahne yeniden kuruluyor.
			return
	if main == null or not get_tree().paused:
		_leave()
		_rect = Rect2()
		keys.on = false # Yeni ekranda ilk basış yine yalnız gösterir: ölünce basılan atılma tuşu köyde uyandırmasın.
		scroll.stop()
		return
	_scroll(delta)
	if not shows():
		_leave()
		return
	if not valid():
		pick()
	elif _seek > 0:
		_seek -= 1
		_reveal()
	if valid():
		_rect = focus.get_global_rect()
	_wait -= delta
	if _stick.length() < 0.5:
		_wait = 0.0
		_repeating = false
	elif _wait <= 0.0:
		_wait = REPEAT if _repeating else FIRST_REPEAT
		_repeating = true
		move(Vector2(signf(_stick.x), 0) if absf(_stick.x) > absf(_stick.y) else Vector2(0, signf(_stick.y)))
