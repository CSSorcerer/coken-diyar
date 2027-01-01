extends Control
## Satıcı ve sandık ekranı. Açıkken oyun durur.

const Trade := preload("res://game/scripts/items/trade.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const BagGrid := preload("res://game/scripts/ui/bag_grid.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const Lock := preload("res://game/scripts/items/item_lock.gd")
const Buyback := preload("res://game/scripts/items/buyback.gd")
const CELL := 59.0
const TITLE_SIDE := 232.0 ## Raf satırında simgenin ve fiyatın addan aldığı en.
const NOTE_SIDE := 216.0 ## Küçük yazıdan aldığı.
const GOODS := {"can": "UI_POTION_HP", "mana": "UI_POTION_MP", "tomar": "UI_SCROLL_ID", "donus": "UI_SCROLL_TP"}
const GOOD_ICONS := {"can": "iksir_can", "mana": "iksir_mana", "tomar": "tomar", "donus": "tomar_donus"}

var inventory: RefCounted
var stash: RefCounted
var prices := {}
var bench: Control ## Tezgâh ekranı (bench_screen.gd).
var stock: Array[Dictionary] = []
var keeper := "NPC_001" ## Tezgâhın başındaki satıcı.
var mode := "" ## "satici" / "sandik"
var sold := Buyback.new() ## Satılanlar: geri alınabilir.
var _back := false ## Sol sayfada mallar yerine satılanlar mı var?
var _picked := {} ## Telefonda seçilen eşya: {"yer": "raf" | "geri" | "canta" | "sandik", "sira"}. Farede tek tık satar, alır, taşır.
var _said := "" ## Olmayan işin sebebi.
var _panel: Control
var _tip := ItemTip.new()
var _grids := {} ## "canta" / "sandik" -> ızgarası.
var _kinds := {} ## "canta" / "sandik" -> süzgeci.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tip)

func open(job: String) -> void:
	mode = job
	for list: String in ["raf", "geri", "canta", "sandik"]:
		set_meta(list, 0.0)
	_kinds = {}
	_back = false
	_picked = {}
	_said = ""
	get_tree().paused = true
	_build()
	Kit.enter(_panel)

func close() -> void:
	_tip.close()
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func _refresh(done := true, why := "") -> void:
	_said = "" if done else tr(why)
	_picked = {} if done else _picked
	_back = _back and not sold.goods.is_empty()
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_tip.close()
	_tip.move_to_front()
	Kit.layer(stage, _paint_shop if mode == "satici" else _paint_stash)
	Kit.closer(stage, close)
	_grids = {}
	if mode == "satici":
		_build_shop(stage)
	else:
		_build_stash(stage)

## Telefonda seçilen eşyanın kaydı ve tek işi; ikinci dokunuş da aynı işi yapar.
func _card(stage: Control, rect: Rect2) -> void:
	var from: String = _picked["yer"]
	var i: int = _picked["sira"]
	var item: Dictionary = stock[i] if from == "raf" else sold.goods[i]["esya"] if from == "geri" else (inventory if from == "canta" else stash).bag[i]["esya"]
	var price := Trade.buy_price(item, prices)
	var act := [tr("UI_MOVE"), _move.bind(i, inventory, stash) if from == "canta" else _move.bind(i, stash, inventory), false]
	if from == "raf":
		act = ["%s · %d" % [tr("UI_BUY"), price], _buy_item.bind(i), inventory.gold < price]
	elif from == "geri":
		act = ["%s · %d" % [tr("UI_BUY"), sold.goods[i]["fiyat"]], _buy_back.bind(i), inventory.gold < sold.goods[i]["fiyat"]]
	elif mode == "satici":
		act = ["%s · %d" % [tr("UI_SELL"), Trade.sell_price(item, prices)], _sell.bind(i), false]
	List.card(stage, rect, item, inventory, inventory.equipped.get(inventory.slot_for(item), {}), [act])

func _pick(i: int, from: String, act: Callable) -> void:
	var what := {"yer": from, "sira": i}
	if not Kit.phone or _picked == what:
		act.call(i)
		return
	_picked = what
	_said = ""
	_panel.queue_free()
	_build()

## Satıcının defteri: sol sayfa satılanlar, sağ sayfa Kurye'nin çantası. Ortada cilt.
func _paint_shop(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(10, 26, 1260, 684))
	Kit.nine(ci, "kagit", Rect2(28, 42, 598, 652))
	Kit.nine(ci, "kagit", Rect2(620, 42, 632, 652))
	Kit.draw(ci, "sirt", Rect2(586, 54, 74, 626))
	Kit.draw_fit(ci, "terazi", Rect2(56, 58, 48, 48))
	Kit.draw_fit(ci, "altin", Rect2(652, 58, 48, 48))
	if _picked.is_empty():
		for k in 3:
			Kit.draw_fit(ci, ["iksir_can", "tomar", "tomar_donus"][k], Rect2(656 + k * 196, 440, 46, 52))
		if sold.goods.is_empty(): # Yerinde geri alma düğmesi durur.
			Kit.draw(ci, "damga", Rect2(1090, 548, 124, 124), Color(Kit.WAX, 0.45))

func _build_shop(stage: Control) -> void:
	Kit.label(stage, tr("UI_BUYBACK" if _back else keeper + "_NAME"), Vector2(112, 60), 34, "MurekkepBaslik")
	# Satırlar sayfayı doldurur; sekiz satırda parmakla basılacak kadar yüksektir (72 px).
	var y := 106.0
	var count := sold.goods.size() if _back else GOODS.size() + stock.size()
	var pitch := maxf(Kit.TAP + 2.0 if Kit.phone else 0.0, minf((690.0 - y) / count, 80.0))
	var left := stage
	var x := 48.0
	var talls: Array[float] = []
	var total := 0.0 if _back else pitch * GOODS.size()
	for i in sold.goods.size() if _back else stock.size():
		var item: Dictionary = sold.goods[i]["esya"] if _back else stock[i]
		talls.append(maxf(pitch, _deep(ItemText.title(item), _note(item), 548.0)))
		total += talls[i]
	if Kit.phone or total > 690.0 - y + 1.0: # Satırlar parmak boyunda ya da özellikleri birkaç satır: sayfa kayar.
		left = List.page(stage, Rect2(46, y, 562, 574), total, self, "geri" if _back else "raf")
		x = 0.0
		y = 0.0
	for i in sold.goods.size() if _back else 0:
		var item: Dictionary = sold.goods[i]["esya"]
		_goods_line(left, Rect2(x, y, 548, talls[i] - 1.0), item, sold.goods[i]["fiyat"], _pick.bind(i, "geri", _buy_back))
		y += talls[i]
	for kind: String in GOODS if not _back else {}:
		_line(left, Rect2(x, y, 548, pitch - 1.0), GOOD_ICONS[kind], tr(GOODS[kind]), "", int(prices[kind]), Kit.INK, _buy.bind(kind))
		y += pitch
	for i in stock.size() if not _back else 0:
		_goods_line(left, Rect2(x, y, 548, talls[i] - 1.0), stock[i], Trade.buy_price(stock[i], prices), _pick.bind(i, "raf", _buy_item))
		y += talls[i]
	Kit.label(stage, str(inventory.gold), Vector2(708, 60), 34, "MurekkepBaslik")
	if _said == "":
		Kit.label(stage, tr("UI_SELL_HINT"), Vector2(652, 112), 19, "Murekkep", Color(Kit.INK, 0.8))
	else:
		Kit.label(stage, _said, Vector2(652, 110), 21, "MurekkepBaslik", Kit.WAX)
	_tools(stage, inventory, Vector2(872, 46), "canta")
	_grid(inventory, Vector2(640, 146), "canta", _sell)
	if not _picked.is_empty():
		_card(stage, Rect2(652, 398, 580, 276))
		return
	var held := ["%d + %d / %d" % [inventory.potions("can"), inventory.potions("mana"), inventory.belt_size], str(inventory.scrolls), str(inventory.portals)]
	for k in 3:
		Kit.label(stage, held[k], Vector2(708 + k * 196, 442), 22, "Murekkep")
		Kit.label(stage, tr(["UI_BELT", "UI_SCROLL_ID", "UI_SCROLL_TP"][k]), Vector2(708 + k * 196, 468), 18, "Murekkep", Color(Kit.INK, 0.7), 142.0)
	if bench:
		Kit.button(stage, "%s · %s" % [tr("UI_BENCH"), tr("UI_GAMBLE")], Rect2(652, 572, 420, 88), func() -> void:
			close()
			bench.open(), "", 24)
	if not sold.goods.is_empty():
		Kit.button(stage, tr("UI_GOODS") if _back else "%s\n(%d)" % [tr("UI_BUYBACK"), sold.goods.size()], Rect2(1084, 572, 152, 88), _turn, "Satir", 22)

## Sol sayfa: mallar <-> satılanlar.
func _turn() -> void:
	_back = not _back
	_refresh()

func _goods_line(left: Control, rect: Rect2, item: Dictionary, price: int, action: Callable) -> void:
	_hook(_line(left, rect, Kit.item_icon(item["item"], inventory.items[item["item"]]["yuva"]), ItemText.title(item), _note(item), price, ItemText.ink(item), action, Kit.phone), item, "")

## Eşyanın küçük yazısı: telefonda türü, farede bütün özellikleri. Kısa özellik satır sonunda bölünmez ("Max mana" / "+12%" olmaz).
func _note(item: Dictionary) -> String:
	if Kit.phone:
		return ItemText.kind_line(item, inventory)
	var parts := PackedStringArray()
	for part in ((ItemText.rank_word(item) + "\n").lstrip("\n") + ItemText.lines(item, inventory)).split("\n"):
		parts.append(part if part.length() > 34 else part.replace(" ", "\u00a0"))
	return ", ".join(parts)

## Yazı okunur boyda tek satıra sığmıyorsa kaç satır tutar? 1: sığıyor.
static func _rows(text: String, wide: float, size: int) -> int:
	var least := 20 if Kit.phone else 16
	return 1 if Kit.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, least).x <= wide else Kit.rows(text, wide, Kit.px(size))

