extends Control
## Emeği geçenler ve lisanslar: solda bölümler, sağda kayan kâğıt. Motorun ve parçalarının yazısı motorun kendisinden okunur (Engine.get_*),
## yazı tiplerininki yanlarındaki OFL dosyalarından (dışa aktarmada `include_filter` taşır).
## Uzun metin parça parça etikete bölünür ve yalnız sayfa açılınca kurulur: ekranda görünmeyen parça çizilmez.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const PAGES := ["GAME", "FONTS", "ENGINE", "PARTS", "TEXTS"]
const GAME := ["MODELS", "SOUND", "PICTURES", "LETTERING", "ENGINE"]
const FONTS := [["Grenze Gotisch", "res://assets/arayuz/GrenzeGotisch_OFL.txt"], ["Alegreya Sans", "res://assets/arayuz/AlegreyaSans_OFL.txt"]]
const SHEET := Rect2(338, 100, 918, 598)
const PART := 1800 ## Bir etiketteki en çok harf (paragraf bölünmez).

var on_close := Callable()
var page := "GAME"
var text_at := 0 ## "TEXTS"te kaçıncı lisans.
var _panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open() -> void:
	get_tree().paused = true
	page = "GAME"
	text_at = 0
	_build()
	Kit.enter(_panel, "SFX_007")

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func show_page(name_: String, at := 0) -> void:
	page = name_
	text_at = posmod(at, Engine.get_license_info().size())
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, _paint)
	Kit.label(stage, tr("UI_CREDITS"), Vector2(108, 34), 38, "Baslik")
	Kit.closer(stage, close)
	var high := Kit.tall(72.0)
	for n in PAGES.size():
		var b := Kit.button(stage, tr("UI_CREDITS_" + PAGES[n]), Rect2(30, 104 + n * (high + 10.0), 294, high), show_page.bind(PAGES[n]), "Satir", 24)
		if PAGES[n] == page:
			b.add_theme_color_override("font_color", Kit.WAX)
	var room := SHEET.grow_individual(-34, -26, -20, -24)
	if page == "TEXTS":
		room = _pager(stage, room)
	var body := List.column(List.scroll(stage, room), Vector2.ZERO, room.size.x - 18.0, 10)
	for row: Array in rows(page, text_at):
		_write(body, row[0], row[1])

## Lisanslar tek tek okunur: önceki, adı, sonraki. Dönen: yazıya kalan yer.
func _pager(stage: Control, room: Rect2) -> Rect2:
	var high := Kit.tall(56.0)
	var names := Engine.get_license_info().keys()
	for side in 2:
		var b := Kit.button(stage, ["<", ">"][side], Rect2(room.position.x + side * (room.size.x - 100.0), room.position.y - 8.0, 92, high), show_page.bind("TEXTS", text_at + side * 2 - 1), "", 28)
		b.tooltip_text = tr(["UI_CREDITS_BEFORE", "UI_CREDITS_AFTER"][side])
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.write(ci, Vector2(room.position.x + 100.0, room.position.y - 8.0 + high * 0.5 + 9.0), "%s  ·  %d / %d" % [names[text_at], text_at + 1, names.size()], room.size.x - 208.0, 27, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER, true, false))
	return room.grow_side(SIDE_TOP, -high - 6.0)

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(8, 20, 1264, 692))
	Kit.nine(ci, "kagit", SHEET)
	Kit.draw_fit(ci, "tomar", Rect2(34, 26, 64, 66))

func _write(body: VBoxContainer, head: String, text: String) -> void:
	if head != "":
		List.row(body, head, 27, "MurekkepBaslik", Kit.WAX)
	for part in parts(text):
		List.row(body, part, 19)

## Sayfanın içeriği: [başlık, metin].
func rows(what: String, at := 0) -> Array:
	var out := []
	match what:
		"GAME":
			var v := Engine.get_version_info()
			out.append(["%s  %s" % [tr("UI_GAME_NAME"), FileAccess.get_file_as_string("res://version.txt").strip_edges()], ""])
			for key: String in GAME:
				var text := tr("CREDITS_%s_TEXT" % key)
				out.append([tr("CREDITS_" + key), text % ("%d.%d.%d" % [v["major"], v["minor"], v["patch"]]) if key == "ENGINE" else text])
		"FONTS":
			for font: Array in FONTS:
				out.append([font[0], reflow(FileAccess.get_file_as_string(font[1]))])
		"ENGINE":
			out.append([tr("UI_CREDITS_ENGINE"), reflow(Engine.get_license_text())])
		"PARTS":
			var lines := PackedStringArray([tr("CREDITS_PARTS_TEXT")])
			for one: Dictionary in Engine.get_copyright_info():
				var said := PackedStringArray([one["name"]])
				for part: Dictionary in one["parts"]:
					said.append("© " + "\n© ".join(part["copyright"]))
					said.append(tr("UI_CREDITS_UNDER") % part["license"])
				lines.append("\n".join(said))
			out.append([tr("UI_CREDITS_PARTS"), "\n\n".join(lines)])
		"TEXTS":
			out.append(["", reflow(Engine.get_license_info().values()[at])])
	return out

## 80 harfte elle bölünmüş satırları paragrafa toplar: dar kâğıtta kırık satır kalmaz. Sözün kendisine dokunmaz.
static func reflow(text: String) -> String:
	var out := PackedStringArray()
	var before := ""
	for line in text.replace("\r", "").split("\n"):
		var bare := line.strip_edges()
		var goes_on := before.length() > 54 and bare.length() > 0 and not before.begins_with("---") and not _starts(bare)
		if goes_on:
			out[-1] += " " + bare
		else:
			out.append(bare)
		before = bare
	return "\n".join(out).strip_edges()

## Yeni madde mi: "1.", "(a)", "-", "*" ya da çizgi.
static func _starts(line: String) -> bool:
	return line[0] in ["-", "*", "=", "(", "•"] or line.get_slice(" ", 0).trim_suffix(".").is_valid_float() or line.get_slice(" ", 0).ends_with(")") or line.begins_with("Copyright")

## Metni paragraf aralarından böler; parçaların arasındaki boşluğu sütun verir.
static func parts(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var now := ""
	for block in text.split("\n\n", false):
		if now != "" and now.length() + block.length() > PART:
			out.append(now)
			now = ""
		now += ("\n\n" if now != "" else "") + block
	if now != "":
		out.append(now)
	return out
