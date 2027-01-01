extends Control
## Kayıtlar ve bildirim: kaydı dosyaya verme, dosyadan alma, kenarda saklanan dosyalar, hata bildirimi (report_screen.gd).
## Dosyanın kendisine core/save_transfer.gd bakar. Yükleme sırası: denetle, içindekini göster, onay al, eskisini sakla, yerine yaz, sahneyi yeniden kur.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const Transfer := preload("res://game/scripts/core/save_transfer.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const REPORT := "res://game/scripts/ui/report_screen.gd"
const LEFT := Rect2(28, 88, 560, 604)
const RIGHT := Rect2(604, 88, 648, 604)
const NAMED := 4 ## Kenardaki dosyanın satırında en çok bu kadar ad.
const DIM := Color(Kit.INK, 0.72)

static var _loaded := false ## Kayıt değişti, sahne yeniden kuruluyor.
static var _heard: JavaScriptObject ## Sayfanın geri çağrısı bellekte tutulmalı.

var on_close := Callable()
var on_lost := Callable() ## Kayıt değişince: oyun menüden yeniden açılır (menu.gd).
var _panel: Control
var _stage: Control
var _offer := {} ## Onay bekleyen kayıt: save_transfer.gd `check` sonucu.
var _note := "" ## Son işin sonucu (UI_CARE_...).
var _kept: Array = []
var _asking := false ## Dosya penceresi açık.
var _dialog: FileDialog
var _report: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _loaded: # Yüklenen kayıtla yeni sahne: artık yazılabilir. Kahramansızsa ilk açılıştaki gibi beklenir.
		_loaded = false
		Save.hold = _mine().is_empty()

func open() -> void:
	get_tree().call_group("kayit", "save_game") # Dosyaya son hâl çıksın; `hold` iken yazmaz.
	get_tree().paused = true
	_offer = {}
	_note = ""
	_asking = false
	_look_aside()
	_build()
	Kit.enter(_panel)

## Onay sorulurken yalnız sorudan vazgeçer.
func close() -> void:
	if not _offer.is_empty():
		_offer = {}
		_rebuild()
		return
	_leave()
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func _leave() -> void:
	if _dialog:
		_dialog.queue_free()
		_dialog = null
	Kit.leave(_panel)
	_panel = null

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _say(key: String) -> void:
	_note = key
	if _panel:
		_rebuild()

func _mine() -> Array:
	return Roster.open(Save.PATH)["kahramanlar"]

func _look_aside() -> void:
	_kept = Roster.kept(Save.PATH)
	for one: Dictionary in _kept:
		var seen := Transfer.check(FileAccess.get_file_as_string(one["dosya"]))
		one["ozet"] = seen.get("ozet", [])
		one["acilir"] = seen["hata"] == ""

# --- Görünüş ---

func _build() -> void:
	_panel = Kit.screen(self, 0.8)
	_stage = Kit.stage(_panel)
	Kit.layer(_stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(8, 72, 1264, 640))
		Kit.nine(ci, "kagit", LEFT)
		Kit.nine(ci, "kagit", RIGHT)
		Kit.draw_fit(ci, "tomar", Rect2(30, 14, 54, 54)))
	Kit.label(_stage, tr("UI_CARE" if _offer.is_empty() else "UI_CARE_ASK"), Vector2(96, 18), 38, "Baslik")
	Kit.closer(_stage, close)
	if _offer.is_empty():
		_build_left()
		_build_kept()
	else:
		_build_ask()

func _build_left() -> void:
	var x := LEFT.position.x + 26.0
	var wide := LEFT.size.x - 52.0
	var high := Kit.tall(66.0)
	var y := LEFT.position.y + 22.0
	for row: Array in [["UI_CARE_EXPORT", _export], ["UI_CARE_IMPORT", _ask_file], ["UI_CARE_REPORT", _open_report]]:
		var b := Kit.button(_stage, tr(row[0]), Rect2(x, y, wide, high), row[1], "", 26)
		b.disabled = row[0] == "UI_CARE_EXPORT" and _mine().is_empty() or row[0] == "UI_CARE_REPORT" and not ResourceLoader.exists(REPORT)
		Kit.label(_stage, tr(row[0] + "_NOTE"), Vector2(x + 8, y + high + 4), 18, "Murekkep", DIM, wide - 16.0)
		y += high + (62.0 if Kit.phone else 66.0)
	if _note != "":
		Kit.label(_stage, tr(_note), Vector2(x + 8, y + 8), 21, "Murekkep", Kit.WAX if _note.begins_with("UI_CARE_ERR_") else Kit.INK, wide - 16.0)

