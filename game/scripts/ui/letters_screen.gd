extends Control
## Mektup günlüğü: ulaşmamış mektuplar perde perde bir posta gözünde durur, seçilen sağda açılır. Okunmayanın yeri boş ve kesik çizgilidir.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ink := preload("res://game/scripts/ui/road_ink.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
static var ROW: int: ## Bir sıradaki göz: dört perde ve yirmi dört mektup panoya sığar.
	get: return 8 if Kit.phone else 6
static var CELL: Vector2: ## Gözün boyu: parmakla basılır.
	get: return Vector2(74, 86) if Kit.phone else Vector2(86, 70)
const BOARD := Rect2(26, 104, 640, 594)
const SHEET := Rect2(690, 104, 564, 594)

var main: Node
var picked := ""
var _panel: Control
var _plan: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plan = JSON.parse_string(FileAccess.get_file_as_string("res://data/mektuplar.json"))["perde"]

static func total() -> int:
	var n := 0
	for list: Array in (JSON.parse_string(FileAccess.get_file_as_string("res://data/mektuplar.json"))["perde"] as Dictionary).values():
		n += list.size()
	return n

func open() -> void:
	if _panel or get_tree().paused:
		return
	var read: Array = main.hero.journey.letters
	picked = read[-1] if not read.is_empty() else ""
	get_tree().paused = true
	_build()
	Kit.enter(_panel, "SFX_007")

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false

func pick(id: String) -> void:
	picked = id
	_panel.queue_free()
	_build()

func _rows() -> Array:
	return _plan.keys().filter(func(act: String) -> bool: return Acts.is_open(get_node("/root/Db"), int(act)))

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	var read: Array = main.hero.journey.letters
	Kit.layer(stage, _paint)
	Kit.label(stage, tr("UI_LETTERS"), Vector2(108, 36), 40, "Baslik")
	Kit.label(stage, tr("UI_LETTERS_DONE") if read.size() >= total() else "%d / %d" % [read.size(), total()], Vector2(980, 46), 26, "", Kit.CREAM)
	Kit.closer(stage, close)
	var y := BOARD.position.y + 18
	for act: String in _rows():
		Kit.label(stage, "%s %s · %s" % [tr("UI_ACT"), ["I", "II", "III", "IV"][int(act) - 1], tr("UI_ACT_%s" % act)], Vector2(BOARD.position.x + 26, y), 22, "Baslik")
		for n in (_plan[act] as Array).size():
			var id: String = _plan[act][n]
			if read.has(id):
				Kit.button(stage, "", Rect2(_cell(y, n), CELL), pick.bind(id), "Duz")
		y += 38 + CELL.y * ceilf((_plan[act] as Array).size() / float(ROW)) + 14
	if picked == "":
		Kit.label(stage, tr("UI_NO_LETTERS"), Vector2(740, 300), 23, "Murekkep", Color.TRANSPARENT, 464.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	var words := Kit.label(stage, tr(picked), Vector2(748, 232), 29, "Murekkep", Color.TRANSPARENT, 448.0)
	words.add_theme_constant_override("line_spacing", 9)
	var fate := picked + "_FATE" # Mektuba ne oldu: Gece Memuru'nun kenar notu.
	var from := Kit.label(stage, tr(fate) if tr(fate) != fate else tr("UI_LETTER_FATE"), Vector2(748, 522), 21, "Murekkep", Color(Kit.INK, 0.8), 350.0)
	from.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func _cell(y: float, n: int) -> Vector2:
	return Vector2(BOARD.position.x + 34 + (n % ROW) * (CELL.x + (2 if Kit.phone else 12)), y + 34 + (n / ROW) * CELL.y)

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(8, 20, 1264, 692))
	Kit.nine(ci, "tahta", BOARD)
	Kit.nine(ci, "kagit", SHEET)
	if picked != "":
		Kit.draw_turned(ci, "damga", Vector2(1156, 622), Vector2(150, 150), -0.22, Color(Kit.WAX, 0.75))
		for k in 3:
			Kit.draw(ci, "murekkep_%d" % k, Rect2(748, 188 + k * 0.0, 448, 6), Color(Kit.INK, 0.3))
		Kit.draw(ci, "murekkep_1", Rect2(748, 510, 210, 6), Color(Kit.INK, 0.45)) # Altı: mektuba ne olduğu.
	Ink.fit(ci, "zarf_acik", Rect2(34, 28, 70, 66), Kit.CREAM)
	var read: Array = main.hero.journey.letters
	var y := BOARD.position.y + 18
	for act: String in _rows():
		for n in (_plan[act] as Array).size():
			var id: String = _plan[act][n]
			var box := Rect2(_cell(y, n), CELL).grow(-6)
			var lean := (n * 7 % 5 - 2) * 0.012
			if read.has(id):
				if id == picked:
					Ink.fit(ci, "isilti", box.grow(26), Color(1.0, 0.72, 0.34, 0.5))
				ci.draw_set_transform(box.get_center(), lean)
				Ink.fit(ci, "zarf_acik" if id == picked else "zarf_kapali", Rect2(box.size * -0.5, box.size))
				ci.draw_set_transform(Vector2.ZERO)
			else:
				Ink.fit(ci, "zarf_bos", box, Color(Kit.CREAM, 0.28))
		y += 38 + CELL.y * ceilf((_plan[act] as Array).size() / float(ROW)) + 14
	if picked != "": # Mektubun başı: hangi perdede, yeşil gözün altına dönen son zerresiyle mühürlü.
		Ink.fit(ci, "muhur", Rect2(936, 122, 72, 72))
