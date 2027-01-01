extends SceneTree
## GEÇİCİ: görev yarıda ölüm / çıkış / zorluk / kapatma; daire; son sahne. Her adım gerçek sahne. -- <bölüm: gorev|corba|daire|son|zorluk|kayip>
const Save := preload("res://game/scripts/core/save.gd")
var main: Node
var n := 0
var wait := 0
var fails := 0
var part := ""
var co: Callable
var keep := {}

func check(ok: bool, text: String) -> void:
	print(("  ok " if ok else "  HATA ") + text)
	if not ok: fails += 1

func boot() -> void:
	if main: main.free()
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await frames(6)
	main.road._cues.clear()
	if main.road.act_screen._panel: main.road.act_screen.close()
	paused = false

func frames(k: int) -> void:
	for i in k: await process_frame

func zone(id: String) -> void:
	main.town.travel(id)
	await frames(3)

func die() -> void:
	var h: RefCounted = main.player.health
	h.invulnerable = 0.0
	h.cheat = Callable() if h.get("cheat") != null else h.cheat
	h.damage(1e9, 0.0)
	h.damage(1e9, 0.0)
	await frames(2)
	check(main.get_node("Ui/Son").visible, "ölüm ekranı")
	main.get_node("Ui/Son")._retry()
	paused = false
	await frames(2)

func things(id: String) -> Array:
	return main.get_node("Emanetler").things.filter(func(t: Dictionary) -> bool: return t["id"] == id)

func take(id: String, many: int) -> void:
	for k in many:
		var t: Dictionary = things(id)[0]
		main.town._place(t["at"])
		main.player.health.invulnerable = 5.0
		await frames(2)
		if t["kullan"]:
			if main.town.near != "nesne": print("     near: ", main.town.near)
			main.town.interact()
			await frames(2)

func q(id: String) -> String: return "%s %d" % [main.quests.status(id), main.quests.progress(id)]

func slay() -> void:
	var s: RefCounted = main.swarm_view.swarm
	for i in range(s.count() - 1, -1, -1):
		if i < s.count():
			s.mind[i].erase("dokunulmaz")
			s._remove(i, false)

func _process(_d: float) -> bool:
	n += 1
	if n == 1:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		part = OS.get_cmdline_user_args()[0]
		run()
	return false

func run() -> void:
	await boot()
	main.player.health.setup(5000.0) if part != "x" else null
	for b: String in ["BOS_001", "BOS_002", "BOS_003"] + (["BOS_004"] if part in ["daire", "kayip"] else []): main.hero.journey.mark(main.hero.journey.bosses, b)
	main.hero.waypoints = ["MAP_009", "MAP_011", "MAP_015", "MAP_003", "MAP_017", "MAP_019", "MAP_004", "MAP_006", "MAP_005"]
	await call(part)
	print("SONUC %s: %d hata" % [part, fails])
	quit()