## Adı ya da küçük yazısı birkaç satır süren satırın boyu; ikisi de tek satırsa 0 (sıradan boy yeter).
static func _deep(title: String, note: String, wide: float) -> float:
	var names := _rows(title, wide - TITLE_SIDE, 21)
	var notes := _rows(note, wide - NOTE_SIDE, 16)
	return 0.0 if names + notes < 3 else 18.0 + names * Kit.font().get_height(Kit.px(21)) + notes * Kit.font().get_height(Kit.px(16))

## Defter satırı: simge, ad, noktalar, fiyat.
func _line(stage: Control, rect: Rect2, icon: String, title: String, note: String, price: int, tint: Color, action: Callable, browse := false) -> Button:
	var b := List.pass_(Kit.button(stage, "", rect, action, "Satir"))
	b.disabled = inventory.gold < price and not browse # Parası yetmese de okunur.
	var fade := 0.55 if inventory.gold < price else 1.0 # Yalnız resimler solar, fiyat kızarır: yazı açık kâğıtta hep okunur.
	if b.disabled:
		b.add_theme_stylebox_override("disabled", b.get_theme_stylebox("normal"))
	var deep := _deep(title, note, rect.size.x) > 0.0
	Kit.layer(b, func(ci: Control) -> void:
		Kit.draw_fit(ci, icon, Rect2(12, 5, 58, rect.size.y - 12), Color(fade, fade, fade))
		Kit.draw_fit(ci, "altin", Rect2(rect.size.x - 52, rect.size.y * 0.5 - 18, 34, 34), Color(fade, fade, fade))
		if deep:
			var names := _rows(title, rect.size.x - TITLE_SIDE, 21)
			if names > 1:
				Kit.write_lines(ci, Vector2(84, 7.0 + Kit.font().get_ascent(Kit.px(21))), title, rect.size.x - TITLE_SIDE, 21, names, tint)
			else:
				Kit.write(ci, Vector2(84, 7.0 + Kit.font().get_ascent(Kit.px(21))), title, rect.size.x - TITLE_SIDE, 21, tint, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			var low := 7.0 + names * Kit.font().get_height(Kit.px(21)) + Kit.font().get_ascent(Kit.px(16))
			Kit.write_lines(ci, Vector2(84, low), note, rect.size.x - NOTE_SIDE, 16, _rows(note, rect.size.x - NOTE_SIDE, 16), Color(Kit.INK, 0.72))
		var mid := rect.size.y * 0.5 + (-4.0 if note != "" else 6.0)
		if not deep:
			Kit.write(ci, Vector2(84, mid), title, rect.size.x - TITLE_SIDE, 21, tint, HORIZONTAL_ALIGNMENT_LEFT, false, false)
		Kit.write(ci, Vector2(rect.size.x - 160, rect.size.y * 0.5 + 7), str(price), 100, 21, Color(Kit.INK if inventory.gold >= price else Kit.WAX, 1), HORIZONTAL_ALIGNMENT_RIGHT, false, false)
		if note != "" and not deep:
			Kit.write(ci, Vector2(84, mid + (21.0 * Kit.Legible.zoom if Kit.phone else 21.0)), note, rect.size.x - NOTE_SIDE, 18, Color(Kit.INK, 0.72), HORIZONTAL_ALIGNMENT_LEFT, false, false))
	return b

## Açık sandık: sol yanda çanta, sağda demir kuşaklı sandığın içi.
func _paint_stash(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(8, 84, 624, 340))
	Kit.nine(ci, "kagit", Rect2(12, 428, 616, 284) if Kit.phone else Rect2(40, 452, 560, 190))
	Kit.nine(ci, "tahta", Rect2(628, 60, 644, 612))
	Kit.draw_fit(ci, "canta", Rect2(30, 30, 64, 64))
	Kit.draw_fit(ci, "sandik", Rect2(654, 6, 92, 76))

func _build_stash(stage: Control) -> void:
	Kit.label(stage, tr("UI_BAG"), Vector2(104, 38), 34, "Baslik")
	Kit.label(stage, tr("UI_STASH"), Vector2(756, 14), 34, "Baslik")
	_tools(stage, inventory, Vector2(300, 22), "canta")
	_tools(stage, stash, Vector2(872, 2), "sandik")
	_grid(inventory, Vector2(20, 132), "canta", _move.bind(inventory, stash))
	_grid(stash, Vector2(650, 126), "sandik", _move.bind(stash, inventory))
	if not _picked.is_empty():
		_card(stage, Rect2(40, 446, 562, 244))
		return
	Kit.label(stage, tr("UI_STASH_HINT"), Vector2(80, 484), 20, "Murekkep", Color.TRANSPARENT, 480.0)
	Kit.label(stage, tr("UI_STASH_STORY"), Vector2(80, 540), 18, "Murekkep", Color(Kit.INK, 0.7), 480.0)

## Izgaranın süzgeci ve topla düğmesi.
func _tools(stage: Control, bag: RefCounted, at: Vector2, from: String) -> void:
	var kind: String = _kinds.get(from, BagGrid.ALL)
	var y := maxf(at.y - (Kit.tall(56) - 56.0) * 0.7, 2.0)
	Kit.button(stage, tr(BagGrid.KINDS[kind]["ad"]), Rect2(at.x, y, 190, Kit.tall(56)), func() -> void:
		_kinds[from] = BagGrid.after(kind)
		_fresh(from), "Satir", 20)
	Kit.button(stage, tr("UI_SORT"), Rect2(at.x + 196, y, 122, Kit.tall(56)), func() -> void:
		bag.sort()
		_fresh(from), "Satir", 20)

func _fresh(from: String) -> void:
	set_meta(from, 0.0)
	_refresh()

## Çanta ızgarası; eşyaya dokununca action(sıra).
func _grid(bag: RefCounted, at: Vector2, from: String, action: Callable) -> void:
	_grids[from] = BagGrid.put(Kit.stage(_panel), bag, at, 8 if from == "sandik" else 4, CELL, self, from, _kinds.get(from, BagGrid.ALL), func(i: int) -> void: _pick(i, from, action), func(b: Button, item: Dictionary, i: int) -> void:
		if _picked == {"yer": from, "sira": i}:
			(b.get_parent() as BagGrid.ItemBoard).selected = b
		_hook(b, item, "" if mode != "satici" else tr("UI_LOCKED_SELL") if Lock.on(item) else "%s: %d" % [tr("UI_SELL_FOR"), Trade.sell_price(item, prices)]))

func _hook(b: Button, item: Dictionary, extra: String) -> void:
	b.mouse_entered.connect(func() -> void: _tip.open(item, inventory, extra))
	b.mouse_exited.connect(_tip.close)

func _buy(kind: String) -> void:
	_refresh(Trade.buy(inventory, kind, prices), "UI_BELT_FULL")

func _buy_item(i: int) -> void:
	_refresh(Trade.buy_item(inventory, stock, i, prices))

func _sell(i: int) -> void:
	_refresh(sold.sell(inventory, i, prices), "UI_LOCKED_SELL")

func _buy_back(i: int) -> void:
	_refresh(sold.buy(inventory, i))

## bind sırası: action.bind(from, to).bind(i) -> (i, from, to)
func _move(i: int, from: RefCounted, to: RefCounted) -> void:
	Trade.move(from, i, to)
	_refresh()
