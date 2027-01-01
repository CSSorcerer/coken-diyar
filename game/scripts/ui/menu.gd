extends Control
## Ana menü ve duraklatma. Açılışta arkada gece köyü yaşar (menu_scene.gd); ayarlar açılan bir mektuptur.

const Settings := preload("res://game/scripts/core/settings.gd")
const KeysScreen := preload("res://game/scripts/ui/keys_screen.gd")
const ReadingScreen := preload("res://game/scripts/ui/reading_screen.gd")
const HeroSelect := preload("res://game/scripts/ui/hero_select.gd")
const CareScreen := preload("res://game/scripts/ui/care_screen.gd")
const CreditsScreen := preload("res://game/scripts/ui/credits_screen.gd")
const DifficultyScreen := preload("res://game/scripts/ui/difficulty_screen.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const MenuScene := preload("res://game/scripts/ui/menu_scene.gd")
static var LETTER: Rect2: ## Telefonda bütün boy: satırlar parmak yüksekliğinde.
	get: return Rect2(680, 8, 572, 706) if Kit.phone else Rect2(700, 96, 548, 604)

static var skip := false ## Oyun bir kez açıldıysa (ölüm, yeni kahraman) menü çıkmaz.

var open_button: Button
var _panel: Control
var _title := false ## Açılış menüsü mü, duraklatma mı.
var _letter := false ## Ayar mektubu açık mı.
var _row := 0
var _keys := KeysScreen.new()
var _reading := ReadingScreen.new()
var _heroes := HeroSelect.new()
var _care := CareScreen.new() ## Kaydı dosyaya verme, dosyadan alma, hata bildirimi.
var _credits := CreditsScreen.new()
var _scene := MenuScene.new()
var tiers := DifficultyScreen.new() ## Zorluk seçimi; geçit haritası da bunu açar.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = Kit.button(self, "", Rect2(24, 192, 72, 72), open.bind(false), "Duz")
	get_parent().add_child.call_deferred(_keys)
	get_parent().add_child.call_deferred(_reading)
	get_parent().add_child.call_deferred(_heroes)
	get_parent().add_child.call_deferred(_care)
	get_parent().add_child.call_deferred(_credits)
	_heroes.tiers = tiers
	tiers.name = "Zorluk"
	get_parent().add_child.call_deferred(tiers)
	add_child(_scene)
	if not skip and DisplayServer.get_name() != "headless":
		open(true)
	skip = true

## Android geri tuşu: menüyü açar, kapatır; açılış menüsünde oyundan çıkar.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if _panel and _title:
		_quit()
	else:
		back()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_ESCAPE:
		back()
	elif event.keycode == KEY_F11:
		Settings.change("tam_ekran", not Settings.values["tam_ekran"])

## Açık ekranı kapatır; hiçbiri açık değilse menüyü açar.
func back() -> void:
	var road := Packs.get_node_or_null("Yol") # Bekleme ekranı: dönüşü varsa geri döner.
	if road:
		if road._turn.visible and Packs.state != Packs.STALE:
			road.close()
		return
	if _panel:
		if _letter:
			_toggle_letter()
		elif not _title:
			close()
		return
	for screen in get_parent().get_children():
		if screen.get("_panel") != null:
			if screen.has_method("close") or screen.has_method("toggle"): # Son ekranı kapanmaz, okunur.
				screen.call("close" if screen.has_method("close") else "toggle")
			return
	open(false)

func on_title() -> bool:
	return _panel != null and _title and not _letter

func _quit() -> void:
	get_tree().call_group("kayit", "save_game")
	if preload("res://game/scripts/ui/save_notice.gd").hold_quit(): # Yazılamadıysa ilk basış uyarır.
		return
	var left := get_parent().get_node_or_null("Geride")
	if left and left.hold_quit(get_tree().quit): # Yerde değerli eşya kaldı: soru menünün yerine açıldı.
		get_tree().call_group("kisi_adi", "show")
		return
	get_tree().quit()

func open(title: bool) -> void:
	if _panel or get_tree().paused:
		return
	_title = title
	_letter = false
	get_tree().paused = true
	get_tree().call_group("kisi_adi", "hide") # Sahnedeki ad başlığın arkasından okunmasın.
	_build()
	Kit.enter(_panel)
	if title:
		_scene.start(get_tree().root)

func close() -> void:
	Settings.fill_screen()
	_scene.stop()
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kisi_adi", "show")

func _rebuild() -> void:
	_panel.queue_free()
	_build()

func _toggle_letter() -> void:
	_letter = not _letter
	_rebuild()
	get_node("/root/Audio").play("SFX_012", 0.8)

func _build() -> void:
	_panel = Kit.screen(self, 0.0 if _title else 0.62)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, _paint)
	var art := TextureRect.new()
	art.texture = load("res://assets/arayuz/baslik_en.webp")
	art.position = Vector2(24, 4) if _title else Vector2(40, 14)
	art.scale = Vector2.ONE * (0.86 if _title else 0.62)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(art)
	var saved := not (Save.Roster.open(Save.PATH)["kahramanlar"] as Array).is_empty() # Yeni kurulan kahraman ilk kayıttan önce de sayılır.
	var y := 322.0 if _title else 262.0
	if _title:
		Kit.label(stage, tr("UI_TAGLINE"), Vector2(92, y - 6), 21, "", Kit.CREAM)
		y += 38.0
	var quits := OS.has_feature("pc") and not Settings.as_phone
	var pitch := 74.0 if quits else Kit.tall(74.0)
	Save.hold = _title and not saved # Kahraman seçilmeden kayıt açılmasın.
	var rows := [[tr("UI_CONTINUE" if saved or not _title else "UI_PLAY"), close if saved or not _title else _open_heroes, "kapi"]]
	if saved:
		rows.append([tr("UI_HEROES"), _open_heroes, "karakter"])
	rows.append([tr("UI_SETTINGS"), _toggle_letter, "gorev"])
	if quits:
		rows.append([tr("UI_QUIT"), _quit, "kapat"])
	for n in rows.size():
		var high := maxf(86.0, pitch) if n == 0 else pitch
		Kit.button(stage, rows[n][0], Rect2(88, y, 380, high), rows[n][1], "", 30 if n == 0 else 23, rows[n][2])
		y += high + 10.0
	Kit.label(stage, "v" + FileAccess.get_file_as_string("res://version.txt").strip_edges(), Vector2(24, 688), 15, "Soluk")
	if _title: # Sürüm satırının ucunda, mektubun soluna kadar.
		Kit.button(stage, tr("UI_CREDITS_OPEN"), Rect2(484, 706 - Kit.tall(48), 186, Kit.tall(48)), _open_credits, "Satir", 18)
	if _letter:
		_build_letter(stage)

