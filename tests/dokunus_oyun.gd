extends SceneTree
## Dokunma ve ekran akışı gerçek girdiyle: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/dokunus_oyun.gd
## Ana menüden başlar: kahraman kurar, köyde ve sahada çubuk, saldırı, yetenek, atılma, iksir (aynı anda beş parmak); ekran açılınca kaybolan parmak, çanta, sandık, satıcı, ölüm, silme.

const Save := preload("res://game/scripts/core/save.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Settings := preload("res://game/scripts/core/settings.gd")

var main: Node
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

func down(at: Vector2, finger := 0) -> void:
	_touch(at, finger, true)

func up(at: Vector2, finger := 0) -> void:
	_touch(at, finger, false)

func _touch(at: Vector2, finger: int, on: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = root.get_final_transform() * at
	e.pressed = on
	Input.parse_input_event(e)

func slide(from: Vector2, to: Vector2, finger := 0) -> void:
	var e := InputEventScreenDrag.new()
	e.index = finger
	e.position = root.get_final_transform() * to
	e.relative = to - from
	Input.parse_input_event(e)

func tap(at: Vector2, finger := 0) -> void:
	down(at, finger)
	await wait()
	up(at, finger)
	await wait(3)

func key(code: Key) -> void:
	for on: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = on
		Input.parse_input_event(e)
		await wait()

## Yazısı ya da ucu verilen düğmeye parmakla basar.
func press(text: String, top: Node = null) -> void:
	for b: Button in (top if top else root).find_children("*", "Button", true, false):
		if b.text.begins_with(text) and b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion():
			await tap(b.get_global_rect().get_center())
			return
	check(false, "düğme yok: " + text)

func ui(name_: String) -> Node:
	return main.get_node("Ui/" + name_)

func find_main() -> void:
	for k in 400:
		await process_frame
		if current_scene and current_scene.get("town") != null and current_scene.town.main != null:
			main = current_scene
			await wait(12)
			return
	check(false, "sahne açılmadı")

func still(what: String) -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "attack", "dash", "skill_1", "potion_hp"]:
		check(not Input.is_action_pressed(action), "%s: %s basılı kaldı" % [what, action])

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(780, 360) # 360 css boyunda telefon.
	Settings.as_phone = true
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = false
	change_scene_to_file("res://game/scenes/main.tscn")
	await find_main()
	if main.menu._panel == null:
		main.menu.open(true) # Başsız açılışta menü kendiliğinden çıkmaz.
		await wait(20)
	await _menu()
	await _village()
	await _field()
	await _screens()
	await _road()
	await _mouse()
	await _death()
	await _heroes()
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails else 0)

func _menu() -> void:
	await press("Settings")
	var before: float = Settings.values["muzik"]
	await press("−")
	check(Settings.values["muzik"] < before, "ses kısılmadı")
	await press("Screen shake")
	await press("Graphics")
	await wait(14)
	for b: Button in main.menu._graphics._panel.find_children("*", "Button", true, false):
		if b.tooltip_text == "Render scale" and b.text == "<":
			await tap(b.get_global_rect().get_center())
			break
	var kept: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Settings.PATH))
	check(is_equal_approx(kept["muzik"], Settings.values["muzik"]) and kept["sarsinti"] == false and kept["cozunurluk"] == 0.9, "ayarlar dosyaya yazılmadı")
	var now: Dictionary = Settings.values.duplicate(true)
	Settings.values["muzik"] = 0.3
	Settings.values["sarsinti"] = true
	Settings.restore()
	check(is_equal_approx(Settings.values["muzik"], now["muzik"]) and Settings.values["sarsinti"] == false, "ayarlar geri okunmadı")
	await key(KEY_ESCAPE)
	await wait(14)
	check(main.menu._graphics._panel == null and main.menu._panel != null, "grafik sayfası menüye dönmedi")
	await press("Settings")
	await press("Screen shake")
	await key(KEY_ESCAPE)
	check(main.menu._panel != null and not main.menu._letter, "geri tuşu yalnız mektubu kapatmalı")
	await press("Play")
	check(main.menu._heroes._panel != null and main.menu._heroes._making, "ilk açılışta kahraman kurulmalı")
	await tap(root.get_visible_rect().get_center() + Vector2(120, -120)) # Bir portre.
	check(main.menu._heroes._class != "", "sınıf seçilmedi")
	main.menu._heroes._class = "CHR_001"
	main.menu._heroes._rebuild()
	await wait()
	await press("Another name")
	await press("Begin")
	await wait(6)
	await find_main()
	check(not Save.read().is_empty() or Save.Roster.open(Save.PATH)["kahramanlar"].size() == 1, "kahraman kaydedilmedi")
	for k in 200: # Perde açılış yazısı: önce tamamla, sonra geç.
		await process_frame
		if main.road.act_screen._panel:
			break
	check(main.road.act_screen._panel != null, "ilk perde yazısı çıkmadı")
	await wait(60)
	await tap(Vector2(700, 300))
	check(main.road.act_screen._panel != null, "ilk dokunuş yazıyı tamamlamalı")
	await tap(Vector2(700, 300))
	check(main.road.act_screen._panel == null and not paused, "ikinci dokunuş geçmeli")
	still("perde yazısından sonra")

