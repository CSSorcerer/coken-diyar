extends PanelContainer
## Fareyle eşyanın üstüne gelince çıkan bilgi kutusu; kuşanılanla yan yana karşılaştırır. Dokunmatikte çıkmaz.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")

static var enabled := false ## Fare ya da kol kullanılıyor mu?
static var point := Vector2.ZERO ## Kutunun yanında duracağı yer.

var _tint := Color.WHITE
var _row := HBoxContainer.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_index = 10
	theme_type_variation = "Ipucu"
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
	_tint = ItemText.color(item)
	_column(item, inventory, "", extra)
	var worn: Dictionary = inventory.equipped.get(inventory.slot_for(item), {}) if compare else {}
	if not worn.is_empty():
		_column(worn, inventory, tr("UI_EQUIPPED"), "")
	visible = true
	reset_size()
	queue_redraw()
	_place()

## Üst kenarda nadirlik renginde ip: göz önce onu görür.
func _draw() -> void:
	Kit.draw(self, "beyaz", Rect2(8, 5, size.x - 16, 3), Color(_tint, 0.95))
	Kit.draw(self, "beyaz", Rect2(8, 8, size.x - 16, 16), Color(_tint, 0.10))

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
	box.add_theme_constant_override("separation", 3)
	_row.add_child(box)
	if head != "":
		_text(box, head, 15, Kit.FADED)
	_text(box, ItemText.title(item), 24, ItemText.color(item), "Baslik")
	_text(box, tr("UI_SLOT_" + String(inventory.items[item["item"]]["yuva"]).to_upper()), 15, Kit.FADED)
	_text(box, ItemText.lines(item, inventory), 18, Color(0.76, 0.83, 1.0))
	if extra != "":
		_text(box, extra, 18, Kit.GOLD)

func _text(box: Control, text: String, px: int, tint: Color, kind := "") -> void:
	Kit.label(box, text, Vector2.ZERO, px, kind, tint)
