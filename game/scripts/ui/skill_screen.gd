extends Control
## Yetenek ağacı ekranı: 3 sütun. Açıkken oyun durur.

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
	_label("%s: %d" % [tr("UI_SKILL_POINTS"), book.hero.skill_points], Vector2(40, 30), 28)
	_button(_panel, tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), toggle)
	for column in TREES.size():
		var x := 40.0 + column * 410.0
		_label(tr("UI_TREE_" + TREES[column].to_upper()), Vector2(x, 90), 28)
		var row := 0
		for id: String in book.skills:
			if book.skills[id]["agac"] != TREES[column]:
				continue
			var text := "%s  %d/%d" % [tr(id + "_NAME"), book.rank(id), int(book.skills[id]["en_cok"])]
			var at: int = book.slots.find(id)
			if at >= 0:
				text += "  [%d]" % (at + 1)
			var b := _button(_panel, text, Rect2(x, 132 + row * 92, 390, 80), select.bind(id))
			if book.rank(id) == 0:
				b.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65))
			row += 1
	if not book.hero.reset_used:
		var reset := _button(_panel, tr("UI_RESET_SURE" if _sure else "UI_RESET"), Rect2(660, 12, 360, 68), _reset)
		reset.disabled = not in_town.call()
		if reset.disabled:
			reset.text = tr("UI_RESET_TOWN")
			reset.add_theme_font_size_override("font_size", 18)
	if _selected != "":
		_build_detail()

func _build_detail() -> void:
	var s: Dictionary = book.skills[_selected]
	var info: String
	if s["tur"] == "aktif":
		info = "%s · %s · %s %d" % [tr("UI_ACTIVE"), tr("UI_DESC_" + String(s["davranis"]).to_upper()), tr("UI_MANA"), int(s["mana"])]
		if book.rank(_selected) > 0:
			info += " · %s %d" % [tr("UI_DAMAGE"), roundi(book.damage_of(_selected))]
	else:
		var value: float = s["artis"]
		var amount := "%+d" % int(value) if value >= 1.0 or s["stat"] == "savunma" else "%+d%%" % roundi(value * 100.0)
		info = "%s · %s %s" % [tr("UI_PASSIVE"), tr("UI_STAT_" + String(s["stat"]).to_upper()), amount]
	_label(tr(_selected + "_NAME"), Vector2(40, 430), 30)
	_label(info, Vector2(40, 478), 22)
	var reason: String = book.blocked(_selected)
	if reason == "seviye":
		_label("%s: %d" % [tr("UI_REQUIRES_LEVEL"), int(s["gerekli_seviye"])], Vector2(40, 516), 22)
	elif reason == "kosul":
		_label("%s: %s" % [tr("UI_REQUIRES"), tr(String(s["on_kosul"]) + "_NAME")], Vector2(40, 516), 22)
	var learn := _button(_panel, tr("UI_LEARN"), Rect2(40, 580, 220, 80), _learn)
	learn.disabled = reason != ""
	if s["tur"] == "aktif" and book.rank(_selected) > 0:
		for slot in 2:
			_button(_panel, "%s %d" % [tr("UI_SLOT"), slot + 1], Rect2(290 + slot * 240, 580, 220, 80), _assign.bind(slot))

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

func _label(text: String, at: Vector2, size_px: int) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	_panel.add_child(label)
