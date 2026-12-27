extends Control
## Kahraman seçme ve oluşturma. Kahramanlar roster.gd'de; sınıf, verisi etkin olunca kendiliğinden açılır.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const CLASSES := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]
const NAMES := ["Aldric", "Maren", "Tobias", "Ysolde", "Corwin", "Hester", "Emeric", "Wilda", "Osric", "Thea", "Lorcan", "Brida"]
const DIM := Color(1, 1, 1, 0.55)

var on_close := Callable() ## Seçmeden dönünce (menüye).
var on_lost := Callable() ## Sahnedeki kahraman silindiyse: oyun menüden yeniden açılır.
var _panel: Control
var _shown := 0 ## Listede seçilen kahraman.
var _making := false
var _class := "CHR_001"
var _name := ""
var _sure := false
var _lost := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func is_ready(id: String) -> bool:
	return Db.registry[id]["status"] == "active"

func open() -> void:
	get_tree().call_group("kayit", "save_game")
	get_tree().paused = true
	var data := Roster.open(Save.PATH)
	_shown = int(data["secili"])
	_making = (data["kahramanlar"] as Array).is_empty()
	_name = NAMES.pick_random()
	_sure = false
	_build()

func close() -> void:
	_panel.queue_free()
	_panel = null
	get_tree().paused = false
	if _lost:
		on_lost.call()
	elif on_close.is_valid():
		on_close.call()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.07, 0.97)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_label(tr("UI_HEROES"), Vector2(40, 26), 34, Color("ffd36b"))
	_button(tr("UI_BACK"), Rect2(1040, 12, 200, 68), close)
	var heroes: Array = Roster.open(Save.PATH)["kahramanlar"]
	for n in heroes.size():
		var hero: Dictionary = heroes[n]
		var b := _button("%s\n%s · %s %d" % [hero["ad"], tr(String(hero["sinif"]) + "_NAME"), tr("UI_LEVEL"), int(hero.get("seviye", 1))], Rect2(40, 96 + n * 66, 360, 60), _show_hero.bind(int(hero["no"])))
		b.add_theme_font_size_override("font_size", 18)
		b.disabled = not _making and int(hero["no"]) == _shown
	if heroes.size() < Roster.LIMIT:
		_button("+ " + tr("UI_NEW_HERO"), Rect2(40, 96 + heroes.size() * 66, 360, 60), _start_making).disabled = _making
	if _making:
		_build_maker()
	else:
		_build_hero()

func _show_hero(no: int) -> void:
	_shown = no
	_making = false
	_sure = false
	_rebuild()

func _start_making() -> void:
	_making = true
	_rebuild()

# --- Var olan kahraman ---

func _build_hero() -> void:
	for hero: Dictionary in Roster.open(Save.PATH)["kahramanlar"]:
		if int(hero["no"]) != _shown:
			continue
		_portrait(hero["sinif"], Rect2(460, 110, 240, 300), true)
		_label(hero["ad"], Vector2(730, 110), 38)
		_label("%s · %s %d" % [tr(String(hero["sinif"]) + "_NAME"), tr("UI_LEVEL"), int(hero.get("seviye", 1))], Vector2(732, 164), 22, DIM)
		var minutes := int(float(hero.get("oynama_sn", 0.0)) / 60.0)
		var places: Array = hero.get("gecitler", ["MAP_009"])
		var worn := (hero.get("kusanilan", {}) as Dictionary).size()
		_label("%s: %d\n%s: %d:%02d\n%s: %s\n%s: %d / 10" % [tr("UI_GOLD"), int(hero.get("altin", 0)), tr("UI_TIME_PLAYED"), minutes / 60, minutes % 60, tr("UI_FARTHEST"), tr(String(places[-1]) + "_NAME"), tr("UI_WORN"), worn], Vector2(732, 214), 22)
		_button(tr("UI_PLAY"), Rect2(730, 440, 400, 100), _play.bind(_shown))
		_button(tr("UI_DELETE_SURE" if _sure else "UI_DELETE"), Rect2(730, 560, 400, 72), _delete)
		return

func _play(no: int) -> void:
	Save.hold = false
	Roster.select(no, Save.PATH)
	_reload()

