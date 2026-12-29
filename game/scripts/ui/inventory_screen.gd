extends Control
## Çanta ve kuşanma ekranı. Açıkken oyun durur.

const Inventory := preload("res://game/scripts/items/inventory.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemBoard := preload("res://game/scripts/ui/item_board.gd")
const DRAG_START := 10.0
const CELL := 68.0
const BAG_AT := Vector2(522, 96)
## Kurye'nin bedeni üstünde yuvalar: baş başa, ayak ayağa denk gelir.
const BODY := {"baslik": Rect2(194, 74, 92, 92), "muska": Rect2(300, 92, 72, 72), "silah": Rect2(48, 132, 92, 236), "zirh": Rect2(178, 180, 124, 176), "yan_el": Rect2(340, 176, 104, 124),
	"eldiven": Rect2(48, 382, 100, 100), "kemer": Rect2(172, 370, 136, 72), "ayakkabi": Rect2(340, 382, 104, 104), "yuzuk1": Rect2(162, 456, 74, 74), "yuzuk2": Rect2(244, 456, 74, 74)}

var inventory: RefCounted
var on_drop := Callable() ## Atılan eşyayı yere koyar.
var open_button: Button
var _panel: Control
var _tip := ItemTip.new()
var _board: ItemBoard
var _slot_rects := {} ## yuva -> Rect2
var _press := Vector2.INF
var _drag := {} ## Sürüklenen: {"yuva"} ya da {"sira"}
var _ghost: Button
var _selected := {} ## {"yuva": ad} ya da {"sira": i}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = Kit.button(self, "", Rect2(0, 0, 72, 72), toggle, "Duz")
	add_child(_tip)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		toggle()

func toggle() -> void:
	_tip.close()
	_drag = {}
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_selected = {}
		_build()
		Kit.enter(_panel)

func select(what: Dictionary) -> void:
	if not _drag.is_empty():
		return
	_selected = what
	_rebuild()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_tip.close()
	_tip.move_to_front()
	Kit.layer(stage, _paint)
	Kit.closer(stage, toggle)
	Kit.label(stage, tr("UI_BAG"), Vector2(BAG_AT.x + 4, 32), 38, "Baslik")
	Kit.button(stage, tr("UI_SORT"), Rect2(1036, 30, 150, 60), _act.bind("topla"), "Satir", 20)
	_board = ItemBoard.new(inventory)
	stage.add_child(_board)
	for slot: String in Inventory.SLOTS:
		var item: Dictionary = inventory.equipped.get(slot, {})
		_board.well(slot, BODY[slot], not item.is_empty())
		_slot_rects[slot] = BODY[slot]
		if not item.is_empty():
			var b := _board.add(item, BODY[slot].grow(-5), select.bind({"yuva": slot}))
			_mark(b, {"yuva": slot})
			_hook(b, item, {"yuva": slot})
	_board.grid(BAG_AT, Inventory.WIDTH, Inventory.HEIGHT, CELL)
	for i in inventory.bag.size():
		var entry: Dictionary = inventory.bag[i]
		var item: Dictionary = entry["esya"]
		var b := _board.add(item, Rect2(BAG_AT + Vector2(entry["x"], entry["y"]) * CELL, Vector2(inventory.size_of(item)) * CELL - Vector2(1, 1)), select.bind({"sira": i}))
		_mark(b, {"sira": i})
		_hook(b, item, {"sira": i})
	var purse := [inventory.gold, inventory.scrolls, inventory.portals]
	for k in 3:
		Kit.label(stage, str(purse[k]), Vector2(98 + k * 142, 592), 24)
		Kit.label(stage, tr(["UI_GOLD", "UI_SCROLL_ID", "UI_SCROLL_TP"][k]), Vector2(42 + k * 142, 640), 18, "Soluk", Kit.FADED, 134.0)
	_build_detail()

func _mark(b: Button, what: Dictionary) -> void:
	if what == _selected:
		_board.selected = b

## Zemin: solda Kurye'nin asılı durduğu deri, sağda çanta ve eşyanın etiketi.
func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(20, 28, 452, 676))
	Kit.nine(ci, "panel", Rect2(494, 28, 736, 356))
	Kit.nine(ci, "kagit", Rect2(494, 384, 736, 326))
	Kit.draw(ci, "boy", Rect2(108, 72, 262, 328), Color(0.66, 0.60, 0.66, 0.85))
	for k in 6:
		Kit.draw(ci, "ip", Rect2(48 + k * 66, 552, 66, 14))
	for k in 3:
		Kit.draw_fit(ci, ["altin", "tomar", "tomar_donus"][k], Rect2(42 + k * 142, 578, 54, 54))
	Kit.draw(ci, "damga", Rect2(1084, 404, 116, 116), Color(Kit.WAX, 0.35))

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
			b.modulate.a = 0.8
		if not _drag.is_empty():
			b.global_position = event.global_position - b.size * 0.5
			_board.queue_redraw()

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
	var stage := Kit.stage(_panel)
	var item: Dictionary = {}
	if _selected.has("yuva"):
		item = inventory.equipped.get(_selected["yuva"], {})
	elif _selected.has("sira") and _selected["sira"] < inventory.bag.size():
		item = inventory.bag[_selected["sira"]]["esya"]
	if item.is_empty():
		Kit.label(stage, tr("UI_BAG_HINT" if ItemTip.enabled else "UI_BAG_HINT_TOUCH"), Vector2(560, 500), 20, "Murekkep", Color.TRANSPARENT, 480.0)
		return
	var worn: Dictionary = inventory.equipped.get(inventory.slot_for(item), {}) if not _selected.has("yuva") else {}
	_describe(stage, item, Vector2(530, 404), 336.0 if not worn.is_empty() else 665.0)
	if _selected.has("yuva"):
		Kit.button(stage, tr("UI_UNEQUIP"), Rect2(530, 622, 210, 72), _act.bind("cikar"))
		return
	if not worn.is_empty():
		_compare(stage, item, worn, Vector2(880, 408))
	var known: bool = item["tanimli"]
	var b := Kit.button(stage, tr("UI_EQUIP" if known else "UI_IDENTIFY"), Rect2(530, 622, 210, 72), _act.bind("kusan" if known else "tanimla"))
	b.disabled = inventory.scrolls <= 0 if not known else not inventory.usable(item) or not inventory.items[item["item"]].has("temel")
	Kit.button(stage, tr("UI_DROP"), Rect2(756, 622, 210, 72), _act.bind("at"))