## Kenardaki dosyalar: neden, tarih, içindekiler; altında iki düğme.
func _build_kept() -> void:
	Kit.label(_stage, tr("UI_CARE_KEPT"), RIGHT.position + Vector2(28, 16), 30, "MurekkepBaslik", Kit.WAX)
	if _kept.is_empty():
		Kit.label(_stage, tr("UI_CARE_KEPT_NONE"), RIGHT.position + Vector2(28, 76), 21, "Murekkep", DIM, RIGHT.size.x - 56.0)
		return
	var high := 168.0 if Kit.phone else 128.0
	var wide := RIGHT.size.x - 44.0
	var leaf := List.page(_stage, Rect2(RIGHT.position + Vector2(22, 70), Vector2(wide, RIGHT.size.y - 88.0)), high * _kept.size(), self, "kenar")
	for n in _kept.size():
		var one: Dictionary = _kept[n]
		var y := n * high + (76.0 if Kit.phone else 60.0)
		List.pass_(Kit.button(leaf, tr("UI_CARE_EXPORT"), Rect2(6, y, 280, Kit.tall(56.0)), _export_kept.bind(one), "Satir", 21))
		if one["acilir"]:
			List.pass_(Kit.button(leaf, tr("UI_CARE_RESTORE"), Rect2(294, y, 280, Kit.tall(56.0)), _look_in_file.bind(one["dosya"]), "Satir", 21))
	Kit.layer(leaf, func(ci: Control) -> void:
		for n in _kept.size():
			var one: Dictionary = _kept[n]
			var y := n * high
			if n > 0:
				Kit.draw(ci, "murekkep_%d" % (n % 4), Rect2(6, y - 1, wide - 30, 6), Color(Kit.INK, 0.28))
			Kit.write(ci, Vector2(10, y + 32), "%s · %s" % [tr("UI_CARE_WHY_" + String(one["neden"]).to_upper()), _date(one["zaman"])], wide - 40, 21, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			Kit.write(ci, Vector2(10, y + (62 if Kit.phone else 54)), _names(one), wide - 40, 17, DIM, HORIZONTAL_ALIGNMENT_LEFT, false, false))

func _names(one: Dictionary) -> String:
	if not one["acilir"]:
		return tr("UI_CARE_UNREADABLE")
	if one["ozet"].is_empty():
		return tr("UI_CARE_NO_HERO")
	var names: Array = (one["ozet"] as Array).map(func(h: Dictionary) -> String: return "%s %d" % [h["ad"], h["seviye"]])
	return ", ".join(names if names.size() <= NAMED else names.slice(0, NAMED - 1) + [tr("UI_CARE_MORE") % (names.size() - NAMED + 1)])

static func _date(unix: int) -> String:
	return Time.get_datetime_string_from_unix_time(unix + int(Time.get_time_zone_from_system()["bias"]) * 60, true).left(16)

## Solda dosyadakiler, sağda yerlerinden olacaklar.
func _build_ask() -> void:
	var now: Dictionary = Roster.open(Save.PATH)
	var sides := [[LEFT, "UI_CARE_INSIDE", _offer["ozet"], (_offer["veri"]["sandik"] as Array).size()], [RIGHT, "UI_CARE_NOW", Transfer.summary(now), (now["sandik"] as Array).size()]]
	for side: Array in sides:
		var box: Rect2 = side[0]
		Kit.label(_stage, tr(side[1]), box.position + Vector2(28, 14), 28, "MurekkepBaslik", Kit.WAX)
		Kit.layer(_stage, func(ci: Control) -> void:
			var heroes: Array = side[2]
			for n in heroes.size():
				var at := box.position + Vector2(28, 58 + n * 43)
				var face := Kit.figure("portre", heroes[n]["sinif"])
				Kit.draw_fit(ci, face if face != "portre" else "karakter", Rect2(at, Vector2(38, 40)))
			for n in heroes.size():
				var at := box.position + Vector2(78, 88 + n * 43)
				Kit.write(ci, at, heroes[n]["ad"], 200, 22, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
				Kit.write(ci, at + Vector2(206, 0), "%s · %s %d" % [tr(String(heroes[n]["sinif"]) + "_NAME"), tr("UI_LEVEL"), heroes[n]["seviye"]], box.size.x - 312.0, 18, DIM, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			if heroes.is_empty():
				Kit.write(ci, box.position + Vector2(30, 88), tr("UI_CARE_NO_HERO"), box.size.x - 60, 22, DIM, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			Kit.write(ci, box.position + Vector2(30, 88 + maxi(heroes.size(), 1) * 43), tr("UI_CARE_STASH") % side[3], box.size.x - 60, 18, DIM, HORIZONTAL_ALIGNMENT_LEFT, false, false))
	var y := LEFT.end.y - 14.0 - Kit.tall(80.0)
	Kit.button(_stage, tr("UI_CARE_CANCEL"), Rect2(LEFT.position.x + 26, y, LEFT.size.x - 52, Kit.tall(80.0)), close, "", 26)
	Kit.button(_stage, tr("UI_CARE_REPLACE"), Rect2(RIGHT.position.x + 26, y, RIGHT.size.x - 52, Kit.tall(80.0)), _accept, "", 26)
	Kit.label(_stage, tr("UI_CARE_ASK_NOTE"), Vector2(500, 22) if Kit.phone else Vector2(520, 26), 19, "", Color(Kit.CREAM, 0.9), 660.0)

# --- Dosyaya verme ---

func _export() -> void:
	_give(Transfer.export_text().to_utf8_buffer(), Transfer.file_name())

func _export_kept(one: Dictionary) -> void:
	_give(FileAccess.get_file_as_bytes(one["dosya"]), "coken-diyar-save-%s-%s.json" % [_date(one["zaman"]).left(10), one["neden"]])

func _give(bytes: PackedByteArray, title: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes, title, "application/json")
		_say("UI_CARE_SENT")
		return
	_ask_path(true, title, func(path: String) -> void: _write_file(path, bytes))

func _write_file(path: String, bytes: PackedByteArray) -> void:
	# Oyunun kendi kayıt klasörü seçilirse açık kaydın üstüne yazılmasın.
	var own := path.get_base_dir().simplify_path().to_lower() == OS.get_user_data_dir().simplify_path().to_lower()
	var file: FileAccess = null if own else FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_say("UI_CARE_ERR_FILE")
		return
	file.store_buffer(bytes)
	file.close()
	_say("UI_CARE_SAVED" if FileAccess.get_file_as_bytes(path) == bytes else "UI_CARE_ERR_FILE")

# --- Dosyadan alma ---

func _ask_file() -> void:
	if OS.has_feature("web"):
		_ask_page()
	else:
		_ask_path(false, "", _look_in_file)

## Dosyayı sayfa seçtirir: tarayıcı, seçme penceresini yalnız sayfadaki gerçek bir dokunuşla açar (kabuk.html: diyarDosya).
func _ask_page() -> void:
	var window: JavaScriptObject = JavaScriptBridge.get_interface("window")
	if not window.diyarDosya:
		_say("UI_CARE_ERR_READ")
		return
	_heard = JavaScriptBridge.create_callback(func(args: Array) -> void: _page_said.call_deferred(str(args[0]), str(args[1])))
	window.diyarDosya(tr("UI_CARE_IMPORT"), tr("UI_CARE_CHOOSE"), tr("UI_CARE_CANCEL"), Transfer.CAP, _heard)

func _page_said(what: String, text: String) -> void:
	match what:
		"tamam": _look_in(text)
		"buyuk": _say("UI_CARE_ERR_BIG")
		"okunmadi": _say("UI_CARE_ERR_READ")

func _look_in_file(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_say("UI_CARE_ERR_READ")
	elif file.get_length() > Transfer.CAP:
		_say("UI_CARE_ERR_BIG")
	else:
		_look_in(file.get_buffer(file.get_length()).get_string_from_utf8())

func _look_in(text: String) -> void:
	if _panel == null: # Pencere açıkken ekran kapandı.
		return
	var seen := Transfer.check(text)
	_offer = seen if seen["hata"] == "" else {}
	_say(seen["hata"])

## Sahnedeki kahraman (numarası yüklenenle aynı olabilir) bundan sonra yazmaz; kilidi yeni sahnenin ekranı açar.
func _accept() -> void:
	var was := Save.hold
	Save.hold = true
	var bad := Transfer.replace(_offer["veri"])
	_offer = {}
	if bad != "":
		Save.hold = was
		_look_aside()
		_say(bad)
		return
	_loaded = true
	_leave()
	get_tree().paused = false
	on_lost.call()

# --- Dosya penceresi (bilgisayar) ---

func _ask_path(saving: bool, title: String, done: Callable) -> void:
	if _asking:
		return
	var folder := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	var kinds := PackedStringArray(["*.json;JSON", "*;*"])
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		var mode := DisplayServer.FILE_DIALOG_MODE_SAVE_FILE if saving else DisplayServer.FILE_DIALOG_MODE_OPEN_FILE
		_asking = true
		if DisplayServer.file_dialog_show(tr("UI_CARE_EXPORT" if saving else "UI_CARE_IMPORT"), folder, title, false, mode, kinds, func(ok: bool, paths: PackedStringArray, _kind: int) -> void:
			_asking = false
			if ok and not paths.is_empty() and _panel:
				done.call_deferred(paths[0])) == OK:
			return
		_asking = false
	if _dialog:
		_dialog.queue_free()
	_dialog = FileDialog.new()
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if saving else FileDialog.FILE_MODE_OPEN_FILE
	_dialog.filters = kinds
	_dialog.current_dir = folder
	_dialog.current_file = title
	_dialog.file_selected.connect(done)
	add_child(_dialog)
	_dialog.popup_centered_ratio(0.8)

# --- Hata bildirimi ---

func _open_report() -> void:
	if _report == null:
		_report = (load(REPORT) as GDScript).new()
		get_parent().add_child(_report)
	_leave()
	get_tree().paused = false
	_report.on_close = open
	_report.open()
