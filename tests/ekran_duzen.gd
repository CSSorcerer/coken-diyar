extends "res://tools/vitrin_arayuz.gd"
## Ekranların düzen sınaması: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/ekran_duzen.gd -- <hepsi|ekran,ekran> <dokun|fare> [1560x720,960x720] [yazi=0..2] [renk=1] [olcu] [kol|klavye] (KAHRAMAN=CHR_005 olur)
## Her ekranı her en-boyda açar: düğme ve yazı ekranın içinde mi, birbirine biniyor mu, telefonda basılacak ve okunacak kadar büyük mü, yazı kesiliyor mu, ham kimlik ya da Türkçe kalmış mı?
## yazi: yazı boyu ayarı, renk: renk körlüğü kipi, olcu: her ekranın ortalama yazı boyunu yazar (ayarın farkı ölçülsün).

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const MORE := ["canta_uzun", "satici_dolu", "harita_11", "harita_15", "harita_19", "harita_19_tabela", "bakim3", "bakim", "bakim2", "acilis3", "kapanis3", "gecit3", "konakgorev3", "soz3", "mektup3", "acilis4", "gecit4", "konakgorev4", "soz4", "memur4", "satici4", "defter4", "zorluk", "zorluk1", "zorluk3", "gecit_z", "kahraman_z", "karakter_z", "bekle", "bekle2", "emek_metin", "emek_parca", "emek_yazi", "baslik2"]
const WAITS := 26 ## Açılış hareketi bitsin (kare).
const HUD := ["hud", "bolge", "seviye", "soz", "soz3", "soz4", "memur4", "harita", "harita2", "boss"]

var sizes: Array[Vector2i] = []
var size_at := 0
var fails := {}
var looked := 0
var touching := false
var sums := {} ## Ekran -> [boy x harf, harf].
var raw := RegEx.create_from_string("\\b(UI|ITM|SKL|MAP|QST|NPC|CHR|ENM|BOS|SET|AFX|WPN|TRP|LETTER|ACT|END|SFX)_[A-Z0-9_]+\\b|%[ds]")

func _note(text: String) -> void:
	fails[text] = fails.get(text, 0) + 1

func _visible(c: Control) -> bool:
	return c.is_visible_in_tree() and not c.is_queued_for_deletion() and c.modulate.a > 0.05

## Kaydırma kutusunun dışında kalan kısım sayılmaz.
func _clip(c: Node, r: Rect2) -> Rect2:
	var up := c.get_parent()
	while up is Control:
		if up is ScrollContainer or up.clip_contents:
			r = r.intersection(up.get_global_rect())
			if not r.has_area():
				return Rect2()
		up = up.get_parent()
	return r

func _root() -> Node:
	var found: Node = null
	for screen in main.get_node("Ui").get_children():
		if screen.get("_panel") != null and screen.name != "Son":
			found = screen.get("_panel")
	if main.get_node("Ui/Son").visible:
		found = main.get_node("Ui/Son")
	if root.has_node("Packs/Yol"):
		found = root.get_node("Packs/Yol")
	return found

