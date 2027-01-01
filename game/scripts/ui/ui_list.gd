extends RefCounted
## Kayan liste ve kâğıda yazılı eşya kaydı. Telefonda satırlar parmak boyunda, metin kaydırılarak okunur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")

const NAME_LEAST := 19 ## Eşya adı tek satırda bundan küçülmez, iki satıra bölünür.
const ROOM := 6 ## Karşılaştırmada düğmelere değmeden sığan satır.

## Dikey kayan kutu. İçine konan düğmeler `pass_` ile kaydırmayı engellemez.
static func scroll(parent: Control, rect: Rect2) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.position = rect.position
	s.size = rect.size
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = 14 # Titreyen parmak dokunuşu kaydırma sayılmaz.
	parent.add_child(s)
	return s

## Elle dizilen satırlar için kayan sayfa: `tall` boyunda boş bir yaprak döner.
## Ekran yeniden kurulunca kaldığı yerden sürer (`host`: ekran, `key`: hangi liste).
static func page(parent: Control, rect: Rect2, tall: float, host: Node, key: String, leaf := Control.new()) -> Control:
	leaf.custom_minimum_size = Vector2(rect.size.x - 14.0, tall)
	leaf.mouse_filter = Control.MOUSE_FILTER_PASS
	var s := scroll(parent, rect)
	s.add_child(leaf)
	var bar := s.get_v_scroll_bar()
	bar.max_value = maxf(tall, rect.size.y)
	bar.page = rect.size.y
	bar.value = float(host.get_meta(key, 0.0))
	if tall > rect.size.y * 8.0: # Çok uzun listede tutamaç incelip yakalanmaz olmasın.
		for state: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
			var skin: StyleBox = bar.get_theme_stylebox(state).duplicate()
			skin.content_margin_top = 24.0
			skin.content_margin_bottom = 24.0
			bar.add_theme_stylebox_override(state, skin)
	bar.value_changed.connect(func(v: float) -> void: host.set_meta(key, v))
	return leaf

static func pass_(b: Button) -> Button:
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	return b

static func column(parent: Control, at: Vector2, width: float, gap: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.position = at
	box.custom_minimum_size.x = width
	box.add_theme_constant_override("separation", gap)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)
	return box

