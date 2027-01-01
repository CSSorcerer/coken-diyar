extends Control
## Olay duyuruları: bölgeye girince adı, seviye atlayınca mühür. Oyunu durdurmaz, dokunuşu engellemez.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const PLACE_TIME := 3.4
const LEVEL_TIME := 2.8

var main: Node
var _place := ""
var _place_left := 0.0
var _level_left := 0.0
var _level := 0

func setup(main_node: Node) -> void:
	main = main_node
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	main.hero.leveled.connect(func() -> void:
		_level = main.hero.level
		_level_left = LEVEL_TIME
		_place_left = minf(_place_left, 0.4))

func _process(delta: float) -> void:
	visible = not get_tree().paused
	if main == null or not visible:
		return
	var place: String = main.town.place_name()
	if place != _place:
		_place = place
		_place_left = PLACE_TIME
	if _place_left > 0.0 or _level_left > 0.0:
		_place_left -= delta
		_level_left -= delta
		queue_redraw()

## Belirir, durur, söner.
static func fade(left: float, whole: float) -> float:
	return clampf(minf((whole - left) / 0.35, left / 0.7), 0.0, 1.0)

## Ortadaki büyük haritanın üstüne bölge adı yazılmaz.
func _map_open() -> bool:
	var map: Control = get_tree().get_first_node_in_group("harita")
	return map != null and map.visible and map.big

func _draw() -> void:
	if _level_left > 0.0:
		_draw_level()
	elif _place_left > 0.0 and not _map_open():
		var a := fade(_place_left, PLACE_TIME)
		var grow := (PLACE_TIME - _place_left) * 5.0
		var y := size.y * (0.42 if main.town.quest_button.visible else 0.3) # Konuşma düğmelerinin altında.
		Kit.draw(self, "serit", Rect2(size.x * 0.5 - 330 - grow, y - 58, 660 + grow * 2, 96), Color(1, 1, 1, a))
		Kit.draw(self, "ip", Rect2(size.x * 0.5 - 90, y + 20, 60, 14), Color(1, 1, 1, a))
		Kit.draw(self, "ip", Rect2(size.x * 0.5 + 30, y + 20, 60, 14), Color(1, 1, 1, a))
		Kit.draw(self, "fiyonk", Rect2(size.x * 0.5 - 33, y + 10, 66, 44), Color(1, 1, 1, a))
		Kit.write(self, Vector2(0, y + 8), _place, size.x, 48, Color(Kit.GOLD, a), HORIZONTAL_ALIGNMENT_CENTER, true)

## Mühür yukarıdan basılır: önce büyük ve soluk, sonra yerine oturur.
func _draw_level() -> void:
	var t := LEVEL_TIME - _level_left
	var a := fade(_level_left, LEVEL_TIME)
	var press := 1.0 + pow(maxf(1.0 - t / 0.28, 0.0), 2.0) * 1.6
	var mid := Vector2(size.x * 0.5, size.y * (0.46 if main.town.talk_button.visible else 0.2) - (Kit.Legible.zoom - 1.0) * 40.0) # Büyüyen alt satır hikâye satırına inmesin.
	Kit.draw(self, "serit", Rect2(mid + Vector2(-300, 24), Vector2(600, 88)), Color(1, 1, 1, a))
	Kit.draw_turned(self, "muhur_ust", mid - Vector2(0, 26), Vector2(118, 118) * press, -0.12, Color(1, 1, 1, a))
	Kit.write(self, mid + Vector2(-60, -10), str(_level), 120, 48, Color(1, 0.9, 0.7, a if t > 0.2 else 0.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	Kit.write(self, Vector2(0, mid.y + 82), tr("UI_LEVEL_UP"), size.x, 48, Color(Kit.GOLD, a), HORIZONTAL_ALIGNMENT_CENTER, true)
	var note := "%s +%d   ·   %s +%d" % [tr("UI_STAT_POINTS"), main.hero.points, tr("UI_SKILL_POINTS"), main.hero.skill_points]
	Kit.write(self, Vector2(0, mid.y + 126), note, size.x, 20, Color(Kit.CREAM, a))
