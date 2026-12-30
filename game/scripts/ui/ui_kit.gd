extends RefCounted
## Arayüz derisi: tek atlas, tema, ortak parçalar ve açılış hareketi. Kullanımı: docs/gdd/10_arayuz.md "Deri".
## Atlas parçaları tools/arayuz/ ile üretilir; adları data/arayuz.json'dadır.

const ATLAS: Texture2D = preload("res://assets/arayuz/atlas.webp")
const FRAMES: Texture2D = preload("res://assets/arayuz/cerceve.webp") ## Uzayan çerçeveler (kenarlı parçalar).
const THEME: Theme = preload("res://assets/arayuz/tema.tres")
const STAGE := Vector2(1280, 720) ## Ekranlar bu ölçüde kurulur, geniş ekranda ortalanır.
const GOLD := Color("f2c878")
const CREAM := Color("eadfc4")
const FADED := Color(0.86, 0.8, 0.68, 0.62)
const INK := Color("2b1a12")
const WAX := Color("8e1f1c")
const MARKS := {"MAP_009": "yer_yol", "MAP_001": "yer_mezar", "MAP_007": "yer_zindan", "MAP_008": "yer_arena", "": "yer_koy"} ## Bölge -> haritadaki çizimi.

static var _slices := {}
static var _margins := {}
static var _framed := {} ## Çerçeve dokusunda olanlar.
static var _textures := {}
static var _own := {} ## Yalnız bir sınıfın atlasında olan parça -> sınıf (assets/arayuz/kahraman_<sınıf>.webp).
static var _sheets := {}
static var phone := false ## Dokunmatik düzen mi? (touch_controls.gd yazar) Telefonda ekran 720 birimi ~360 css pikseline sığdırır: 24 birim = 12 css px.
static var trace: Variant = null ## Sınama: dizi verilirse çizilen her yazı buraya da not edilir (tests/ekran_oyun.gd).
static var hero := "CHR_001" ## Sahnedeki kahraman: "portre" ve "yuruyen_n" onunkidir (hud.gd yazar).

static func _load() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/arayuz.json"))
	for name: String in data["dilim"]:
		var r: Array = data["dilim"][name]
		_slices[name] = Rect2(r[0], r[1], r[2], r[3])
	_margins = data["pay"]
	for name: String in data["cerceve"]:
		_framed[name] = true
	for id: String in data.get("kahraman", {}):
		for name: String in data["kahraman"][id]:
			var r: Array = data["kahraman"][id][name]
			_slices[name] = Rect2(r[0], r[1], r[2], r[3])
			_own[name] = id

## Parçanın dokusu; sınıf atlası ilk istenince yüklenir.
static func sheet(name: String) -> Texture2D:
	if _own.has(name) and has(name):
		var id: String = _own[name]
		if not _sheets.has(id):
			_sheets[id] = load("res://assets/arayuz/kahraman_%s.webp" % id)
		return _sheets[id]
	return FRAMES if _framed.has(name) else ATLAS

## Kahramanın kendi resmi: `who` verilmezse sahnedekinin. Resmi olmayan sınıfta Kurye'ninki.
static func figure(name: String, who := "") -> String:
	var own := "portre_" + (who if who != "" else hero) if name == "portre" else name.replace("yuruyen_", "yuruyen_%s_" % (who if who != "" else hero))
	return own if has(own) else name

static func has(name: String) -> bool:
	if _slices.is_empty():
		_load()
	return _slices.has(name) and (not _own.has(name) or _here(_own[name]))

## Sınıfın atlası elde mi? Ortak sandıkta başka kahramanın silahı durabilir; paketi inmemişse yuva simgesi çizilir.
static func _here(id: String) -> bool:
	return _sheets.has(id) or ResourceLoader.exists("res://assets/arayuz/kahraman_%s.webp" % id)

static func slice(name: String) -> Rect2:
	return _slices[name] if has(name) else _slices["beyaz"]

static func tex(name: String) -> AtlasTexture:
	if not _textures.has(name):
		var t := AtlasTexture.new()
		t.atlas = sheet(name)
		t.region = slice(name)
		_textures[name] = t
	return _textures[name]

## Eşyanın simgesi; çizilmemişse yuvasınınki.
static func item_icon(id: String, slot: String) -> String:
	if has(id):
		return id
	return "yuva_" + slot if has("yuva_" + slot) else "koli"

