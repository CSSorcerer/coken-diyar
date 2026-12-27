extends Control
## Geçit ekranı: bulunan geçit taşları arasında yolculuk. Açıkken oyun durur.

const MAPS := ["MAP_009", "MAP_001", "MAP_007"] ## Geçit taşı olan bölgeler, sırayla.

var main: Node
var _panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Gidilecek tek yer varsa sormadan gider.
func open() -> void:
	var lost: String = main.town.fallen if main.town.inside and not MAPS.has(main.town.fallen) else ""
	if main.town.inside and main.hero.waypoints.size() <= 1 and lost == "":
		go(main.hero.waypoints[0])
		return
	get_tree().paused = true
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.04, 0.07, 0.95)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var label := Label.new()
	label.text = tr("UI_WAYPOINT")
	label.position = Vector2(400, 60)
	label.add_theme_font_size_override("font_size", 32)
	_panel.add_child(label)
	_button(tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), close)
	_button(tr("UI_TOWN"), Rect2(400, 130, 480, 84), go.bind("")).disabled = main.town.inside
	if lost != "":
		_button("%s: %s" % [tr("UI_WHERE_FELL"), tr(lost + "_NAME")], Rect2(400, 230 + MAPS.size() * 100, 480, 84), go.bind(lost))
	for n in MAPS.size():
		var known: bool = main.hero.waypoints.has(MAPS[n])
		var b := _button(tr(MAPS[n] + "_NAME") if known else tr("UI_UNKNOWN_PLACE"), Rect2(400, 230 + n * 100, 480, 84), go.bind(MAPS[n]))
		b.disabled = not known or (not main.town.inside and main.map_id == MAPS[n])

func close() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
		get_tree().paused = false

func go(map: String) -> void:
	close()
	if map == "":
		main.town.enter()
	else:
		main.town.travel(map)
	main.save_game()

func _button(text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(action)
	_panel.add_child(b)
	return b