func _village() -> void:
	var touch: Control = main.touch
	var at: Vector3 = main.player.position
	down(Vector2(300, 400))
	await wait()
	slide(Vector2(300, 400), Vector2(410, 400))
	await wait(20)
	check(main.player.position.x > at.x + 0.5, "çubuk yürütmedi")
	# Yürürken ikinci parmakla çanta açılır; birinci parmak ekran açıkken kalkar.
	await tap(ui("Envanter").open_button.get_global_rect().get_center(), 1)
	check(paused and ui("Envanter")._panel != null, "çanta ikinci parmakla açılmadı")
	still("çanta açılınca")
	up(Vector2(410, 400))
	await wait(3)
	await press("Sort")
	await key(KEY_ESCAPE)
	await wait(3)
	check(not paused, "çanta kapanmadı")
	still("parmak ekran açıkken kalktı")
	at = main.player.position
	await wait(20)
	check(main.player.position.distance_to(at) < 0.05, "kahraman kendi başına yürüyor")
	down(Vector2(300, 400), 0)
	await wait()
	slide(Vector2(300, 400), Vector2(300, 510))
	await wait(3)
	check(Input.is_action_pressed("move_down"), "çubuk yeniden tutulmadı")
	# Parmak hiç kalkmadan ekran açılıp kapanır: çubuk sürer.
	await key(KEY_C)
	still("karakter açılınca")
	check(ui("Karakter")._panel != null, "C karakteri açmadı")
	await key(KEY_C)
	await wait(3)
	check(Input.is_action_pressed("move_down"), "basılı parmak ekran kapanınca sürmeli")
	touch.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	still("odak gidince")
	up(Vector2(300, 510))
	await wait()

