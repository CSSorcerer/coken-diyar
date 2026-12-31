extends "res://tools/denge_gezi.gd"
## Oyun sonunun gerçek sahnede yürüyüşü (T-F15 D4): XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/sonrasi_oyun.gd [-- <ilk şerh>]
## Memurdan görev, daireye iniş, bot dört katı dövüşerek bitirir, koliyi alıp çıkar; yeniden iner, düşer (yalnız o katın kolisi gider),
## kayıt dosyadan yeniden okunur; tek çorapla Kayıp Eşya'ya girilir, bütün fişler okunur; yirmi dördüncü mektup kapanışı açar.

const Save := preload("res://game/scripts/core/save.gd")
const LIMIT := 60 * 60 * 9 ## Bir katın en çok süresi (kare).

var fails := 0
var step := 0
var wait := 0
var since := 0
var floors: Array = []
var gold := 0
var bag := 0
var keep := {}
var read: Array = []

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _office() -> Node:
	return main.road.office

func _button(host: Node, text: String) -> Button:
	for b: Button in host.find_children("*", "Button", true, false):
		if b.text == text and not b.is_queued_for_deletion():
			return b
	check(false, "düğme yok: " + text)
	return null

func _press(host: Node, text: String) -> void:
	var b := _button(host, text)
	if b:
		b.pressed.emit()

func _stand(at: Vector3) -> void:
	main.town._place(at)
	main.town._process(0.0)

func _slay(count := 9999) -> void:
	var s: RefCounted = main.swarm_view.swarm
	for i in range(s.count() - 1, -1, -1):
		if count > 0 and i < s.count():
			count -= 1
			s.mind[i].erase("dokunulmaz")
			s._remove(i, false)

func _talk(tag: String) -> void:
	var land: RefCounted = main.traps.land.by["hikaye"]
	for spot: Dictionary in land.spots.filter(func(s: Dictionary) -> bool: return s["ad"] == tag):
		main.town._place(main.room.nearest_safe(spot["at"] + Vector3(0, 0, 0.3)))
		land.tick(0.001)
		main.town._process(0.0)
		check(not land.close.is_empty() and land.close["ad"] == tag and main.town.near == "hikaye", tag + " yanına varılmadı: " + main.town.near)
		check(main.town.reach.text() != "TALE_%s_DO" % tag, tag + " düğmesinin sözü yok")
		if main.town.near == "hikaye" and land.close.get("ad", "") == tag:
			main.town.interact()
		return
	check(false, tag + " bölgede yok")

func _boot() -> void:
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	wait = 3

func _process(_delta: float) -> bool:
	if main == null:
		who = "CHR_001"
		build = "fener"
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		_boot()
		return false
	n += 1
	if wait > 0:
		wait -= 1
		return false
	if step == 1:
		return _fight()
	call("_step_%d" % step)
	if step == 99:
		print("SONRASI: %s · %d hata" % [", ".join(floors), fails])
		quit(1 if fails > 0 else 0)
		return true
	return false

# --- Görev ve ilk iniş ---

func _step_0() -> void:
	main.road._cues.clear()
	_dress([27, 2.5])
	check(main.quests.offer_of("NPC_012") != "QST_026" and not main.town.travel_screen.stops(4).has("MAP_020"), "daire son boss'tan önce açık")
	for boss: String in ["BOS_001", "BOS_002", "BOS_003", "BOS_004"]:
		main.hero.journey.mark(main.hero.journey.bosses, boss)
	main.town.enter(Vector3.INF, "MAP_019")
	main.road._cues.clear()
	for id: String in ["QST_020", "QST_021", "QST_022", "QST_023", "QST_024"]:
		main.quests.state[id] = {"durum": "bitti", "sayi": 1}
	check(main.quests.offer_of("NPC_012") == "QST_026", "memur görevi vermiyor")
	main.quests.accept("QST_026")
	_office()._process(0.02)
	check(main.hero.waypoints.has("MAP_020") and main.town.travel_screen.stops(4).has("MAP_020"), "geçit taşı uyanmadı")
	main.town.travel("MAP_020")
	check(main.map_id == "MAP_020" and _office().n == 1 and not main.town.inside, "daireye girilmedi")
	_office().order = (_office().cfg["serhler"] as Dictionary).keys()
	if not OS.get_cmdline_user_args().is_empty():
		_office().order = [OS.get_cmdline_user_args()[0]]
	main.ground_loot.set_process(false)
	main.mouse.set_process(false)
	main.player.health.cheat = func() -> void: main.player.health.hp = 0.01
	main.swarm_view.swarm.removed.connect(func(_a: Vector3, _d: Dictionary, fell: bool) -> void: killed += int(not fell))
	step = 1
	wait = 2
	since = n

