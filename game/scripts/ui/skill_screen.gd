extends Control
## Yetenek ağacı ekranı: 3 sütun. Açıkken oyun durur.

const SkillText := preload("res://game/scripts/skills/skill_text.gd")
const TREES := ["fener", "teslimat", "yol"]

var book: RefCounted
var open_button: Button
var _panel: Control
var _selected := ""
var in_town := func() -> bool: return true ## Sıfırlama yalnız kasabada.
var _sure := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = _button(self, "", Rect2(0, 0, 200, 72), toggle)
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.offset_left = -224.0
	open_button.offset_right = -24.0
	open_button.offset_top = 240.0
	open_button.offset_bottom = 312.0
	open_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN

func _process(_delta: float) -> void:
	if book:
		var points: int = book.hero.skill_points
		open_button.text = "%s (+%d)" % [tr("UI_SKILLS"), points] if points > 0 else tr("UI_SKILLS")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skills"):
		toggle()

func toggle() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_selected = ""
		_sure = false
		_build()

func select(id: String) -> void:
	_selected = id
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.07, 0.95)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_label("%s: %d" % [tr("UI_SKILL_POINTS"), book.hero.skill_points], Vector2(40, 24), 26)
	_button(_panel, tr("UI_CLOSE"), Rect2(1040, 12, 200, 60), toggle)
	for column in TREES.size():
		var x := 40.0 + column * 410.0
		_label(tr("UI_TREE_" + TREES[column].to_upper()), Vector2(x, 78), 24)
		for id: String in book.skills:
			if book.skills[id]["agac"] != TREES[column]:
				continue
			# Yeri veridedir: satır seviye kapısı, sütun dal.
			var s: Dictionary = book.skills[id]
			var text := "%s  %d/%d" % [tr(id + "_NAME"), book.rank(id), int(s["en_cok"])]
			var at: int = book.slots.find(id)
			if at >= 0:
				text += "  [%d]" % (at + 1)
			var b := _button(_panel, text, Rect2(x + int(s["sutun"]) * 198, 114 + int(s["satir"]) * 58, 192, 52), select.bind(id))
			b.add_theme_font_size_override("font_size", 15)
			b.clip_text = true
			if id == _selected:
				b.add_theme_color_override("font_color", Color(1.0, 0.82, 0.4))
			elif book.rank(id) == 0:
				b.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65) if book.blocked(id) in ["", "puan"] else Color(0.4, 0.4, 0.44))
	if not book.hero.reset_used:
		var reset := _button(_panel, tr("UI_RESET_SURE" if _sure else "UI_RESET"), Rect2(660, 12, 360, 60), _reset)
		reset.disabled = not in_town.call()
		if reset.disabled:
			reset.text = tr("UI_RESET_TOWN")
			reset.add_theme_font_size_override("font_size", 18)
	if _selected != "":
		_build_detail()

func _build_detail() -> void:
	var s: Dictionary = book.skills[_selected]
	_label("%s · %s" % [tr(_selected + "_NAME"), tr("UI_ACTIVE" if s["tur"] == "aktif" else "UI_PASSIVE")], Vector2(40, 412), 24)
	_label(SkillText.summary(_selected), Vector2(40, 444), 17, 1200)
	var x := 40.0
	if book.rank(_selected) > 0:
		_label("%s (%d)\n%s" % [tr("UI_SK_SIMDI"), book.rank(_selected), "\n".join(_pairs(SkillText.lines(book, _selected, book.rank(_selected))))], Vector2(x, 500), 14)
		x += 420.0
	var next := SkillText.next_lines(book, _selected)
	if not next.is_empty():
		_label("%s\n%s" % [tr("UI_SK_SONRA"), "\n".join(_pairs(next))], Vector2(x, 500), 14)
		x += 420.0
	var mates := SkillText.synergies(book, _selected)
	if not mates.is_empty():
		_label("%s\n%s" % [tr("UI_SK_SINERJI"), "\n".join(mates)], Vector2(x, 500), 14)
	var reason: String = book.blocked(_selected)
	if reason == "seviye":
		_label("%s: %d" % [tr("UI_REQUIRES_LEVEL"), int(s["gerekli_seviye"])], Vector2(260, 664), 18)
	elif reason == "kosul":
		_label("%s: %s" % [tr("UI_REQUIRES"), tr(book.missing(_selected) + "_NAME")], Vector2(260, 664), 18)
	var learn := _button(_panel, tr("UI_LEARN"), Rect2(40, 650, 200, 58), _learn)
	learn.disabled = reason != ""
	if s["tur"] == "aktif" and book.rank(_selected) > 0:
		for slot: int in book.slots.size():
			_button(_panel, "%s %d" % [tr("UI_SLOT"), slot + 1], Rect2(560 + slot * 170, 650, 160, 58), _assign.bind(slot))

## İki sütunluk satırlar: uzun liste ekrana sığsın.
func _pairs(rows: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for n in range(0, rows.size(), 2):
		out.append(rows[n] + ("   ·   " + rows[n + 1] if n + 1 < rows.size() else ""))
	return out

## İki kez basınca sıfırlar.
func _reset() -> void:
	if _sure:
		book.reset()
	_sure = not _sure
	select("")

func _learn() -> void:
	book.learn(_selected)
	select(_selected)

func _assign(slot: int) -> void:
	book.assign(_selected, slot)
	select(_selected)

func _button(parent: Control, text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int, wide := 0) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	if wide > 0:
		label.custom_minimum_size.x = wide
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(label)
