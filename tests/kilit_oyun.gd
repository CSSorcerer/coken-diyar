extends SceneTree
## Kilit, geri alma ve "yerde ganimet kaldı" sorusu gerçek sahnede: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/kilit_oyun.gd
## Soru yalnız ganimet gerçekten kaybolacaksa çıkar: bölge yeniden kurulurken, arenadan konağa çıkarken, kahraman değişirken. Köye dönerken, ölürken çıkmaz.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")

var main: Node
var ask: Control
var fails := 0
var seen := 0

func check(ok: bool, text: String) -> void:
	seen += 1
	if not ok:
		fails += 1
		print("  - " + text)

func wait(frames := 3) -> void:
	for k in frames:
		await process_frame

func _init() -> void:
	_run.call_deferred()

func _item(rank: String) -> Dictionary:
	return {"item": "ITM_009", "nadirlik": rank, "ekler": [], "tanimli": true}

func _drop(rank := "nadir") -> void:
	main.ground_loot.drop({"tur": "esya", "esya": _item(rank)}, main.start_at)

func _field(map: String) -> void:
	main.load_map(map)
	main.town.return_at = Vector3.INF
	main.town.fallen = ""
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.swarm_view.clear()
	await wait()

## Merdivene basar.
func _gate() -> void:
	main.town.near = "cikis"
	main.town.interact()
	await wait()

func _press(text: String, top: Node) -> void:
	for b: Button in top.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and not b.disabled and b.is_visible_in_tree() and not b.is_queued_for_deletion():
			b.pressed.emit()
			await wait()
			return
	check(false, "düğme yok: " + text)

func _scene() -> void:
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	await wait(6)
	ask = main.town.travel_screen.leaving
	main.road._cues.clear()
	main.mouse.set_process(false)
	main.player.health.setup(100000.0)

func _run() -> void:
	seed(5)
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	await _scene()
	check(not ask.on, "ekransız sınamada soru kapalı başlamalı")
	ask.on = true
	await _leaving()
	await _arena()
	await _others()
	await _bag()
	await _closing()
	await _shop()
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails > 0 else 0)

func _leaving() -> void:
	await _field("MAP_009")
	_drop("buyulu")
	main.ground_loot.drop({"tur": "esya", "esya": _item("benzersiz"), "atildi": true}, main.start_at)
	await _gate()
	check(main.map_id == "MAP_001" and not paused, "değersiz ya da kendi attığı için sormamalı")
	await _field("MAP_009")
	for rank: String in ["nadir", "benzersiz", "nadir", "set", "nadir", "nadir"]:
		_drop(rank)
	await _gate()
	check(ask._panel != null and paused and main.map_id == "MAP_009", "merdivende sormadı")
	check(ask.valuables()[0]["nadirlik"] == "benzersiz", "en değerlisi başta olmalı")
	main.menu.back()
	await wait()
	check(ask._panel == null and not paused and main.map_id == "MAP_009" and main.ground_loot.drops.size() == 6, "geri tuşu 'geri dön' demek")
	await wait(20)
	check(ask._panel == null and not paused, "kendiliğinden yeniden sordu")
	await _gate()
	await _press("Go back", ask)
	check(main.map_id == "MAP_009" and not paused, "geri dön düğmesi")
	main.town.travel_screen.go("")
	await wait()
	check(main.town.inside and ask._panel == null, "köye giderken saha durur, sormamalı")
	main.town.travel_screen.go("MAP_009")
	await wait()
	check(not main.town.inside and ask._panel == null and main.ground_loot.drops.size() == 6, "aynı bölgeye dönüşte sordu ya da ganimet gitti")
	main.town.travel_screen.go("")
	await wait()
	main.town.travel_screen.go("MAP_001")
	await wait()
	check(ask._panel != null and main.town.inside and main.map_id == "MAP_009", "haritadan başka bölgeye giderken sormadı")
	await _press("Leave it", ask)
	check(main.map_id == "MAP_001" and not main.town.inside and not paused and ask._panel == null and main.ground_loot.drops.is_empty(), "bırakınca yola çıkmalı, bir kez sormalı")

func _arena() -> void:
	await _field("MAP_008")
	_drop("benzersiz")
	main.hero.journey.bosses = ["BOS_001"]
	main.hero.journey.seen = ["ACT_1_CLOSE", "ACT_2_OPEN"]
	check(main.town.next_place() == "MAP_011", "arenanın kapısı konağa: %s" % main.town.next_place())
	await _gate()
	check(ask._panel != null, "arenadan konağa çıkınca dönülmez: sormalı")
	await _press("Leave it", ask)
	check(main.town.inside and main.map_id == "MAP_008" and not paused, "konağa çıkmadı")
	main.town.travel_screen.go("MAP_009")
	await wait()
	check(ask._panel == null and main.map_id == "MAP_009", "bırakılan ganimet ikinci kez soruldu")
	await _field("MAP_008")
	_drop("benzersiz")
	main.inventory.portals = 1
	main.town.use_portal()
	await wait()
	check(ask._panel == null and main.town.inside, "dönüş kapısı sahayı saklar, sormamalı")
	main.town.use_portal()
	await wait()
	check(not main.town.inside and main.ground_loot.drops.size() == 1 and ask._panel == null, "kapıdan dönünce ganimet yerinde olmalı")
	main.get_tree().call_group("olum", "revive")
	await wait()
	check(main.town.inside and ask._panel == null, "ölünce sormamalı")
	main.town.travel_screen.go("MAP_009")
	await wait()
	check(ask._panel != null, "düştüğü yerde ganimet varken başka yere giderken sormalı")
	main.menu.back()
	await wait()
	main.town.travel_screen.go("MAP_008")
	await wait()
	check(ask._panel == null and main.map_id == "MAP_008" and main.ground_loot.drops.size() == 1, "düştüğü yere dönüş")