func _paint(ci: Control) -> void:
	if _title:
		# Yazıların arkasında karanlık: köy sağda açık kalır.
		for k in 3:
			Kit.draw(ci, "serit", Rect2(-460 - k * 60, -170 + k * 40, 1260, 1050), Color(1, 1, 1, 0.42))
	if _letter:
		Kit.nine(ci, "kagit", LETTER)
		Kit.draw(ci, "ip", Rect2(LETTER.position.x + 30, LETTER.position.y + 74, 60, 14), Color(1, 1, 1, 0.9))
		for k in range(1, 8):
			Kit.draw(ci, "ip", Rect2(LETTER.position.x + 30 + k * 60, LETTER.position.y + 74, 60, 14), Color(1, 1, 1, 0.9))

## Ayarlar: açılmış mektup. Satırlar mürekkep, düğmeler kâğıt şerit.
func _build_letter(stage: Control) -> void:
	Kit.label(stage, tr("UI_SETTINGS"), LETTER.position + Vector2(36, 26), 38, "MurekkepBaslik")
	Kit.closer(stage, _toggle_letter, Vector2(LETTER.end.x - 88, LETTER.position.y + (0.0 if Kit.phone else 6.0)))
	_row = 0
	_volume(stage, "muzik", tr("UI_MUSIC"))
	_volume(stage, "efekt", tr("UI_SFX"))
	_option(stage, "UI_QUALITY", tr("UI_QUALITY_%d" % Settings.quality()), func() -> void:
		Settings.change("kalite", float((Settings.quality() + 1) % 3)))
	_option(stage, "UI_RESOLUTION", "%d%%" % roundi(Settings.values["cozunurluk"] * 100.0), func() -> void:
		Settings.change("cozunurluk", 1.0 if Settings.values["cozunurluk"] <= 0.5 else Settings.values["cozunurluk"] - 0.25))
	_option(stage, "UI_SHAKE", tr("UI_ON" if Settings.values["sarsinti"] else "UI_OFF"), func() -> void:
		Settings.change("sarsinti", not Settings.values["sarsinti"]))
	if Settings.has_window() or Settings.on_phone():
		_option(stage, "UI_FULLSCREEN", tr("UI_ON" if Settings.is_full() else "UI_OFF"), func() -> void:
			Settings.change("tam_ekran", not Settings.is_full()))
	if Settings.has_window():
		Kit.button(stage, tr("UI_KEYS"), _next_row(), _open_page.bind(_keys), "Satir", 22)
	var row := _next_row() # Mektupta tek satır yer var: iki sayfa yan yana.
	var half := Vector2(row.size.x * 0.5 - 2.0, row.size.y)
	Kit.button(stage, tr("UI_READING"), Rect2(row.position, half), _open_page.bind(_reading), "Satir", 22)
	Kit.button(stage, tr("UI_CARE"), Rect2(row.position + Vector2(half.x + 4.0, 0), half), _open_care, "Satir", 22)

