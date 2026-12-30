extends Node
## Tarayıcı sayfasıyla konuşma (tools/web/kabuk.html): ad yazma kutusu, geri tuşu, uygulamadan çıkıp dönme. Web dışında hiçbir şey yapmaz.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")

static var _typed: JavaScriptObject ## Geri çağrılar bellekte tutulmalı.
var _event: JavaScriptObject
var main: Node

## Telefonda oyunun yazı kutusu klavye açamaz: dokununca sayfanın kendi kutusu açılır, sonuç buraya yazılır.
static func type_into(edit: LineEdit, title: String) -> void:
	if not OS.has_feature("web") or not Kit.phone:
		return
	edit.virtual_keyboard_enabled = false
	edit.gui_input.connect(func(event: InputEvent) -> void:
		if not (event is InputEventMouseButton) or event.pressed:
			return
		_typed = JavaScriptBridge.create_callback(func(args: Array) -> void:
			if is_instance_valid(edit) and args.size() > 0:
				edit.text = str(args[0]).left(edit.max_length)
				edit.text_changed.emit(edit.text))
		var window: JavaScriptObject = JavaScriptBridge.get_interface("window")
		if window.diyarYazi:
			window.diyarYazi(title, edit.text, edit.max_length, _typed))

func setup(main_node: Node) -> void:
	main = main_node
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("web"):
		return
	_event = JavaScriptBridge.create_callback(func(args: Array) -> void: heard(str(args[0])))
	(JavaScriptBridge.get_interface("window") as JavaScriptObject).diyarOlay = _event
	JavaScriptBridge.eval("window.diyarGeri && window.diyarGeri()", true)

## "gizli": sekme arkaya gitti, "geri": telefonun geri tuşu.
func heard(what: String) -> void:
	match what:
		"gizli":
			main.touch.let_go()
			main.save_game()
			if not main.town.inside: # Dönünce savaşın ortasına düşmesin.
				main.menu.open(false)
		"geri":
			if not main.menu.on_title():
				main.menu.back()
			elif OS.has_feature("web"):
				main.save_game()
				JavaScriptBridge.eval("window.diyarCik && window.diyarCik()", true)
