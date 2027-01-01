extends SceneTree
## Ekranlar yalnız klavyeyle, sonra kolla: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/klavye_oyun.gd
## Gerçek tuş ve kol olaylarıyla menüden başlar: ad yazılır, kahraman kurulur, her ekran açılıp gezilir, uzun yazılar kaydırılır, tuş atanır, kapatan tuş oyuna sızmaz.

const Save := preload("res://game/scripts/core/save.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const Map := preload("res://game/scripts/ui/focus_map.gd")

var main: Node
var pad: Control
var fails := 0
var seen := 0

func check(ok: bool, text: String) -> void:
	seen += 1
	if not ok:
		fails += 1
		print("  - " + text)

func wait(frames := 2) -> void:
	for k in frames:
		await process_frame

func hold(code: Key, on: bool, shift := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.shift_pressed = shift
	e.pressed = on
	if on and code >= KEY_A and code <= KEY_Z:
		e.unicode = code + 32
	Input.parse_input_event(e)

func key(code: Key, shift := false) -> void:
	hold(code, true, shift)
	await wait()
	hold(code, false, shift)
	await wait(4)

func joy(button: JoyButton) -> void:
	for on: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = on
		Input.parse_input_event(e)
		await wait()
	await wait(3)

func axis(which: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = which
	e.axis_value = value
	Input.parse_input_event(e)

func mouse(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * at
	Input.parse_input_event(e)
	await wait(3)

func find_main() -> void:
	for k in 400:
		await process_frame
		if current_scene and current_scene.get("town") != null and current_scene.town.main != null:
			main = current_scene
			await wait(16)
			pad = get_first_node_in_group("odak")
			return
	check(false, "sahne açılmadı")

func panel(host: Node) -> bool:
	return host.get("_panel") != null

func name_of(c: Control) -> String:
	return "yok" if c == null else (c.text if c.text != "" else "%s %s" % [c.tooltip_text, c.get_global_rect()])

## Çerçeve bir şeyin üstünde ve kayan kutunun içinde mi?
func framed(what: String) -> void:
	var box: Rect2 = pad.frame()
	check(box.has_area(), what + ": çerçeve yok")
	if pad.valid() and Map.scroll_of(pad.focus):
		check(Map.scroll_of(pad.focus).get_global_rect().grow(1.0).encloses(box), "%s: çerçeve kutunun dışında %s" % [what, box])

## Tab ile yazısı verilen düğmeye gider ve Enter'a basar.
func press(text: String, code := KEY_ENTER) -> void:
	for k in 60:
		if pad.valid() and pad.focus is Button and pad.focus.text.begins_with(text) and pad.keys.on:
			await key(code)
			return
		await key(KEY_TAB)
	check(false, "Tab ile bulunamadı: " + text)

## Bütün düğmelere Tab ile uğrar; hepsi görünür olmalı.
func tour(what: String) -> void:
	await key(KEY_TAB)
	var many: int = pad.controls().size()
	check(many > 0, what + ": düğme yok")
	var met := {}
	for k in mini(many, 70):
		framed(what)
		met[pad.focus] = true
		await key(KEY_TAB)
	check(met.size() >= mini(many, 70), "%s: %d düğmeden %d gezildi" % [what, many, met.size()])
	var from: Control = pad.focus
	for code: Key in [KEY_DOWN, KEY_RIGHT, KEY_UP, KEY_LEFT]:
		await key(code)
		framed(what)
	check(many < 3 or from != null, what)

func still(what: String) -> void:
	for action in ["dash", "attack", "interact", "skill_1"]:
		check(not Input.is_action_pressed(action), "%s: %s basılı kaldı" % [what, action])

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1280, 720)
	Settings.as_phone = false
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = false
	change_scene_to_file("res://game/scenes/main.tscn")
	await find_main()
	if not panel(main.menu):
		main.menu.open(true)
		await wait(20)
	await _title()
	await _credits()
	await _hero()
	await _screens()
	await _keys()
	await _reading()
	await _graphics()
	await _leak()
	await _pad()
	await _ends()
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails else 0)

func _title() -> void:
	check(not pad.frame().has_area(), "basmadan çerçeve çıkmamalı")
	await key(KEY_ENTER)
	check(panel(main.menu) and pad.frame().has_area(), "ilk Enter yalnız çerçeveyi göstermeli")
	check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "klavye imleci gizlememeli")
	var first: Control = pad.focus
	await key(KEY_DOWN)
	check(pad.focus != first and pad.focus.get_global_rect().position.y > first.get_global_rect().position.y, "aşağı ok gitmedi")
	await key(KEY_UP)
	check(pad.focus == first, "yukarı ok dönmedi")
	await key(KEY_TAB)
	await key(KEY_TAB, true)
	check(pad.focus == first, "Shift+Tab dönmedi")
	await mouse(Vector2(900, 200))
	await mouse(Vector2(920, 230))
	check(not pad.frame().has_area(), "fare oynayınca çerçeve gitmeli")
	await press("Settings")
	check(main.menu._letter, "ayarlar Enter ile açılmadı")
	await tour("ayar")
	await press("Screen shake", KEY_SPACE)
	check(Settings.values["sarsinti"] == false, "Boşluk ayarı değiştirmedi")
	check(pad.focus and pad.focus.text.begins_with("Screen shake"), "ekran yenilenince odak kaydı: " + name_of(pad.focus))
	await key(KEY_ESCAPE)
	check(panel(main.menu) and not main.menu._letter, "Esc yalnız mektubu kapatmalı")

func _credits() -> void:
	var screen: Node = main.menu._credits
	await press("Credits")
	await wait(14)
	check(panel(screen) and not panel(main.menu), "lisans ekranı açılmadı")
	for name_: String in ["Fonts", "Components", "Licence texts"]:
		await press(name_)
		var s := Map.scroller(screen._panel, pad.focus)
		check(s != null, name_ + ": kayacak yazı yok")
		if s == null:
			continue
		await key(KEY_PAGEDOWN)
		await wait(40)
		check(s.scroll_vertical > 200 and is_instance_valid(s), "%s: Page Down %d" % [name_, s.scroll_vertical])
		await key(KEY_END)
		await wait(60)
		check(absf(s.scroll_vertical - Map.room(s)) < 2.0, "%s: End sona gitmedi %d / %d" % [name_, s.scroll_vertical, Map.room(s)])
		await key(KEY_HOME)
		await wait(60)
		check(s.scroll_vertical == 0, name_ + ": Home başa gitmedi")
		# Kolun sağ çubuğu: titreme kaydırmaz, itilince kayar, bırakılınca durur.
		axis(JOY_AXIS_RIGHT_Y, 0.1)
		await wait(10)
		check(s.scroll_vertical == 0, name_ + ": titreyen çubuk kaydırdı")
		axis(JOY_AXIS_RIGHT_Y, 1.0)
		await wait(20)
		axis(JOY_AXIS_RIGHT_Y, 0.0)
		await wait()
		var at := s.scroll_vertical
		check(at > 200, "%s: sağ çubuk kaydırmadı %d" % [name_, at])
		await wait(10)
		check(s.scroll_vertical == at, name_ + ": bırakılan çubuk durmadı")
	# Tekerlek ve parmak da kaydırır.
	var paper := Map.scroller(screen._panel, null)
	var mid := root.get_final_transform() * paper.get_global_rect().get_center()
	var at := paper.scroll_vertical
	await mouse(paper.get_global_rect().get_center())
	for k in 6:
		var turn := InputEventMouseButton.new()
		turn.button_index = MOUSE_BUTTON_WHEEL_DOWN
		turn.position = mid
		turn.pressed = k % 2 == 0
		Input.parse_input_event(turn)
		await wait()
	check(paper.scroll_vertical > at, "tekerlek kaydırmadı")
	at = paper.scroll_vertical
	Input.emulate_touch_from_mouse = true # Kutu parmağı yalnız dokunmatik aygıtta dinler; başsız sürümde bu ayar öyle gösterir.
	for k in 10:
		var finger: InputEvent = InputEventScreenDrag.new() if k in range(1, 9) else InputEventScreenTouch.new()
		finger.position = mid - Vector2(0, 20 * k)
		if finger is InputEventScreenDrag:
			finger.relative = Vector2(0, -20)
		else:
			finger.pressed = k == 0
		Input.parse_input_event(finger)
		await wait()
	check(paper.scroll_vertical > at + 60, "parmak kaydırmadı: %d" % (paper.scroll_vertical - at))
	Input.emulate_touch_from_mouse = false
	await wait(60)
	await key(KEY_TAB)
	await tour("lisans")
	await press(">")
	check(screen.text_at == 1, "sonraki lisans açılmadı")
	await key(KEY_ESCAPE)
	await wait(14)
	check(panel(main.menu) and main.menu._title and not panel(screen), "Esc menüye dönmedi")

func _hero() -> void:
	await press("Play")
	await wait(14)
	var list: Node = main.menu._heroes
	check(panel(list) and list._making, "kahraman ekranı açılmadı")
	for k in 40:
		if pad.focus is LineEdit:
			break
		await key(KEY_TAB)
	check(pad.focus is LineEdit, "ad kutusuna ulaşılamadı")
	await key(KEY_ENTER)
	var edit := pad.focus as LineEdit
	check(edit.is_editing(), "ad kutusu yazıya açılmadı")
	edit.select_all()
	for code: Key in [KEY_A, KEY_X, KEY_I, KEY_L]: # X ve I menünün, çantanın tuşudur: burada harftir.
		await key(code)
	await key(KEY_LEFT)
	await key(KEY_HOME)
	check(list._name == "axil" and edit.caret_column == 0 and edit.is_editing(), "yazı kutusunun tuşu çalındı: %s %d" % [list._name, edit.caret_column])
	await key(KEY_TAB)
	check(not edit.has_focus() and pad.focus != edit and panel(list), "Tab kutudan çıkmadı")
	await press("Begin")
	await wait(6)
	await find_main()
	check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 1 and String(Save.Roster.open(Save.PATH)["kahramanlar"][0]["ad"]).to_lower() == "axil", "kahraman bu adla kurulmadı")
	for k in 200:
		await process_frame
		if main.road.act_screen._panel:
			break
	await wait(60)
	await key(KEY_SPACE)
	check(main.road.act_screen._panel != null, "ilk tuş yazıyı tamamlamalı")
	main.player.cooldown_left = 0.0
	await key(KEY_SPACE)
	await wait(4)
	check(main.road.act_screen._panel == null and not paused, "ikinci tuş geçmeli")
	check(main.player.cooldown_left <= 0.0, "hikâyeyi geçen Boşluk atılma oldu")

