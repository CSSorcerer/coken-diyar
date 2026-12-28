extends Control
## Tuş atama ekranı: satıra bas, yeni tuşa bas. Kullanılan tuş seçilirse ikisi yer değiştirir.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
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
	Kit.enter(_panel)

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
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
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	var rows := []
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(20, 14, 1240, 696))
		Kit.nine(ci, "kagit", Rect2(38, 92, 1204, 602))
		Kit.draw_fit(ci, "anahtar", Rect2(44, 26, 58, 62)))
	Kit.label(stage, tr("UI_PRESS_KEY" if _waiting != "" else "UI_KEYS"), Vector2(112, 32), 38, "Baslik")
	Kit.closer(stage, close, Vector2(1182, 8))
	var n := 0
	for action: String in InputSetup.REBINDABLE:
		var key := "…" if _waiting == action else InputSetup.key_name(action)
		var b := Kit.button(stage, "", Rect2(62 + (n % 2) * 584, 112 + (n / 2) * 62, 572, 58), _wait_for.bind(action), "Satir")
		rows.append([b, tr("UI_ACT_" + action.to_upper()), key])
		n += 1
	Kit.layer(stage, func(ci: Control) -> void:
		for row: Array in rows:
			Kit.nine(ci, "etiket", Rect2(row[0].position + Vector2(400, 12), Vector2(150, 34)))
		for row: Array in rows:
			Kit.write(ci, row[0].position + Vector2(26, 36), row[1], 360, 20, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			Kit.write(ci, row[0].position + Vector2(400, 36), row[2], 150, 20, Kit.WAX, HORIZONTAL_ALIGNMENT_CENTER, false, false))
	Kit.button(stage, tr("UI_KEYS_DEFAULT"), Rect2(646, 112 + (n / 2) * 62, 572, 58), _reset, "", 20)

func _wait_for(action: String) -> void:
	_waiting = action
	_rebuild()

func _reset() -> void:
	InputSetup.restore_defaults()
	Settings.change("tuslar", {})
	_rebuild()