## Son kayıt başka kahramanın üstüne yazılmasın diye sahne kayıtsız yeniden kurulur.
func _reload() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

## İkinci basışta siler. Sandık bütün kahramanların olduğu için kalır.
func _delete() -> void:
	if not _sure:
		_sure = true
		_rebuild()
		return
	var was_current := int(Roster.open(Save.PATH)["secili"]) == _shown
	Roster.remove(_shown, Save.PATH)
	_lost = _lost or was_current
	Save.hold = _lost # Silinen kahraman sahnede duruyor: kendini geri yazmasın.
	_sure = false
	_shown = int(Roster.open(Save.PATH)["secili"])
	_making = _shown == 0
	_rebuild()

# --- Yeni kahraman ---

func _build_maker() -> void:
	_label(tr("UI_CHOOSE_CLASS"), Vector2(440, 96), 24)
	for n in CLASSES.size():
		var id: String = CLASSES[n]
		var open_class := is_ready(id)
		var rect := Rect2(440 + n * 164, 136, 154, 250)
		_portrait(id, Rect2(rect.position + Vector2(8, 8), Vector2(138, 172)), open_class)
		var b := _button("%s\n%s" % [tr(id + "_NAME").replace(" ", "\n"), "" if open_class else tr("UI_NOT_YET")], rect, _choose.bind(id))
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_constant_override("line_spacing", 0)
		b.flat = true
		b.disabled = not open_class
		_push_text_down(b)
		if id == _class:
			_frame(rect, Color("ffd36b"))
	_label(tr(_class + "_ROLE"), Vector2(440, 398), 18, Color(0.95, 0.85, 0.7))
	_label(tr("UI_NAME"), Vector2(440, 474), 22)
	var edit := LineEdit.new()
	edit.text = _name
	edit.max_length = Roster.NAME_LIMIT
	edit.position = Vector2(540, 466)
	edit.custom_minimum_size = Vector2(300, 56)
	edit.add_theme_font_size_override("font_size", 24)
	edit.text_changed.connect(func(text: String) -> void: _name = text)
	edit.text_submitted.connect(func(_text: String) -> void: _create())
	_panel.add_child(edit)
	_button(tr("UI_ANOTHER_NAME"), Rect2(860, 462, 260, 64), func() -> void:
		_name = NAMES.pick_random()
		_rebuild())
	_button(tr("UI_BEGIN"), Rect2(540, 556, 400, 96), _create)

## Yazı portrenin altında kalsın.
func _push_text_down(b: Button) -> void:
	var box := StyleBoxEmpty.new()
	box.content_margin_top = 182.0
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(state, box)

func _choose(id: String) -> void:
	_class = id
	_rebuild()

func _create() -> void:
	var clean := Roster.clean_name(_name)
	if clean == "":
		_name = NAMES.pick_random()
		_rebuild()
		return
	Save.hold = false
	if Roster.create(clean, _class, Save.PATH) > 0:
		_reload()

## Portre yuvası: `portre_<kimlik>.jpg` varsa resim, yoksa kapalı bir siluet.
func _portrait(id: String, rect: Rect2, open_class: bool) -> void:
	var back := ColorRect.new()
	back.color = Color(0.1, 0.11, 0.18) if open_class else Color(0.05, 0.05, 0.08)
	back.position = rect.position
	back.size = rect.size
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(back)
	var path := "res://assets/textures/portre_%s.jpg" % id
	if open_class and ResourceLoader.exists(path):
		var picture := TextureRect.new()
		picture.texture = load(path)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.position = rect.position
		picture.size = rect.size
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(picture)
	else:
		var mark := _label("?" if not open_class else tr(id + "_NAME").left(1), rect.position + Vector2(rect.size.x * 0.5 - 18, rect.size.y * 0.5 - 40), 56, DIM)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame(rect, Color(0.5, 0.45, 0.36) if open_class else Color(0.25, 0.24, 0.26))

func _frame(rect: Rect2, tint: Color) -> void:
	var frame := ReferenceRect.new()
	frame.editor_only = false
	frame.border_color = tint
	frame.border_width = 2.0
	frame.position = rect.position
	frame.size = rect.size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(frame)

func _button(text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(action)
	_panel.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int, tint := Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", tint)
	_panel.add_child(label)
	return label
