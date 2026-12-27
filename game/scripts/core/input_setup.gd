extends RefCounted
## Klavye ve kumanda eylemleri. Dokunmatik aynı eylemleri basar (ui/touch_controls.gd);
## fare: player/mouse_control.gd; kolun A düğmesi ve ekranları: ui/pad.gd.

const Settings := preload("res://game/scripts/core/settings.gd")

## Eylem -> varsayılan klavye tuşları. Sıra, tuş atama ekranının sırasıdır.
const REBINDABLE := {
	"move_up": [KEY_W], "move_down": [KEY_S], "move_left": [KEY_A], "move_right": [KEY_D],
	"attack": [KEY_J], "dash": [KEY_SPACE], "skill_1": [KEY_1], "skill_2": [KEY_2], "skill_3": [KEY_3], "skill_4": [KEY_4],
	"potion_hp": [KEY_Q], "potion_mp": [KEY_E], "interact": [KEY_F], "inventory": [KEY_I],
	"character": [KEY_C], "skills": [KEY_K], "journal": [KEY_L], "map": [KEY_TAB, KEY_M], "portal": [KEY_T],
}
const PAD := {
	"attack": JOY_BUTTON_X, "skill_1": JOY_BUTTON_B, "skill_2": JOY_BUTTON_Y,
	"potion_hp": JOY_BUTTON_LEFT_SHOULDER, "potion_mp": JOY_BUTTON_RIGHT_SHOULDER,
	"character": JOY_BUTTON_DPAD_LEFT, "inventory": JOY_BUTTON_DPAD_RIGHT, "skills": JOY_BUTTON_DPAD_UP,
	"skill_3": JOY_BUTTON_LEFT_STICK,
	"journal": JOY_BUTTON_DPAD_DOWN, "map": JOY_BUTTON_BACK, "portal": JOY_BUTTON_RIGHT_STICK,
}
const AXES := {
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0], "attack": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "skill_4": [JOY_AXIS_TRIGGER_LEFT, 1.0],
}

static func ensure() -> void:
	if InputMap.has_action("dash"):
		return
	for action: String in REBINDABLE:
		InputMap.add_action(action, 0.2)
		if PAD.has(action):
			var button := InputEventJoypadButton.new()
			button.button_index = PAD[action]
			InputMap.action_add_event(action, button)
		if AXES.has(action):
			var axis := InputEventJoypadMotion.new()
			axis.axis = AXES[action][0]
			axis.axis_value = AXES[action][1]
			InputMap.action_add_event(action, axis)
	restore_defaults()
	for action: String in Settings.values["tuslar"]:
		if REBINDABLE.has(action):
			_set_keys(action, [int(Settings.values["tuslar"][action])])

static func restore_defaults() -> void:
	for action: String in REBINDABLE:
		_set_keys(action, REBINDABLE[action])

## Tuşu eyleme verir; tuş başkasınınsa eski tuş ona geçer. Dönen: kaydedilecek değişiklikler.
static func rebind(action: String, code: Key) -> Dictionary:
	var changed: Dictionary = Settings.values["tuslar"].duplicate()
	var old := keys_of(action)[0]
	for other: String in REBINDABLE:
		if other != action and keys_of(other).has(code):
			_set_keys(other, [old])
			changed[other] = old
	_set_keys(action, [code])
	changed[action] = code
	return changed

static func keys_of(action: String) -> Array[int]:
	var out: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			out.append(event.physical_keycode)
	return out

## Klavyede yazan harf (Türkçe klavyede de doğru).
static func key_name(action: String) -> String:
	var code := keys_of(action)[0] as Key
	if code == KEY_SPACE:
		return TranslationServer.translate("UI_KEY_SPACE")
	var shown := KEY_NONE
	# Tarayıcı ve telefonda bu sorgu yok.
	if OS.has_feature("pc") and DisplayServer.get_name() != "headless":
		shown = DisplayServer.keyboard_get_label_from_physical(code)
	return OS.get_keycode_string(shown if shown != KEY_NONE else code)

static func _set_keys(action: String, codes: Array) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	for code: int in codes:
		var key := InputEventKey.new()
		key.physical_keycode = code as Key
		InputMap.action_add_event(action, key)