# --- Bot katı gerçekten dövüşür ---

func _fight() -> bool:
	var office := _office()
	if office.cleared:
		_done_floor()
		return false
	if since == n - 1 or not floors.is_empty() and target == -2:
		target = -1
	var h: RefCounted = main.player.health
	if h.hp <= h.max_hp * 0.02:
		deaths += 1
		h.hp = h.max_hp
		h.invulnerable = 1.5
		potions = 4
	elif h.hp < h.max_hp * 0.45 and potions > 0:
		potions -= 1
		drunk += 1
		h.heal(h.max_hp * 0.4)
	if n - since == 5:
		check(main.exit_at == Vector3.INF and not main.exit_marker.visible, "kat bitmeden merdiven açık")
		check(office.active.size() == (1 if office.n >= 3 else 0), "%d. katta %d şerh" % [office.n, office.active.size()])
	_step(main.player, main.swarm_view.swarm)
	if n - since > LIMIT or main.swarm_view.swarm.count() == 0 and office.left() > 0:
		check(false, "%d. kat bitmedi: %d kaldı" % [office.n, office.left()])
		_slay()
	return false

func _done_floor() -> void:
	var office := _office()
	floors.append("kat %d %.1f dk ölüm %d iksir %d" % [office.n, (n - since) / 3600.0, deaths, drunk])
	deaths = 0
	drunk = 0
	main.player.steer = Vector2.ZERO
	main.arsenal_view.mouse_attack = false
	check(main.exit_at != Vector3.INF and main.exit_marker.visible, "merdiven açılmadı")
	check(not (office.parcel["esyalar"] as Array).is_empty() and office.parcel.has("mektup"), "koli boş")
	check(main.hero.journey.kat == office.n, "en derin kat yazılmadı")
	main.player.health.hp = main.player.health.max_hp
	_stand(main.exit_at)
	check(main.town.near == "cikis" and main.town.reach.text() == main.tr("UI_OFFICE_DOOR"), "merdivenin düğmesi: " + main.town.reach.text())
	main.town.interact()
	check(office.screen.is_open() and paused, "karar ekranı açılmadı")
	if office.n < 4:
		var before: int = office.n
		_press(office.screen, main.tr("UI_OFFICE_DOWN") % (before + 1))
		check(office.n == before + 1 and not paused and main.map_id == "MAP_020" and not main.town.inside, "aşağı inilmedi")
		var kat := pow(1.12, before)
		check(is_equal_approx(main.swarm_view.swarm.power, 7.0 * kat), "%d. katın gücü %.2f" % [office.n, main.swarm_view.swarm.power])
		since = n
		wait = 2
	else:
		gold = main.inventory.gold
		bag = main.inventory.bag.size()
		_press(office.screen, main.tr("UI_OFFICE_TAKE"))
		check(main.town.inside and main.town.settlement.place == "MAP_019", "çıkınca konakta olunmalı")
		var held: int = main.hero.journey.emanet.size() # Büyük parçalar çantayı doldurabilir: artanı memur saklar.
		check(main.inventory.bag.size() + held > bag + 3 and main.inventory.gold > gold, "dört katın kolisi verilmedi: %d -> %d + %d" % [bag, main.inventory.bag.size(), held])
		check(main.hero.journey.letters.size() >= 4, "mektuplar deftere girmedi")
		check(main.quests.status("QST_026") == "hazir", "görev hazır değil")
		main.inventory.bag.clear()
		_office().hand_over()
		check(main.hero.journey.emanet.is_empty() and main.inventory.bag.size() == held, "memurun sakladığı verilmedi")
		main.inventory.bag.clear()
		check(main.quests.turn_in("QST_026", main.hero, main.inventory, main.loot) and main.quests.offer_of("NPC_012") == "QST_030", "bir kat bitince memur makineyi söylemeli")
		main.quests.accept("QST_030")
		check(main.quests.offer_of("NPC_012") == "QST_026", "görev yinelenmiyor")
		step = 2