func _screens() -> void:
	var bag: RefCounted = main.inventory
	for n in 26:
		bag.add({"item": ["ITM_005", "ITM_013", "ITM_007"][n % 3], "nadirlik": "siradan", "ekler": [], "tanimli": true})
	bag.gold = 5000
	main.hero.journey.letters = ["LETTER_01", "LETTER_02", "LETTER_03"]
	main.hero.waypoints = ["MAP_009", "MAP_001", "MAP_007"]
	for row: Array in [["çanta", KEY_I, main.get_node("Ui/Envanter")], ["karakter", KEY_C, main.get_node("Ui/Karakter")], ["yetenek", KEY_K, main.get_node("Ui/Agac")], ["görev", KEY_L, main.town.journal]]:
		await key(row[1])
		await wait(14)
		check(panel(row[2]), row[0] + " açılmadı")
		await tour(row[0])
		await key(KEY_ESCAPE)
		check(not paused, row[0] + " kapanmadı")
	await key(KEY_I)
	await key(KEY_DOWN)
	check(panel(main.get_node("Ui/Envanter")) and pad.frame().has_area(), "çantada çerçeve yok")
	await key(KEY_I)
	check(not paused, "ekranı açan tuş kapatmalı")
	# Uzun çanta: aşağı ok görünmeyen satırlara iner, End dibe gider, odak hep görünen bir eşyadadır.
	for n in 200:
		bag.add({"item": ["ITM_005", "ITM_013", "ITM_007"][n % 3], "nadirlik": "siradan", "ekler": [], "tanimli": true})
	await key(KEY_I)
	await wait(14)
	var grid: Control = main.get_node("Ui/Envanter")._grid
	await key(KEY_END)
	await wait(90)
	check(grid._bar.value >= grid._bar.max_value - grid._bar.page - 1.0, "End dibe inmedi: %d" % grid._bar.value)
	await key(KEY_HOME)
	await wait(90)
	check(grid._bar.value <= 1.0, "Home başa dönmedi: %d" % grid._bar.value)
	pad.enter(grid.board._items[0]["dugme"])
	for k in 30:
		await key(KEY_DOWN)
		check(pad.valid() and pad.frame().has_area() and grid.is_ancestor_of(pad.focus), "aşağı okla odak kayboldu (%d)" % k)
	check(grid._bar.value > 600.0, "aşağı ok çantayı kaydırmadı: %d" % grid._bar.value)
	await key(KEY_I)
	bag.bag = bag.bag.slice(0, 26)
	for row: Array in [["satıcı", func() -> void: main.town.screen.open("satici")], ["sandık", func() -> void: main.town.screen.open("sandik")], ["geçit", main.town.travel_screen.open], ["mektup", main.road.letters.open], ["tezgâh", main.town.screen.bench.open]]:
		row[1].call()
		await wait(14)
		check(paused, row[0] + " açılmadı")
		await tour(row[0])
		await key(KEY_ESCAPE)
		await wait(3)
		check(not paused, row[0] + " Esc ile kapanmadı")
	# Zorluk: çerçeve bakılan fişi, rakam çerçeveyi izler.
	var tiers: Node = main.menu.tiers
	tiers.on_close = Callable()
	var chosen := []
	tiers.open({"zorluk": "normal", "denemeler": ["normal", "kabus", "cehennem"]}, func(id: String) -> void: chosen.append(id))
	await wait(14)
	await key(KEY_3)
	check(tiers._at == 2 and pad.focus == tiers._doors[2], "3 üçüncü fişe gitmeli")
	await key(KEY_LEFT)
	check(tiers._at == 1, "sol ok ikinci fişe gitmeli")
	await key(KEY_ENTER)
	check(chosen == ["kabus"], "Enter bakılan fişi seçmeli: %s" % [chosen])
	await key(KEY_ESCAPE)
	check(not paused, "zorluk kapanmadı")