## Kâğıda yazılı eşya kaydı. Uzun liste küçülür ki düğmelerin üstünde kalsın; yanında karşılaştırma yoksa bütün kâğıda yayılır.
## Hikâyesi yeri varsa yazar: dokunmatikte bilgi kutusu açılmaz, söz yalnız burada okunur.
func _describe(stage: Control, item: Dictionary, at: Vector2, wide: float) -> void:
	Kit.label(stage, ItemText.title(item), at, 26, "MurekkepBaslik", ItemText.ink(item))
	Kit.label(stage, ItemText.kind_line(item, inventory), at + Vector2(0, 34), 17, "Murekkep", Color(Kit.INK, 0.7))
	var text := ItemText.lines(item, inventory)
	var room := 152.0
	var lore := ItemText.lore(item)
	var broad := minf(wide, 530.0) # Kâğıdın damgasına değmez.
	var taken := _tall(lore, broad, 16) + 3.0
	if lore != "" and _tall(text, wide, 14) + taken <= room:
		Kit.label(stage, lore, at + Vector2(0, 58), 16, "Murekkep", Color(Kit.INK, 0.62), broad)
		at.y += taken
		room -= taken
	var px := 19
	while px > 13 and _tall(text, wide, px) > room:
		px -= 1
	Kit.label(stage, text, at + Vector2(0, 58), px, "Murekkep", Color.TRANSPARENT, wide)

func _tall(text: String, wide: float, px: int) -> float:
	return Kit.font().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide, px).y

## Üstündekiyle fark: yeşil kazanç, kırmızı kayıp.
func _compare(stage: Control, item: Dictionary, worn: Dictionary, at: Vector2) -> void:
	Kit.label(stage, "%s · %s" % [tr("UI_EQUIPPED"), ItemText.title(worn)], at, 19, "Murekkep", ItemText.ink(worn), 220.0)
	var rows := ItemText.compare(item, worn, inventory)
	if rows.is_empty():
		return
	Kit.label(stage, tr("UI_IF_WORN"), at + Vector2(0, 54), 17, "Murekkep", Color(Kit.INK, 0.7))
	var px := 18 if rows.size() <= 9 else 15
	for n in mini(rows.size(), 12):
		Kit.label(stage, rows[n]["yazi"], at + Vector2(0, 78 + n * (px + 5)), px, "Murekkep", ItemText.GOOD_INK if rows[n]["iyi"] else ItemText.BAD_INK)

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
