extends RefCounted
## Klavye ve kumanda eylemleri. Dokunmatik aynı eylemleri basar (ui/touch_controls.gd); fare: player/mouse_control.gd.

static func ensure() -> void:
	_action("move_left", [_key(KEY_A), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_action("move_right", [_key(KEY_D), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_action("move_up", [_key(KEY_W), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_action("move_down", [_key(KEY_S), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	var attack: Array = [_key(KEY_J), _button(JOY_BUTTON_X)]
	_action("attack", attack)
	_action("character", [_key(KEY_C), _button(JOY_BUTTON_BACK)])
	_action("inventory", [_key(KEY_I)])
	_action("interact", [_key(KEY_F)])
	_action("skills", [_key(KEY_K)])
	_action("portal", [_key(KEY_T)])
	_action("journal", [_key(KEY_L)])
	_action("map", [_key(KEY_TAB), _key(KEY_M)])
	_action("skill_1", [_key(KEY_1), _button(JOY_BUTTON_B)])
	_action("skill_2", [_key(KEY_2), _button(JOY_BUTTON_Y)])
	_action("potion_hp", [_key(KEY_Q), _button(JOY_BUTTON_LEFT_SHOULDER)])
	_action("potion_mp", [_key(KEY_E), _button(JOY_BUTTON_RIGHT_SHOULDER)])
	_action("dash", [_key(KEY_SPACE), _button(JOY_BUTTON_A)])

static func _action(name: String, events: Array) -> void:
	if InputMap.has_action(name):
		return
	InputMap.add_action(name, 0.2)
	for e: InputEvent in events:
		InputMap.action_add_event(name, e)

static func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

static func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e

static func _button(index: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = index
	return e