func _field() -> void:
	var touch: Control = main.touch
	main.town.travel("MAP_009")
	await wait(10)
	main.road._cues.clear()
	main.skill_view.book.ranks["SKL_001"] = 1
	main.skill_view.book.slots[0] = "SKL_001"
	main.player.health.invulnerable = 600.0
	var aim: Vector2 = touch.button_center()
	down(Vector2(260, 420), 0)
	down(aim, 1)
	await wait()
	slide(Vector2(260, 420), Vector2(360, 420), 0)
	await wait(4)
	down(aim + touch.SKILL_OFFSETS[0], 2)
	down(aim + touch.DASH_OFFSET, 3)
	main.player.health.hp = 20.0
	var held: int = main.inventory.potions("can")
	down(touch.potion_center(0), 4)
	await wait(3)
	check(Input.is_action_pressed("attack") and Input.is_action_pressed("move_right") and Input.is_action_pressed("skill_1"), "beş parmak aynı anda işlemedi")
	check(main.inventory.potions("can") == held - 1, "iksir beşinci parmakla içilmedi")
	check(main.player.cooldown_left > 0.0, "atılma dördüncü parmakla olmadı")
	slide(aim, aim + Vector2(-400, -200), 1) # Saldırı parmağı kayıp düğmeden çıkar.
	await wait()
	check(Input.is_action_pressed("attack"), "kayan parmak saldırıyı kesmemeli")
	down(aim + Vector2(10, 10), 5) # Aynı düğmeye ikinci parmak; birincisi kalkar.
	await wait()
	up(aim, 1)
	await wait()
	check(Input.is_action_pressed("attack"), "düğmede hâlâ parmak var")
	for finger in [0, 2, 3, 4, 5]:
		up(Vector2(5, 5), finger)
	await wait()
	still("bütün parmaklar kalkınca")
	# Aynı karede basılıp bırakılan düğme de sayılır.
	await wait(120)
	main.player.cooldown_left = 0.0
	down(aim + touch.DASH_OFFSET)
	up(aim + touch.DASH_OFFSET)
	await wait(2)
	check(main.player.cooldown_left > 0.0, "çok çabuk dokunuş yutuldu")
	# İki ekran art arda: ikincisi açılmaz, kapatınca oyun sürer.
	await key(KEY_K)
	await key(KEY_L)
	await key(KEY_I)
	check(ui("Agac")._panel != null and ui("Envanter")._panel == null and main.town.journal._panel == null, "iki ekran üst üste açıldı")
	await key(KEY_ESCAPE)
	check(not paused, "Esc ekranı kapatmadı")
	# Yerdeki eşyaya dokunarak alma.
	var before: int = main.inventory.bag.size()
	main.ground_loot.drop({"tur": "esya", "esya": {"item": "ITM_013", "nadirlik": "siradan", "ekler": [], "tanimli": true}}, main.player.position)
	await wait(30)
	var node: Node3D = main.ground_loot.drops[-1]["node"]
	await tap(main.camera.unproject_position(node.position + Vector3(0, 0.2, 0)))
	check(main.inventory.bag.size() == before + 1, "yerdeki eşya dokununca alınmadı")
	await wait(5)

func _give(id: String, rank := "siradan") -> void:
	main.inventory.add({"item": id, "nadirlik": rank, "ekler": [], "tanimli": true})

## Çantadaki n'inci eşyanın düğmesi (görünür satırdaysa).
func _item(screen: Node, n: int) -> Button:
	var grid: Control = screen._grids["canta"] if screen == main.town.screen else screen._grid
	for row: Dictionary in grid.board._items:
		if is_same(row["esya"], main.inventory.bag[n]["esya"]):
			return row["dugme"]
	return null

