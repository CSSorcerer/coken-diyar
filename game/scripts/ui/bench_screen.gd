extends Control
## Hüsnü'nün tezgâhı: yuva açma, taş ve rün takma, üç taşı birleştirme; ikinci sayfada kapalı çıkın (kumar). Açıkken oyun durur.

const Sockets := preload("res://game/scripts/items/sockets.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const GAMBLE := ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "yuzuk", "muska"]
const DIM := Color(1, 1, 1, 0.6)

var main: Node
var prices := {}
var _panel: Control
var _page := "yuva" ## yuva | kumar
var _picked := {} ## Seçilen eşya (örneğin kendisi).
var _said := "" ## Son işin sonucu.
var _said_tint := Color.WHITE

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	get_tree().paused = true
	_picked = {}
	_say("")
	_build()

func close() -> void:
	_panel.queue_free()
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func _say(text: String, tint := Color(1.0, 0.85, 0.5)) -> void:
	_said = text
	_said_tint = tint

func _show(page: String) -> void:
	_page = page
	_say("")
	_rebuild()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.05, 0.04, 0.03, 0.96)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_label("%s: %d" % [tr("UI_GOLD"), main.inventory.gold], Vector2(32, 24), 28)
	_button(tr("UI_BENCH"), Rect2(330, 12, 240, 64), _show.bind("yuva")).disabled = _page == "yuva"
	_button(tr("UI_GAMBLE"), Rect2(590, 12, 240, 64), _show.bind("kumar")).disabled = _page == "kumar"
	_button(tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), close)
	_label(_said, Vector2(32, 676), 20, _said_tint)
	if _page == "yuva":
		_build_bench()
	else:
		_build_gamble()

# --- Yuva, taş, birleştirme ---

## Yuvası olan ya da açılabilen her eşya: önce kuşanılanlar.
func _workable() -> Array:
	var all: Array = main.inventory.equipped.values() + main.inventory.bag.map(func(e: Dictionary) -> Dictionary: return e["esya"])
	return all.filter(func(item: Dictionary) -> bool:
		return item["tanimli"] and (item.has("yuvalar") or Sockets.room_for(item, main.inventory.items) > 0))

func _build_bench() -> void:
	var items := _workable()
	_label(tr("UI_BENCH_HINT"), Vector2(32, 92), 15, DIM)
	if items.is_empty():
		_label(tr("UI_BENCH_EMPTY"), Vector2(32, 130), 20)
	for n in mini(items.size(), 9):
		var item: Dictionary = items[n]
		var holes: Array = item.get("yuvalar", [])
		var b := _button("%s  %s" % [ItemText.title(item), "◆".repeat(holes.size() - holes.count("")) + "◇".repeat(holes.count(""))], Rect2(32, 124 + n * 60, 380, 54), _pick.bind(item))
		b.add_theme_color_override("font_color", ItemText.color(item))
		b.disabled = is_same(item, _picked)
	if not _picked.is_empty():
		_build_item(_picked)
	_build_combine()

func _build_item(item: Dictionary) -> void:
	var inventory: RefCounted = main.inventory
	_label(ItemText.title(item), Vector2(440, 86), 24, ItemText.color(item))
	_label(ItemText.lines(item, inventory), Vector2(440, 126), 16)
	if Sockets.room_for(item, inventory.items) > 0:
		var price := Sockets.open_price(item, prices)
		_button("%s · %d" % [tr("UI_OPEN_SOCKET"), price], Rect2(440, 372, 380, 56), _open_socket).disabled = inventory.gold < price
	if (item.get("yuvalar", []) as Array).has(""):
		_label(tr("UI_SET_GEM_HINT"), Vector2(440, 434), 16, DIM)
		var shown := {}
		for i: int in inventory.bag.size():
			var gem: Dictionary = inventory.bag[i]["esya"]
			if not Sockets.is_gem(inventory.items[gem["item"]]) or shown.has(gem["item"]) or shown.size() >= 8:
				continue
			var at := Vector2(440 + shown.size() % 2 * 194, 460 + shown.size() / 2 * 52)
			shown[gem["item"]] = true
			var gift := ", ".join(ItemText.rows(Sockets.gift(inventory.items[gem["item"]], inventory.items[item["item"]]["yuva"])))
			var b := _button("%s\n%s" % [ItemText.title(gem), gift], Rect2(at, Vector2(188, 48)), _insert.bind(i))
			b.add_theme_font_size_override("font_size", 13)
			b.add_theme_color_override("font_color", ItemText.color(gem))