## Ekrandaki bütün yazılar: [yazı, kutu, boy, sahibi].
func _texts(top: Node, traced: Array) -> Array:
	var out := []
	for l: Label in top.find_children("*", "Label", true, false):
		if not _visible(l) or l.text.strip_edges() == "":
			continue
		var px := l.get_theme_font_size("font_size")
		var f := l.get_theme_font("font")
		var need := f.get_multiline_string_size(l.text, l.horizontal_alignment, l.size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0, px)
		var x := 0.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT else (l.size.x - need.x) * (0.5 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
		var tall := l.get_line_count() * l.get_line_height()
		var r := l.get_global_transform() * Rect2(x, (l.size.y - tall) * (0.5 if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER else 0.0), need.x, tall)
		out.append([l.text, _clip(l, r), px, l])
	for row: Dictionary in traced:
		var ci: CanvasItem = row["ci"]
		if not is_instance_valid(ci) or not ci.is_visible_in_tree() or row["a"] < 0.1 or not (top == ci or top.is_ancestor_of(ci)):
			continue
		var f := Kit.font(row["baslik"])
		var need := f.get_multiline_string_size(row["yazi"], HORIZONTAL_ALIGNMENT_LEFT, row["en"] if row["satir"] != 1 else -1.0, row["boy"])
		if top == main.town.screen.get("_panel") and row["a"] < 0.6: # Parası yetmeyen satır da okunur (T39).
			_note("yazı soluk: \"%s\" (%.2f)" % [row["yazi"].left(40), row["a"]])
		if row["en"] > 0.0 and row["satir"] == 1 and need.x > row["en"] + 1.0:
			_note("yazı kesiliyor: \"%s\" (%d > %d)" % [row["yazi"], need.x, row["en"]])
		if row.get("tam", row["yazi"]) != row["yazi"]:
			_note("yazı kısaltılmış: \"%s\"" % row["tam"])
		if row["satir"] > 1 and Kit.rows(row["yazi"], row["en"], row["boy"]) > row["satir"]:
			_note("satır kesiliyor: \"%s\"" % row["yazi"])
		var x := 0.0
		if row["en"] > 0.0 and row["hiza"] != HORIZONTAL_ALIGNMENT_LEFT:
			x = (float(row["en"]) - need.x) * (0.5 if row["hiza"] == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
		var r: Rect2 = ci.get_global_transform() * Rect2(row["at"] + Vector2(x, -f.get_ascent(row["boy"])), need)
		out.append([row["yazi"], _clip(ci, r), row["boy"], ci])
	return out.filter(func(t: Array) -> bool: return (t[1] as Rect2).has_area())

func _look(what: String, traced: Array) -> void:
	var view := root.get_visible_rect().grow(1.0)
	var top := _root()
	var where: Node = top if top else main.get_node("Ui")
	var buttons: Array = []
	for b: Button in where.find_children("*", "Button", true, false):
		var r := _clip(b, b.get_global_rect())
		if not _visible(b) or not r.has_area():
			continue
		if b.get_parent() is VScrollBar:
			continue
		buttons.append([b, r, b.text if b.text != "" else String(b.tooltip_text)])
		looked += 1
		if not view.encloses(r):
			_note("düğme ekran dışında: \"%s\" %s" % [b.text, r])
		var full := b.get_global_rect()
		var small := 40.0 if touching else 24.0 # 5 mm... hücreler ve yuvalar ayrıca bakılır.
		var item: bool = b.get_parent().get_script() == load("res://game/scripts/ui/item_board.gd")
		if touching and not item:
			small = 74.0
		if minf(full.size.x, full.size.y) < small - 0.5:
			_note("düğme küçük: \"%s\" %s" % [b.text, full.size])
		if b.text != "":
			var skin := b.get_theme_stylebox("normal")
			var px := b.get_theme_font_size("font_size")
			var room := b.size.x - skin.get_minimum_size().x - (b.size.y * 0.72 + 4.0 if b.icon else 0.0)
			for line in b.text.split("\n"):
				if b.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room + 1.0:
					_note("düğmenin yazısı sığmıyor: \"%s\"" % line)
			_letters(b.text, px)
	for row: Array in buttons: # Üstünü başka bir şey örtmesin: imleç ortasına konunca o düğme bulunmalı.
		var e := InputEventMouseMotion.new()
		e.device = InputEvent.DEVICE_ID_EMULATION
		e.position = root.get_final_transform() * (row[1] as Rect2).get_center()
		root.push_input(e)
		var hit := root.gui_get_hovered_control()
		if not row[0].disabled and hit != row[0]:
			_note("düğmeye basılamıyor: \"%s\" %s, üstünde %s" % [row[2], row[1], hit])
	for i in buttons.size():
		for j in range(i + 1, buttons.size()):
			if buttons[i][0].is_ancestor_of(buttons[j][0]) or not top and false:
				continue
			var both: Rect2 = (buttons[i][1] as Rect2).intersection(buttons[j][1])
			if minf(both.size.x, both.size.y) > 4.0:
				_note("düğmeler üst üste: \"%s\" ve \"%s\" %s" % [buttons[i][2], buttons[j][2], both])
	var texts := _texts(where, traced)
	for t: Array in texts:
		looked += 1
		if not view.encloses((t[1] as Rect2).grow(-2.0)):
			_note("yazı ekran dışında: \"%s\" %s" % [t[0], t[1]])
		_letters(t[0], t[2], not t[3] is Label)
		var sum: Array = sums.get_or_add(what, [0.0, 0.0])
		sum[0] += float(t[2]) * String(t[0]).length()
		sum[1] += String(t[0]).length()
	for i in texts.size():
		for j in range(i + 1, texts.size()):
			if texts[i][0] == texts[j][0]:
				continue
			var both: Rect2 = (texts[i][1] as Rect2).grow(-2.0).intersection((texts[j][1] as Rect2).grow(-2.0))
			if minf(both.size.x, both.size.y) > 3.0:
				_note("yazılar üst üste: \"%s\" ve \"%s\" %s" % [texts[i][0].left(40), texts[j][0].left(40), both.size])
		for row: Array in buttons:
			var b: Button = row[0]
			var own: Node = texts[i][3]
			if b == own or b.is_ancestor_of(own) or b.text == "" and what != "x" and _dull(b):
				continue
			var both: Rect2 = (texts[i][1] as Rect2).grow(-3.0).intersection((row[1] as Rect2).grow(-3.0))
			if minf(both.size.x, both.size.y) > 3.0:
				_note("yazı düğmenin altında: \"%s\" / \"%s\" %s" % [texts[i][0].left(40), row[2], both.size])
	if what.begins_with("harita"): # Yan yana iki ad arasında belirgin boşluk kalsın.
		for i in texts.size():
			for j in range(i + 1, texts.size()):
				var both: Rect2 = (texts[i][1] as Rect2).grow_individual(6, -4, 0, -4).intersection((texts[j][1] as Rect2).grow_individual(0, -4, 6, -4))
				var said: Label = main.get_node("Emanetler").caption # Ekranın altındaki söz haritanın adlarına değmez.
				if texts[j][3] == said and texts[i][3].get("seen") != null or texts[i][3] == said and texts[j][3].get("seen") != null:
					if (texts[i][1] as Rect2).intersects(texts[j][1]):
						_note("söz haritadaki ada değiyor: \"%s\" ve \"%s\"" % [texts[i][0], texts[j][0]])
				if texts[i][0] != texts[j][0] and texts[i][3] == texts[j][3] and texts[i][3].get("seen") != null and both.has_area():
					_note("adlar birbirine değiyor: \"%s\" ve \"%s\"" % [texts[i][0], texts[j][0]])
	_look_help(traced, texts, buttons)
	if top == null and touching: # Parmağın altındaki düğmeler: yazı ve köşe düğmesi onların altında kalmasın.
		var touch: Control = main.touch
		var pads := [[touch.button_center(), touch.BUTTON_RADIUS], [touch.button_center() + touch.DASH_OFFSET, touch.DASH_RADIUS]]
		for at: Vector2 in touch.SKILL_OFFSETS:
			pads.append([touch.button_center() + at, touch.SKILL_RADIUS])
		for k in 2:
			pads.append([touch.potion_center(k), touch.POTION_RADIUS])
		for pad: Array in pads:
			for row: Array in texts + buttons.map(func(b: Array) -> Array: return [b[2], b[1], 0, b[0]]):
				if row[3] == touch:
					continue
				var r: Rect2 = row[1]
				var near: Vector2 = (pad[0] as Vector2).clamp(r.position, r.end)
				if near.distance_to(pad[0]) < float(pad[1]) - 4.0:
					_note("dokunma düğmesinin altında: \"%s\" %s" % [row[0].left(40), r])

## Kolun ya da klavyenin yardım satırı: pencerenin kenarına, ekranın yazısına ve düğmesine değmez.
func _look_help(traced: Array, texts: Array, buttons: Array) -> void:
	var odak: Control = get_first_node_in_group("odak")
	for row: Dictionary in traced:
		if row["ci"] != odak:
			continue
		looked += 1
		var f := Kit.font()
		var r := Rect2(row["at"] - Vector2(0, f.get_ascent(row["boy"])), f.get_string_size(row["yazi"], HORIZONTAL_ALIGNMENT_LEFT, -1, row["boy"]))
		if not root.get_visible_rect().grow(-8.0).encloses(r):
			_note("yardım satırı kenara değiyor: %s" % r)
		for other: Array in texts + buttons.map(func(b: Array) -> Array: return [b[2], b[1]]):
			var both: Rect2 = r.intersection(other[1])
			if minf(both.size.x, both.size.y) > 1.0:
				_note("yardım satırı başka şeyin üstünde: \"%s\" %s" % [String(other[0]).left(40), both])

## Bütün işi görünmez düğme olan ve üstüne yazısı ayrı katmanda çizilenler.
func _dull(b: Button) -> bool:
	return b.theme_type_variation == "Duz" or b.theme_type_variation == "Satir"

func _letters(text: String, px: int, drawn := false) -> void:
	if px < ((20 if drawn else 24) if touching else 13): # Elle çizilen uzun ad kutuya sığana dek küçülür.
		_note("yazı küçük (%d): \"%s\"" % [px, text.left(50)])
	if raw.search(text):
		_note("ham kimlik: \"%s\"" % text.left(60))
	for c in "ğşıİĞŞçÇöÖüÜ":
		if text.contains(c):
			_note("Türkçe harf: \"%s\"" % text.left(60))
			break

func _open(what: String) -> void:
	if what.begins_with("bekle"):
		main.town.screen.open("sandik") if false else null
		var packs: Node = root.get_node("Packs")
		var screen: Node = packs.WaitScreen.new()
		screen.name = "Yol"
		if what == "bekle2":
			screen.face = "CHR_003"
		packs.add_child(screen)
		screen.set_process(false)
		screen.setup(packs, 3, func() -> void: pass)
		packs.lost = what == "bekle2"
		screen._say()
		return
	super(what)
	if what.begins_with("harita"):
		for screen in main.get_node("Ui").get_children():
			if screen.get("_level_left") != null: # Geçici duyuru haritanın üstüne düşmesin.
				screen._level_left = 0.0
				screen._place_left = 0.0
			if what.ends_with("_tabela") and screen.has_method("hush"):
				screen.visible = false
				main.player.position = Vector3(8.0, 0, 1.6) # "Please wait." okunurken harita açık (T40).
			elif screen.has_method("hush"): # Yanından geçilen kişinin sözü kendi kâğıdındadır, haritanın adlarıyla ölçülmez.
				screen.visible = false

func _close(what: String) -> void:
	if root.has_node("Packs/Yol"):
		root.get_node("Packs/Yol").close()
		return
	super(what)
	for k in 3:
		if paused:
			main.menu.back()
	main.menu._title = false
	if main.get_node("Ui/Son").visible:
		main.get_node("Ui/Son").visible = false
		main.get_node("Ui/Son")._root.queue_free()
		paused = false

## `ad=sayı` biçimli ek seçenek; yoksa 0.
func _option(name_: String) -> float:
	for a in args:
		if a.begins_with(name_ + "="):
			return float(a.get_slice("=", 1))
	return 0.0

func _process(_delta: float) -> bool:
	if main == null:
		args = OS.get_cmdline_user_args()
		seed(5)
		touching = args.has("dokun")
		for a in args:
			if a.contains("x7") or a.contains("x9"):
				for s in a.split(","):
					sizes.append(Vector2i(int(s.get_slice("x", 0)), int(s.get_slice("x", 1))))
		if sizes.is_empty():
			sizes = [Vector2i(1280, 720), Vector2i(1560, 720), Vector2i(1600, 720), Vector2i(960, 720)]
		var settings: GDScript = load("res://game/scripts/core/settings.gd")
		settings.as_phone = touching
		settings.values["yazi"] = _option("yazi")
		settings.values["renk_yardimi"] = _option("renk") > 0.0
		settings.apply()
		TranslationServer.set_locale(settings.LANGUAGE)
		list = ALL + MORE if args[0] == "hepsi" else Array(args[0].split(","))
		list = list.filter(func(w: String) -> bool: return not (touching and w in ["tus", "ipucu", "kol"]))
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		root.size = sizes[0]
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		if args.has("olcu"): # Ganimetin kendi zarı var, seed(5) onu bağlamaz: iki ölçüm aynı tezgâha baksın.
			main.loot.rng.seed = 5
			main.town.screen.stock = (load("res://game/scripts/items/trade.gd") as GDScript).restock(main.loot, JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"], main.hero.level)
		current_scene = main
		return false
	n += 1
	main.touch.visible = touching
	(load("res://game/scripts/ui/item_tip.gd") as GDScript).enabled = not touching
	if n == 3:
		_fill()
	if n < 12:
		main.road._cues.clear()
		return false
	var rest := WAITS + (90 if at >= 0 and ((list[at] as String).begins_with("soz") or list[at] == "memur4") else 0)
	if n - wait == rest - 1: # Bütün yazılar aynı karede bir daha çizilsin: hepsi `trace`e düşer.
		Kit.trace = []
		for c: Node in root.find_children("*", "Control", true, false):
			(c as Control).queue_redraw()
	if at < 0 or n - wait >= rest:
		if at >= 0:
			var before := fails.duplicate()
			_look(list[at], Kit.trace)
			for text: String in fails:
				if not before.has(text):
					print("  - %s %s: %s" % [sizes[size_at], list[at], text])
			_close(list[at])
		at += 1
		wait = n
		if at >= list.size():
			size_at += 1
			at = 0
			if size_at >= sizes.size():
				for what: String in sums if args.has("olcu") else {}:
					print("OLCU %s %.2f" % [what, sums[what][0] / sums[what][1]])
				print("SONUC: %d kusur, %d parçaya bakıldı" % [fails.size(), looked])
				quit(1 if fails.size() > 0 else 0)
				return true
			root.size = sizes[size_at]
		_open(list[at])
		if args.has("kol") or args.has("klavye"): # Her ekran çerçeve ve yardım satırıyla.
			(load("res://game/scripts/ui/pad.gd") as GDScript).active = args.has("kol")
			get_first_node_in_group("odak").keys.on = args.has("klavye")
	return false