func _screens() -> void:
	var bag: RefCounted = main.inventory
	bag.bag.clear()
	for id in ["ITM_005", "ITM_013", "ITM_007"]:
		_give(id)
	# Sahada: titreyen parmak seçer, sürüklemek taşır, dışarı bırakmak yere atar.
	await key(KEY_I)
	await wait(16)
	var screen: Node = ui("Envanter")
	var worn: int = bag.equipped.size()
	var at := _item(screen, 0).get_global_rect().get_center()
	down(at)
	await wait()
	slide(at, at + Vector2(14, 8))
	await wait()
	up(at + Vector2(14, 8))
	await wait(3)
	check(screen._selected == {"sira": 0}, "titreyen dokunuş seçmeli: %s" % screen._selected)
	await press("Equip", screen)
	check(bag.equipped.size() >= worn, "kuşanılmadı")
	var many: int = bag.bag.size()
	var last := _item(screen, bag.bag.size() - 1)
	at = last.get_global_rect().get_center()
	down(at)
	await wait()
	for k in 6:
		slide(at, at + Vector2(0, 60 * k))
		await wait(1)
	up(at + Vector2(0, 300))
	await wait(4)
	check(bag.bag.size() == many - 1, "dışarı bırakılan eşya yere düşmeli")
	# Sürüklerken uygulamadan çıkılır: eşya yerine döner, çanta donmaz.
	_give("ITM_005")
	screen._rebuild()
	await wait(3)
	at = _item(screen, 0).get_global_rect().get_center()
	down(at)
	await wait()
	slide(at, at + Vector2(90, 40))
	await wait()
	check(not screen._drag.is_empty(), "sürükleme başlamadı")
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await wait(3)
	up(at)
	await tap(at)
	check(screen._drag.is_empty() and screen._selected.has("sira"), "odak gidince çanta dondu %s %s" % [screen._drag, screen._selected])
	# Sürüklerken ekran kapanır.
	if not bag.bag.is_empty():
		at = _item(screen, 0).get_global_rect().get_center()
		down(at)
		await wait()
		slide(at, at + Vector2(80, 40))
		await wait()
		await key(KEY_ESCAPE)
		up(at)
		await wait(4)
		check(not paused and screen._panel == null, "sürüklerken kapanmadı")
	# Köyde yere atılmaz: saha gizlidir.
	main.town.enter(Vector3.INF, "")
	await wait(5)
	main.road._cues.clear()
	bag.bag.clear()
	_give("ITM_005")
	await key(KEY_I)
	await wait(16)
	at = _item(screen, 0).get_global_rect().get_center()
	down(at)
	await wait()
	slide(at, at + Vector2(0, 330))
	await wait()
	up(at + Vector2(0, 330))
	await wait(4)
	check(bag.bag.size() == 1, "köyde atılan eşya kayboldu")
	await key(KEY_I)
	await _deep(screen, bag)
	# Satıcı: ilk dokunuş kaydı açar, ikincisi satar; parası yetmeyen alamaz.
	var shop: Node = main.town.screen
	main.town.screen.open("satici")
	await wait(16)
	var gold: int = bag.gold
	at = _item(shop, 0).get_global_rect().get_center()
	await tap(at)
	check(bag.bag.size() == 1 and bag.gold == gold, "tek dokunuş satmamalı")
	await press("Sell", shop)
	check(bag.bag.is_empty() and bag.gold > gold, "Sell satmadı")
	bag.gold = 0
	shop._refresh()
	await wait(3)
	held_goods(shop, bag)
	bag.gold = 5000
	shop._refresh()
	await wait(3)
	while bag.add_potion("can"):
		pass
	await tap(shop._panel.find_children("*", "ScrollContainer", true, false)[0].get_global_rect().position + Vector2(200, 40))
	check(shop._said != "" and bag.gold == 5000, "dolu kemer sebebini söylemeli")
	var small: Array = bag.items.keys().filter(func(id: String) -> bool: return bag.items[id]["boyut"] == [1.0, 1.0])
	for k in 60: # Çanta dolmaz: eski 40 karenin üstünde de satın alınır.
		_give(small[0])
	var stocked: int = shop.stock.size()
	shop._pick(0, "raf", shop._buy_item)
	shop._pick(0, "raf", shop._buy_item)
	check(bag.gold < 5000 and bag.bag.size() == 61 and shop.stock.size() == stocked - 1, "çok eşya varken satın alınamadı")
	await key(KEY_ESCAPE)
	check(not paused, "satıcı kapanmadı")
	# Sandık: taşıma iki yönlü.
	shop.open("sandik")
	await wait(16)
	var full: int = bag.bag.size()
	await tap(_item(shop, 0).get_global_rect().get_center())
	await press("Move", shop)
	check(bag.bag.size() == full - 1 and main.stash.bag.size() == 1, "sandığa taşınmadı")
	await key(KEY_ESCAPE)
	# Nitelik ve yetenek.
	main.hero.points = 2
	main.hero.skill_points = 2
	await key(KEY_C)
	await wait(14)
	await press("+", ui("Karakter"))
	check(main.hero.points == 1, "nitelik puanı harcanmadı")
	await key(KEY_ESCAPE)
	await key(KEY_K)
	await wait(14)
	var tree: Node = ui("Agac")
	await tap(tree._nodes["SKL_001"].get_global_rect().get_center())
	check(tree._selected == "SKL_001", "yetenek seçilmedi")
	var rank: int = main.skill_view.book.rank("SKL_001")
	await press("Learn", tree)
	check(main.skill_view.book.rank("SKL_001") == rank + 1, "yetenek öğrenilmedi")
	var slots: Array = tree._panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.tooltip_text.ends_with(" 3"))
	await tap(slots[0].get_global_rect().get_center())
	check(main.skill_view.book.slots[2] == "SKL_001", "yetenek kemere konmadı")
	await key(KEY_ESCAPE)
	# Oyun sırasında ekran döner ve boy değişir.
	for s: Vector2i in [Vector2i(360, 780), Vector2i(960, 720), Vector2i(780, 360)]:
		root.size = s
		await wait(3)
		check(main.touch.size.is_equal_approx(root.get_visible_rect().size), "dokunma katmanı %s boyuna uymadı" % s)
	check(not paused, "boy değişince oyun durdu")

