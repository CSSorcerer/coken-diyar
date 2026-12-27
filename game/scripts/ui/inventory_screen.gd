extends Control
## Çanta ve kuşanma ekranı. Açıkken oyun durur.

const Inventory := preload("res://game/scripts/items/inventory.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const DRAG_START := 10.0
const CELL := 68.0
const BAG_AT := Vector2(520, 92)

var inventory: RefCounted
var on_drop := Callable() ## Atılan eşyayı yere koyar.
var open_button: Button
var _panel: Control
var _tip := ItemTip.new()
var _slot_rects := {} ## yuva -> Rect2
var _press := Vector2.INF
var _drag := {} ## Sürüklenen: {"yuva"} ya da {"sira"}
var _ghost: Button
var _selected := {} ## {"yuva": ad} ya da {"sira": i}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = _button(self, "", Rect2(0, 0, 200, 72), toggle)
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.offset_left = -224.0
	open_button.offset_right = -24.0
	open_button.offset_top = 156.0
	open_button.offset_bottom = 228.0
	open_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_tip)

func _process(_delta: float) -> void:
	if inventory:
		open_button.text = tr("UI_BAG")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		toggle()

func toggle() -> void:
	_tip.close()
	_drag = {}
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
	if not _drag.is_empty():
		return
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
	_tip.close()
	_tip.move_to_front()
	if ItemTip.enabled:
		_label(tr("UI_BAG_HINT"), Vector2(BAG_AT.x, 70), 15, Color(1, 1, 1, 0.55))
	_label("%s: %d   %s: %d" % [tr("UI_GOLD"), inventory.gold, tr("UI_SCROLLS"), inventory.scrolls], Vector2(BAG_AT.x, 32), 24)
	_button(_panel, tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), toggle)
	_button(_panel, tr("UI_SORT"), Rect2(880, 12, 150, 68), _act.bind("topla"))
	for i in Inventory.SLOTS.size():
		var slot: String = Inventory.SLOTS[i]
		var rect := Rect2(32 + (i % 2) * 232, 40 + (i / 2) * 100, 224, 92)
		var item: Dictionary = inventory.equipped.get(slot, {})
		var text := tr("UI_SLOT_" + slot.trim_suffix("1").trim_suffix("2").to_upper()) if item.is_empty() else ItemText.title(item)
		var b := _button(_panel, text, rect, select.bind({"yuva": slot}))
		b.disabled = item.is_empty()
		_slot_rects[slot] = rect
		if not item.is_empty():
			b.add_theme_color_override("font_color", ItemText.color(item))
			_hook(b, item, {"yuva": slot})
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
		var b := _button(_panel, ItemText.short(item).replace(" ", "\n"), rect, select.bind({"sira": i}))
		b.add_theme_color_override("font_color", ItemText.color(item))
		b.add_theme_font_size_override("font_size", 14 if inventory.size_of(item).x == 1 else 18)
		b.add_theme_stylebox_override("normal", _frame(ItemText.color(item)))
		b.size = rect.size
		_hook(b, item, {"sira": i})
	_build_detail()

## Fare: üstüne gelince bilgi, sağ tık kuşan / tanımla / çıkar, sürükle taşı.
func _hook(b: Button, item: Dictionary, what: Dictionary) -> void:
	b.mouse_entered.connect(func() -> void:
		if _drag.is_empty():
			_tip.open(item, inventory, "", what.has("sira")))
	b.mouse_exited.connect(_tip.close)
	b.gui_input.connect(_on_item_input.bind(b, what))

func _on_item_input(event: InputEvent, b: Button, what: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_selected = what
		if what.has("yuva"):
			_act("cikar")
		else:
			_act("kusan" if inventory.bag[what["sira"]]["esya"]["tanimli"] else "tanimla")
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = event.global_position
		else:
			_press = Vector2.INF
			if not _drag.is_empty():
				_finish_drag.call_deferred()
	elif event is InputEventMouseMotion and _press != Vector2.INF:
		if _drag.is_empty() and event.global_position.distance_to(_press) > DRAG_START:
			_drag = what
			_ghost = b
			_tip.close()
			b.z_index = 5
			b.modulate.a = 0.75
		if not _drag.is_empty():
			b.global_position = event.global_position - b.size * 0.5

## Bırakılan yere göre: yuva -> kuşan, çanta -> taşı, dışarısı -> yere at.
func _finish_drag() -> void:
	var what := _drag
	_drag = {}
	if _panel == null or what.is_empty():
		return
	var center := _ghost.position + _ghost.size * 0.5
	var corner := (_ghost.position - BAG_AT) / CELL
	if what.has("yuva"):
		# Kuşanma düğmesi eşyadan büyüktür: imlecin altındaki hücre esas alınır.
		corner = (center - BAG_AT) / CELL - Vector2(0.5, 0.5)
	var cell := Vector2i(corner.round())
	_selected = {}
	if Rect2(BAG_AT, Vector2(Inventory.WIDTH, Inventory.HEIGHT) * CELL).has_point(center):
		if what.has("sira"):
			inventory.place(what["sira"], cell.x, cell.y)
		elif inventory.unequip(what["yuva"]):
			inventory.place(inventory.bag.size() - 1, cell.x, cell.y)
	elif center.x > BAG_AT.x:
		if what.has("sira"):
			_selected = what
			_act("at")
			return
	elif what.has("sira"):
		for slot: String in _slot_rects:
			if _slot_rects[slot].has_point(center):
				inventory.equip(what["sira"], slot)
	_rebuild()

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
	_label(ItemText.lines(item, inventory), at + Vector2(0, 40), 16)
	if _selected.has("yuva"):
		_button(_panel, tr("UI_UNEQUIP"), Rect2(at.x, 624, 210, 72), _act.bind("cikar"))
		return
	var worn: Dictionary = inventory.equipped.get(inventory.slot_for(item), {})
	if not worn.is_empty():
		_label("%s: %s" % [tr("UI_EQUIPPED"), ItemText.title(worn)], at + Vector2(360, 0), 22, ItemText.color(worn))
		_label(ItemText.lines(worn, inventory), at + Vector2(360, 40), 16)
	var first := "kusan" if item["tanimli"] else "tanimla"
	var b := _button(_panel, tr("UI_EQUIP") if item["tanimli"] else tr("UI_IDENTIFY"), Rect2(at.x, 624, 210, 72), _act.bind(first))
	b.disabled = inventory.scrolls <= 0 if not item["tanimli"] else not inventory.usable(item) or not inventory.items[item["item"]].has("temel")
	_button(_panel, tr("UI_DROP"), Rect2(at.x + 230, 624, 210, 72), _act.bind("at"))

func _act(what: String) -> void:
	match what:
		"topla":
			_selected = {}
			inventory.sort()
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
