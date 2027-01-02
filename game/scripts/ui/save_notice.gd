extends Control
## Kayıtla ilgili uyarılar (0.23): yazılamayan kayıt, kenara alınan dosya, kaydı tutmayan tarayıcı. Oyunu durdurmaz; kendi düğmesi dışında dokunuşu geçirir.
## Durum `static`tir: sahne yeniden kurulunca yarım kalan uyarı sürer. Her ekranın üstünde kendi katmanında durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const PATH := "user://save.json"
const LAYER := 80 ## Yol bekleme ekranının (60) üstü, açılışın (100) altı.
const EVERY := 0.5 ## Bakma aralığı (sn).
const LONG := 25.0 ## Yazılamadı uyarısı bu kadar açık durur, sonra köşede küçük damga kalır.
const AGAIN := 90.0 ## Düzelip yeniden bozulan kayıt bu süre içinde yalnız küçük damgayı açar.
const SAVED := 4.0
const RETRY := 20.0 ## Tarayıcı deposuna inmeyen kayıt bu aralıkla yeniden yazılır (sn).

static var _queue: Array[String] = [] ## Oyuncunun kapatacağı yazılar.
static var _read := false ## Açılışta kenara alınanlar söylendi mi: sonrakiler yazarken bulunanlardır.
static var _web := false
static var late := "" ## Web: kayıt belleğe yazıldı ama tarayıcı depoya indiremedi (kabuk.html `diyarDepo`): hatanın adı.
static var _fault := ""
static var _small := false
static var _warned := false ## Çıkış bir kez tutuldu, büyük uyarı hâlâ açık.
static var _left := 0.0 ## Büyük uyarının kalan süresi.
static var _good := 0.0 ## "Yeniden kaydedildi" yazısının kalan süresi.
static var _told := -INF ## Büyük uyarının son açıldığı an (sn).

var _wait := 0.0
var _again := RETRY
var _shown := ""
var _box: Control

## main.gd bir kez çağırır.
static func start(main: Node) -> void:
	var above := CanvasLayer.new()
	above.name = "KayitUyari"
	above.layer = LAYER
	var own: Control = (load("res://game/scripts/ui/save_notice.gd") as GDScript).new()
	above.add_child(own)
	main.add_child(above)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ask_browser(OS.has_feature("web"), OS.is_userfs_persistent())
	look()

func _exit_tree() -> void:
	get_tree().auto_accept_quit = true

## Pencere kapatılırken önce main.gd kaydeder (üst düğüm önce duyar); yazılamadıysa ilk kapatış tutulur.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().auto_accept_quit = not hold_quit() and not _loot_left()

## Yerde değerli eşya kaldıysa sorar; "bırak" denince oyun kapanır.
func _loot_left() -> bool:
	var ask := get_tree().current_scene.get_node_or_null("Ui/Geride") if get_tree().current_scene else null
	return ask != null and ask.hold_quit(get_tree().quit)

## Yazılamayan kayıt varken ilk çıkışı tutar ve uyarıyı büyütür; uyarı açıkken ikincisi geçer.
static func hold_quit() -> bool:
	if trouble() == "" or _warned:
		return false
	_fault = trouble()
	_enlarge()
	_warned = true
	return true

static func ask_browser(web: bool, lasting: bool) -> void:
	if web and not lasting and not _web:
		_web = true
		_queue.append("UI_SAVE_BROWSER")

static func _enlarge() -> void:
	_small = false
	_left = LONG
	_told = Time.get_ticks_msec() / 1000.0

## Durumu günceller; ne gösterileceğini `wanted` söyler.
static func look(path := PATH) -> void:
	if not Roster.aside.is_empty():
		_queue.append(_aside_text(path))
		Roster.aside.clear()
	_read = true
	if trouble() == _fault:
		return
	if trouble() == "":
		_good = SAVED
		_warned = false
	elif _fault == "" and Time.get_ticks_msec() / 1000.0 - _told < AGAIN:
		_small = true
	else:
		_enlarge()
	_fault = trouble()

## Son kaydın derdi: dosyaya yazılamadı (roster.gd `fault`) ya da "depo": yazıldı ama tarayıcı saklayamadı.
static func trouble() -> String:
	return Roster.fault if Roster.fault != "" else ("depo" if late != "" else "")