## Çok eşyalı çanta: dikey kayan parmak kaydırır (eşya kıpırdamaz, seçilmez), bekleyip sürükleyen ya da yana çeken taşır; süzgeç ve topla düğmeleri çalışır.
func _deep(screen: Node, bag: RefCounted) -> void:
	bag.bag.clear()
	for n in 120:
		_give(["ITM_005", "ITM_013", "ITM_007", "ITM_009"][n % 4])
	var spots := str(bag.bag.map(func(e: Dictionary) -> Array: return [e["x"], e["y"]]))
	await key(KEY_I)
	await wait(16)
	var box: ScrollContainer = screen._grid.get_parent()
	check(screen._grid.board._items.size() < 60, "görünmeyen eşyalar da kuruldu: %d" % screen._grid.board._items.size())
	var at := box.get_global_rect().get_center()
	Input.emulate_touch_from_mouse = true # Kaydırma kutusu parmağı yalnız dokunmatik ekranda dinler; ekransız sürücü bunu böyle söyler.
	down(at)
	await wait()
	for k in 8:
		slide(at + Vector2(0, -16 * k), at + Vector2(0, -16 * (k + 1)))
		await wait(1)
	up(at + Vector2(0, -128))
	await wait(4)
	check(box.scroll_vertical > 60, "parmak çantayı kaydırmadı: %d" % box.scroll_vertical)
	check(screen._selected.is_empty() and screen._drag.is_empty() and spots == str(bag.bag.map(func(e: Dictionary) -> Array: return [e["x"], e["y"]])), "kaydırırken eşya seçildi ya da taşındı")
	await wait(150) # Savrulan kutu dursun.
	# Bekleyen parmak eşyayı dikey de taşır: dışarı, kâğıdın üstüne bırakılınca köyde yerinde kalır, çanta kaymaz.
	var was := box.scroll_vertical
	at = screen._grid.board._items.filter(func(row: Dictionary) -> bool: return box.get_global_rect().encloses(row["dugme"].get_global_rect()))[0]["dugme"].get_global_rect().get_center()
	down(at)
	await wait()
	OS.delay_msec(screen.HOLD_MS + 40)
	slide(at, at + Vector2(4, 60))
	await wait(1)
	check(not screen._drag.is_empty(), "bekleyen parmak eşyayı almadı")
	up(at + Vector2(4, 60))
	await wait(4)
	check((screen._grid.get_parent() as ScrollContainer).scroll_vertical == was, "taşırken çanta kaydı: %d -> %d" % [was, (screen._grid.get_parent() as ScrollContainer).scroll_vertical])
	# Süzgeç yalnız o türü gösterir, yerleri bozmaz.
	spots = str(bag.bag)
	screen._filter("taki")
	await wait(3)
	check(not screen._grid.board._items.is_empty() and screen._grid.board._items.all(func(row: Dictionary) -> bool: return bag.items[row["esya"]["item"]]["yuva"] in ["yuzuk", "muska"]), "süzgeç başka tür gösterdi")
	check(spots == str(bag.bag), "süzgeç eşyaların yerini değiştirdi")
	screen._filter("hepsi")
	screen._act("topla")
	check(bag.bag.size() == 120, "toplarken eşya kayboldu")
	Input.emulate_touch_from_mouse = false
	await key(KEY_I)
	bag.bag.clear()
	_give("ITM_005")

func held_goods(shop: Node, bag: RefCounted) -> void:
	for b: Button in shop._panel.find_children("*", "ScrollContainer", true, false)[0].find_children("*", "Button", true, false).slice(0, 4):
		check(b.disabled, "parasızken satın alma açık")
	check(bag.gold == 0, "altın eksiye düştü")