# ---------------- görevler
func gorev() -> void:
	for row: Array in [["QST_020", "MAP_004", 5, "MAP_006"], ["QST_022", "MAP_006", 6, "MAP_004"], ["QST_023", "MAP_005", 3, "MAP_004"], ["QST_016", "MAP_003", 3, "MAP_004"]]:
		var id: String = row[0]
		var total: int = row[2]
		print("== ", id)
		main.quests.accept(id)
		await zone(row[1])
		main.swarm_view.swarm.clear()
		check(things(id).size() == total, "%d nesne (%d)" % [total, things(id).size()])
		await take(id, 1)
		check(q(id) == "aktif 1", "1 alındı: " + q(id))
		await die()
		check(main.town.inside and q(id) == "aktif 1", "ölünce ilerleme: " + q(id))
		await zone(row[1])
		check(main.map_id == row[1] and things(id).size() == total - 1, "ölüp dönünce kalan %d" % things(id).size())
		await zone(row[3])
		await zone(row[1])
		main.swarm_view.swarm.clear()
		check(things(id).size() == total - 1, "bölgeden çıkıp dönünce kalan %d" % things(id).size())
		await take(id, 1)
		main.save_game()
		await boot()
		check(q(id) == "aktif 2", "kapatıp açınca: " + q(id))
		await zone(row[1])
		main.swarm_view.swarm.clear()
		check(things(id).size() == total - 2, "açınca kalan %d" % things(id).size())
		main.hero.attempts = ["normal", "kabus", "cehennem"]
		main.save_game()
		Save.change_tier("kabus")
		await boot()
		check(main.hero.difficulty == "kabus" and main.quests.status(id) == "yok", "kâbusta görev ayrı: " + q(id))
		main.save_game()
		Save.change_tier("normal")
		await boot()
		check(q(id) == "aktif 2", "normale dönünce: " + q(id))
		await zone(row[1])
		main.swarm_view.swarm.clear()
		await take(id, things(id).size())
		check(q(id) == "hazir %d" % total, "bitti: " + q(id))
		main.save_game()
		await boot()
		check(main.quests.status(id) == "hazir" and main.quests.offer_of(main.quests.receiver(id)) == id, "hazır, teslim edilir")
		await zone(row[1])
		await frames(5)
		if id == "QST_016": check(main.traps.list.filter(func(t: Dictionary) -> bool: return t.has("hat")).all(func(t: Dictionary) -> bool: return t.get("kapali", false) or t.get("sus", false)), "vagonlar kapalı %s" % [main.traps.list.filter(func(t: Dictionary) -> bool: return t.has("hat")).map(func(t: Dictionary) -> Array: return t.keys())])
		if id == "QST_023": check(main.traps.land.by["durus"].shut, "duruş kapalı")
		var gold: int = main.inventory.gold
		check(main.quests.turn_in(id, main.hero, main.inventory, main.loot) and main.inventory.gold - gold == int(main.quests.defs[id]["odul"]["altin"]), "ödül")
		main.save_game()

func corba() -> void:
	main.quests.accept("QST_018")
	check(main.quests.carried() == "QST_018", "tas elde")
	await zone("MAP_017")
	main.swarm_view.swarm.clear()
	await frames(120)
	var left: float = main.quests.state["QST_018"]["kalan"]
	check(left < 149.0 and left > 145.0, "soğuyor %.1f" % left)
	main.save_game()
	await boot()
	check(absf(float(main.quests.state["QST_018"]["kalan"]) - left) < 0.5 and main.quests.carried() == "QST_018", "kapatınca süre %.1f" % main.quests.state["QST_018"]["kalan"])
	await zone("MAP_004")
	await frames(60)
	check(absf(float(main.quests.state["QST_018"]["kalan"]) - left) < 0.5, "başka bölgede soğumaz")
	await zone("MAP_017")
	main.swarm_view.swarm.clear()
	check(things("QST_018").size() == 1, "sofra")
	await die()
	print("     ölünce: ", main.quests.state["QST_018"], " caption: ", main.get_node("Emanetler").caption.text)
	check(main.quests.state["QST_018"].has("bos"), "ölünce dökülür")
	main.save_game()
	await boot()
	check(main.quests.state["QST_018"].has("bos") and main.quests.carried() == "", "boş tas kayıtta")
	await zone("MAP_017")
	check(things("QST_018").is_empty(), "boş tasla sofra yok")
	main.town.travel("MAP_015")
	await frames(2)
	main.player.position = main.town.settlement.hearth + Vector3(0, 0, 2.0)
	await frames(3)
	check(main.quests.carried() == "QST_018", "ocakta doldu")
	await zone("MAP_017")
	main.swarm_view.swarm.clear()
	# süre bitimi
	main.quests.state["QST_018"]["kalan"] = 0.05
	await frames(10)
	check(main.quests.state["QST_018"].has("bos") and main.get_node("Emanetler").caption.text == main.tr("QST_018_COLD"), "soğuma sözü: " + main.get_node("Emanetler").caption.text)
	main.town.travel("MAP_011")
	await frames(2)
	print("     MAP_011 ocak ", main.town.settlement.hearth)
	main.town.travel("MAP_015")
	await frames(2)
	main.player.position = main.town.settlement.hearth + Vector3(0, 0, 2.0)
	await frames(3)
	await zone("MAP_017")
	main.swarm_view.swarm.clear()
	await take("QST_018", 1)
	check(q("QST_018") == "hazir 1" and main.quests.carried() == "", "sofraya kondu " + q("QST_018"))

