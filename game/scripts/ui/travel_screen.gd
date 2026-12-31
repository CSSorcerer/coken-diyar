extends Control
## Geçit ekranı: Kurye'nin rota haritası. Her perde ayrı bir kâğıttır, üstteki sekmelerle çevrilir; sekmeler ve duraklar
## data/perdeler.json'dan gelir. Bulunan taşlar arasında yolculuk yapılır. Açıkken oyun durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ink := preload("res://game/scripts/ui/road_ink.gd")
const LeaveScreen := preload("res://game/scripts/ui/leave_screen.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const SHEET := Rect2(120, 96, 1040, 590)
const PLACES := {"MAP_011": "yer_konak", "MAP_012": "yer_patika", "MAP_002": "yer_orman", "MAP_013": "yer_kovuk", "MAP_014": "yer_halka",
	"MAP_015": "yer_kuyu", "MAP_016": "yer_ayaz", "MAP_003": "yer_maden", "MAP_017": "yer_damar", "MAP_018": "yer_gol", "MAP_019": "yer_iskele",
	"MAP_004": "yer_sehir", "MAP_006": "yer_ocak", "MAP_005": "yer_kule", "MAP_021": "yer_kadran", "MAP_020": "zarf_bos", "MAP_031": "yer_konak"} ## road_ink.gd'deki resmi; öbürleri ui_kit.gd: MARKS.

var main: Node
var db: Node ## Boşsa oyunun Db'si (sınamada elle verilir).
var act := 1 ## Açık kâğıt.
var leaving := LeaveScreen.new() ## "Yerde ganimet kaldı" sorusu.
var _panel: Control
var _stops: Array[Dictionary] = [] ## {harita, yer, acik, burada}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if db == null:
		db = get_node("/root/Db")
	leaving.main = main
	get_parent().add_child.call_deferred(leaving)

## Kahramanın bulunduğu yer: "" köy, konak ya da bölge.
func _here() -> String:
	return main.town.settlement.place if main.town.inside else main.map_id

func known(map: String) -> bool:
	return map == "" or main.hero.waypoints.has(map) or map == _lost() or map == _new_hub()

## Yeni açılan perdenin konağı: boss yenildiyse taşına dokunmadan da gidilir.
func _new_hub() -> String:
	var n: int = main.hero.journey.reach(Acts.all())
	return Acts.door(db, n) if n > 1 and Acts.is_open(db, n) else ""

## Sekmesi görünen perdeler: açık olanlar.
func pages() -> Array:
	return range(1, Acts.all().size() + 1).filter(func(n: int) -> bool: return Acts.is_open(db, n))

func reached(n: int) -> bool:
	return stops(n).any(known)

## Perdenin durakları; Ölü Mektuplar Dairesi yalnız taşı uyanınca görünür (QST_026).
func stops(n: int) -> Array:
	var extra: Array = Acts.extras(db).filter(func(e: Dictionary) -> bool: return int(e.get("perde", 0)) == n and main.hero.waypoints.has(e["harita"])).map(func(e: Dictionary) -> String: return e["harita"])
	return Acts.stops(db, n) + extra + (["MAP_020"] if n == Acts.all().size() and main.hero.waypoints.has("MAP_020") else [])

## Gidilecek tek yer varsa sormadan gider.
func open() -> void:
	var here: Array = main.hero.waypoints
	if main.town.inside and main.town.settlement.place == "" and here.size() <= 1 and _lost() == "" and _new_hub() == "" and not _choice():
		go(here[0])
		return
	var lost := _lost()
	act = Acts.of_map(db, lost if lost != "" else (_new_hub() if _new_hub() != "" and not here.has(_new_hub()) else _here()))
	get_tree().paused = true
	_build()
	Kit.enter(_panel)

func turn_to(n: int) -> void:
	act = n
	_panel.queue_free()
	_build()
	get_node("/root/Audio").play("SFX_007", 1.1)

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_plan()
	var tabs := pages()
	for k in tabs.size() if tabs.size() > 1 else 0:
		var n: int = tabs[k]
		var tab := Kit.button(stage, tr("UI_ACT") + " " + ["I", "II", "III", "IV"][n - 1], Rect2(150 + k * 176, 6 if n == act else 14, 168, 88 if Kit.phone else 78), turn_to.bind(n), "", 26)
		tab.disabled = n == act or not reached(n)
		if n == act:
			tab.add_theme_color_override("font_disabled_color", Kit.GOLD)
			tab.add_theme_stylebox_override("disabled", Kit.THEME.get_stylebox("hover", "Button"))
	Kit.layer(stage, _paint)
	var title := Kit.label(stage, tr("UI_ACT_%d" % act) if tabs.size() > 1 else tr("UI_WAYPOINT"), Vector2(SHEET.position.x, 114), 40, "MurekkepBaslik", Color.TRANSPARENT, SHEET.size.x)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.closer(stage, close, Vector2(1110, 62 if Kit.phone else 70))
	if _choice() and main.town.inside:
		Kit.button(stage, "%s: %s" % [tr("UI_DIFF"), tr(main.menu.tiers.rules_name(main.hero.difficulty))], Rect2(150, 590, 400, Kit.tall(72)), _open_tiers, "Satir", 22)
	var lost := _lost()
	for stop in _stops:
		var map: String = stop["harita"]
		var text := tr("UI_TOWN") if map == "" else (tr(map + "_NAME") if stop["acik"] else tr("UI_UNKNOWN_PLACE"))
		var b := Kit.button(stage, text, Rect2(stop["yer"] + Vector2(-124, 30 if Kit.phone else 34), Vector2(248, Kit.tall(74))), go.bind(map), "Satir", 21)
		if map == lost and lost != "":
			b.text = "%s\n%s" % [tr("UI_WHERE_FELL"), text]
			Kit.letter(b, 18)
		b.disabled = not stop["acik"] or stop["burada"]

## Duraklar kâğıdın üstünde kıvrılan yola eşit aralıkla dizilir.
func _plan() -> void:
	_stops.clear()
	var lost := _lost()
	var all: Array = stops(act)
	if lost != "" and Acts.of_map(db, lost) == act:
		all.insert(1 if Acts.act(act)["ilk"] == lost else all.size(), lost)
	for n in all.size():
		var t := float(n) / maxf(all.size() - 1, 1.0)
		var at := Vector2(lerpf(260, 1020, t), 354.0 + (112.0 if n % 2 == 0 else -86.0))
		_stops.append({"harita": all[n], "yer": at, "acik": known(all[n]), "burada": all[n] == _here() and (main.town.inside or not Acts.is_hub(all[n]))})

## Geçidi olmayan yerde (arena, konağın yanı) düştüyse oraya dönüş yolu; yoksa "".
func _lost() -> String:
	var fallen: String = main.town.fallen
	if not main.town.inside or fallen == "" or stops(Acts.of_map(db, fallen)).has(fallen):
		return ""
	return fallen

## Başka bir teslim denemesi açık mı?
func _choice() -> bool:
	return main.hero.attempts.size() > 1

## Konaktan zorluk değiştirme: kahraman o denemenin köyünde uyanır (kayıt yazılır, sahne yeniden kurulur).
func _open_tiers() -> void:
	close()
	var tiers: Control = main.menu.tiers
	tiers.on_close = open
	tiers.open({"zorluk": main.hero.difficulty, "denemeler": main.hero.attempts}, func(id: String) -> void: leaving.ask(_change_tier.bind(id)))

func _change_tier(id: String) -> void:
	main.save_game()
	main.Save.change_tier(id)
	get_tree().paused = false
	get_tree().reload_current_scene()

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", SHEET.grow(16))
	Kit.nine(ci, "kagit", SHEET)
	for n in _stops.size() - 1:
		var a: Vector2 = _stops[n]["yer"]
		var b: Vector2 = _stops[n + 1]["yer"]
		var walked: bool = _stops[n + 1]["acik"]
		var count := int(a.distance_to(b) / 24.0)
		for k in range(2, count - 1):
			var t := float(k) / count
			var at := a.lerp(b, t) + Vector2(0, -24 + sin(t * TAU) * 22.0)
			var clear := _stops.all(func(stop: Dictionary) -> bool: return not Rect2(stop["yer"] + Vector2(-136, 24), Vector2(272, 94)).has_point(at)) # Ayak izi yazının altından geçmez.
			if clear and absf(at.x - a.x) > 48 and absf(at.x - b.x) > 48:
				Kit.draw_turned(ci, "adim", at, Vector2(26, 26), (b - a).angle() + cos(t * TAU) * 0.4, Color(Kit.WAX, 0.9) if walked else Color(Kit.INK, 0.25))
	for stop in _stops:
		if not PLACES.has(stop["harita"]) or not stop["acik"]:
			var mark: String = Kit.MARKS.get(stop["harita"], "yer_mezar") if stop["acik"] else "yer_bilinmez"
			Kit.draw(ci, mark, Rect2(stop["yer"] - Vector2(70, 100), Vector2(140, 140)), Color(Kit.INK, 0.92 if stop["acik"] else 0.4))
	for stop in _stops:
		if stop["burada"]:
			Kit.draw(ci, "yuruyen_0", Rect2(stop["yer"] + Vector2(34, -66), Vector2(84, 84)))
	Kit.draw_turned(ci, "damga", SHEET.end - Vector2(98, 92), Vector2(130, 130), 0.3, Color(Kit.WAX, 0.4))
	Kit.draw(ci, "fiyonk", Rect2(SHEET.position + Vector2(24 if pages().size() < 2 else 780, -20), Vector2(96, 64)))
	for stop in _stops: # Son: ayrı dokudan, tek çizimde.
		if PLACES.has(stop["harita"]) and stop["acik"]:
			Ink.draw(ci, PLACES[stop["harita"]], Rect2(stop["yer"] - Vector2(76, 106), Vector2(152, 152)), Color(Kit.INK, 0.95))
	if pages().size() > 1: # Kâğıdın altına perdenin gravürü soluk basılıdır.
		Ink.draw(ci, "perde_%d" % act, Rect2(SHEET.position + Vector2(300, 390), Vector2(400, 200)), Color(Kit.INK, 0.17))

func close() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false

func go(map: String) -> void:
	close()
	leaving.ask(_set_out.bind(map), main.town.reach.abandons(map))

func _set_out(map: String) -> void:
	main.town.travel(map)
	main.save_game()
