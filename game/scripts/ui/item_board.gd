extends Control
## Izgaradaki ve yuvadaki eşyaları çizen tahta: hücre -> yuva -> nadirlik çerçevesi -> simge sırasıyla, eşya sayısından bağımsız birkaç çizimle.
## Eşyalar görünmez düğmedir (`add`); sürüklenirken düğmenin yeri izlenir.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const RankMark := preload("res://game/scripts/ui/rank_mark.gd")
const LockMark := preload("res://game/scripts/ui/lock_mark.gd")
const SLOP := 26.0
const EMPTY := {"yuzuk1": "yuzuk", "yuzuk2": "yuzuk"}

var inventory: RefCounted ## Eşya verisi için.
var _cells: Array[Rect2] = []
var _touch := Vector2.INF ## Eşyanın yanına değen parmağın yeri.
var _wells: Array[Dictionary] = [] ## {kutu, yuva, dolu}
var _items: Array[Dictionary] = [] ## {dugme, esya}
var selected: Button

func _init(owner_bag: RefCounted) -> void:
	inventory = owner_bag
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP if Kit.phone else Control.MOUSE_FILTER_IGNORE

## Telefonda eşyanın hemen yanına değen parmak onu seçer: küçük eşya parmak ucundan dardır.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var b := _beside(event.position)
		if event.pressed:
			_touch = event.global_position if b and not b.get_rect().has_point(event.position) else Vector2.INF # Üstüne değeni düğme kendisi alır.
		elif b and _touch.distance_to(event.global_position) < SLOP: # Kaydıran parmak seçmez.
			_touch = Vector2.INF
			b.pressed.emit()

## Eşyadan uzakta dokunuş tahtaya değil altındaki satırlara gider.
func _has_point(at: Vector2) -> bool:
	return _beside(at) != null

func _beside(at: Vector2) -> Button:
	var best: Button = null
	var gap := SLOP
	for row in _items:
		var r: Rect2 = (row["dugme"] as Button).get_rect()
		var far := at.distance_to(at.clamp(r.position, r.end))
		if far < gap:
			gap = far
			best = row["dugme"]
	return best

func grid(at: Vector2, columns: int, rows: int, cell: float) -> void:
	for y in rows:
		for x in columns:
			_cells.append(Rect2(at + Vector2(x, y) * cell, Vector2(cell - 1, cell - 1)))

func clear_grid() -> void:
	_cells.clear()

## Listeden çıkan (silinen) düğmeler unutulur.
func forget() -> void:
	_items = _items.filter(func(row: Dictionary) -> bool: return is_instance_valid(row["dugme"]) and not row["dugme"].is_queued_for_deletion())
	queue_redraw()

func well(slot: String, rect: Rect2, filled: bool) -> void:
	_wells.append({"kutu": rect, "yuva": slot, "dolu": filled})

func add(item: Dictionary, rect: Rect2, action: Callable) -> Button:
	var b := Kit.button(self, "", rect, action, "Duz")
	b.mouse_entered.connect(queue_redraw)
	b.mouse_exited.connect(queue_redraw)
	_items.append({"dugme": b, "esya": item})
	return b

func _draw() -> void:
	for r in _cells:
		Kit.draw(self, "hucre", r)
	for w in _wells:
		Kit.nine(self, "yuva", w["kutu"])
	for row in _items:
		var b: Button = row["dugme"]
		var lit := 1.35 if b.is_hovered() or b == selected else 1.0
		var rank: String = row["esya"]["nadirlik"]
		Kit.nine(self, "nad_" + (rank if Kit.has("nad_" + rank) else "siradan"), b.get_rect().grow(-1), Color(lit, lit, lit, b.modulate.a)) # Taş ve rün: rengi kendinde.
	for w in _wells:
		if not w["dolu"]:
			var slot: String = EMPTY.get(w["yuva"], w["yuva"])
			if Kit.has("bos_" + slot):
				Kit.draw_fit(self, "bos_" + slot, w["kutu"].grow(-12))
	var unknown := []
	for row in _items:
		var b: Button = row["dugme"]
		var item: Dictionary = row["esya"]
		var known: bool = item["tanimli"]
		var tint := Color(1, 1, 1, b.modulate.a) if known else Color(0.16, 0.14, 0.24, b.modulate.a)
		if b.is_hovered() or b == selected:
			tint = Color(tint.r * 1.18, tint.g * 1.15, tint.b * 1.1, tint.a)
		Kit.draw_fit(self, Kit.item_icon(item["item"], inventory.items[item["item"]]["yuva"]), b.get_rect().grow(-3), tint)
		if not known:
			unknown.append(b)
	for row in _items:
		RankMark.draw(self, row["esya"], row["dugme"].get_rect(), row["dugme"].modulate.a)
	for b: Button in unknown:
		Kit.write(self, b.position + Vector2(0, b.size.y * 0.5 + 12), "?", b.size.x, 34, Kit.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	for row in _items:
		if row["esya"].has("kilit"):
			LockMark.draw(self, (row["dugme"] as Button).get_rect(), (row["dugme"] as Button).modulate.a)