## Perdenin paketi inmemişse: bekleme ekranı, kopuk bağlantı yazısı, dönüş düğmesi, paket gelince yola devam.
func _road() -> void:
	var packs: Node = root.get_node("Packs")
	var pack := int(packs.List.plan()["2"]["gerek"][0])
	packs._here[pack] = false
	main.town.travel("MAP_002")
	await wait(20)
	check(packs.has_node("Yol") and paused, "bekleme ekranı çıkmadı")
	check(packs.lost and packs.get_node("Yol").line.text.begins_with(tr("UI_ROAD_LOST").get_slice("%", 0)), "bağlantı kopunca yazı değişmeli: " + packs.get_node("Yol").line.text)
	await press(tr("UI_ROAD_BACK"), packs)
	await wait(3)
	check(not packs.has_node("Yol") and not paused, "geri dönülemedi")
	main.town.travel("MAP_002")
	await wait(20)
	await key(KEY_ESCAPE)
	await wait(3)
	check(not packs.has_node("Yol") and not paused, "Esc bekleme ekranından dönmeli")
	main.town.travel("MAP_002")
	await wait(20)
	packs._here[pack] = true
	packs._queue.clear()
	packs.state = packs.IDLE
	await wait(6)
	check(main.map_id == "MAP_002" and not main.town.inside and not paused, "paket gelince yola devam edilmedi")
	main.road._cues.clear()
	main.town.enter(Vector3.INF, "")
	await wait(3)
	main.road._cues.clear()

func _move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * at
	Input.parse_input_event(e)
	await wait()

func _mouse_button(at: Vector2, button: MouseButton, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = root.get_final_transform() * at
	e.button_index = button
	e.pressed = on
	Input.parse_input_event(e)

func click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	await _move(at)
	for on: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = root.get_final_transform() * at
		e.button_index = button
		e.pressed = on
		Input.parse_input_event(e)
		await wait()

## Fare ve klavye: düzen değişir, bilgi kutusu açılır, sağ tık kuşanır, tek tık satar, tuş atanır.
func _mouse() -> void:
	Settings.as_phone = false
	root.size = Vector2i(1280, 720)
	main.touch._last_touch = -100000
	await _move(Vector2(640, 300))
	check(not main.touch.visible and not Kit.phone, "fare oynayınca fare düzenine geçilmedi")
	var bag: RefCounted = main.inventory
	bag.bag.clear()
	bag.equipped.erase("muska")
	_give("ITM_013")
	await key(KEY_I)
	await wait(16)
	var screen: Node = ui("Envanter")
	var at := _item(screen, 0).get_global_rect().get_center()
	await _move(at)
	check(screen._tip.visible and root.get_visible_rect().encloses(screen._tip.get_global_rect()), "bilgi kutusu açılmadı ya da taştı")
	await click(at, MOUSE_BUTTON_RIGHT)
	check(bag.bag.is_empty(), "sağ tık kuşanmadı")
	# Tekerlek uzun çantayı kaydırır, bilgi kutusu imlecin altındakine döner; sürüklenen eşya bırakıldığı kareye konur.
	for n in 80:
		_give(["ITM_005", "ITM_007", "ITM_013"][n % 3])
	screen._rebuild()
	await wait(3)
	var box: ScrollContainer = screen._grid.get_parent()
	at = box.get_global_rect().get_center()
	await _move(at)
	for k in 12:
		await click(at, MOUSE_BUTTON_WHEEL_DOWN)
	await wait(4)
	check(box.scroll_vertical > 200, "tekerlek kaydırmadı: %d" % box.scroll_vertical)
	var under := root.gui_get_hovered_control()
	check(screen._over.is_empty() or under.get_global_rect().has_point(at) and is_same(screen._item_of(screen._over), screen._grid.board._items.filter(func(r: Dictionary) -> bool: return r["dugme"] == under)[0]["esya"]), "kayınca imlecin altındaki eşya eskide kaldı")
	_give("ITM_013")
	bag.place(80, 9, bag.rows_used())
	screen.set_meta("canta", 1e6)
	screen._rebuild()
	await wait(3)
	box = screen._grid.get_parent()
	var free: int = bag.rows_used()
	var moved: Dictionary = bag.bag[80]["esya"]
	var b := _item(screen, 80)
	var from := b.get_global_rect().get_center()
	var to: Vector2 = Vector2(box.get_global_rect().position.x + b.size.x * 0.5 + 2, box.get_global_rect().end.y - 34)
	_mouse_button(from, MOUSE_BUTTON_LEFT, true)
	await wait()
	await _move(from + (to - from) * 0.5)
	await _move(to)
	_mouse_button(to, MOUSE_BUTTON_LEFT, false)
	await wait(4)
	var spot: Dictionary = bag.bag.filter(func(e: Dictionary) -> bool: return is_same(e["esya"], moved))[0]
	check(int(spot["x"]) == 0 and int(spot["y"]) == free, "en alttaki boş satıra konmadı: %s, satır %d" % [spot, free])
	bag.bag.clear()
	screen._rebuild()
	await key(KEY_ESCAPE)
	_give("ITM_005")
	main.town.screen.open("satici")
	await wait(16)
	var gold: int = bag.gold
	await click(_item(main.town.screen, 0).get_global_rect().get_center())
	check(bag.bag.is_empty() and bag.gold > gold, "fareyle tek tık satmalı")
	await key(KEY_ESCAPE)
	var keys: Node = main.menu._keys
	keys.on_close = Callable()
	keys.open()
	await wait(16)
	var row: Button = keys._panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.theme_type_variation == "Satir")[4] # Saldırı.
	await click(row.get_global_rect().get_center())
	await key(KEY_P)
	check(int(Settings.values["tuslar"].get("attack", 0)) == KEY_P, "tuş atanmadı: %s" % Settings.values["tuslar"])
	await press_mouse(tr("UI_KEYS_DEFAULT"), keys)
	check(Settings.values["tuslar"].is_empty(), "varsayılan tuşlar dönmedi")
	await key(KEY_ESCAPE)
	check(not paused, "tuş ekranı kapanmadı")
	Settings.as_phone = true
	root.size = Vector2i(780, 360)
	await tap(Vector2(700, 100))
	check(main.touch.visible and Kit.phone, "dokununca telefon düzenine geçilmedi")

