extends Control
## Hata bildirimi: kopyalanacak metnin tamamı ekranda durur, oyuncu ne verdiğini görür. Hiçbir yere yollanmaz (core/report.gd).

const Report := preload("res://game/scripts/core/report.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const GOOD := Color("9fd08a")
const BAD := Color("ff9d7a")

static var _heard: JavaScriptObject ## Geri çağrı bellekte tutulmalı.

var on_close := Callable()
var _panel: Control
var _text := "" ## Ekrandaki ve kopyalanan aynı metin.
var _note: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	if _panel:
		return
	get_tree().paused = true
	_text = Report.text(get_tree())
	_build()
	Kit.enter(_panel)

func close() -> void:
	if _panel == null:
		return
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	var high := Kit.tall(62.0)
	var foot := 696.0 - high - 6.0
	var sheet := Rect2(38, 92, 1204, foot - 102.0)
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(20, 14, 1240, 696))
		Kit.nine(ci, "kagit", sheet)
		Kit.draw_fit(ci, "gorev", Rect2(44, 26, 58, 62)))
	Kit.label(stage, tr("UI_REPORT_TITLE"), Vector2(112, 32), 38, "Baslik")
	Kit.closer(stage, close, Vector2(1182, 8))
	var room := sheet.grow_individual(-26, -20, -20, -20)
	var body := List.column(List.scroll(stage, room), Vector2.ZERO, room.size.x - 18.0, 2)
	for line in _text.split("\n"):
		List.row(body, line if line != "" else " ", 18, "Murekkep", Kit.WAX if line.begins_with("- [") else Color.TRANSPARENT)
	Kit.button(stage, tr("UI_REPORT_COPY"), Rect2(44, foot, 300, high), _copy, "", 24)
	Kit.button(stage, tr("UI_CLOSE"), Rect2(1036, foot, 200, high), close, "", 24)
	_note = Kit.label(stage, "", Vector2(360, foot), 21, "", Color.TRANSPARENT, 660.0)
	_note.size.y = high
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_say("UI_REPORT_NOTE", Kit.CREAM)

func _say(key: String, tint: Color) -> void:
	_note.text = tr(key)
	_note.add_theme_color_override("font_color", tint)

func _copy() -> void:
	if OS.has_feature("web"): # Motorun panosu telefon tarayıcısında sessizce başarısız olabilir: sayfa kopyalar ve sonucu söyler.
		var window: JavaScriptObject = JavaScriptBridge.get_interface("window")
		if window.diyarKopya:
			_heard = JavaScriptBridge.create_callback(func(args: Array) -> void: _done(args.size() > 0 and str(args[0]) == "tamam"))
			window.diyarKopya(_text, _heard)
			return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		_done(false)
		return
	DisplayServer.clipboard_set(_text)
	_done(not OS.has_feature("pc") or DisplayServer.clipboard_get().replace("\r", "") == _text) # Telefonda pano okumak uyarı çıkarır.

func _done(ok: bool) -> void:
	if _panel and is_instance_valid(_note):
		_say("UI_REPORT_COPIED" if ok else "UI_REPORT_FAILED", GOOD if ok else BAD)
