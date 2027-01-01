extends Control
## Hüsnü'nün tezgâhı: yuva açma, taş ve rün takma, üç taşı birleştirme; ikinci sayfada kapalı çıkın (kumar). Açıkken oyun durur.

const Sockets := preload("res://game/scripts/items/sockets.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const GAMBLE := ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "yuzuk", "muska"]
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const LazyLeaf := preload("res://game/scripts/ui/lazy_leaf.gd")
const DIM := Color(Kit.INK, 0.72)
const LEFT := Rect2(28, 104, 412, 576) ## Üç kâğıt: üstünde çalışılabilen eşya, seçilen eşya, birleştirme ve sözler.
const MIDDLE := Rect2(440, 104, 420, 576)
const RIGHT := Rect2(860, 104, 392, 576)

var main: Node
var prices := {}
var _panel: Control
var _stage: Control
var _page := "yuva" ## yuva | kumar
var _picked := {} ## Seçilen eşya (örneğin kendisi).
var _goods_on := {} ## Yaprak -> üstündeki eşya satırları: hepsi tek katmanda çizilir.
var _said := "" ## Son işin sonucu.
var _said_tint := Kit.GOLD

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	get_tree().paused = true
	_picked = {}
	for list: String in ["esya", "tas", "ucluk", "soz"]:
		set_meta(list, 0.0)
	_say("")
	_build()
	Kit.enter(_panel)

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func _say(text: String, tint := Kit.GOLD) -> void:
	_said = text
	_said_tint = tint

func _show(page: String) -> void:
	_page = page
	_say("")
	_rebuild()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

## Hüsnü'nün tahta tezgâhı: üstünde kâğıtlar, köşede örsü ve terazisi.
func _build() -> void:
	_panel = Kit.screen(self)
	_stage = Kit.stage(_panel)
	_goods_on.clear()
	Kit.layer(_stage, _paint)
	_label(str(main.inventory.gold), Vector2(88, 34), 32, Kit.GOLD, "Baslik")
	_button(tr("UI_BENCH"), Rect2(210, 24 - (Kit.tall(72) - 72) * 0.8, 250, Kit.tall(72)), _show.bind("yuva"), "").disabled = _page == "yuva"
	_button(tr("UI_GAMBLE"), Rect2(470, 24 - (Kit.tall(72) - 72) * 0.8, 250, Kit.tall(72)), _show.bind("kumar"), "").disabled = _page == "kumar"
	_label(_said, Vector2(738, 32), 20, _said_tint, "", 440.0)
	Kit.closer(_stage, close)
	if _page == "yuva":
		_build_bench()
	else:
		_build_gamble()

func _paint(ci: Control) -> void:
	Kit.nine(ci, "tahta", Rect2(4, 8, 1272, 704))
	for sheet: Rect2 in [LEFT, MIDDLE, RIGHT] if _page == "yuva" else [Rect2(28, 104, 1224, 576)]:
		Kit.nine(ci, "kagit", sheet)
	Kit.draw_fit(ci, "altin", Rect2(36, 30, 48, 48))
	if _page != "yuva":
		Kit.draw_turned(ci, "damga_kare", Vector2(1150, 150), Vector2(150, 58), -0.12, Color(Kit.WAX, 0.5))
	elif _picked.is_empty():
		Kit.draw_fit(ci, "guc", Rect2(550, 270, 200, 200), Color(Kit.INK, 0.2))
	else:
		var icon := Kit.item_icon(_picked["item"], main.inventory.items[_picked["item"]]["yuva"])
		Kit.nine(ci, "yuva", Rect2(464, 126, 76, 92))
		Kit.draw_fit(ci, icon, Rect2(471, 133, 62, 78))

# --- Yuva, taş, birleştirme ---

## Yuvası olan ya da açılabilen her eşya: önce kuşanılanlar.
func _workable() -> Array:
	var all: Array = main.inventory.equipped.values() + main.inventory.bag.map(func(e: Dictionary) -> Dictionary: return e["esya"])
	return all.filter(func(item: Dictionary) -> bool:
		return item["tanimli"] and (item.has("yuvalar") or Sockets.room_for(item, main.inventory.items) > 0))

func _build_bench() -> void:
	var items := _workable()
	Kit.bound(Kit.label(_stage, tr("UI_BENCH_HINT"), LEFT.position + Vector2(28, 22), 17, "Murekkep", DIM), LEFT.end.x - 24.0)
	if items.is_empty():
		_label(tr("UI_BENCH_EMPTY"), LEFT.position + Vector2(28, 60), 20, Kit.INK, "Murekkep", 350.0)
	var high := Kit.tall(60.0) + 2.0
	var leaf := LazyLeaf.new()
	List.page(_stage, Rect2(LEFT.position.x + 14, LEFT.position.y + 50, 386, 510), high * items.size() + 4.0, self, "esya", leaf)
	leaf.start(items.size(), high, func(n: int) -> Array:
		var item: Dictionary = items[n]
		var holes: Array = item.get("yuvalar", [])
		var b := _row(leaf, Rect2(4, 3 + n * high, 366, high - 2.0), _pick.bind(item))
		if is_same(item, _picked):
			Kit.layer(b, func(ci: Control) -> void: Kit.nine(ci, "odak", Rect2(-3, -3, b.size.x + 6, b.size.y + 6)))
		_goods(b, item, ItemText.title(item), "◆".repeat(holes.size() - holes.count("")) + "◇".repeat(holes.count("")))
		return [b])
	if not _picked.is_empty():
		_build_item(_picked)
	_build_combine()

func _row(leaf: Control, rect: Rect2, action: Callable) -> Button:
	return List.pass_(Kit.button(leaf, "", rect, action, "Satir", 21))

## Kâğıt şerit üstünde eşya: simge, ad (nadirlik mürekkebi), altta küçük satır. Çizimi yaprağın tek katmanındadır.
func _goods(b: Button, item: Dictionary, title: String, note: String, extra := "") -> void:
	var leaf := b.get_parent()
	if not _goods_on.has(leaf):
		_goods_on[leaf] = []
		var ink := Kit.layer(leaf, _paint_goods.bind(leaf))
		ink.z_index = 1 # Sonradan eklenen satırların da üstünde.
		if leaf is LazyLeaf:
			leaf.turned.connect(ink.queue_redraw)
	_goods_on[leaf].append([b, Kit.item_icon(item["item"], main.inventory.items[item["item"]]["yuva"]), ItemText.ink(item), title, " · ".join(PackedStringArray([ItemText.rank_word(item), note]).slice(0 if ItemText.rank_word(item) != "" else 1)).trim_suffix(" · "), extra])

func _paint_goods(ci: Control, leaf: Node) -> void:
	_goods_on[leaf] = (_goods_on.get(leaf, []) as Array).filter(func(row: Array) -> bool: return is_instance_valid(row[0]) and not row[0].is_queued_for_deletion()) # Kayıp giden satırlar.
	List.goods(ci, _goods_on[leaf])

func _build_item(item: Dictionary) -> void:
	var inventory: RefCounted = main.inventory
	_label(ItemText.title(item), Vector2(552, 126), 24, ItemText.ink(item), "MurekkepBaslik", 284.0)
	var body := List.column(List.scroll(_stage, Rect2(466, 224, 374, 152)), Vector2.ZERO, 356.0, 0)
	List.row(body, ItemText.lines(item, inventory), 16)
	var y := 382.0
	if Sockets.room_for(item, inventory.items) > 0 and Sockets.sealed(inventory, item):
		_label(tr("UI_WORD_SEALED"), Vector2(466, y), 17, DIM, "Murekkep", 370.0)
		y += 62.0 if Kit.phone else 50.0
	elif Sockets.room_for(item, inventory.items) > 0:
		var price := Sockets.open_price(item, prices)
		_button("%s · %d" % [tr("UI_OPEN_SOCKET"), price], Rect2(462, y, 376, Kit.tall(60)), _open_socket, "").disabled = inventory.gold < price
		y += Kit.tall(60) + 4.0
	if (item.get("yuvalar", []) as Array).has(""):
		_label(tr("UI_SET_GEM_HINT"), Vector2(466, y), 17, DIM)
		y += 34.0 if Kit.phone else 26.0
		var shown := Sockets.loose(inventory)
		var across := 1 if Kit.phone else 2
		var high := Kit.tall(60.0) + 2.0
		var leaf := List.page(_stage, Rect2(452, y, 396, 666.0 - y), high * ceilf(shown.size() / float(across)) + 2.0, self, "tas")
		for n in shown.size():
			var gem: Dictionary = inventory.bag[shown[n]]["esya"]
			# Sayı başta: dar satır kısalırsa adın sonu gider, değeri okunur.
			var gift := ", ".join(Array(ItemText.rows(Sockets.gift(inventory.items[gem["item"]], inventory.items[item["item"]]["yuva"]))).map(func(row: String) -> String: return "%s %s" % [row.get_slice(" ", row.get_slice_count(" ") - 1), row.left(row.rfind(" "))]))
			var b := _row(leaf, Rect2(2 + n % across * 191, n / across * high, 380.0 / across - 2.0, high - 2.0), _insert.bind(shown[n]))
			var early: bool = inventory.locks_out(item, gem["item"]) # Takılan taş çıkmaz: eşyayı giyilmez yapacaksa takılmaz.
			b.disabled = Sockets.Lock.on(gem) or early
			_goods(b, gem, ItemText.title(gem), tr("UI_LOCKED") if Sockets.Lock.on(gem) else "%s %d" % [tr("UI_NEEDS_LEVEL"), inventory.gem_level(gem["item"])] if early else gift)

## Sağda: üçü bir araya gelen taşlar, altında eldeki rünlerin sezdirdiği sözler.
func _build_combine() -> void:
	var inventory: RefCounted = main.inventory
	var x := RIGHT.position.x + 28
	_label(tr("UI_COMBINE"), Vector2(x, 122), 26, Color("4a140e"), "MurekkepBaslik")
	var ready := Sockets.combinable(inventory)
	if ready.is_empty():
		_label(tr("UI_COMBINE_HINT"), Vector2(x, 160), 17, DIM, "Murekkep", 336.0)
	var high := Kit.tall(60.0) + 2.0
	var leaf := List.page(_stage, Rect2(RIGHT.position.x + 14, 158, 370, 190), high * ready.size() + 2.0, self, "ucluk")
	for n in ready.size():
		var data: Dictionary = inventory.items[ready[n]]
		var price := Sockets.combine_price(data, prices)
		var b := _row(leaf, Rect2(4, n * high, 350, high - 2.0), _combine.bind(ready[n]))
		_goods(b, {"item": data["ust"], "nadirlik": "run" if data["yuva"] == "run" else "tas"}, tr(String(data["ust"]) + "_NAME"), "3 × " + tr(ready[n] + "_NAME"), str(price))
		b.disabled = inventory.gold < price
	_label(tr("UI_RUNE_WORDS"), Vector2(x, 356), 26, Color("4a140e"), "MurekkepBaslik")
	var held := {}
	for entry: Dictionary in inventory.bag:
		held[entry["esya"]["item"]] = true
	var words := List.column(List.scroll(_stage, Rect2(x, 394, 344, 272)), Vector2.ZERO, 326.0, 0)
	for word: Dictionary in inventory.words:
		if not (word["runler"] as Array).any(func(id: String) -> bool: return held.has(id)):
			continue
		var names := PackedStringArray()
		for id: String in word["runler"]:
			names.append(tr(id + "_NAME").trim_suffix(" Rune"))
		var slots := PackedStringArray()
		for slot: String in word["yuvalar"]:
			slots.append(tr("UI_SLOT_" + slot.to_upper()))
		List.row(words, "%s — %s" % [tr(word["anahtar"]), " + ".join(names)], 17, "Murekkep", ItemText.stain("benzersiz"))
		List.row(words, ", ".join(slots), 15, "Murekkep", DIM)
	if words.get_child_count() == 0:
		_label(tr("UI_RUNE_WORDS_HINT"), Vector2(x, 394), 17, DIM, "Murekkep", 336.0)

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
			_say("%s: %s" % [tr("UI_WORD_WAKES"), tr(word["anahtar"])], ItemText.tone("benzersiz"))
			Audio.play("SFX_008")
	_rebuild()

func _combine(id: String) -> void:
	if Sockets.combine(main.inventory, id, prices):
		_say("%s: %s" % [tr("UI_COMBINED"), tr(String(main.inventory.items[id]["ust"]) + "_NAME")])
		Audio.play("SFX_006", 1.3)
	_rebuild()

# --- Kapalı çıkın ---

func _build_gamble() -> void:
	_label(tr("UI_GAMBLE_HINT"), Vector2(60, 128), 20, DIM)
	for n in GAMBLE.size():
		var slot: String = GAMBLE[n]
		var price := Trade.gamble_price(slot, prices, main.hero.level)
		var b := _button("", Rect2(56 + n % 3 * 392, 176 + n / 3 * 162, 380, 152), _gamble.bind(slot))
		b.disabled = main.inventory.gold < price
		var fade := 0.5 if b.disabled else 1.0
		# Bağlı çıkın: içindeki yalnız gölgesiyle bellidir.
		Kit.layer(b, func(ci: Control) -> void:
			Kit.draw_fit(ci, "koli", Rect2(22, 22, 108, 108), Color(fade, fade, fade))
			Kit.draw_fit(ci, "yuva_" + slot, Rect2(150, 26, 56, 60), Color(Kit.INK, 0.6 * fade))
			Kit.draw_fit(ci, "altin", Rect2(148, 96, 34, 34), Color(fade, fade, fade))
			Kit.write(ci, Vector2(216, 66), tr("UI_SLOT_" + slot.to_upper()), 150, 24, Color(Kit.INK, fade), HORIZONTAL_ALIGNMENT_LEFT, true, false)
			Kit.write(ci, Vector2(190, 121), str(price), 150, 22, Color(Kit.INK if fade == 1.0 else Kit.WAX, 1), HORIZONTAL_ALIGNMENT_LEFT, false, false))

func _gamble(slot: String) -> void:
	var item: Dictionary = Trade.gamble(main.inventory, main.loot, slot, prices, main.hero.level)
	if not item.is_empty():
		_say("%s: %s" % [tr("UI_GAMBLE_GOT"), ItemText.title(item)], ItemText.color(item))
		Audio.play("SFX_008" if item["nadirlik"] in ["benzersiz", "set"] else "SFX_012")
	_rebuild()

func _button(text: String, rect: Rect2, action: Callable, kind := "Satir") -> Button:
	return Kit.button(_stage, text, rect, action, kind, 21)

func _label(text: String, at: Vector2, size_px: int, tint := Kit.INK, kind := "Murekkep", width := 0.0) -> void:
	Kit.label(_stage, text, at, size_px, kind, tint, width)