# --- Yeniden iniş, düşüş ---

func _step_2() -> void:
	main.inventory.bag.clear()
	main.town.travel("MAP_020")
	check(_office().screen.is_open() and main.town.inside, "hangi kat sorulmadı")
	_press(_office().screen, "%s 4   ·   %s" % [main.tr("UI_FLOOR"), main.tr("UI_OFFICE_NOTES") % 1])
	check(_office().n == 4 and not main.town.inside, "4. kattan başlanmadı: %d" % _office().n)
	step = 3
	wait = 3

func _step_3() -> void:
	_slay()
	step = 4
	wait = 3

func _step_4() -> void:
	_stand(main.exit_at)
	main.town.interact()
	keep = _office().parcel.duplicate(true)
	_press(_office().screen, main.tr("UI_OFFICE_DOWN") % 5)
	check(main.hero.journey.emanet.size() == keep["esyalar"].size(), "biten katın kolisi postalanmadı")
	step = 5
	wait = 3

func _step_5() -> void:
	gold = main.inventory.gold
	bag = main.inventory.bag.size()
	main.player.health.cheat = Callable()
	main.player.health.invulnerable = 0.0
	main.player.health.damage(1e9, 0.0)
	main.player.health.damage(1e9, 0.0)
	check(main.get_node("Ui/Son").visible, "ölüm ekranı açılmadı")
	main.get_node("Ui/Son")._retry()
	check(main.town.inside and _office().waiting, "ölünce iniş bitmeli")
	check(main.inventory.gold == gold + int(keep["altin"]) and main.inventory.bag.size() == bag + keep["esyalar"].size(), "düşünce yalnız o katın kolisi gitmeli: altın %d, eşya %d" % [main.inventory.gold - gold, main.inventory.bag.size() - bag])
	check(main.hero.journey.kat == 4, "en derin kat 4 kalmalı")
	main.save_game()
	check((Save.read()["kahraman"]["yolculuk"]["koli"] as Dictionary).is_empty(), "ölünce kayıtta kat kolisi kalmamalı")
	keep = {"mektup": main.hero.journey.letters.duplicate(), "altin": main.inventory.gold}
	var saved: Dictionary = Save.read()["kahraman"]["yolculuk"]
	check(int(saved["kat"]) == 4 and (saved["emanet"] as Array).is_empty(), "kayıtta en derin kat yok")
	main.hero.journey.emanet = [main.loot.make_item("nadir")] # Çanta doluyken kapanmış gibi.
	main.save_game()
	main.free()
	step = 6
	_boot()

# --- Kayıttan dönüş ---

func _step_6() -> void:
	main.road._cues.clear()
	var j: RefCounted = main.hero.journey
	check(j.kat == 4 and j.letters == keep["mektup"] and main.inventory.gold == keep["altin"], "kayıttan dönünce daire bilgisi değişti")
	check(j.emanet.is_empty(), "bekleyen koli açılışta verilmeli")
	check(main.hero.waypoints.has("MAP_020") and _office().waiting, "geçit taşı kayıtta kalmalı")
	step = 60
	main.town.travel("MAP_020")
	_press(_office().screen, "%s 4   ·   %s" % [main.tr("UI_FLOOR"), main.tr("UI_OFFICE_NOTES") % 1])
	wait = 3

