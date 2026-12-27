extends Control
## Çanta ve kuşanma ekranı. Açıkken oyun durur.

const Inventory := preload("res://game/scripts/items/inventory.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const CELL := 68.0
const BAG_AT := Vector2(520, 92)

var inventory: RefCounted
var on_drop := Callable() ## Atılan eşyayı yere koyar.
var _open_button: Button
var _panel: Control
var _selected := {} ## {"yuva": ad} ya da {"sira": i}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_open_button = _button(self, "", Rect2(0, 0, 200, 72), toggle)
	_open_button.anchor_left = 1.0
	_open_button.anchor_right = 1.0
	_open_button.offset_left = -224.0
	_open_button.offset_right = -24.0
	_open_button.offset_top = 156.0
	_open_button.offset_bottom = 228.0
	_open_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN

func _process(_delta: float) -> void:
	if inventory:
		_open_button.text = tr("UI_BAG")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		toggle()

func toggle() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_selected = {}
		_build()

func select(what: Dictionary) -> void:
	_selected = what
	_rebuild()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.07, 0.95)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_label("%s: %d   %s: %d" % [tr("UI_GOLD"), inventory.gold, tr("UI_SCROLLS"), inventory.scrolls], Vector2(BAG_AT.x, 40), 24)
	_button(_panel, tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), toggle)
	for i in Inventory.SLOTS.size():
		var slot: String = Inventory.SLOTS[i]
		var rect := Rect2(32 + (i % 2) * 232, 40 + (i / 2) * 100, 224, 92)
		var item: Dictionary = inventory.equipped.get(slot, {})
		var text := tr("UI_SLOT_" + slot.trim_suffix("1").trim_suffix("2").to_upper()) if item.is_empty() else ItemText.title(item)
		var b := _button(_panel, text, rect, select.bind({"yuva": slot}))
		b.disabled = item.is_empty()
		if not item.is_empty():
			b.add_theme_color_override("font_color", ItemText.color(item))
	for y in Inventory.HEIGHT:
		for x in Inventory.WIDTH:
			var cell := ColorRect.new()
			cell.color = Color(1, 1, 1, 0.07)
			cell.position = BAG_AT + Vector2(x, y) * CELL
			cell.size = Vector2(CELL - 2, CELL - 2)
			_panel.add_child(cell)
	for i in inventory.bag.size():
		var entry: Dictionary = inventory.bag[i]
		var item: Dictionary = entry["esya"]
		var rect := Rect2(BAG_AT + Vector2(entry["x"], entry["y"]) * CELL, Vector2(inventory.size_of(item)) * CELL - Vector2(2, 2))
		# Kelimeler alt alta: küçük hücreden taşmasın.
		var b := _button(_panel, ItemText.title(item).replace(" ", "\n"), rect, select.bind({"sira": i}))
		b.add_theme_color_override("font_color", ItemText.color(item))
		b.add_theme_font_size_override("font_size", 14 if inventory.size_of(item).x == 1 else 18)
		b.add_theme_stylebox_override("normal", _frame(ItemText.color(item)))
		b.size = rect.size
	_build_detail()

func _build_detail() -> void:
	var item: Dictionary = {}
	if _selected.has("yuva"):
		item = inventory.equipped.get(_selected["yuva"], {})
	elif _selected.has("sira") and _selected["sira"] < inventory.bag.size():
		item = inventory.bag[_selected["sira"]]["esya"]
	if item.is_empty():
		return
	var at := Vector2(BAG_AT.x, 384)
	_label(ItemText.title(item), at, 28, ItemText.color(item))
	_label(ItemText.lines(item, inventory), at + Vector2(0, 40), 20)
	if _selected.has("yuva"):
		_button(_panel, tr("UI_UNEQUIP"), Rect2(at.x, 624, 210, 72), _act.bind("cikar"))
		return
	var worn: Dictionary = inventory.equipped.get(inventory.slot_for(item), {})
	if not worn.is_empty():
		_label("%s: %s" % [tr("UI_EQUIPPED"), ItemText.title(worn)], at + Vector2(360, 0), 22, ItemText.color(worn))
		_label(ItemText.lines(worn, inventory), at + Vector2(360, 40), 20)
	var first := "kusan" if item["tanimli"] else "tanimla"
	var b := _button(_panel, tr("UI_EQUIP") if item["tanimli"] else tr("UI_IDENTIFY"), Rect2(at.x, 624, 210, 72), _act.bind(first))
	b.disabled = not item["tanimli"] and inventory.scrolls <= 0
	_button(_panel, tr("UI_DROP"), Rect2(at.x + 230, 624, 210, 72), _act.bind("at"))

func _act(what: String) -> void:
	match what:
		"cikar":
			inventory.unequip(_selected["yuva"])
			_selected = {}
		"kusan":
			inventory.equip(_selected["sira"])
			_selected = {}
		"tanimla":
			inventory.identify(inventory.bag[_selected["sira"]]["esya"])
		"at":
			var item: Dictionary = inventory.take(_selected["sira"])
			_selected = {}
			if on_drop.is_valid():
				on_drop.call(item)
	_rebuild()

func _frame(tint: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(tint, 0.14)
	box.border_color = Color(tint, 0.8)
	box.set_border_width_all(2)
	return box

func _button(parent: Control, text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int, tint := Color.WHITE) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", tint)
	_panel.add_child(label)