func _others() -> void:
	await _field("MAP_020")
	_drop()
	var went := [0]
	main.road.office.screen._leave_floor(func() -> void: went[0] += 1)
	await wait()
	check(ask._panel != null and went[0] == 0, "daire katından ayrılırken sormadı")
	await _press("Leave it", ask)
	check(went[0] == 1 and not paused, "daire: bırakınca inmeli")
	await _field("MAP_009")
	_drop()
	var heroes: Control = main.menu._heroes
	heroes.open()
	await wait()
	check(heroes._warn(func() -> void: went[0] += 1) and heroes._panel == null and ask._panel != null and went[0] == 1, "kahraman değişirken sormadı")
	main.menu.back()
	await wait()
	check(not paused and went[0] == 1 and main.ground_loot.drops.size() == 1, "vazgeçince oyuna dönmeli")
	main.ground_loot.clear()

func _bag() -> void:
	var bag: RefCounted = main.inventory
	bag.bag.clear()
	bag.equipped.clear()
	bag.add(_item("nadir"))
	var screen: Control = main.get_node("Ui/Envanter")
	screen.toggle()
	screen.select({"sira": 0})
	await _press("Lock", screen._panel)
	check(bag.bag[0]["esya"].has("kilit"), "düğme kilitlemedi")
	screen._act("at")
	await wait()
	check(bag.bag.size() == 1 and main.ground_loot.drops.is_empty(), "kilitli eşya yere atıldı")
	var press := InputEventKey.new()
	press.keycode = KEY_L
	press.pressed = true
	screen._unhandled_input(press)
	await wait()
	check(not bag.bag[0]["esya"].has("kilit"), "L tuşu açmadı")
	screen._unhandled_input(press)
	screen._act("kusan")
	screen.select({"yuva": "silah"})
	await _press("Unlock", screen._panel)
	check(not bag.equipped["silah"].has("kilit"), "kuşanılanın kilidi açılmadı")
	screen.toggle()
	await wait()

## Oyun kapanırken: pencerenin çarpısı ve menünün Quit düğmesi. Yerdeki eşya kayda girmez, bir kez sorulur.
func _closing() -> void:
	await _field("MAP_009")
	main.ground_loot.clear()
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(auto_accept_quit and ask._panel == null, "yerde bir şey yokken kapanış tutuldu")
	auto_accept_quit = false # Sınama kapanmasın.
	_drop()
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(not auto_accept_quit and ask._panel != null and paused, "yerde nadir eşya varken oyun sormadan kapanıyor")
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(auto_accept_quit, "soru açıkken ikinci kapatış geçmeli")
	auto_accept_quit = false
	await _press("Go back", ask)
	check(ask._panel == null and not paused and main.ground_loot.drops.size() == 1, "geri dönünce oyun sürmeli")
	# Köydeyken de sahadaki eşya kaybolur.
	main.town.enter(main.player.position)
	await wait()
	main.menu.open(false)
	await wait()
	main.menu._quit()
	check(ask._panel != null and main.menu._panel == null and paused, "menüden çıkarken sorulmadı")
	await _press("Go back", ask)
	check(not paused, "menüden çıkış geri alınınca oyun sürmeli")
	# "Bırak" denince verilen iş çalışır.
	var went := [0]
	check(ask.hold_quit(func() -> void: went[0] += 1), "soru açılmadı")
	await _press("Leave it", ask)
	check(went[0] == 1 and ask._panel == null, "bırakınca kapanmadı")
	main.ground_loot.clear()

func _shop() -> void:
	var bag: RefCounted = main.inventory
	var shop: Control = main.town.screen
	main.town.enter()
	for phone: bool in [false, true]:
		main.touch.visible = phone
		Kit.phone = phone
		shop.sold.goods.clear()
		bag.bag.clear()
		bag.gold = 0
		bag.add(_item("nadir"))
		bag.bag[0]["esya"]["kilit"] = true
		shop.open("satici")
		for k in 2 if phone else 1: # Telefonda ikinci dokunuş satar.
			shop._pick(0, "canta", shop._sell)
		check(bag.bag.size() == 1 and bag.gold == 0 and shop._said != "", "kilitli eşya satıldı ya da sebebi yazmadı")
		bag.bag[0]["esya"].erase("kilit")
		shop._refresh()
		for k in 2 if phone else 1:
			shop._pick(0, "canta", shop._sell)
		var got: int = bag.gold
		check(bag.bag.is_empty() and got > 0, "satılmadı")
		await _press("Buy back", shop._panel)
		if phone:
			shop._pick(0, "geri", shop._buy_back)
			await _press("Buy", shop._panel)
		else:
			shop._pick(0, "geri", shop._buy_back)
		check(bag.bag.size() == 1 and bag.gold == 0 and shop.sold.goods.is_empty() and not shop._back, "geri alınmadı")
		shop._sell(0)
		shop.close()
		await wait()
	Kit.phone = false
	main.queue_free()
	await wait()
	paused = false
	await _scene()
	check(main.town.screen.sold.goods.is_empty(), "satılanlar yeniden kurulan sahneye geçti")