func _keys() -> void:
	var keys: Node = main.menu._keys
	keys.on_close = Callable()
	keys.open()
	await wait(14)
	await tour("tuş")
	for k in 40:
		if pad.focus == keys._panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.theme_type_variation == "Satir")[5]:
			break
		await key(KEY_TAB)
	for code: Key in [KEY_DOWN, KEY_ENTER, KEY_TAB]: # Menünün tuşları da atanabilir.
		await key(KEY_SPACE)
		check(keys._waiting == "dash", "tuş beklenmiyor: " + keys._waiting)
		await key(code)
		check(int(Settings.values["tuslar"].get("dash", 0)) == code and keys._waiting == "", "tuş atanmadı: %s" % OS.get_keycode_string(code))
	keys._reset()
	await key(KEY_ESCAPE)
	check(not paused, "tuş ekranı kapanmadı")

## Grafik sayfası: ayar mektubundan açılır, sekme ve oklar klavyeyle çalışır, kamera kapanınca yerine döner.
func _graphics() -> void:
	var page: Node = main.menu._graphics
	var Graphics: GDScript = load("res://game/scripts/core/graphics.gd")
	main.menu.open(false)
	await wait(14)
	await press("Settings")
	await wait(14)
	await press("Graphics")
	await wait(14)
	check(panel(page) and not panel(main.menu), "Grafik sayfası açılmadı")
	check(main.camera.h_offset < -1.0, "kahraman kâğıdın arkasında kaldı")
	await press("Lighting")
	await tour("grafik")
	check(page._tab == 2, "sekme değişmedi")
	var was: int = Graphics.level("golge")
	page._step(1, "golge")
	await wait(4)
	check(Graphics.level("golge") == was + 1 and Graphics.custom() and page.summary() == "Custom", "gölge ayarı değişmedi")
	await press("Restore defaults")
	check(Graphics.level("golge") == was or Settings.values["grafik"].is_empty(), "varsayılana dönmedi")
	await key(KEY_ESCAPE)
	await wait(14)
	check(not panel(page) and panel(main.menu) and main.camera.h_offset == 0.0, "Esc menüye döndürmeli, kamera yerine dönmeli")
	await key(KEY_ESCAPE)
	await wait(14)