static func skill_icon(id: String) -> String:
	return id if has(id) else "yetenek"

static func font(title := false) -> Font:
	return THEME.get_font("font", "Baslik") if title else THEME.default_font

## Telefonda okunan en küçük yazı (12 css px) ve parmakla basılan en alçak düğme (44 css px).
const READ := 24
const TAP := 88.0

static func px(n: int) -> int:
	return maxi(n, READ) if phone else n

static func tall(n: float) -> float:
	return maxf(n, TAP) if phone else n

## Yazı kutuya sığmıyorsa küçülür: farede 13'e, telefonda 20'ye kadar.
static func fit(text: String, width: float, size: int, title := false) -> int:
	var least := 20 if phone else 13
	while width > 0.0 and size > least and font(title).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		size -= 1
	return size

# ---------- Çizim (aynı türdekileri art arda çağır: hepsi tek çizim olur)
static func draw(ci: CanvasItem, name: String, rect: Rect2, tint := Color.WHITE) -> void:
	if hero != "CHR_001" and (name == "portre" or name.begins_with("yuruyen_")):
		name = figure(name)
	elif hero != "CHR_001" and name == "saldiri" and has("saldiri_" + hero): # Düğmede kendi asası.
		name = "saldiri_" + hero
	var from := slice(name)
	ci.draw_texture_rect_region(sheet(name), rect, from, tint)

## Oranını bozmadan kutuya ortalar.
static func draw_fit(ci: CanvasItem, name: String, box: Rect2, tint := Color.WHITE) -> void:
	var from := slice(name).size
	var size := from * minf(box.size.x / from.x, box.size.y / from.y)
	draw(ci, name, Rect2(box.position + (box.size - size) * 0.5, size), tint)

static func draw_turned(ci: CanvasItem, name: String, center: Vector2, size: Vector2, angle: float, tint := Color.WHITE) -> void:
	ci.draw_set_transform(center, angle)
	draw(ci, name, Rect2(size * -0.5, size), tint)
	ci.draw_set_transform(Vector2.ZERO)

## Kenarı bozulmadan uzayan çerçeve.
static func nine(ci: CanvasItem, name: String, rect: Rect2, tint := Color.WHITE) -> void:
	var from := slice(name)
	var m: Array = _margins.get(name, [0, 0, 0, 0])
	var from_sheet := sheet(name)
	RenderingServer.canvas_item_add_nine_patch(ci.get_canvas_item(), rect, from, from_sheet.get_rid(), Vector2(m[0], m[1]), Vector2(m[2], m[3]),
		RenderingServer.NINE_PATCH_TILE_FIT, RenderingServer.NINE_PATCH_TILE_FIT, true, tint)

static func write(ci: CanvasItem, at: Vector2, text: String, width: float, size: int, tint := CREAM, align := HORIZONTAL_ALIGNMENT_CENTER, title := false, shadow := true) -> void:
	var f := font(title)
	size = fit(text, width, px(size), title)
	if shadow:
		ci.draw_string(f, at + Vector2(1, 2), text, align, width, size, Color(0.02, 0.01, 0.03, tint.a * 0.85))
	ci.draw_string(f, at, text, align, width, size, tint)
	if trace != null:
		trace.append({"ci": ci, "at": at, "yazi": text, "en": width, "boy": size, "hiza": align, "baslik": title, "a": tint.a, "satir": 1})

## Çok satırlı yazı; `lines` satırdan uzunsa küçülür.
static func write_lines(ci: CanvasItem, at: Vector2, text: String, width: float, size: int, lines: int, tint := INK, shown := "") -> void:
	size = px(size)
	while lines > 0 and size > (20 if phone else 13) and rows(text, width, size) > lines:
		size -= 1
	ci.draw_multiline_string(font(), at, shown if shown != "" else text, HORIZONTAL_ALIGNMENT_LEFT, width, size, lines, tint)
	if trace != null:
		trace.append({"ci": ci, "at": at, "yazi": text, "en": width, "boy": size, "hiza": HORIZONTAL_ALIGNMENT_LEFT, "baslik": false, "a": tint.a, "satir": lines})

static func rows(text: String, width: float, size: int) -> int:
	return roundi(font().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y / font().get_height(size))