## Kat biter, koli alınmadan oyun kapanır: açılışta koli çantadadır.
func _step_60() -> void:
	_slay()
	step = 61
	wait = 3

func _step_61() -> void:
	keep = _office().parcel.duplicate(true)
	check(not keep.is_empty(), "kat bitti, koli yok")
	gold = main.inventory.gold
	main.inventory.bag.clear()
	main.save_game()
	main.free()
	step = 62
	_boot()

func _step_62() -> void:
	main.road._cues.clear()
	var j: RefCounted = main.hero.journey
	check(main.inventory.gold == gold + int(keep["altin"]) and main.inventory.bag.size() + j.emanet.size() == keep["esyalar"].size(), "kapanınca alınmayan koli açılışta verilmeli: altın %d, eşya %d" % [main.inventory.gold - gold, main.inventory.bag.size()])
	check(j.koli.is_empty() and j.letters.has(keep["mektup"]), "koli bir kez verilmeli, mektubu deftere girmeli")
	check((Save.read()["kahraman"]["yolculuk"]["koli"] as Dictionary).is_empty(), "verilen koli kayıtta kalmamalı")
	main.get_node("Ui/Karakter").toggle()
	check(main.get_node("Ui/Karakter").find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == main.tr("UI_OFFICE_DEEPEST") % 4), "kahraman ekranında en derin kat yok")
	main.get_node("Ui/Karakter").toggle()
	main.town.travel("MAP_004")
	main.swarm_view.swarm.clear()
	step = 7
	wait = 3

# --- Tek çorap ve gizli bölge ---

func _step_7() -> void:
	_talk("DOLAP")
	check(main.get_node("Emanetler").caption.text == main.tr("TALE_DOLAP"), "çekmecenin etiketi okunmadı")
	main.traps.land.by["hikaye"].strike()
	step = 8
	wait = 110

func _step_8() -> void:
	_talk("CORAP")
	_talk("DOLAP_AC")
	check(main.map_id == "MAP_022" and not main.town.inside, "Kayıp Eşya açılmadı: " + main.map_id)
	step = 9
	wait = 3

func _step_9() -> void:
	check(main.get_node("Emanetler").caption.text == main.tr("SIGN_13"), "girişte 'Lütfen bekleyiniz' yazmalı")
	main.swarm_view.swarm.clear()
	var shelves: Array = main.traps.land.by["hikaye"].tale.shelves
	check(shelves.size() == 14, "%d raf yerleşti" % shelves.size())
	for shelf: Dictionary in shelves:
		_talk("K_" + String(shelf["ad"]))
		read.append(main.get_node("Emanetler").caption.text)
	check(read.all(func(line: String) -> bool: return line != "" and not line.begins_with("TALE_")), "sözü olmayan raf: %s" % str(read))
	check(main.hero.journey.heard.has("TALE_K_ES") and main.ground_loot.drops.size() >= 2, "çorabın eşi bir koli bırakmalı")
	_stand(main.exit_at)
	main.town.interact()
	check(main.town.inside and main.town.settlement.place == "MAP_019", "çıkış konağa varmalı")
	# Yirmi dört mektup.
	var journey: RefCounted = main.hero.journey
	main.road._cues.clear()
	while _office().missing_letter() != "":
		main.road.read_letter(_office().missing_letter())
	gold = main.hero.skill_points
	step = 10
	wait = 60 * 7

func _step_10() -> void:
	check(_office().closing._panel != null and paused, "koleksiyonun kapanışı açılmadı")
	check(main.hero.skill_points == gold + 2, "kapanışın ödülü verilmedi")
	_office().closing._t = 99.0
	step = 11
	wait = 2

func _step_11() -> void:
	_press(_office().closing, main.tr("LETTERS_CLOSE_DO"))
	check(main.road.letters._panel != null, "imzadan sonra defter açılmalı")
	main.road.letters.close()
	check(main.hero.journey.heard.has("LETTERS_ALL"), "kapanış kayda girmedi")
	step = 99