func daire() -> void:
	var o: Node = main.road.office
	main.quests.accept("QST_026")
	await zone("MAP_019")
	await frames(3)
	await zone("MAP_020")
	check(o.n == 1 and o.running(), "1. kat")
	# kat ortasında kapatma
	var s: RefCounted = main.swarm_view.swarm
	for k in 3: s._remove(s.count() - 1, false)
	main.save_game()
	await boot()
	o = main.road.office
	check(main.town.inside and o.n == 0 and main.hero.journey.kat == 0 and main.hero.waypoints.has("MAP_020"), "kat ortasında kapatınca köyde, kat kaydı 0")
	await zone("MAP_020")
	check(o.n == 1, "yeniden 1. kat %d" % o.n)
	# kat ortasında dönüş tomarı, geri dönüş
	s = main.swarm_view.swarm
	for k in 3: s._remove(s.count() - 1, false)
	await frames(2)
	var sent: int = o.sent
	var seed_: int = main.map_seed
	main.inventory.portals = 5
	main.town.use_portal()
	await frames(3)
	check(main.town.inside and o.running(), "kapıyla konakta")
	main.town.use_portal()
	await frames(3)
	check(not main.town.inside and o.sent == sent and main.map_seed == seed_, "kata dönüldü, sayı aynı")
	main.town.use_portal()
	await frames(2)
	await zone("MAP_020")
	check(o.sent == sent and main.map_seed == seed_, "taştan dönüşte de kat aynı (sent %d / %d)" % [o.sent, sent])
	# QST_017 açıkken taştan dönüş
	main.quests.accept("QST_017")
	main.town.use_portal()
	await frames(2)
	await zone("MAP_020")
	check(main.map_seed == seed_ and o.sent == sent, "QST_017 açıkken taştan dönüş katı bozmaz (türler %s)" % [o.kinds])
	main.quests.state.erase("QST_017")
	# ölüm kat ortasında
	var gold: int = main.inventory.gold
	await die()
	check(main.town.inside and not o.running() and main.inventory.gold == gold, "kat ortasında ölüm: altın aynı")
	# düştükten sonra kapıdan
	main.town.use_portal()
	await frames(2)
	check(main.town.travel_screen._panel != null, "ölümden sonra kapı düğmesi yol ekranını açar")
	if main.town.travel_screen._panel: main.town.travel_screen.close()
	await zone("MAP_020")
	check(o.n == 1 and o.running(), "yeniden 1. kat")
	slay()
	await frames(3)
	check(o.cleared and not o.parcel.is_empty() and main.exit_at != Vector3.INF, "kat bitti, koli")
	check(main.quests.status("QST_026") == "hazir", "görev hazır")
	# koli varken ölüm
	await die()
	check(o.parcel.is_empty() and main.hero.journey.emanet.is_empty(), "biten katta ölünce koli gider")
	await zone("MAP_020")
	slay()
	await frames(3)
	var par: Dictionary = o.parcel.duplicate(true)
	gold = main.inventory.gold
	# koli varken taştan başka bölge
	await zone("MAP_004")
	check(not main.hero.journey.koli.is_empty(), "koli yolda durur")
	main.player.health.invulnerable = 9.0
	await die()
	var lost := int(gold * 0.2)
	print("     altın %d -> %d, koli altını %d" % [gold, main.inventory.gold, par["altin"]])
	check(main.hero.journey.koli.is_empty() and main.inventory.gold == gold - int(gold * main.get_node("Olum").share if main.has_node("Olum") else lost) + int(par["altin"]), "başka bölgede ölüp konağa dönünce koli verildi")
	# zorluk değişimi koli varken
	await zone("MAP_020")
	slay()
	await frames(3)
	par = o.parcel.duplicate(true)
	gold = main.inventory.gold
	var bag: int = main.inventory.bag.size()
	main.hero.attempts = ["normal", "kabus", "cehennem"]
	main.save_game()
	Save.change_tier("kabus")
	await boot()
	o = main.road.office
	check(main.hero.journey.kat == 0 and main.inventory.gold == gold + int(par["altin"]) and main.inventory.bag.size() == bag + par["esyalar"].size(), "zorluk değişince koli bir kez verildi, kat 0 (%d)" % main.hero.journey.kat)
	main.save_game()
	Save.change_tier("normal")
	await boot()
	o = main.road.office
	check(main.hero.journey.kat == 1 and main.inventory.gold == gold + int(par["altin"]), "geri dönünce kat 1, altın tek")
	# 5. kat salonu
	o.next = 5
	o._picked = true
	main.quests.accept("QST_030")
	await zone("MAP_020")
	check(o.n == 5 and o.hall.here and main.swarm_view.swarm.boss_index() >= 0, "5. kat salonu")
	check(main.exit_at == Vector3.INF, "makine durmadan çıkış yok")
	slay()
	await frames(5)
	check(o.cleared and main.exit_at == Vector3.INF and main.hero.journey.bosses.has("BOS_005") and main.quests.status("QST_030") == "hazir", "makine durdu, kapı bekler")
	main.save_game()
	await frames(60 * 10)
	check(main.exit_at != Vector3.INF, "kapı açıldı")
	par = o.parcel.duplicate(true)
	gold = main.inventory.gold
	await boot()
	o = main.road.office
	check(main.inventory.gold == gold + int(par["altin"]) and main.hero.journey.kat == 5, "salonda kapatınca koli açılışta")
	check(main.quests.status("QST_030") == "hazir" and main.quests.status("QST_026") in ["hazir"], "görevler")
	# 6. katın girişleri
	await zone("MAP_019")
	main.town.travel("MAP_020")
	await frames(2)
	check(o.screen.is_open(), "hangi kat")
	var names: Array = o.screen.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	print("     ", names)
	o.screen.close()
	await frames(2)
	check(main.town.inside and not paused, "vazgeçilir")
	main.town.travel("MAP_020")
	o.screen.close()
	o.start(4)
	await frames(3)
	check(o.n == 4, "4. kat")
	slay()
	await frames(3)
	o.go_down()
	await frames(3)
	check(o.n == 5 and o.hall.here, "4'ten 5'e iniş salon")
	# salonda makine ölürken kahraman da ölür
	slay()
	await frames(30)
	await die()
	check(o.parcel.is_empty() and main.town.inside and not o.hall.opens(0.0), "salonda ölüm")
	await frames(60 * 10)
	check(main.town.inside and not main.exit_marker.visible, "konakta merdiven görünmez")
	await zone("MAP_004")
	check(o.n == 0 and main.town.place_name().find("Floor") < 0, "daire dışı ad: " + main.town.place_name())