## Okunurluk sayfası: ayar mektubundan açılır, seçince çerçeve yerinde kalır, Esc menüye döner.
func _reading() -> void:
	var page: Node = main.menu._reading
	main.menu.open(false)
	await wait(14)
	await press("Settings")
	await wait(14)
	await press("Readability")
	await wait(14)
	check(panel(page) and not panel(main.menu), "Okunurluk sayfası açılmadı")
	await tour("okunurluk")
	await press("Largest")
	check(Settings.values["yazi"] == 2.0 and pad.valid() and pad.focus.text.ends_with("Largest"), "yazı boyu değişmedi ya da çerçeve kaydı: " + name_of(pad.focus))
	await press("Colour-blind marks", KEY_SPACE)
	check(Settings.values["renk_yardimi"] == true and pad.valid() and pad.focus.text.ends_with("On"), "renk körlüğü kipi açılmadı: " + name_of(pad.focus))
	framed("okunurluk, en büyük yazı")
	await press("Colour-blind marks", KEY_SPACE)
	await press("Normal")
	check(Settings.values["yazi"] == 0.0 and Settings.values["renk_yardimi"] == false, "ayarlar geri dönmedi")
	await key(KEY_ESCAPE)
	await wait(14)
	check(not panel(page) and panel(main.menu), "Esc menüye döndürmeli")
	await key(KEY_ESCAPE)
	await wait(6)
	check(not paused, "menü kapanmadı")