# ---------- Ekran kurma
## Karartma + ortalanmış 1280x720 sahne. `host._panel` olarak saklanacak kök döner; parçalar `stage(kök)` içine konur.
static func screen(host: Control, dim := 0.66) -> ColorRect:
	var root := ColorRect.new()
	root.color = Color(0.02, 0.015, 0.045, dim)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(root)
	var inner := Control.new()
	inner.name = "Sahne"
	inner.set_anchors_preset(Control.PRESET_CENTER)
	inner.offset_left = STAGE.x * -0.5
	inner.offset_top = STAGE.y * -0.5
	inner.offset_right = STAGE.x * 0.5
	inner.offset_bottom = STAGE.y * 0.5
	inner.pivot_offset = STAGE * 0.5
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(inner)
	return root

static func stage(root: Control) -> Control:
	return root.get_node("Sahne")

## Açılış: ekran sessizce belirir ve yerine oturur.
static func enter(root: Control, sound := "SFX_012") -> void:
	var inner := stage(root)
	var home := inner.position
	root.modulate.a = 0.0
	inner.scale = Vector2.ONE * 0.965
	inner.position = home + Vector2(0, 16)
	var move := root.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	move.tween_property(root, "modulate:a", 1.0, 0.14)
	move.tween_property(inner, "scale", Vector2.ONE, 0.2)
	move.tween_property(inner, "position", home, 0.2)
	root.get_node("/root/Audio").play(sound, randf_range(0.8, 0.9))

## Kapanış: dokunuşu hemen bırakır, solarken kendini siler.
static func leave(root: Control) -> void:
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var move := root.create_tween().set_parallel()
	move.tween_property(root, "modulate:a", 0.0, 0.11)
	move.tween_property(stage(root), "position:y", stage(root).position.y + 12.0, 0.11)
	move.chain().tween_callback(root.queue_free)
	root.get_node("/root/Audio").play("SFX_012", randf_range(0.62, 0.7))

## Kendi çizdiği katman: `paint(katman)` atlasla çizer. Bir ekranın bütün süsü tek katmanda toplanmalı.
static func layer(parent: Control, paint: Callable) -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(paint.bind(c))
	parent.add_child(c)
	return c

## kind: "" deri, "Satir" kâğıt, "Muhur" mum mühür, "Duz" görünmez. icon: atlas parçası.
static func button(parent: Node, text: String, rect: Rect2, action: Callable, kind := "", size := 22, icon := "") -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.theme_type_variation = kind
	if icon != "":
		b.icon = tex(icon)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", int(rect.size.y * 0.72))
	parent.add_child(b)
	letter(b, size)
	b.pressed.connect(func() -> void:
		b.get_node("/root/Audio").play("SFX_012", randf_range(0.95, 1.08))
		action.call())
	return b

## Düğmenin yazısı: telefonda okunacak kadar büyük, uzunsa kutuya sığacak kadar küçük.
static func letter(b: Button, size: int) -> void:
	size = px(size)
	var skin := b.get_theme_stylebox("normal")
	var room := b.size.x - skin.get_margin(SIDE_LEFT) - skin.get_margin(SIDE_RIGHT) - (b.size.y * 0.72 + 8.0 if b.icon else 0.0)
	for line in b.text.split("\n"):
		size = mini(size, fit(line, room, size))
	b.add_theme_font_size_override("font_size", size)

## Sağ üstteki kapat mührü: iki çapraz sandık çivisi.
static func closer(parent: Control, action: Callable, at := Vector2(1196, 8)) -> Button:
	var b := button(parent, "", Rect2(at, Vector2(76, 76)), action, "Muhur")
	b.tooltip_text = parent.tr("UI_CLOSE")
	b.set_meta("kapat", true)
	layer(b, func(ci: CanvasItem) -> void: draw_fit(ci, "kapat", Rect2(18, 16, 40, 40)))
	return b

## kind: "" açık yazı, "Baslik", "Murekkep" (kâğıt üstü), "MurekkepBaslik", "Soluk".
static func label(parent: Node, text: String, at: Vector2, size := 0, kind := "", tint := Color.TRANSPARENT, width := 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.position = at
	l.theme_type_variation = kind
	if size > 0:
		l.add_theme_font_size_override("font_size", px(size))
	if tint.a > 0.0:
		l.add_theme_color_override("font_color", tint)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = width
	parent.add_child(l)
	if width > 0.0:
		l.size = Vector2(width, 0)
	return l
