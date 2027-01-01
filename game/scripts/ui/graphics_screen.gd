extends Control
## Grafik ayarları sayfası: beş sekme (data/grafik.json). Kâğıt soldadır, sağda oyunun kendisi durur: her seçim hemen orada görünür.

const Settings := preload("res://game/scripts/core/settings.gd")
const Graphics := preload("res://game/scripts/core/graphics.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const SHEET := Rect2(8, 6, 700, 708)
const ASIDE := -7.4 ## Kamera bu kadar kayar (m): kahraman kâğıdın yanında görünür.
const LEFT := 30.0
const WIDE := 656.0

var on_close := Callable()
var _panel: Control
var _tab := 0
var _told := "" ## Altta açıklaması duran seçenek.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	get_tree().paused = true
	_told = ""
	_shift(ASIDE)
	_build()
	Kit.enter(_panel)

func close() -> void:
	_shift(0.0)
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func _shift(aside: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		camera.h_offset = aside
		camera.v_offset = 0.0

## Menüdeki satırda: hazır ayarın adı ya da Custom.
func summary() -> String:
	if Graphics.custom():
		return tr("UI_GFX_CUSTOM")
	var name_ := tr("UI_QUALITY_%d" % Graphics.preset())
	return name_ if Settings.values["kalite"] >= 0.0 else tr("UI_GFX_AUTO") % name_

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _changed(key: String) -> void:
	_told = key
	get_tree().call_group("goruntu", "apply_quality")
	if key in ["iz", "hazir"]:
		_show_prints()
	_rebuild()

## İz ayarı: kahramanın yanına örnek adımlar basılır.
func _show_prints() -> void:
	var stage := get_tree().get_first_node_in_group("olay_sahnesi")
	if stage and stage.sprites.prints.on():
		stage.sprites.prints.sample(stage.hero())

func _keys() -> Array:
	return Graphics.data()["secenek"].keys().filter(func(key: String) -> bool:
		return Graphics.row(key)["sayfa"] == Graphics.data()["sayfa"][_tab] and Graphics.offered(key))

func _build() -> void:
	_panel = Kit.screen(self, 0.0)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", SHEET)
		Kit.nine(ci, "kagit", Rect2(20, 84, 676, 618)))
	Kit.label(stage, tr("UI_GFX_TITLE"), Vector2(44, 26), 36, "Baslik")
	Kit.button(stage, tr("UI_GFX_RESET"), Rect2(330, 8, 272, 76), func() -> void:
		Graphics.reset()
		_changed("hazir"), "", 20)
	Kit.closer(stage, close, Vector2(616, 8))
	var tabs: Array = Graphics.data()["sayfa"]
	var tab_wide := WIDE / tabs.size()
	var tab_high := 75.0 if Kit.phone else 56.0
	for n in tabs.size():
		Kit.button(stage, tr("UI_GFX_TAB_" + String(tabs[n]).to_upper()), Rect2(LEFT + n * tab_wide, 90, tab_wide - 4, tab_high), func() -> void:
			_tab = n
			_told = ""
			_rebuild(), "Satir" if n == _tab else "", 19) # Açık sekme kâğıttandır.
	var top := 94.0 + tab_high
	var pitch := 76.0 if Kit.phone else 61.0
	if _tab == 0: # Hazır ayar ve çizim ölçeği ekran sekmesinin başındadır.
		_row(stage, top, pitch, tr("UI_GFX_PRESET"), summary(), _step_preset)
		_row(stage, top + pitch, pitch, tr("UI_GFX_SCALE"), "%d%%" % roundi(Settings.values["cozunurluk"] * 100.0), _step_scale)
		top += pitch * 2.0
	for key: String in _keys():
		var choice: String = Graphics.row(key)["secim"][Graphics.level(key)]
		_row(stage, top, pitch, tr(Graphics.row(key)["ad"]), tr(choice) if choice.begins_with("UI_") else choice, _step.bind(key))
		top += pitch
	var note := {"": "UI_GFX_HINT", "hazir": "UI_GFX_PRESET_NOTE", "olcek": "UI_GFX_SCALE_NOTE"}
	Kit.bound(Kit.label(stage, tr(note[_told] if note.has(_told) else Graphics.row(_told)["ad"] + "_NOTE"), Vector2(LEFT + 14, 630), 20, "Murekkep", Kit.INK, WIDE - 28), LEFT + WIDE - 14, 694)

## Ad solda, seçim ortada, iki yanında oklar.
func _row(stage: Control, y: float, pitch: float, title: String, value: String, step: Callable) -> void:
	var high := pitch - 2.0
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.write(ci, Vector2(LEFT + 14, y + high * 0.5 + 8), title, 238, 21, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
		Kit.nine(ci, "etiket", Rect2(LEFT + 342, y + high * 0.5 - 20, 226, 40))
		Kit.write(ci, Vector2(LEFT + 350, y + high * 0.5 + 8), value, 210, 20, Kit.WAX, HORIZONTAL_ALIGNMENT_CENTER, false, false))
	for way: int in [-1, 1]:
		var b := Kit.button(stage, "<" if way < 0 else ">", Rect2(LEFT + (262 if way < 0 else 574), y, 76, high), step.bind(way), "", 24)
		b.tooltip_text = title

func _step(way: int, key: String) -> void:
	var count: int = Graphics.row(key)["secim"].size()
	Graphics.choose(key, posmod(Graphics.level(key) + way, count))
	_changed(key)

func _step_preset(way: int) -> void:
	var now := int(Settings.values["kalite"])
	if Graphics.custom(): # Önce bulunduğu hazır ayara döner.
		now = Graphics.preset() - way
	Graphics.take_preset(posmod(now + 1 + way, 5) - 1)
	_changed("hazir")

func _step_scale(way: int) -> void:
	var steps: Array = Graphics.data()["cozunurluk"]
	var at := 0
	for n in steps.size():
		if absf(float(steps[n]) - float(Settings.values["cozunurluk"])) < absf(float(steps[at]) - float(Settings.values["cozunurluk"])):
			at = n
	Settings.change("cozunurluk", float(steps[posmod(at + way, steps.size())]))
	_changed("olcek")