## Sağda: üçü bir araya gelen taşlar, altında eldeki rünlerin sezdirdiği sözler.
func _build_combine() -> void:
	var inventory: RefCounted = main.inventory
	_label(tr("UI_COMBINE"), Vector2(860, 92), 22)
	var ready := Sockets.combinable(inventory)
	if ready.is_empty():
		_label(tr("UI_COMBINE_HINT"), Vector2(860, 126), 16, DIM)
	for n in mini(ready.size(), 4):
		var data: Dictionary = inventory.items[ready[n]]
		var price := Sockets.combine_price(data, prices)
		var b := _button("3 %s → %s · %d" % [tr(ready[n] + "_NAME"), tr(String(data["ust"]) + "_NAME"), price], Rect2(860, 126 + n * 56, 388, 50), _combine.bind(ready[n]))
		b.add_theme_font_size_override("font_size", 16)
		b.disabled = inventory.gold < price
	_label(tr("UI_RUNE_WORDS"), Vector2(860, 366), 22)
	var held := {}
	for entry: Dictionary in inventory.bag:
		held[entry["esya"]["item"]] = true
	var y := 400.0
	for word: Dictionary in inventory.words:
		if y > 640.0 or not (word["runler"] as Array).any(func(id: String) -> bool: return held.has(id)):
			continue
		var names := PackedStringArray()
		for id: String in word["runler"]:
			names.append(tr(id + "_NAME").trim_suffix(" Rune"))
		var slots := PackedStringArray()
		for slot: String in word["yuvalar"]:
			slots.append(tr("UI_SLOT_" + slot.to_upper()))
		_label("%s — %s\n%s" % [tr(word["anahtar"]), " + ".join(names), ", ".join(slots)], Vector2(860, y), 15, Color(0.95, 0.78, 0.55))
		y += 48.0
	if y == 400.0:
		_label(tr("UI_RUNE_WORDS_HINT"), Vector2(860, 400), 16, DIM)

func _pick(item: Dictionary) -> void:
	_picked = item
	_rebuild()

func _open_socket() -> void:
	if Sockets.open(main.inventory, _picked, prices):
		_say(tr("UI_SOCKET_OPENED"))
		Audio.play("SFX_009", 0.8)
	_rebuild()

func _insert(i: int) -> void:
	if Sockets.insert(main.inventory, _picked, i):
		Audio.play("SFX_007", 0.8)
		var word := Sockets.word_of(_picked, main.inventory.items, main.inventory.words)
		if word.is_empty():
			_say(tr("UI_GEM_SET"))
		else:
			# Söz uyanınca eşya adını ondan alır.
			_picked["soz"] = word["anahtar"]
			_say("%s: %s" % [tr("UI_WORD_WAKES"), tr(word["anahtar"])], ItemText.COLORS["benzersiz"])
			Audio.play("SFX_008")
	_rebuild()

func _combine(id: String) -> void:
	if Sockets.combine(main.inventory, id, prices):
		_say("%s: %s" % [tr("UI_COMBINED"), tr(String(main.inventory.items[id]["ust"]) + "_NAME")])
		Audio.play("SFX_006", 1.3)
	_rebuild()

# --- Kapalı çıkın ---

func _build_gamble() -> void:
	_label(tr("UI_GAMBLE_HINT"), Vector2(32, 92), 18, DIM)
	for n in GAMBLE.size():
		var price := Trade.gamble_price(GAMBLE[n], prices, main.hero.level)
		var b := _button("%s · %d" % [tr("UI_SLOT_" + String(GAMBLE[n]).to_upper()), price], Rect2(32 + n % 3 * 400, 130 + n / 3 * 110, 380, 96), _gamble.bind(GAMBLE[n]))
		b.disabled = main.inventory.gold < price

func _gamble(slot: String) -> void:
	var item: Dictionary = Trade.gamble(main.inventory, main.loot, slot, prices, main.hero.level)
	if item.is_empty():
		_say(tr("UI_BAG_FULL"), ItemText.BAD)
	else:
		_say("%s: %s" % [tr("UI_GAMBLE_GOT"), ItemText.title(item)], ItemText.color(item))
		Audio.play("SFX_008" if item["nadirlik"] in ["benzersiz", "set"] else "SFX_012")
	_rebuild()

func _button(text: String, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	_panel.add_child(b)
	return b

func _label(text: String, at: Vector2, size_px: int, tint := Color.WHITE) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", tint)
	_panel.add_child(label)