static func row(box: VBoxContainer, text: String, size: int, kind := "Murekkep", tint := Color.TRANSPARENT) -> void:
	if text == "":
		return
	var label := Kit.label(box, text, Vector2.ZERO, size, kind, tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Telefonda eşyanın kaydı: solda kayan metin, sağda alt alta düğmeler. `acts`: [[yazı, iş, kapalı mı]].
static func card(stage: Control, rect: Rect2, item: Dictionary, inventory: RefCounted, worn: Dictionary, acts: Array) -> void:
	var side := 214.0
	var y := rect.position.y
	for act: Array in acts:
		var b := Kit.button(stage, act[0], Rect2(rect.end.x - side, y, side, Kit.TAP), act[1], "", 24)
		b.disabled = act[2]
		y += Kit.TAP + 8.0
	var wide := rect.size.x - side - 14.0
	var body := column(scroll(stage, Rect2(rect.position, Vector2(wide, rect.size.y))), Vector2.ZERO, wide - 16.0, 2)
	row(body, ItemText.title(item), 27, "MurekkepBaslik", ItemText.ink(item))
	row(body, ItemText.kind_line(item, inventory), 24, "Murekkep", Color(Kit.INK, 0.7))
	row(body, ItemText.lines(item, inventory), 24)
	if not worn.is_empty():
		var rows := ItemText.compare(item, worn, inventory)
		row(body, "%s · %s" % [body.tr("UI_EQUIPPED"), ItemText.title(worn)], 24, "Murekkep", ItemText.ink(worn))
		if not rows.is_empty():
			row(body, body.tr("UI_IF_WORN"), 24, "Murekkep", Color(Kit.INK, 0.7))
		for change in rows:
			row(body, change["yazi"], 24, "Murekkep", ItemText.verdict(change["iyi"], true))
	row(body, ItemText.lore(item), 24, "Murekkep", Color(Kit.INK, 0.62))

## Eşya satırları tek katmanda: simgeler, adlar, küçük yazılar. Satır: [düğme, simge, mürekkep, ad, not, fiyat].
static func goods(ci: Control, rows: Array) -> void:
	for row: Array in rows:
		var r: Rect2 = row[0].get_rect()
		Kit.draw_fit(ci, row[1], Rect2(r.position + Vector2(10, 6), Vector2(44, r.size.y - 12)))
		if row[5] != "":
			Kit.draw_fit(ci, "altin", Rect2(r.position + Vector2(r.size.x - 40, r.size.y * 0.5 - 13), Vector2(26, 26)))
	for row: Array in rows:
		var r: Rect2 = row[0].get_rect()
		var mid := r.position + Vector2(60, r.size.y * 0.5)
		var wide := r.size.x - 74.0 - (66.0 if row[5] != "" else 0.0)
		if Kit.phone and Kit.font().get_string_size(row[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x > wide: # Uzun ad iki satır: kesilmez.
			Kit.write_lines(ci, r.position + Vector2(60, 3.0 + Kit.font().get_ascent(20)), row[3], wide, 18, 2, row[2], "", 50.0, 20)
			continue
		Kit.write(ci, mid + Vector2(0, 6 if row[4] == "" else (-5 if Kit.phone else -2)), row[3], wide, 18, row[2], HORIZONTAL_ALIGNMENT_LEFT, false, false)
	for row: Array in rows:
		var r: Rect2 = row[0].get_rect()
		if row[5] != "":
			Kit.write(ci, r.position + Vector2(r.size.x - 104, r.size.y * 0.5 + 6), row[5], 60, 18, Kit.INK, HORIZONTAL_ALIGNMENT_RIGHT, false, false)
		if row[4] != "":
			Kit.write(ci, r.position + Vector2(60, r.size.y * 0.5 + (25 if Kit.phone else 17)), row[4], r.size.x - 74.0 - (66.0 if row[5] != "" else 0.0), 14, Color(Kit.INK, 0.72), HORIZONTAL_ALIGNMENT_LEFT, false, false)

# ---------- Fare düzeni (çantanın kâğıdı)
## Uzun liste küçülür ki düğmelerin üstünde kalsın; yanında karşılaştırma yoksa bütün kâğıda yayılır.
static func describe(stage: Control, item: Dictionary, inventory: RefCounted, at: Vector2, wide: float) -> void:
	var head := ItemText.title(item)
	var room := 152.0
	var big := Kit.fit(head, wide, 26, true)
	if big < NAME_LEAST: # Yanında karşılaştırma varken çok uzun ad iki satıra bölünür, altındakiler iner.
		big = NAME_LEAST
		while big > 13 and Kit.font(true).get_multiline_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, wide, big).y > Kit.font(true).get_height(big) * 2.0 + 1.0:
			big -= 1
		var more := Kit.font(true).get_height(big) * 2.0 - 36.0
		Kit.label(stage, head, at - Vector2(0, 4), big, "MurekkepBaslik", ItemText.ink(item), wide).add_theme_constant_override("line_spacing", 0)
		at.y += more
		room -= more
	else:
		Kit.label(stage, head, at, big, "MurekkepBaslik", ItemText.ink(item))
	var kind := ItemText.kind_line(item, inventory)
	Kit.label(stage, kind, at + Vector2(0, 34), Kit.fit(kind, wide, 17), "Murekkep", Color(Kit.INK, 0.7))
	var text := ItemText.lines(item, inventory)
	var lore := ItemText.lore(item)
	var broad := minf(wide, 530.0) # Kâğıdın damgasına değmez.
	var taken := _tall(lore, broad, 16) + 3.0
	if lore != "" and _tall(text, wide, 14) + taken <= room:
		Kit.label(stage, lore, at + Vector2(0, 58), 16, "Murekkep", Color(Kit.INK, 0.62), broad)
		at.y += taken
		room -= taken
	var size := 19
	while size > 13 and _tall(text, wide, size) > room:
		size -= 1
	Kit.label(stage, text, at + Vector2(0, 58), size, "Murekkep", Color.TRANSPARENT, wide)

static func _tall(text: String, wide: float, size: int) -> float:
	return Kit.font().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide, size).y

## Üstündekiyle fark: yeşil kazanç, kırmızı kayıp.
static func versus(stage: Control, item: Dictionary, worn: Dictionary, inventory: RefCounted, at: Vector2) -> void:
	var head := "%s · %s" % [stage.tr("UI_EQUIPPED"), ItemText.title(worn)]
	var size := 19
	while size > 13 and _tall(head, 220.0, size) > 52.0: # Altındaki satıra binmesin.
		size -= 1
	Kit.label(stage, head, at, size, "Murekkep", ItemText.ink(worn), 220.0)
	var rows := ItemText.compare(item, worn, inventory)
	if rows.is_empty():
		return
	Kit.label(stage, stage.tr("UI_IF_WORN"), at + Vector2(0, 54), 17, "Murekkep", Color(Kit.INK, 0.7))
	size = 18 if rows.size() <= 5 else 15
	if rows.size() <= ROOM: # Altında düğmeler var: daha uzunu kendi kutusunda kayar.
		for n in rows.size():
			Kit.label(stage, rows[n]["yazi"], at + Vector2(0, 78 + n * (size + 5)), size, "Murekkep", ItemText.verdict(rows[n]["iyi"], true))
		return
	var body := column(scroll(stage, Rect2(at + Vector2(0, 78), Vector2(300, 130))), Vector2.ZERO, 280.0, 0)
	for one in rows:
		row(body, one["yazi"], 15, "Murekkep", ItemText.verdict(one["iyi"], true))
