extends Control
## Geçit ekranı: Kurye'nin rota haritası. Bulunan geçit taşları arasında yolculuk. Açıkken oyun durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const MAPS := ["MAP_009", "MAP_001", "MAP_007"] ## Geçit taşı olan bölgeler, sırayla.
const SHEET := Rect2(120, 70, 1040, 610)

var main: Node
var _panel: Control
var _stops: Array[Dictionary] = [] ## {harita, yer, acik, burada}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Gidilecek tek yer varsa sormadan gider.
func open() -> void:
	var lost := _lost()
	if main.town.inside and main.hero.waypoints.size() <= 1 and lost == "":
		go(main.hero.waypoints[0])
		return
	get_tree().paused = true
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_plan()
	Kit.layer(stage, _paint)
	var title := Kit.label(stage, tr("UI_WAYPOINT"), Vector2(SHEET.position.x, 92), 40, "MurekkepBaslik", Color.TRANSPARENT, SHEET.size.x)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.closer(stage, close, Vector2(1110, 50))
	for stop in _stops:
		var map: String = stop["harita"]
		var text := tr("UI_TOWN") if map == "" else (tr(map + "_NAME") if stop["acik"] else tr("UI_UNKNOWN_PLACE"))
		var b := Kit.button(stage, text, Rect2(stop["yer"] + Vector2(-124, 34), Vector2(248, 74)), go.bind(map), "Satir", 21)
		if map == lost and lost != "":
			b.text = "%s\n%s" % [tr("UI_WHERE_FELL"), text]
			b.add_theme_font_size_override("font_size", 18)
		b.disabled = not stop["acik"] or stop["burada"]
	Kit.enter(_panel)

## Duraklar kâğıdın üstünde kıvrılan yola eşit aralıkla dizilir.
func _plan() -> void:
	_stops.clear()
	var lost := _lost()
	var all := [""] + MAPS + ([lost] if lost != "" else [])
	for n in all.size():
		var t := float(n) / maxf(all.size() - 1, 1.0)
		var at := Vector2(lerpf(260, 1020, t), 336.0 + (112.0 if n % 2 == 0 else -86.0))
		_stops.append({"harita": all[n], "yer": at, "acik": all[n] == "" or main.hero.waypoints.has(all[n]) or all[n] == lost, "burada": main.town.inside if all[n] == "" else (not main.town.inside and main.map_id == all[n])})

## Geçidi olmayan yerde (arena) düştüyse oraya dönüş yolu; yoksa "".
func _lost() -> String:
	return main.town.fallen if main.town.inside and not MAPS.has(main.town.fallen) else ""

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", SHEET.grow(16))
	Kit.nine(ci, "kagit", SHEET)
	for n in _stops.size() - 1:
		var a: Vector2 = _stops[n]["yer"]
		var b: Vector2 = _stops[n + 1]["yer"]
		var known: bool = _stops[n + 1]["acik"]
		var count := int(a.distance_to(b) / 24.0)
		for k in range(2, count - 1):
			var t := float(k) / count
			var at := a.lerp(b, t) + Vector2(0, -24 + sin(t * TAU) * 22.0)
			var clear := _stops.all(func(stop: Dictionary) -> bool: return not Rect2(stop["yer"] + Vector2(-136, 24), Vector2(272, 94)).has_point(at)) # Ayak izi yazının altından geçmez.
			if clear and absf(at.x - a.x) > 48 and absf(at.x - b.x) > 48:
				Kit.draw_turned(ci, "adim", at, Vector2(26, 26), (b - a).angle() + cos(t * TAU) * 0.4, Color(Kit.WAX, 0.9) if known else Color(Kit.INK, 0.25))
	for stop in _stops:
		var mark: String = Kit.MARKS.get(stop["harita"], "yer_mezar") if stop["acik"] else "yer_bilinmez"
		Kit.draw(ci, mark, Rect2(stop["yer"] - Vector2(70, 100), Vector2(140, 140)), Color(Kit.INK, 0.92 if stop["acik"] else 0.4))
	for stop in _stops:
		if stop["burada"]:
			Kit.draw(ci, "yuruyen_0", Rect2(stop["yer"] + Vector2(34, -66), Vector2(84, 84)))
	Kit.draw_turned(ci, "damga", SHEET.end - Vector2(98, 92), Vector2(130, 130), 0.3, Color(Kit.WAX, 0.4))
	Kit.draw(ci, "fiyonk", Rect2(SHEET.position + Vector2(24, -20), Vector2(96, 64)))

func close() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false

func go(map: String) -> void:
	close()
	if map == "":
		main.town.enter()
	else:
		main.town.travel(map)
	main.save_game()