## Kapatan tuş oyuna sızmaz; oyunda basılmış tuş ekranda düğmeye basmaz.
func _leak() -> void:
	main.menu.open(false)
	await wait(14)
	await key(KEY_DOWN)
	await key(KEY_UP)
	main.player.cooldown_left = 0.0
	check(pad.focus.text == main.tr("UI_CONTINUE"), "odak Devam'da olmalı: " + name_of(pad.focus))
	hold(KEY_SPACE, true)
	await wait(6)
	check(paused, "basılıyken kapanmamalı")
	hold(KEY_SPACE, false)
	await wait(6)
	check(not paused and main.player.cooldown_left <= 0.0, "menüyü kapatan Boşluk atılma oldu")
	main.menu.open(false) # Basış ve bırakış aynı karede.
	await wait(14)
	await key(KEY_DOWN)
	hold(KEY_SPACE, true)
	hold(KEY_SPACE, false)
	await wait(6)
	check(not paused and main.player.cooldown_left <= 0.0, "çabuk basılan Boşluk atılma oldu")
	still("menü kapanınca")
	hold(KEY_SPACE, true)
	await wait(3)
	main.menu.open(false)
	await wait(14)
	hold(KEY_SPACE, false)
	await wait(6)
	check(paused, "oyunda basılı kalan Boşluk düğmeye bastı")
	await key(KEY_ESCAPE)
	still("atılmadan sonra")

func _pad() -> void:
	Settings.as_phone = true # Telefon düzeninde listeler kayar.
	main.touch.visible = true
	await wait(3)
	main.town.screen.open("satici")
	await wait(14)
	for k in 14:
		await joy(JOY_BUTTON_DPAD_DOWN)
		framed("kolla satıcı")
	var s: ScrollContainer = null
	for one: ScrollContainer in main.town.screen._panel.find_children("*", "ScrollContainer", true, false):
		if Map.room(one) > 100.0:
			s = one
	check(s != null, "satıcıda kayan liste yok")
	if s:
		var inside: Array[Control] = pad.controls().filter(func(c: Control) -> bool: return Map.scroll_of(c) == s)
		pad.enter(inside[0])
		await wait(3)
		for k in inside.size() + 2:
			await joy(JOY_BUTTON_DPAD_DOWN)
			framed("kolla liste")
		check(s.scroll_vertical > 50, "odak inince liste kaymalı")
		pad.enter(inside[0])
		await wait(3)
		check(s.scroll_vertical < 20, "odak dönünce liste başa kaymalı")
		axis(JOY_AXIS_RIGHT_Y, 1.0)
		for k in 30:
			await wait(1)
			framed("sağ çubukla liste")
		axis(JOY_AXIS_RIGHT_Y, 0.0)
		check(s.scroll_vertical > 100 and pad.focus != inside[0], "odak kayan listeyle yürümeli")
	await joy(JOY_BUTTON_B)
	check(not paused, "B kapatmadı")
	main.road.act_screen.open("ACT_1_CLOSE")
	await wait(60)
	await joy(JOY_BUTTON_A)
	check(main.road.act_screen._panel != null, "A yazıyı tamamlamalı")
	await joy(JOY_BUTTON_A)
	await wait(3)
	check(main.road.act_screen._panel == null and not paused, "A hikâyeyi geçmeli")
	Settings.as_phone = false
	await mouse(Vector2(500, 300))
	await mouse(Vector2(540, 300))
	check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "fare dönünce imleç görünmeli")

func _ends() -> void:
	var ending: Control = main.road.post.last.screen if main.road.get("post") else null
	for c in main.get_node("Ui").get_children():
		if c.has_method("choose") and c.has_signal("chosen"):
			ending = c
	check(ending != null, "son ekranı yok")
	if ending:
		var said := []
		for link in ending.chosen.get_connections():
			ending.chosen.disconnect(link["callable"])
		ending.chosen.connect(func(what: String) -> void: said.append(what))
		ending.choose()
		await wait(60)
		await key(KEY_LEFT)
		await key(KEY_RIGHT)
		check(said.is_empty() and pad.focus == ending._buttons[1], "ok yalnız çerçeveyi gezdirmeli %s" % [said])
		await key(KEY_ESCAPE)
		check(panel(ending), "Esc seçimi kapatmamalı")
		await key(KEY_ENTER)
		check(said == ["iade"] and not paused, "Enter seçmedi: %s" % [said])
	main.get_node("Ui/Son").open()
	await wait(40)
	await key(KEY_ENTER)
	check(main.get_node("Ui/Son").visible, "ölümde ilk Enter yalnız gösterir")
	await key(KEY_ENTER)
	await wait(4)
	check(not main.get_node("Ui/Son").visible and not paused, "ölüm ekranı Enter ile geçilmedi")