func son() -> void:
	var p: Node3D = main.road.last_post
	main.quests.accept("QST_024")
	await arena()
	var s: RefCounted = main.swarm_view.swarm
	s.hit(s.boss_index(), 1e9)
	await frames(60 * 5)
	check(p.state == p.OFFERED, "koli bekler")
	main.inventory.portals = 5
	main.town.use_portal()
	await frames(5)
	main.town.use_portal()
	await frames(5)
	check(p.state == p.OFFERED and things("LETTER_DELIVER").size() == 1, "kapıyla gidip dönünce sahne durur")
	main.save_game()
	await boot()
	p = main.road.last_post
	check(not main.hero.journey.bosses.has("BOS_004") and main.quests.status("QST_024") == "aktif" and main.hero.journey.deneme == 0, "teslimden önce kapatınca dövüş baştan")
	await arena()
	s = main.swarm_view.swarm
	s.hit(s.boss_index(), 1e9)
	await frames(60 * 5)
	await die()
	check(main.town.fallen == "MAP_021" and not paused, "teslim beklerken ölüm: konakta")
	await zone("MAP_021")
	check(p.state == p.OFFERED and s.boss_index() >= 0 and things("LETTER_DELIVER").size() == 1, "dönünce Müdür hâlâ diz çökmüş")
	await take("LETTER_DELIVER", 1)
	check(p.state == p.TAKING, "teslim alınıyor")
	main.town.use_portal()
	await frames(60 * 4)
	check(main.town.inside and p.state == p.TAKING and not paused, "alırken kapıdan çıkınca bekler")
	main.town.use_portal()
	await frames(60 * 3)
	check(p.state == p.STORY and p.screen._panel != null, "dönünce hikâye")
	# hikâye sırasında kapatma
	main.save_game()
	await boot()
	p = main.road.last_post
	check(not main.hero.journey.bosses.has("BOS_004") and main.hero.journey.deneme == 0 and not main.hero.attempts.has("kabus"), "hikâye sırasında kapatınca baştan (hiçbir şey yarım yazılmaz)")
	await arena()
	s = main.swarm_view.swarm
	s.hit(s.boss_index(), 1e9)
	await frames(60 * 5)
	await take("LETTER_DELIVER", 1)
	await read(p)
	await frames(3)
	check(main.hero.journey.bosses.has("BOS_004") and main.quests.status("QST_024") == "hazir" and main.hero.attempts.has("kabus") and main.hero.journey.deneme == 1, "bitti: %s %s" % [main.hero.attempts, main.hero.journey.deneme])
	# kapanış sözü çıkmadan kapatma
	await boot()
	check(main.hero.journey.bosses.has("BOS_004") and main.hero.attempts == ["normal", "kabus"] and main.quests.status("QST_024") == "hazir", "hemen kapatınca kazanım kayıtta")
	await frames(60 * 12)
	print("     kapanış ekranı açılışta: ", main.road.act_screen._key if main.road.act_screen._panel else "yok", "  görüldü ", main.hero.journey.seen)
	# ikinci ve üçüncü deneme
	for row: Array in [["kabus", ""], ["cehennem", "iade"], ["cehennem", "teslim"]]:
		if main.hero.difficulty != row[0]:
			main.save_game()
			Save.change_tier(row[0])
			await boot()
			check(main.hero.difficulty == row[0], "deneme " + row[0])
			check(main.hero.journey.bosses.is_empty() and main.quests.state.is_empty() and main.hero.waypoints == ["MAP_009"] and main.hero.journey.kat == 0, "denemenin başı boş: %s %s" % [main.hero.journey.bosses, main.hero.waypoints])
			for b: String in ["BOS_001", "BOS_002", "BOS_003"]: main.hero.journey.mark(main.hero.journey.bosses, b)
		p = main.road.last_post
		if main.road.act_screen._panel: main.road.act_screen.close()
		main.road._cues.clear()
		await arena()
		s = main.swarm_view.swarm
		s.hit(s.boss_index(), 1e9)
		await frames(60 * 5)
		await take("LETTER_DELIVER", 1)
		if row[1] != "":
			check(p.screen._choosing, "seçim sayfası")
			await frames(90)
			p.screen.pick(row[1])
		await read(p)
		await frames(60 * 12)
		print("     kapanış: ", main.road.act_screen._key if main.road.act_screen._panel else "yok", " son=", main.hero.journey.son, " deneme=", main.hero.journey.deneme, " denemeler=", main.hero.attempts)
		check(main.hero.journey.son == row[1], "son yazıldı " + row[1])
		if main.road.act_screen._panel: main.road.act_screen.close()
		check(main.exit_at != Vector3.INF and main.town.next_place() == "MAP_019", "yol eve: %s" % main.town.next_place())
		main.save_game()
		await boot()
		check(main.hero.journey.son == row[1], "son kayıtta")
		main.town.travel("MAP_019")
		await frames(3)
		var who: Array = main.town.people.map(func(x: Dictionary) -> String: return x["veri"]["id"])
		print("     konakta: ", who, " QST_025: ", main.quests.status("QST_025"))

