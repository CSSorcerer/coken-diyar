extends Control
## Çanta ve kuşanma ekranı. Açıkken oyun durur.

const Inventory := preload("res://game/scripts/items/inventory.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemBoard := preload("res://game/scripts/ui/item_board.gd")
const BagGrid := preload("res://game/scripts/ui/bag_grid.gd")
const Lock := preload("res://game/scripts/items/item_lock.gd")
const Detail := preload("res://game/scripts/ui/bag_detail.gd")
const DRAG_START := 10.0 ## Parmakta üç katı: dokunan parmak birkaç birim kayar.
const HOLD_MS := 300 ## Uzun çantada parmak dikey kayınca çanta kayar; önce bu kadar bekleyen parmak eşyayı taşır.
const ROWS := 4 ## Bir bakışta görünen satır.
const CELL := 68.0
const BAG_AT := Vector2(522, 96)
## Kurye'nin bedeni üstünde yuvalar: baş başa, ayak ayağa denk gelir.
const BODY := {"baslik": Rect2(194, 74, 92, 92), "muska": Rect2(300, 92, 72, 72), "silah": Rect2(48, 132, 92, 236), "zirh": Rect2(178, 180, 124, 176), "yan_el": Rect2(340, 176, 104, 124),
	"eldiven": Rect2(48, 382, 100, 100), "kemer": Rect2(172, 370, 136, 72), "ayakkabi": Rect2(340, 382, 104, 104), "yuzuk1": Rect2(162, 456, 74, 74), "yuzuk2": Rect2(244, 456, 74, 74)}

var inventory: RefCounted
var on_drop := Callable() ## Atılan eşyayı yere koyar.
var can_drop := func() -> bool: return true ## Güvenli yerde yere eşya atılmaz: saha gizlidir, eşya kaybolurdu.
var open_button: Button
var _panel: Control
var _tip := ItemTip.new()
var _board: ItemBoard ## Bedendeki yuvalar.
var _grid: BagGrid
var _kind := BagGrid.ALL ## Süzgeç.
var _slot_rects := {} ## yuva -> Rect2
var _press := Vector2.INF
var _press_ms := 0
var _drag := {} ## Sürüklenen: {"yuva"} ya da {"sira"}
var _ghost: Button ## İmleci izleyen eşya; asılı durduğu kutunun dışına da çıkar.
var _lift: ItemBoard
var _over := {} ## Farenin üstünde durduğu; L onu kilitler.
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
	elif _panel and event is InputEventKey and event.keycode == KEY_L and event.pressed and not event.echo:
		_lock(_over if not _over.is_empty() else _selected)

## Sürüklerken uygulamadan çıkılırsa bırakma gelmez: eşya yerine döner.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and not _drag.is_empty() and _panel:
		_drag = {}
		_press = Vector2.INF
		_rebuild.call_deferred() # Bildirim dağılırken düğüm eklenmez.

func _process(delta: float) -> void:
	if _panel and not _drag.is_empty() and is_instance_valid(_ghost) and is_instance_valid(_grid):
		_grid.nudge(_ghost.position + _ghost.size * 0.5, delta)

func toggle() -> void:
	_tip.close()
	_drag = {}
	_press = Vector2.INF
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_selected = {}
		_kind = BagGrid.ALL
		set_meta("canta", 0.0)
		_build()
		Kit.enter(_panel)

func select(what: Dictionary) -> void:
	if not _drag.is_empty():
		return
	_selected = what
	_rebuild()

func _rebuild() -> void:
	if _panel == null:
		return
	_panel.queue_free()
	_over = {}
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_tip.close()
	_tip.move_to_front()
	Kit.layer(stage, _paint)
	Kit.closer(stage, toggle)
	Kit.label(stage, tr("UI_BAG"), Vector2(BAG_AT.x + 4, 32), 38, "Baslik")
	Kit.button(stage, tr("UI_SORT"), Rect2(1036, 6 if Kit.phone else 30, 142, Kit.tall(60)), _act.bind("topla"), "Satir", 20)
	_tabs(stage)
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
	_grid = BagGrid.put(stage, inventory, BAG_AT, ROWS, CELL, self, "canta", _kind, func(i: int) -> void: select({"sira": i}), func(b: Button, item: Dictionary, i: int) -> void:
		if _selected == {"sira": i}:
			(b.get_parent() as ItemBoard).selected = b
		_hook(b, item, {"sira": i}))
	var purse := [inventory.gold, inventory.scrolls, inventory.portals]
	for k in 3:
		Kit.label(stage, str(purse[k]), Vector2(98 + k * 142, 592 - _purse_up()), 24)
		Kit.label(stage, tr(["UI_GOLD", "UI_SCROLL_ID", "UI_SCROLL_TP"][k]), Vector2(42 + k * 142, 636 - _purse_up()), 18, "Soluk", Kit.FADED, 134.0)
	Detail.build(self, stage, _item_of(_selected), _selected.has("yuva"))

func _mark(b: Button, what: Dictionary) -> void:
	if what == _selected:
		_board.selected = b

## Telefonda büyüyen iki satırlı tomar adı çerçevenin dikişine inmesin diye kese satırı yükselir.
func _purse_up() -> int:
	return 20 if Kit.phone and Kit.Legible.zoom > 1.0 else 0

## Tür süzgeci: hepsi, silah, zırh, takı, taş ve rün.
func _tabs(stage: Control) -> void:
	var n := 0
	for kind: String in BagGrid.KINDS:
		var b := Kit.button(stage, "", Rect2(606 + n * 84, 6 if Kit.phone else 30, 82, Kit.tall(60)), _filter.bind(kind), "Satir")
		b.tooltip_text = tr(BagGrid.KINDS[kind]["ad"])
		Kit.layer(b, func(ci: Control) -> void:
			if kind == _kind:
				Kit.nine(ci, "odak", Rect2(Vector2.ZERO, b.size).grow(1.0))
			Kit.draw_fit(ci, BagGrid.KINDS[kind]["simge"], Rect2(Vector2.ZERO, b.size).grow(-12.0), Color.WHITE if kind == "hepsi" else Color(Kit.INK, 0.9)))
		n += 1

func _filter(kind: String) -> void:
	_kind = kind
	_selected = {}
	set_meta("canta", 0.0)
	_rebuild()

## Zemin: solda Kurye'nin asılı durduğu deri, sağda çanta ve eşyanın etiketi.
func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(20, 28, 452, 676))
	Kit.nine(ci, "panel", Rect2(494, 28, 736, 356))
	Kit.nine(ci, "kagit", Rect2(494, 384, 736, 326))
	Kit.draw(ci, "boy", Rect2(108, 72, 262, 328), Color(0.66, 0.60, 0.66, 0.85))
	for k in 6:
		Kit.draw(ci, "ip", Rect2(48 + k * 66, 552 - _purse_up() / 2, 66, 14))
	for k in 3:
		Kit.draw_fit(ci, ["altin", "tomar", "tomar_donus"][k], Rect2(42 + k * 142, 578 - _purse_up(), 54, 54))
	Kit.draw(ci, "damga", Rect2(1084, 404, 116, 116), Color(Kit.WAX, 0.35))

