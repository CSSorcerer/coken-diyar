extends Control
## Dairenin iki kararı: kat bitince "in ya da koliyi al çık", girişte "hangi kattan". Solda bu katın kolisi, sağda aşağıdaki katın kâğıdı. Açıkken oyun durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ink := preload("res://game/scripts/ui/road_ink.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const Floor := preload("res://game/scripts/endgame/office_floor.gd")
const Hall := preload("res://game/scripts/endgame/office_hall.gd")
const LEFT := Rect2(50, 110, 580, 470)
const RIGHT := Rect2(650, 110, 580, 470)
const ROWS := 7 ## Kâğıda sığan eşya satırı.

var office: Node
var mode := ""
var _panel: Control
var _icons: Array[Dictionary] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func is_open() -> bool:
	return _panel != null

func _open(what: String) -> Control:
	mode = what
	_icons.clear()
	get_tree().paused = true
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, _paint)
	return stage

func close() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false

func _act(what: Callable) -> void:
	close()
	what.call()

## Kattan ayrılmak: yerde kalan bir daha alınmaz.
func _leave_floor(what: Callable) -> void:
	close()
	office.main.town.travel_screen.leaving.ask(what)

## Kat bitti.
func floor_done() -> void:
	if _panel or get_tree().paused:
		return
	var stage := _open("kat")
	var parcel: Dictionary = office.parcel
	Kit.label(stage, tr("UI_OFFICE_DONE") % office.n, Vector2(108, 34), 40, "Baslik")
	Kit.closer(stage, close)
	_head(stage, LEFT, tr("UI_OFFICE_PARCEL"))
	_head(stage, RIGHT, "%s %d" % [tr("UI_FLOOR"), office.n + 1] + (" · " + tr("MAP_030_NAME") if Hall.due(office.n + 1, office.cfg) else ""))
	var y := LEFT.position.y + 66
	if parcel.is_empty():
		Kit.label(stage, tr("UI_OFFICE_POSTED"), Vector2(LEFT.position.x + 34, y), 21, "Murekkep", Color.TRANSPARENT, 510.0)
	else:
		if parcel["altin"] > 0:
			y = _row(stage, y, "altin", "%d %s" % [parcel["altin"], tr("UI_GOLD")], Kit.INK)
		var items: Array = parcel["esyalar"]
		for item: Dictionary in items.slice(0, ROWS if items.size() <= ROWS else ROWS - 1):
			y = _row(stage, y, Kit.item_icon(item["item"], office.main.inventory.items[item["item"]]["yuva"]), ItemText.title(item), ItemText.ink(item))
		if items.size() > ROWS:
			y = _row(stage, y, "koli", tr("UI_OFFICE_MORE") % (items.size() - ROWS + 1), Kit.INK)
		if parcel.has("mektup"):
			y += 6
			Kit.label(stage, tr("UI_OFFICE_LETTER"), Vector2(LEFT.position.x + 104, y), 17, "Murekkep", Color(Kit.INK, 0.65))
			Kit.label(stage, "“%s”" % tr(parcel["mektup"]), Vector2(LEFT.position.x + 104, y + 20), 18, "Murekkep", Color.TRANSPARENT, 440.0)
			_icons.append({"ad": "zarf_acik", "kutu": Rect2(LEFT.position.x + 30, y + 6, 62, 52), "murekkep": true})
	_next_floor(stage)
	Kit.label(stage, tr("UI_OFFICE_RULE"), Vector2(50, 676), 18, "", Kit.CREAM, 1180.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.button(stage, tr("UI_OFFICE_TAKE"), Rect2(50, 590, 580, 80), _leave_floor.bind(office.leave), "", 26, "koli")
	Kit.button(stage, tr("UI_OFFICE_DOWN") % (office.n + 1), Rect2(650, 590, 580, 80), _leave_floor.bind(office.go_down), "", 26, "kapi")
	Kit.enter(_panel, "SFX_007")

## Aşağıdaki kat: ne kadar güçlü, hangi şerhlerle.
func _next_floor(stage: Control) -> void:
	var x := RIGHT.position.x + 34
	var y := RIGHT.position.y + 62
	var more := roundi((Floor.strength(office.n + 1, office.cfg) - 1.0) * 100.0)
	Kit.label(stage, tr("UI_OFFICE_HALL" if Hall.due(office.n + 1, office.cfg) else "UI_OFFICE_STRONGER") % more, Vector2(x, y), 20, "Murekkep", Color.TRANSPARENT, 512.0)
	y += 58
	var notes := Floor.notes(office.order, office.n + 1, office.cfg)
	var fresh := Floor.fresh(office.order, office.n + 1, office.cfg)
	if notes.is_empty():
		Kit.label(stage, tr("UI_OFFICE_NO_NOTES"), Vector2(x, y), 20, "Murekkep", Color(Kit.INK, 0.75), 512.0)
		return
	for id: String in notes:
		_icons.append({"ad": "damga_kare", "kutu": Rect2(x - 6, y - 2, 214, 40), "renk": Color(Kit.WAX, 0.95 if id == fresh else 0.7)})
		var name := Kit.label(stage, tr(id), Vector2(x - 6, y + 3), 20, "MurekkepBaslik", Kit.WAX, 214.0)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if id == fresh:
			Kit.label(stage, tr("UI_OFFICE_NEW"), Vector2(x + 222, y + 6), 19, "Murekkep", Kit.WAX)
		Kit.label(stage, tr(id + "_NE"), Vector2(x, y + 42), 19, "Murekkep", Color.TRANSPARENT, 512.0)
		y += 104

func _head(stage: Control, box: Rect2, text: String) -> void:
	Kit.label(stage, text, Vector2(box.position.x, box.position.y + 18), 30, "MurekkepBaslik", Color.TRANSPARENT, box.size.x).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _row(stage: Control, y: float, icon: String, text: String, ink: Color) -> float:
	_icons.append({"ad": icon, "kutu": Rect2(LEFT.position.x + 38, y - 4, 46, 38)})
	Kit.label(stage, text, Vector2(LEFT.position.x + 104, y), 21, "Murekkep", ink)
	return y + 41

## Dönüşte: 1. kat ya da bitirilen her üç katın sonrası.
func choose(floors: Array) -> void:
	if _panel:
		return
	var stage := _open("secim")
	Kit.label(stage, tr("MAP_020_NAME"), Vector2(108, 34), 40, "Baslik")
	Kit.closer(stage, close)
	_head(stage, Rect2(320, 110, 640, 470), tr("UI_OFFICE_WHICH"))
	Kit.label(stage, tr("UI_OFFICE_DEEPEST") % office.deepest(), Vector2(320, 176), 21, "Murekkep", Color(Kit.INK, 0.75), 640.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var shown: Array = floors if floors.size() <= 4 else [1] + floors.slice(-3)
	for k in shown.size():
		var at: int = shown[shown.size() - 1 - k] # En derindeki üstte.
		var count := Floor.notes(range(9), at, office.cfg).size()
		var text := "%s %d" % [tr("UI_FLOOR"), at] + ("   ·   " + tr("UI_OFFICE_NOTES") % count if count > 0 else "")
		if Hall.due(at, office.cfg):
			text = "%s %d   ·   %s" % [tr("UI_FLOOR"), at, tr("MAP_030_NAME")]
		Kit.button(stage, text, Rect2(400, 226 + k * 84, 480, 74), _act.bind(office.start.bind(at)), "Satir", 25)
	Kit.enter(_panel, "SFX_007")

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(8, 20, 1264, 692))
	if mode == "kat":
		Kit.nine(ci, "kagit", LEFT)
		Kit.nine(ci, "kagit", RIGHT)
	else:
		Kit.nine(ci, "kagit", Rect2(320, 110, 640, 470))
	Kit.draw_fit(ci, "gorev", Rect2(34, 30, 64, 64))
	for icon in _icons.filter(func(i: Dictionary) -> bool: return not i.has("murekkep")):
		Kit.draw_fit(ci, icon["ad"], icon["kutu"], icon.get("renk", Color.WHITE)) if icon["ad"] != "damga_kare" else Kit.draw(ci, icon["ad"], icon["kutu"], icon["renk"])
	if mode == "kat":
		Kit.draw_turned(ci, "damga", LEFT.end - Vector2(84, 70), Vector2(124, 124), -0.24, Color(Kit.WAX, 0.4))
	for icon in _icons.filter(func(i: Dictionary) -> bool: return i.has("murekkep")):
		Ink.fit(ci, icon["ad"], icon["kutu"])