func press_mouse(text: String, top: Node) -> void:
	for b: Button in top.find_children("*", "Button", true, false):
		if b.text == text and not b.is_queued_for_deletion():
			await click(b.get_global_rect().get_center())
			return
	check(false, "düğme yok: " + text)

func _death() -> void:
	main.town.travel("MAP_009")
	await wait(10)
	main.road._cues.clear()
	down(main.touch.button_center())
	await wait()
	main.player.health.invulnerable = 0.0
	main.player.health.hp = 0.0
	main.player.health.died.emit()
	await wait(4)
	check(ui("Son").visible and paused, "ölüm ekranı açılmadı")
	still("ölünce")
	await key(KEY_ESCAPE)
	check(ui("Son").visible, "ölüm ekranı Esc ile kapanmaz")
	await wait(12)
	up(main.touch.button_center())
	await press("Awaken")
	await wait(40)
	check(not ui("Son").visible and main.town.inside and not paused, "köyde uyanmadı")
	check(main.get_node("Ui/Son").get_child_count() == 0, "ölüm ekranı arkada kaldı")

func _heroes() -> void:
	main.menu.open(false)
	await wait(14)
	await press("Heroes")
	await wait(14)
	var list: Node = main.menu._heroes
	await press("+ New")
	await press("Begin")
	await wait(4)
	await find_main()
	check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 2, "ikinci kahraman açılmadı")
	for k in 200:
		await process_frame
		if main.road.act_screen._panel:
			main.road.act_screen.close()
			break
	await wait(20)
	main.menu.open(false)
	await wait(14)
	await press("Heroes")
	await wait(14)
	list = main.menu._heroes
	await press("Delete")
	check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 2, "tek basış silmemeli")
	list._delete()
	check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 2, "çift tık silmemeli")
	await wait(45) # Onay düğmesi biraz sonra açılır.
	for b: Button in list._panel.find_children("*", "Button", true, false):
		if b.text == tr("UI_DELETE_SURE"):
			await tap(b.get_global_rect().get_center())
			break
	check((Save.Roster.open(Save.PATH)["kahramanlar"] as Array).size() == 1, "kahraman silinmedi")
	await key(KEY_ESCAPE)
	await wait(6)
	await find_main()
	check(Save.active_class() == "CHR_001", "sahne kalan kahramanla kurulmalı")
