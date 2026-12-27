extends Control
## Tuş atama ekranı: satıra bas, yeni tuşa bas. Kullanılan tuş seçilirse ikisi yer değiştirir.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const FIXED := [KEY_ESCAPE, KEY_F11] ## Atanamaz.

var on_close := Callable()
var _panel: Control
var _waiting := "" ## Tuş beklenen eylem.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	get_tree().paused = true
	_waiting = ""
	_build()

func close() -> void:
	_panel.queue_free()
	_panel = null
	get_tree().paused = false
	on_close.call()

func _input(event: InputEvent) -> void:
	if _waiting == "" or not (event is InputEventKey or event is InputEventJoypadButton) or not event.is_pressed():
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and not event.physical_keycode in FIXED:
		Settings.change("tuslar", InputSetup.rebind(_waiting, event.physical_keycode))
	_waiting = ""
	_rebuild()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.08, 0.96)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var title := Label.new()
	title.text = tr("UI_PRESS_KEY" if _waiting != "" else "UI_KEYS")
	title.position = Vector2(60, 28)
	title.add_theme_font_size_override("font_size", 30)
	_panel.add_child(title)
	_button(tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), close)
	var n := 0
	for action: String in InputSetup.REBINDABLE:
		var key := "…" if _waiting == action else InputSetup.key_name(action)
		_button("%s:  %s" % [tr("UI_ACT_" + action.to_upper()), key], Rect2(60 + (n % 2) * 590, 100 + (n / 2) * 62, 570, 54), _wait_for.bind(action))
		n += 1
	_button(tr("UI_KEYS_DEFAULT"), Rect2(650, 100 + (n / 2) * 62, 570, 54), _reset)

func _wait_for(action: String) -> void:
	_waiting = action
	_rebuild()

func _reset() -> void:
	InputSetup.restore_defaults()
	Settings.change("tuslar", {})
	_rebuild()

func _button(text: String, rect: Rect2, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	_panel.add_child(b)