func read(p: Node3D) -> void:
	var guard := 0
	while p.state != p.OVER and guard < 6000:
		guard += 1
		if p.screen._panel and p.screen.done(): p.screen.skip()
		await frames(1)
	check(p.state == p.OVER, "hikâye okundu")

func arena() -> void:
	main.load_map("MAP_021")
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.player.health.setup(1e6)
	await frames(6)

func kayip() -> void:
	var o: Node = main.road.office
	main.hero.journey.mark(main.hero.journey.heard, "TALE_CORAP")
	await zone("MAP_004")
	o.open_drawer()
	await frames(4)
	check(main.map_id == "MAP_022" and not main.town.inside, "girildi")
	print("     söz: ", main.get_node("Emanetler").caption.text, " ad: ", main.swarm_view.swarm.title.filter(func(t: String) -> bool: return t != ""))
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	check(tale.shelves.size() == 14, "%d raf" % tale.shelves.size())
	main.swarm_view.swarm.clear()
	# okunmadan ölüm
	await die()
	check(main.town.fallen == "MAP_022", "ölünce düşülen yer")
	main.town.travel_screen.open()
	await frames(1)
	print("     yol ekranı: ", main.town.travel_screen._stops.map(func(x: Dictionary) -> String: return x["harita"]))
	main.town.travel_screen.close()
	await zone("MAP_022")
	check(main.map_id == "MAP_022" and not main.town.inside, "düşülen yere dönüldü")
	for k in 2:
		tale = main.traps.land.by["hikaye"].tale
		for shelf: Dictionary in tale.shelves:
			if shelf["ad"] == "ES":
				var before: int = main.ground_loot.drops.size()
				tale._pair(shelf)
				check(main.ground_loot.drops.size() - before == (2 if k == 0 else 0), "%d. kez çift: %d ganimet" % [k + 1, main.ground_loot.drops.size() - before])
	main.save_game()
	await boot()
	check(main.hero.journey.heard.has("TALE_K_ES") and main.hero.journey.heard.has("TALE_CORAP"), "kayıtta")
	await zone("MAP_004")
	main.road.office.open_drawer()
	await frames(4)
	check(main.map_id == "MAP_022", "sonra yine girilir")