func _open_care() -> void:
	close()
	_care.on_close = open.bind(_title)
	_care.on_lost = func() -> void:
		skip = false
		Packs.open_hero(Save.active_class(), get_tree().reload_current_scene, true)
	_care.open()

## Ayarın kendi sayfası (tuşlar, okunurluk); kapanınca menüye döner.
func _open_page(page: Control) -> void:
	close()
	page.on_close = open.bind(_title)
	page.open()

func _open_credits() -> void:
	close()
	_credits.on_close = open.bind(_title)
	_credits.open()

## Ayar satırının yeri; dokunmatikte satırlar daha yüksek.
func _next_row() -> Rect2:
	var pitch := (68.0 if Settings.has_window() else 87.0) if Kit.phone else (60.0 if Settings.has_window() else 80.0)
	_row += 1
	return Rect2(LETTER.position.x + 34, LETTER.position.y + (0.0 if Kit.phone else 34.0) + _row * pitch, LETTER.size.x - 68.0, pitch - 3.0)

func _option(stage: Control, title: String, value: String, change: Callable) -> void:
	Kit.button(stage, "%s:  %s" % [tr(title), value], _next_row(), func() -> void:
		change.call()
		get_tree().call_group("goruntu", "apply_quality")
		_rebuild(), "Satir", 22)

## Ses düzeyi: on ayak izi, basılanlar kırmızı.
func _volume(stage: Control, key: String, title: String) -> void:
	var rect := _next_row()
	var steps := roundi(Settings.values[key] * 10.0)
	Kit.label(stage, title, rect.position + Vector2(18, rect.size.y * 0.5 - 14), 22, "Murekkep")
	Kit.layer(stage, func(ci: Control) -> void:
		for k in 10:
			Kit.draw_turned(ci, "adim", rect.position + Vector2(rect.size.x - (346 if Kit.phone else 322) + k * 17, rect.size.y * 0.5), Vector2(19, 19), 0.0, Kit.WAX if k < steps else Color(Kit.INK, 0.25)))
	for side in 2:
		Kit.button(stage, ["−", "+"][side], Rect2(rect.end.x - (172 if Kit.phone else 144) + side * (88 if Kit.phone else 74), rect.position.y, 84 if Kit.phone else 70, rect.size.y), func() -> void:
			Settings.change(key, snappedf(clampf(Settings.values[key] + (0.1 if side == 1 else -0.1), 0.0, 1.0), 0.1))
			_rebuild(), "", 26)

func _open_heroes() -> void:
	close()
	_heroes.on_close = open.bind(_title)
	_heroes.on_lost = func() -> void:
		skip = false
		Packs.open_hero(Save.active_class(), get_tree().reload_current_scene, true)
	_heroes.open()