static func _aside_text(path: String) -> String:
	match Roster.aside[0]["neden"]:
		"partial": return "UI_SAVE_PARTIAL UI_SAVE_KEPT"
		"other": return "UI_SAVE_OTHER UI_SAVE_KEPT"
	if _read:
		return "UI_SAVE_SPARE UI_SAVE_KEPT"
	var fresh := (Roster.open(path)["kahramanlar"] as Array).is_empty()
	return "%s %s UI_SAVE_KEPT" % ["UI_SAVE_NEWER" if Roster.aside[0]["neden"] == "newer" else "UI_SAVE_BROKEN", "UI_SAVE_FRESH" if fresh else "UI_SAVE_BACKUP"]

## Şu an görünecek yazının anahtarları; "" hiçbiri, "UI_SAVE_BADGE" küçük damga.
static func wanted() -> String:
	if _fault != "" and not _small:
		return str({"kenar": "UI_SAVE_HELD", "depo": "UI_SAVE_STORE"}.get(_fault, "UI_SAVE_FAILED")) + (" UI_SAVE_QUIT" if _warned else "")
	if not _queue.is_empty():
		return _queue[0]
	if _fault != "":
		return "UI_SAVE_BADGE"
	return "UI_SAVE_AGAIN" if _good > 0.0 else ""

## Kapatma mührü: hata sürüyorsa küçülür, haberse biter.
static func dismiss() -> void:
	if _fault != "" and not _small:
		_small = true
		_warned = false
	else:
		_queue.pop_front()

static func pass_time(delta: float) -> void:
	_good = maxf(_good - delta, 0.0)
	if _fault != "" and not _small:
		_left -= delta
		if _left <= 0.0:
			dismiss()

func _process(delta: float) -> void:
	pass_time(delta)
	_wait -= delta
	if _wait <= 0.0:
		_wait = EVERY
		if OS.has_feature("web"):
			late = str(JavaScriptBridge.eval("window.diyarDepo ? window.diyarDepo() : ''", true))
		look()
	_again = _again - delta if late != "" else RETRY
	if _again <= 0.0:
		_again = RETRY
		get_tree().call_group("kayit", "save_game")
		var nudge := FileAccess.open("user://depo.tmp", FileAccess.WRITE) # Kayıt tutuluyorsa (Save.hold) da motor depoyu yeniden eşitlesin.
		if nudge:
			nudge.store_8(1)
			nudge.close()
	var now := wanted() + ("+" if Kit.phone else "")
	if now != _shown:
		_shown = now
		_build(wanted())
	if _box and wanted() == "UI_SAVE_BADGE": # Yavaş nefes: gözden kaçmaz, oyunu da bölmez.
		_box.modulate.a = 0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.003)

func _build(keys: String) -> void:
	if _box:
		_box.queue_free()
		_box = null
	if keys == "":
		return
	var brief := keys == "UI_SAVE_AGAIN"
	var words := " ".join(Array(keys.split(" ")).map(func(key: String) -> String: return tr(key)))
	_box = Control.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	add_child(_box)
	if keys == "UI_SAVE_BADGE":
		var high := Kit.tall(52.0)
		_place(Vector2(230, high), 262.0)
		Kit.button(_box, words, Rect2(Vector2.ZERO, _box.size), _enlarge, "", 22, "kapat").self_modulate = Color(2.0, 0.8, 0.7) # Kızıl deri: ötekilerden ayrılır.
		return
	var size_px := Kit.px(20)
	var edge := Kit.tall(76.0)
	var wide := 330.0 if brief else (820.0 if Kit.phone else 700.0)
	var room := wide - (108.0 if brief else 124.0 + edge)
	var tall := Kit.font().get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, room, size_px).y
	var high := maxf(tall + 44.0, 72.0 if brief else edge + 24.0)
	_place(Vector2(wide, high), wide * -0.5)
	Kit.layer(_box, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(Vector2.ZERO, ci.size).grow(10))
		Kit.nine(ci, "kagit", Rect2(Vector2.ZERO, ci.size))
		Kit.draw_turned(ci, "damga", Vector2(52, ci.size.y * 0.5), Vector2(56, 56), -0.2, Color(Kit.WAX, 0.85)))
	Kit.label(_box, words, Vector2(92, (high - tall) * 0.5), 20, "Murekkep", Color.TRANSPARENT, room)
	if not brief:
		Kit.closer(_box, dismiss, Vector2(wide - edge - 14.0, (high - edge) * 0.5) + Vector2.ONE * (edge - 76.0) * 0.5)

func _place(box: Vector2, left: float) -> void:
	_box.offset_left = left
	_box.offset_right = left + box.x
	_box.offset_top = 16.0
	_box.offset_bottom = 16.0 + box.y
