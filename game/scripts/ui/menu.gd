extends Control
## Ana menü ve duraklatma: oyna, yeni kahraman, ses, sarsıntı, dil.

const Settings := preload("res://game/scripts/core/settings.gd")
const KeysScreen := preload("res://game/scripts/ui/keys_screen.gd")
const Sample := preload("res://game/scripts/map/sample.gd")
const Save := preload("res://game/scripts/core/save.gd")

static var skip := false ## Oyun bir kez açıldıysa (ölüm, yeni kahraman) menü çıkmaz.

var open_button: Button
var _panel: Control
var _title := false ## Açılış menüsü mü, duraklatma mı.
var _sure := false
var _row := 0
var _keys := KeysScreen.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = _button(self, tr("UI_MENU"), Rect2(24, 192, 260, 72), open.bind(false))
	get_parent().add_child.call_deferred(_keys)
	if not skip and DisplayServer.get_name() != "headless":
		open(true)
	skip = true

## Android geri tuşu: menüyü açar, kapatır; açılış menüsünde oyundan çıkar.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if _panel and _title:
		_quit()
	else:
		back()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_ESCAPE:
		back()
	elif event.keycode == KEY_F11:
		Settings.change("tam_ekran", not Settings.values["tam_ekran"])

## Açık ekranı kapatır; hiçbiri açık değilse menüyü açar.
func back() -> void:
	if _panel:
		if not _title:
			close()
		return
	for screen in get_parent().get_children():
		if screen.get("_panel") != null:
			screen.call("close" if screen.has_method("close") else "toggle")
			return
	open(false)

func _quit() -> void:
	get_tree().call_group("kayit", "save_game")
	get_tree().quit()

func open(title: bool) -> void:
	if _panel or get_tree().paused:
		return
	_title = title
	_sure = false
	get_tree().paused = true
	_build()

func close() -> void:
	_panel.queue_free()
	_panel = null
	get_tree().paused = false

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.08, 0.82)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var name_label := _label(tr("UI_GAME_NAME"), Vector2(90, 100), 70)
	name_label.add_theme_color_override("font_color", Color("ffd36b"))
	_label(tr("UI_TAGLINE"), Vector2(94, 200), 24)
	var saved := not Save.read().is_empty()
	_button(_panel, tr("UI_CONTINUE" if saved or not _title else "UI_PLAY"), Rect2(90, 280, 380, 100), close)
	if _title and saved:
		_button(_panel, tr("UI_NEW_HERO_SURE" if _sure else "UI_NEW_HERO"), Rect2(90, 400, 380, 84), _new_hero)
	_label(FileAccess.get_file_as_string("res://version.txt").strip_edges(), Vector2(94, 650), 18)
	_label(tr("UI_SETTINGS"), Vector2(720, 110), 34)
	_row = 0
	_volume("muzik", tr("UI_MUSIC"))
	_volume("efekt", tr("UI_SFX"))
	_option("%s: %s" % [tr("UI_QUALITY"), tr("UI_QUALITY_%d" % Settings.quality())], func() -> void:
		Settings.change("kalite", float((Settings.quality() + 1) % 3)))
	_option("%s: %d%%" % [tr("UI_RESOLUTION"), roundi(Settings.values["cozunurluk"] * 100.0)], func() -> void:
		Settings.change("cozunurluk", 1.0 if Settings.values["cozunurluk"] <= 0.5 else Settings.values["cozunurluk"] - 0.25))
	_option("%s: %s" % [tr("UI_SHAKE"), tr("UI_ON" if Settings.values["sarsinti"] else "UI_OFF")], func() -> void:
		Settings.change("sarsinti", not Settings.values["sarsinti"]))
	if Settings.has_window():
		_option("%s: %s" % [tr("UI_FULLSCREEN"), tr("UI_ON" if Settings.values["tam_ekran"] else "UI_OFF")], func() -> void:
			Settings.change("tam_ekran", not Settings.values["tam_ekran"]))
	if Settings.has_window():
		_button(_panel, tr("UI_KEYS"), _next_row(), _open_keys)
	if _title:
		_button(_panel, "Türkçe / English", _next_row(), _switch_language)
	var main := get_parent().get_parent()
	_button(_panel, tr("UI_SAMPLE_BACK" if Sample.active(main) else "UI_SAMPLE"), Rect2(90, 504, 380, 64), func() -> void:
		close()
		Sample.toggle(main))
	if OS.has_feature("pc"):
		_button(_panel, tr("UI_QUIT"), Rect2(90, 580, 380, 60), _quit)

func _open_keys() -> void:
	close()
	_keys.on_close = open.bind(_title)
	_keys.open()

## Ayar satırının yeri; dokunmatikte satırlar daha yüksek.
func _next_row() -> Rect2:
	var pitch := 66.0 if Settings.has_window() else 84.0
	_row += 1
	return Rect2(720, 110.0 + _row * pitch, 440, pitch - 8.0)

func _option(text: String, change: Callable) -> void:
	_button(_panel, text, _next_row(), func() -> void:
		change.call()
		get_tree().call_group("goruntu", "apply_quality")
		_rebuild())

func _volume(key: String, title: String) -> void:
	var rect := _next_row()
	_label("%s  %d%%" % [title, roundi(Settings.values[key] * 100.0)], rect.position + Vector2(0, 18), 26)
	for step: float in [-0.1, 0.1]:
		_button(_panel, "−" if step < 0.0 else "+", Rect2(976 if step < 0.0 else 1072, rect.position.y, 88, rect.size.y), func() -> void:
			Settings.change(key, snappedf(clampf(Settings.values[key] + step, 0.0, 1.0), 0.1))
			Audio.play("SFX_012")
			_rebuild())

func _switch_language() -> void:
	Settings.change("dil", "en" if TranslationServer.get_locale().begins_with("tr") else "tr")
	# Bütün yazılar yeni dille kurulsun.
	skip = false
	get_tree().paused = false
	get_tree().reload_current_scene()

## İkinci dokunuşta kahramanı siler.
func _new_hero() -> void:
	if not _sure:
		_sure = true
		_rebuild()
		return
	Save.erase()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _button(parent: Control, text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	_panel.add_child(label)
	return label