## Boss ölür, sessizlik bitmeden oyun kapanır: kapanış ekranı, yol, kayıt.
func sessiz() -> void:
	for row: Array in [["MAP_018", "BOS_003", "ACT_3_CLOSE", "QST_019"]]:
		main.hero.journey.bosses.clear()
		for b: String in ["BOS_001", "BOS_002"]: main.hero.journey.mark(main.hero.journey.bosses, b)
		main.hero.journey.seen.erase(row[2])
		main.quests.accept(row[3])
		main.load_map(row[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		await frames(6)
		slay()
		await frames(60)
		print("     1 sn sonra ekran: ", main.road.act_screen._panel != null, " görüldü: ", main.hero.journey.seen)
		main._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		await boot2()
		await frames(60 * 20)
		check(main.hero.journey.bosses.has(row[1]) and main.quests.status(row[3]) == "hazir", "boss ve görev kayıtta")
		check(main.road.act_screen._panel != null, "%s açılışta gösterilir (görüldü listesi: %s)" % [row[2], main.hero.journey.seen])
		print("     yeni konak açık: ", main.town.travel_screen._new_hub())

func boot2() -> void:
	main.free()
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await frames(3)

## Kâbus ve Cehennem'de daire ve görev: ayrı ilerleme, güç, şerhler.
func zorluk() -> void:
	main.hero.attempts = ["normal", "kabus", "cehennem"]
	main.hero.journey.mark(main.hero.journey.bosses, "BOS_004")
	main.hero.journey.kat = 7
	main.quests.accept("QST_026")
	main.save_game()
	for id: String in ["kabus", "cehennem", "normal"]:
		Save.change_tier(id)
		await boot()
		var j: RefCounted = main.hero.journey
		print("  ", id, " kat ", j.kat, " boss ", j.bosses, " geçit ", main.hero.waypoints, " QST_026 ", main.quests.status("QST_026"), " QST_031 verilir mi: ", main.quests.tier)
		check(j.kat == (7 if id == "normal" else 0), "kat ayrı")
		if id != "normal":
			check(not main.hero.waypoints.has("MAP_020") and main.quests.offer_of("NPC_012") == "", "daire kapalı")
			for b: String in ["BOS_001", "BOS_002", "BOS_003", "BOS_004"]: j.mark(j.bosses, b)
			check(main.quests.offer_of("NPC_012") == "QST_026", "boss sonrası açılır")
			check(main.quests.offer_of("NPC_005") != "", "orman görevleri var %s" % main.quests.offer_of("NPC_005"))
			main.quests.accept("QST_026")
			await frames(3)
			await zone("MAP_020")
			check(main.road.office.n == 1, "1. kat")
			print("     güç ", main.swarm_view.swarm.power, " hasar ", main.swarm_view.swarm.damage_power, " ganimet sv ", main.loot.level)
			slay()
			await frames(3)
			check(j.kat == 1 and main.quests.status("QST_026") == "hazir", "kat 1")
			main.save_game()

## QST_031: Kâbus, taş, dövüş, çıkış, yeniden giriş, kapatma; QST_025 dört bölge; QST_015/017/021 bölge boşalınca.
func ev() -> void:
	check(main.quests.offer_of("NPC_005") != "QST_031", "normalde verilmez")
	main.hero.attempts = ["normal", "kabus"]
	main.save_game()
	Save.change_tier("kabus")
	await boot()
	main.player.health.setup(1e6)
	for b: String in ["BOS_001", "BOS_002"]: main.hero.journey.mark(main.hero.journey.bosses, b)
	for id: String in ["QST_010", "QST_013", "QST_014"]: main.quests.state[id] = {"durum": "bitti", "sayi": 1}
	check(main.quests.offer_of("NPC_005") == "QST_031", "kâbusta verilir: " + main.quests.offer_of("NPC_005"))
	main.quests.accept("QST_031")
	main.town.travel("MAP_011")
	await frames(5)
	check(main.hero.waypoints.has("MAP_031"), "taş uyandı")
	await zone("MAP_031")
	check(main.swarm_view.swarm.boss_index() >= 0, "ev orada")
	await die()
	await zone("MAP_031")
	check(main.map_id == "MAP_031" and main.swarm_view.swarm.boss_index() >= 0, "ölünce dönülür")
	slay()
	for k in 660:
		if main.road.act_screen._panel: main.road.act_screen.close()
		await frames(1)
	check(main.quests.status("QST_031") == "hazir" and main.exit_at != Vector3.INF and main.town.next_place() == "MAP_011", "ev oturdu, yol konağa: %s" % main.town.next_place())
	main.town._place(main.exit_at)
	await frames(2)
	check(main.town.near == "cikis", "çıkış düğmesi: " + main.town.near)
	main.town.interact()
	await frames(3)
	check(main.town.settlement.place == "MAP_011", "konakta")
	main.save_game()
	await boot()
	check(main.quests.status("QST_031") == "hazir" and main.hero.journey.bosses.has("BOS_006"), "kayıtta")
	await zone("MAP_031")
	check(main.swarm_view.swarm.boss_index() >= 0, "yeniden gelince ev yine ayakta")
	main.quests.accept("QST_025")
	for m: String in ["MAP_001", "MAP_002", "MAP_003", "MAP_004"]:
		await zone(m)
		main.swarm_view.swarm.clear()
		check(things("QST_025").size() == 1, m + " pul")
		await take("QST_025", 1)
		await zone("MAP_016")
		await zone(m)
		check(things("QST_025").is_empty(), m + " ikinci pul yok")
	check(q("QST_025") == "hazir 4", q("QST_025"))
	for row: Array in [["QST_015", "MAP_003", "ENM_020"], ["QST_017", "MAP_003", "ENM_022"], ["QST_021", "MAP_004", "ENM_031"]]:
		main.quests.accept(row[0])
		var turns := 0
		while main.quests.status(row[0]) == "aktif" and turns < 12:
			turns += 1
			await zone(row[1])
			var s: RefCounted = main.swarm_view.swarm
			for i in range(s.count() - 1, -1, -1):
				if i < s.count() and s.kind[i] == row[2]: s._remove(i, false)
			await frames(3)
			if row[0] == "QST_015": await take(row[0], things(row[0]).size())
			main.town.travel("MAP_015")
			await frames(2)
		check(main.quests.status(row[0]) == "hazir", "%s %d gidişte bitti (%s)" % [row[0], turns, q(row[0])])

func serh() -> void:
	main.hero.journey.mark(main.hero.journey.bosses, "BOS_004")
	main.hero.waypoints.append("MAP_020")
	var o: Node = main.road.office
	for id: String in ["SERH_BAKIM"]:
		for turn in 4:
			o.next = 3
			o.order = [id]
			main.load_map("MAP_020")
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.town._place(main.start_at)
			main.player.health.invulnerable = 1e6
			await frames(40)
			var s: RefCounted = main.swarm_view.swarm
			var good := false
			var note := ""
			match id:
				"SERH_BAKIM":
					var before: int = s.omens.size()
					o.notes.arm(main.start_at + Vector3(0, 0, -3))
					var all: Array = main.room.painted.props.values()
					for list: Array in all:
						for p: Dictionary in list: if (load("res://game/scripts/wreck/breakables.gd") as GDScript).kind_of(p) != "" and s.omens.size() < 4: main.arsenal_view.arsenal.props.hit(p, 999.0, Vector3.RIGHT)
					await frames(3)
					good = s.omens.size() > before + 1
					note = "%d patlama" % s.omens.size()
				"SERH_KATLAMA":
					good = range(s.count()).all(func(i: int) -> bool: return s.traits[i].has("zirhli") and not s.traits[i].has("isinlanan")) and not s.kind.has("ENM_036")
				"SERH_TAKSA":
					main.ground_loot.clear()
					slay()
					await frames(3)
					var gold: int = main.ground_loot.drops.filter(func(d: Dictionary) -> bool: return d["veri"]["tur"] == "altin").size()
					good = gold == 0 and o.parcel["altin"] == 0 and o.parcel["esyalar"].size() >= 4
					note = "yerde altın %d, ganimet %d, koli %d eşya" % [gold, main.ground_loot.drops.size(), o.parcel["esyalar"].size()]
				"SERH_GECIKME": good = is_equal_approx(main.room.interval, 3.5)
				"SERH_TAAHHUT":
					var packs := {}
					for i: int in s.count(): packs[s.pack[i]] = maxi(packs.get(s.pack[i], 0), s.champion[i])
					good = packs.values().all(func(r: int) -> bool: return r > 0)
					note = str(packs.values())
				"SERH_YAK": good = main.traps.land.by.has("kul_yagmuru") and s.kind.has("ENM_033")
			check(good, "%s %s %s" % [id, note, o.kinds])
			o.parcel = {}
