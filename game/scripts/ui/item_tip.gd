extends PanelContainer
## Fareyle eşyanın üstüne gelince çıkan bilgi kutusu; kuşanılanla yan yana karşılaştırır. Dokunmatikte çıkmaz.

const ItemText := preload("res://game/scripts/items/item_text.gd")

static var enabled := false ## Fare ya da kol kullanılıyor mu?
static var point := Vector2.ZERO ## Kutunun yanında duracağı yer.

var _row := HBoxContainer.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_index = 10
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.02, 0.02, 0.05, 0.97)
	box.border_color = Color(0.55, 0.5, 0.42)
	box.set_border_width_all(2)
	box.set_content_margin_all(12)
	add_theme_stylebox_override("panel", box)
	_row.add_theme_constant_override("separation", 28)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		enabled = false
		visible = false
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		enabled = true
		point = event.position
		if visible:
			_place()

## `extra`: en alta yazılan satır (satış fiyatı gibi). `compare`: kuşanılanı da göster.
func open(item: Dictionary, inventory: RefCounted, extra := "", compare := true) -> void:
	if not enabled:
		return
	for child in _row.get_children():
		child.free()
	_column(item, inventory, "", extra)
	var worn: Dictionary = inventory.equipped.get(inventory.slot_for(item), {}) if compare else {}
	if not worn.is_empty():
		_column(worn, inventory, tr("UI_EQUIPPED"), "")
		var change := ItemText.compare(item, worn, inventory)
		if not change.is_empty():
			var box := _row.get_child(0)
			_text(box, tr("UI_IF_WORN"), 14, Color(1, 1, 1, 0.55))
			for row in change:
				_text(box, row["yazi"], 14, row["renk"])
	visible = true
	reset_size()
	_place()

func close() -> void:
	visible = false

func _place() -> void:
	var room := get_viewport_rect().size - size - Vector2(8, 8)
	var at := point + Vector2(22, 18)
	# Sağa sığmazsa imlecin soluna.
	if at.x > room.x:
		at.x = point.x - size.x - 18.0
	global_position = Vector2(maxf(at.x, 8.0), clampf(at.y, 8.0, maxf(room.y, 8.0)))

func _column(item: Dictionary, inventory: RefCounted, head: String, extra: String) -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size.x = 300.0
	_row.add_child(box)
	if head != "":
		_text(box, head, 14, Color(1, 1, 1, 0.55))
	_text(box, ItemText.title(item), 21, ItemText.color(item))
	_text(box, ItemText.kind_line(item, inventory), 14, Color(1, 1, 1, 0.55))
	_text(box, ItemText.lines(item, inventory), 17, Color(0.75, 0.82, 1.0))
	for need: Dictionary in ItemText.needs(item, inventory):
		if need["tamam"]: # Tutmayan şart satırların içinde yazar.
			_text(box, need["yazi"], 14, Color(1, 1, 1, 0.55))
	if ItemText.lore(item) != "":
		_text(box, ItemText.lore(item), 14, ItemText.LORE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if extra != "":
		_text(box, extra, 15, Color(1.0, 0.85, 0.4))

func _text(box: Control, text: String, px: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", px)
	label.add_theme_color_override("font_color", tint)
	box.add_child(label)
	return label