## Fare: üstüne gelince bilgi, sağ tık kuşan / tanımla / çıkar, orta tık (ya da L) kilitle, sürükle taşı.
func _hook(b: Button, item: Dictionary, what: Dictionary) -> void:
	b.mouse_entered.connect(func() -> void:
		_over = what
		if _drag.is_empty():
			_tip.open(item, inventory, "", what.has("sira")))
	b.mouse_exited.connect(func() -> void:
		_over = {}
		_tip.close())
	b.gui_input.connect(_on_item_input.bind(b, what))

func _on_item_input(event: InputEvent, b: Button, what: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if not _drag.is_empty(): # Elde eşya varken kuşanılmaz.
			return
		_selected = what
		if what.has("yuva"):
			_act("cikar")
		else:
			_act("kusan" if inventory.bag[what["sira"]]["esya"]["tanimli"] else "tanimla")
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed and _drag.is_empty():
		_lock(what)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = event.global_position
			_press_ms = Time.get_ticks_msec()
		else:
			_press = Vector2.INF
			if not _drag.is_empty():
				b.accept_event()
				_finish_drag.call_deferred()
	elif event is InputEventMouseMotion and _press != Vector2.INF:
		var way: Vector2 = event.global_position - _press
		if _drag.is_empty() and _scrolls(way, what):
			_press = Vector2.INF # Kutu kayar, eşya yerinde kalır.
			return
		if _drag.is_empty() and way.length() > DRAG_START * (3.0 if Kit.phone else 1.0):
			_drag = what
			_tip.close()
			_pick_up(b, what)
		if not _drag.is_empty():
			_ghost.global_position = event.global_position - _ghost.size * 0.5
			_lift.queue_redraw()
		if not _drag.is_empty() or Kit.phone and way.length() > BagGrid.SWIPE * 0.8:
			b.accept_event() # Eşya taşınırken altındaki çanta kaymasın.

## Dikey kayan parmak çantayı mı kaydırıyor?
func _scrolls(way: Vector2, what: Dictionary) -> bool:
	return Kit.phone and what.has("sira") and _grid.can_scroll() and way.length() > BagGrid.SWIPE * 0.8 and absf(way.y) > absf(way.x) and Time.get_ticks_msec() - _press_ms < HOLD_MS

func _pick_up(b: Button, what: Dictionary) -> void:
	_lift = ItemBoard.new(inventory)
	_lift.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lift.z_index = 5
	Kit.stage(_panel).add_child(_lift)
	_ghost = _lift.add(_item_of(what), Rect2(Vector2.ZERO, b.size), func() -> void: pass)
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost.modulate.a = 0.85
	b.modulate.a = 0.25
	(b.get_parent() as Control).queue_redraw()

## Bırakılan yere göre: yuva -> kuşan, çanta -> taşı, dışarısı -> yere at.
func _finish_drag() -> void:
	var what := _drag
	_drag = {}
	if _panel == null or what.is_empty() or not is_instance_valid(_ghost):
		return
	var center := _ghost.position + _ghost.size * 0.5
	var corner := _grid.cell_of(_ghost.position)
	if what.has("yuva"):
		# Kuşanma düğmesi eşyadan büyüktür: imlecin altındaki hücre esas alınır.
		corner = _grid.cell_of(center) - Vector2(0.5, 0.5)
	var cell := Vector2i(corner.round())
	var free := _kind == BagGrid.ALL # Süzülmüş görünüşte kareler eşyanın gerçek yeri değildir.
	_selected = {}
	if _grid.view().has_point(center):
		if what.has("yuva") and inventory.unequip(what["yuva"]):
			what = {"sira": inventory.bag.size() - 1}
		if free and what.has("sira"):
			inventory.place(what["sira"], cell.x, cell.y)
	elif center.x > BAG_AT.x:
		if what.has("sira") and can_drop.call():
			_selected = what
			_act("at")
			return
	elif what.has("sira"):
		for slot: String in _slot_rects:
			if _slot_rects[slot].has_point(center):
				inventory.equip(what["sira"], slot)
	_rebuild()

func _item_of(what: Dictionary) -> Dictionary:
	if what.has("yuva"):
		return inventory.equipped.get(what["yuva"], {})
	return inventory.bag[what["sira"]]["esya"] if what.has("sira") and what["sira"] < inventory.bag.size() else {}

## Kilitler ya da açar; eşya seçili kalır ki sonucu kâğıtta okunsun.
func _lock(what: Dictionary) -> void:
	if not _item_of(what).is_empty() and _drag.is_empty():
		Lock.toggle(_item_of(what))
		select(what)

## Kuşanılabilir mi; tanınmamışsa tomar var mı?
func _able(item: Dictionary) -> bool:
	if not item["tanimli"]:
		return inventory.scrolls > 0
	return inventory.usable(item) and inventory.items[item["item"]].has("temel")

func _act(what: String) -> void:
	match what:
		"topla":
			_selected = {}
			set_meta("canta", 0.0)
			inventory.sort()
		"cikar":
			inventory.unequip(_selected["yuva"])
			_selected = {}
		"kusan":
			inventory.equip(_selected["sira"])
			_selected = {}
		"tanimla":
			inventory.identify(inventory.bag[_selected["sira"]]["esya"])
		"at" when Lock.on(_item_of(_selected)): # Dışarı sürüklenen kilitli eşya yerinde kalır, sebebi kâğıtta yazar.
			get_node("/root/Audio").event("ui_hata")
		"at":
			var item: Dictionary = inventory.take(_selected["sira"])
			_selected = {}
			if on_drop.is_valid():
				on_drop.call(item)
	_rebuild()
