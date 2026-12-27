extends Control
## Satıcı ve sandık ekranı. Açıkken oyun durur.

const Trade := preload("res://game/scripts/items/trade.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const CELL := 60.0
const GOODS := {"can": "UI_POTION_HP", "mana": "UI_POTION_MP", "tomar": "UI_SCROLL_ID", "donus": "UI_SCROLL_TP"}

var inventory: RefCounted
var stash: RefCounted
var prices := {}
var stock: Array[Dictionary] = []
var bench: Control ## Tezgâh ekranı (bench_screen.gd).
var mode := "" ## "satici" / "sandik"
var _panel: Control
var _tip := ItemTip.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tip)

func open(job: String) -> void:
	mode = job
	get_tree().paused = true
	_build()

func close() -> void:
	_tip.close()
	_panel.queue_free()
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func _refresh() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.05, 0.04, 0.03, 0.96)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_tip.close()
	_tip.move_to_front()
	_label("%s: %d" % [tr("UI_GOLD"), inventory.gold], Vector2(32, 24), 28)
	_button(tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), close)
	if mode == "satici":
		_build_shop()
	else:
		_build_stash()

func _build_shop() -> void:
	var y := 90.0
	for kind: String in GOODS:
		var b := _button("%s · %d" % [tr(GOODS[kind]), int(prices[kind])], Rect2(32, y, 440, 64), _buy.bind(kind))
		b.disabled = inventory.gold < int(prices[kind])
		y += 70.0
	for i in stock.size():
		var item := stock[i]
		var text := "%s · %d\n%s" % [ItemText.title(item), Trade.buy_price(item, prices), ItemText.lines(item, inventory).replace("\n", ", ")]
		var b := _button(text, Rect2(32, y, 440, 76), _buy_item.bind(i))
		b.add_theme_color_override("font_color", ItemText.color(item))
		b.add_theme_font_size_override("font_size", 17)
		b.disabled = inventory.gold < Trade.buy_price(item, prices)
		_hook(b, item, "")
		y += 82.0
	if bench:
		_button("%s · %s" % [tr("UI_BENCH"), tr("UI_GAMBLE")], Rect2(560, 450, 460, 72), func() -> void:
			close()
			bench.open())
	_label(tr("UI_SELL_HINT"), Vector2(560, 100), 22)
	_grid(inventory, Vector2(560, 140), _sell)
	_label("%s: %d/%d · %s: %d · %s: %d" % [tr("UI_POTION_HP"), inventory.potions("can"), inventory.belt_size, tr("UI_SCROLL_ID"), inventory.scrolls, tr("UI_SCROLL_TP"), inventory.portals], Vector2(560, 400), 18)

func _build_stash() -> void:
	_label(tr("UI_STASH_HINT"), Vector2(400, 30), 22)
	_label(tr("UI_BAG"), Vector2(24, 96), 24)
	_grid(inventory, Vector2(24, 140), _move.bind(inventory, stash))
	_label(tr("UI_STASH"), Vector2(656, 96), 24)
	_grid(stash, Vector2(656, 140), _move.bind(stash, inventory))

## Çanta ızgarası; eşyaya dokununca action(sıra).
func _grid(bag: RefCounted, at: Vector2, action: Callable) -> void:
	for y: int in bag.height:
		for x: int in bag.WIDTH:
			var cell := ColorRect.new()
			cell.color = Color(1, 1, 1, 0.07)
			cell.position = at + Vector2(x, y) * CELL
			cell.size = Vector2(CELL - 2, CELL - 2)
			_panel.add_child(cell)
	for i in bag.bag.size():
		var entry: Dictionary = bag.bag[i]
		var item: Dictionary = entry["esya"]
		var rect := Rect2(at + Vector2(entry["x"], entry["y"]) * CELL, Vector2(bag.size_of(item)) * CELL - Vector2(2, 2))
		var b := _button(ItemText.title(item).replace(" ", "\n"), rect, action.bind(i))
		b.add_theme_color_override("font_color", ItemText.color(item))
		b.add_theme_font_size_override("font_size", 13 if bag.size_of(item).x == 1 else 17)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(ItemText.color(item), 0.14)
		box.border_color = Color(ItemText.color(item), 0.8)
		box.set_border_width_all(2)
		b.add_theme_stylebox_override("normal", box)
		b.size = rect.size
		_hook(b, item, "%s: %d" % [tr("UI_SELL_FOR"), Trade.sell_price(item, prices)] if mode == "satici" else "")

func _hook(b: Button, item: Dictionary, extra: String) -> void:
	b.mouse_entered.connect(func() -> void: _tip.open(item, inventory, extra))
	b.mouse_exited.connect(_tip.close)

func _buy(kind: String) -> void:
	Trade.buy(inventory, kind, prices)
	_refresh()

func _buy_item(i: int) -> void:
	Trade.buy_item(inventory, stock, i, prices)
	_refresh()

func _sell(i: int) -> void:
	Trade.sell(inventory, i, prices)
	_refresh()

## bind sırası: action.bind(from, to).bind(i) -> (i, from, to)
func _move(i: int, from: RefCounted, to: RefCounted) -> void:
	Trade.move(from, i, to)
	_refresh()

func _button(text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	_panel.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	_panel.add_child(label)
