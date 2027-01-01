extends SceneTree
## Arayüz ekranlarının oyun içi resimleri: `bash tools/vitrin_arayuz.sh <ekran,ekran|hepsi> <klasör> [dokun] [MAP_xxx] [yazi=2] [renk=1]`.
## Ekranlar: baslik ayar okunur grafik1-5 tehlike emek emek_metin (KLAVYE=1: klavye çerçevesiyle) hud borc (KAHRAMAN=CHR_005) canta canta2 karakter yetenek yetenek2 gorev gorev2 satici sandik gecit tus ipucu kol yok (arayüzsüz: çizim farkı için) harita harita2 acilis kapanis gecit2 mektup (4. perde: acilis4 gecit4 konakgorev4 konak4 soz4 memur4 yusuf4 elif4 satici4 defter4) (3. perde: acilis3 kapanis3 gecit3 konakgorev3 soz3 mektup3 corba) konakgorev soz olum seviye bolge boss. Her resimde o andaki çizim çağrısını da yazar.

const ALL := ["satici2", "sandik2", "raf2", "hud", "bolge", "seviye", "canta", "canta2", "karakter", "yetenek", "yetenek2", "gorev", "gorev2", "satici", "sandik", "gecit", "dustu", "tus", "ayar", "okunur", "grafik1", "grafik2", "grafik3", "grafik4", "grafik5", "emek", "harita", "harita2", "tezgah", "kumar", "kahraman", "yeni", "yetenek3", "boss", "ipucu", "kol", "acilis", "kapanis", "gecit2", "mektup", "konakgorev", "soz", "olum", "canta_kilit", "satici_kilit", "satici_geri", "geride", "canta_cok", "canta_suz", "satici_cok", "sandik_cok", "tezgah_cok"]

var main: Node
var n := 0
var at := -1
var list: Array = []
var args: PackedStringArray
var wait := 0

func _fill() -> void:
	var bag: RefCounted = main.inventory
	bag.gold = 1240
	bag.scrolls = 3
	bag.belt.assign(["can", "can", "can", "mana"])
	for row: Array in [["ITM_009", "nadir"], ["ITM_010", "siradan"], ["ITM_011", "siradan"], ["ITM_003", "buyulu"], ["ITM_021", "set"], ["ITM_005", "buyulu"], ["ITM_002", "siradan"], ["ITM_019", "benzersiz"]]:
		var item := {"item": row[0], "nadirlik": row[1], "ekler": [["AFX_002", 0.05], ["AFX_001", 0.08]] if row[1] in ["buyulu", "nadir"] else [], "tanimli": true}
		bag.equipped[bag.slot_for(item)] = item
	for row: Array in [["ITM_014", "benzersiz"], ["ITM_016", "benzersiz"], ["ITM_004", "nadir"], ["ITM_012", "siradan"], ["ITM_013", "buyulu"], ["ITM_007", "buyulu"], ["ITM_001", "siradan"], ["ITM_020", "set"], ["ITM_008", "nadir"]]:
		bag.add({"item": row[0], "nadirlik": row[1], "ekler": [["AFX_005", 0.1]], "tanimli": row[0] != "ITM_004"})
	for id: String in ["ITM_015", "ITM_017", "ITM_018", "ITM_006", "ITM_022"]:
		main.stash.add({"item": id, "nadirlik": "benzersiz" if id < "ITM_019" and id != "ITM_006" else "siradan", "ekler": [], "tanimli": true})
	bag.changed.emit()
	main.hero.level = 7
	main.hero.xp = main.hero.required() * 0.62
	main.hero.points = 3
	main.hero.skill_points = 2
	var book: RefCounted = main.skill_view.book
	book.ranks = {"SKL_001": 3, "SKL_022": 1, "SKL_019": 2, "SKL_020": 1, "SKL_031": 1, "SKL_050": 1}
	book.slots.assign(["SKL_001", "SKL_019", "SKL_031", "SKL_050"])
	if main.class_id == "CHR_002":
		book.ranks = {"SKL_100": 3, "SKL_110": 2, "SKL_120": 1, "SKL_101": 2, "SKL_103": 1, "SKL_122": 1}
		book.slots.assign(["SKL_100", "SKL_110", "SKL_103", "SKL_120"])
		bag.equipped["silah"] = {"item": "ITM_145", "nadirlik": "nadir", "ekler": [["AFX_002", 0.05]], "tanimli": true}
		bag.changed.emit()
	if main.class_id == "CHR_003":
		book.ranks = {"SKL_140": 3, "SKL_141": 2, "SKL_143": 1, "SKL_142": 1, "SKL_150": 2, "SKL_151": 1, "SKL_160": 1, "SKL_161": 1}
		book.slots.assign(["SKL_140", "SKL_141", "SKL_151", "SKL_160"])
		bag.equipped["silah"] = {"item": "ITM_154", "nadirlik": "nadir", "ekler": [["AFX_002", 0.05]], "tanimli": true}
		bag.changed.emit()
	if main.class_id == "CHR_004":
		book.ranks = {"SKL_180": 3, "SKL_181": 2, "SKL_182": 1, "SKL_190": 2, "SKL_191": 1, "SKL_193": 1, "SKL_200": 1, "SKL_201": 1}
		book.slots.assign(["SKL_180", "SKL_190", "SKL_191", "SKL_200"])
		bag.equipped["silah"] = {"item": "ITM_165", "nadirlik": "nadir", "ekler": [["AFX_002", 0.05]], "tanimli": true}
		bag.changed.emit()
	if main.class_id == "CHR_005":
		book.ranks = {"SKL_220": 3, "SKL_221": 2, "SKL_222": 1, "SKL_224": 1, "SKL_230": 2, "SKL_231": 1, "SKL_240": 1, "SKL_241": 1}
		book.slots.assign(["SKL_220", "SKL_221", "SKL_230", "SKL_241"])
		bag.equipped["silah"] = {"item": "ITM_175", "nadirlik": "nadir", "ekler": [["AFX_002", 0.05]], "tanimli": true}
		bag.changed.emit()
	main.quests.state = {"QST_001": {"durum": "aktif", "sayi": 9}, "QST_002": {"durum": "bitti", "sayi": 3}, "QST_003": {"durum": "hazir", "sayi": 10}}
	main.hero.waypoints = ["MAP_009", "MAP_001"]

func _open(what: String) -> void:
	var ui: Node = main.get_node("Ui")
	match what:
		"canta_cok", "canta_suz", "satici_cok", "sandik_cok", "tezgah_cok": # Yüzlerce eşya: kaydırılmış, süzülmüş ızgara.
			for bag: RefCounted in [main.inventory, main.stash]:
				for k in 300:
					var item: Dictionary = main.loot.make_item(["siradan", "buyulu", "nadir", "set", "benzersiz"][k % 5], 10 + k % 40)
					item["tanimli"] = k % 9 != 0
					bag.add(item)
				for k in 20:
					bag.add(main.loot.make_gem("tas"))
			if what.begins_with("canta"):
				ui.get_node("Envanter").toggle()
				ui.get_node("Envanter").set_meta("canta", 1000.0)
				ui.get_node("Envanter").select({"sira": 60})
				if what == "canta_suz":
					ui.get_node("Envanter")._filter("taki")
			elif what == "tezgah_cok":
				main.town.screen.bench.set_meta("esya", 3000.0)
				main.town.screen.bench._page = "yuva"
				main.town.screen.bench.open()
				main.town.screen.bench.set_meta("esya", 3000.0)
				main.town.screen.bench._rebuild()
			else:
				main.town.screen.open(what.get_slice("_", 0))
				main.town.screen.set_meta("canta", 800.0)
				main.town.screen.set_meta("sandik", 2000.0)
				main.town.screen._refresh()
		"canta", "canta2":
			ui.get_node("Envanter").toggle()
			if what == "canta2":
				ui.get_node("Envanter").select({"sira": 0})
		"karakter": ui.get_node("Karakter").toggle()
		"yetenek", "yetenek2", "yetenek3":
			ui.get_node("Agac").toggle()
			if what == "yetenek2":
				ui.get_node("Agac").select({"CHR_001": "SKL_001", "CHR_002": "SKL_110", "CHR_004": "SKL_190", "CHR_005": "SKL_221"}.get(main.class_id, "SKL_141"))
			elif what == "yetenek3":
				ui.get_node("Agac").select({"CHR_001": "SKL_036", "CHR_002": "SKL_117", "CHR_004": "SKL_196", "CHR_005": "SKL_237"}.get(main.class_id, "SKL_157"))
		"sifirla", "sifirla2": # Altınla puan sıfırlama: önce bedel, sonra kâğıttan kalkan izler.
			main.hero.reset_used = true
			main.inventory.gold = 90000
			for id: String in ["SKL_019", "SKL_030", "SKL_032", "SKL_001"]:
				main.skill_view.book.raise(id, 1)
			ui.get_node("Agac").toggle()
			if what == "sifirla2":
				ui.get_node("Agac")._reset()
				ui.get_node("Agac")._reset()
		"gorev": main.town.journal.open("")
		"gorev2": main.town.journal.open("QST_004")
		"satici", "sandik": main.town.screen.open(what)
		"satici2", "sandik2", "raf2": # Telefonda seçilen eşyanın kaydı.
			main.town.screen.open("sandik" if what == "sandik2" else "satici")
			main.town.screen._pick(2 if what == "raf2" else 1, "raf" if what == "raf2" else "canta", func(_i: int) -> void: pass)
		"canta_kilit": # Kilitli eşyalar; seçilenin düğmesi "Unlock".
			for k: int in [0, 4, 6]:
				main.inventory.bag[k]["esya"]["kilit"] = true
			main.inventory.equipped["silah"]["kilit"] = true
			ui.get_node("Envanter").toggle()
			ui.get_node("Envanter").select({"sira": 0})
		"satici_kilit", "satici_geri": # Kilitli satılmaz; satılan geri alınır.
			main.inventory.bag[0]["esya"]["kilit"] = true
			main.town.screen.open("satici")
			if what == "satici_kilit":
				main.town.screen._sell(0)
			else:
				for k in 3:
					main.town.screen._sell(1)
				main.town.screen._turn()
		"geride": # Bölgeden ayrılırken yerde kalanlar.
			main.town.travel_screen.leaving.on = true
			for k in 6:
				main.ground_loot.drop({"tur": "esya", "esya": {"item": ["ITM_009", "ITM_014", "ITM_020", "ITM_004", "ITM_016", "ITM_008"][k], "nadirlik": ["nadir", "benzersiz", "set", "nadir", "benzersiz", "nadir"][k], "ekler": [], "tanimli": k != 3}}, main.start_at)
			main.town.travel_screen.leaving.ask(func() -> void: pass)
			main.ground_loot.clear()
		"gecit", "dustu":
			main.town.fallen = "MAP_008" if what == "dustu" else ""
			main.town.travel_screen.open()
		"tezgah", "kumar":
			for row: Array in [["TAS", "tas"], ["RUN", "run"]]:
				var found := 0
				for id: String in main.inventory.items:
					if main.inventory.items[id]["yuva"] == row[1] and found < 3:
						found += 1
						for k in 3 if found == 1 else 1:
							main.inventory.add({"item": id, "nadirlik": row[1], "ekler": [], "tanimli": true})
			var bench: Node = main.town.screen.bench
			bench._page = "yuva" if what == "tezgah" else "kumar"
			bench.open()
			if what == "tezgah" and not bench._workable().is_empty():
				bench._pick(bench._workable()[0])
				bench._open_socket()
		"kahraman", "yeni":
			main.menu._heroes.open()
			if what == "yeni":
				main.menu._heroes._class = main.class_id
				main.menu._heroes._start_making()
		"tus": main.menu._keys.open()
		"okunur": main.menu._reading.open()
		"grafik1", "grafik2", "grafik3", "grafik4", "grafik5": # Grafik sayfasının sekmeleri
			main.menu._graphics._tab = int(what.right(1)) - 1
			main.menu._graphics.open()
		"ayar":
			main.menu.open(false)
			main.menu._toggle_letter()
		"bakim", "bakim2", "bakim3": # Kayıtlar ve bildirim: kenarda dosyalar, onay sorusu, boş liste.
			var save: GDScript = load("res://game/scripts/core/save.gd")
			main.save_game()
			for row: Array in [["broken", "yarım"], ["newer", "{\"save_version\": 99}"], ["import", FileAccess.get_file_as_string("res://tests/kayitlar/v2.json")]] if what != "bakim3" else []:
				var file := FileAccess.open(save.Roster.kept_name(save.PATH, row[0], String(row[1]).md5_text()), FileAccess.WRITE)
				file.store_string(row[1])
				file.close()
			main.menu._care.open()
			if what == "bakim2":
				var data: Dictionary = save.Roster.open(save.PATH).duplicate(true)
				for k in range(data["kahramanlar"].size(), 8):
					data["kahramanlar"].append({"no": 20 + k, "ad": "Wilhelmina Wex", "sinif": "CHR_00%d" % (k % 5 + 1), "yeni": true})
				main.menu._care._look_in(JSON.stringify(data))
			else:
				main.menu._care._say("UI_CARE_ERR_BACKUP")
		"emek", "emek_metin", "emek_parca", "emek_yazi":
			main.menu._credits.on_close = Callable()
			main.menu._credits.open()
			if what != "emek":
				main.menu._credits.show_page({"emek_metin": "TEXTS", "emek_parca": "PARTS", "emek_yazi": "FONTS"}[what])
		"baslik": pass
		"baslik2": # Açılış menüsü, bu düzenle yeniden kurulmuş.
			main.menu.open(true)
		"yok": ui.visible = false
		"borc": main.player.health.mana = -26.0 # Saatçi'nin borcu kürede kırmızı kenardır.
		"ipucu":
			ui.get_node("Envanter").toggle()
			ui.get_node("Envanter")._tip.point = Vector2(560, 180)
			ui.get_node("Envanter")._tip.open(main.inventory.bag[0]["esya"], main.inventory)
		"kol":
			main.town.screen.open("satici")
			(load("res://game/scripts/ui/pad.gd") as GDScript).active = true
		"harita", "harita2":
			for map in ui.get_children():
				if map.get("seen") != null:
					map.visible = true
					map.big = what == "harita2"
		"harita_11", "harita_15", "harita_19", "harita_19_tabela": # Öbür konakların büyük haritası: kişilerin adları birbirine değmesin.
			main.hero.journey.bosses = ["BOS_001", "BOS_002", "BOS_003"]
			main.hero.journey.seen = ["ACT_2_OPEN", "ACT_3_OPEN", "ACT_4_OPEN"]
			main.town.enter(Vector3.INF, "MAP_0" + what.substr(7, 2))
			for map in ui.get_children():
				if map.get("seen") != null:
					map.visible = true
					map.big = true
		"canta_uzun": # Çok uzun adlı eşya, yanında karşılaştırma.
			for item: Dictionary in [main.inventory.equipped["silah"], main.inventory.bag[0]["esya"]]:
				item.merge({"item": "ITM_009", "nadirlik": "buyulu", "seviye": 30, "tanimli": true, "ekler": [["AFX_006", 0.1], ["AFX_001", 0.1]]}, true)
				for id: String in main.loot.affixes:
					var n_ := item["ekler"] as Array
					var k := 1 if tr(id + "_NAME").begins_with("of ") else 0
					if tr(id + "_NAME").length() > tr(String(n_[k][0]) + "_NAME").length() or k == 0 and tr(String(n_[k][0]) + "_NAME").begins_with("of "):
						n_[k] = [id, 0.1]
				item.erase("ad")
			ui.get_node("Envanter").toggle()
			ui.get_node("Envanter").select({"sira": 0})
		"satici_dolu": # Rafın her satırı çok özellikli eşya.
			var full: Array[Dictionary] = []
			for k in 8:
				var best := {"ekler": []}
				for t in 40:
					var item: Dictionary = main.loot.make_item("nadir", 50)
					if item["ekler"].size() > best["ekler"].size():
						best = item
				best["tanimli"] = true
				full.append(best)
			main.town.screen.stock = full
			main.town.screen.open("satici")
		"sayfa1", "sayfa4": # Denemenin sayfası: DUNYA=1 ya da 2 ile.
			main.road.act_screen.open(main.Hero.World.page("ACT_%s_OPEN" % what.right(1)))
			main.road.act_screen._t = 9.0
		"iz2", "iz3": # Konakların görevle değişen köşeleri (town/life_konak.gd).
			main.quests.state["QST_016"] = {"durum": "bitti", "sayi": 3}
			main.hero.journey.bosses = ["BOS_001", "BOS_002", "BOS_003"]
			main.hero.journey.seen = ["ACT_2_OPEN", "ACT_3_OPEN"]
			main.town.enter(Vector3.INF, "MAP_011" if what == "iz2" else "MAP_015")
			main.town._place(Vector3(3.4, 0, -3.8) if what == "iz2" else Vector3(-4.6, 0, -3.2))
		"acilis", "kapanis":
			main.road.act_screen.open("ACT_2_OPEN" if what == "acilis" else "ACT_1_CLOSE")
			main.road.act_screen._t = 9.0
		"acilis3", "kapanis3":
			main.road.act_screen.open("ACT_3_OPEN" if what == "acilis3" else "ACT_3_CLOSE")
			main.road.act_screen._t = 9.0
		"gecit3", "konakgorev3", "soz3", "mektup3", "corba": # 3. perde
			main.hero.journey.bosses = ["BOS_001", "BOS_002"]
			main.hero.journey.seen = ["ACT_2_OPEN", "ACT_3_OPEN"]
			main.hero.waypoints = ["MAP_009", "MAP_001", "MAP_007", "MAP_011", "MAP_002", "MAP_013", "MAP_015", "MAP_003", "MAP_017"]
			main.town.enter(Vector3.INF, "MAP_015")
			main.town.fallen = "MAP_016" if what == "gecit3" else ""
			match what:
				"gecit3": main.town.travel_screen.open()
				"konakgorev3": main.town.journal.open("QST_015")
				"soz3": main.town._place(Vector3(4, 0, -1.4))
				"mektup3":
					main.hero.journey.letters = ["LETTER_01", "LETTER_07", "LETTER_12", "LETTER_13", "LETTER_16"]
					main.road.letters.open()
					main.road.letters.pick("LETTER_16")
				"corba":
					main.quests.accept("QST_018")
					main.town.travel("MAP_017")
		"acilis4":
			main.road.act_screen.open("ACT_4_OPEN")
			main.road.act_screen._t = 9.0
		"gecit4", "konakgorev4", "konak4", "soz4", "memur4", "yusuf4", "elif4", "satici4", "defter4": # 4. perde
			if what == "gecit4": # Haritalar kapalıyken de yolun bütünü görünsün.
				for id: String in ["MAP_004", "MAP_006", "MAP_005"]:
					if not root.get_node("Db").has_id(id):
						(load("res://tools/vitrin_mekanik.gd") as GDScript).draft(id, root.get_node("Db"))
			main.hero.journey.bosses = ["BOS_001", "BOS_002", "BOS_003"]
			main.hero.journey.seen = ["ACT_2_OPEN", "ACT_3_OPEN"]
			main.hero.journey.seen = ["ACT_2_OPEN", "ACT_3_OPEN", "ACT_4_OPEN"]
			main.hero.waypoints = ["MAP_009", "MAP_011", "MAP_002", "MAP_015", "MAP_003", "MAP_017", "MAP_019", "MAP_004", "MAP_006"]
			main.town.enter(Vector3.INF, "MAP_019")
			match what:
				"gecit4": main.town.travel_screen.open()
				"konakgorev4": main.town.journal.open("QST_020")
				"soz4": main.town._place(Vector3(-4.0, 0, -2.4))
				"memur4": main.town._place(Vector3(6.0, 0, 3.0))
				"yusuf4": main.town._place(Vector3(6.4, 0, -1.2))
				"elif4": main.town._place(Vector3(2.0, 0, 8.4))
				"satici4":
					main.town.screen.keeper = "NPC_009"
					main.town.screen.open("satici")
				"defter4":
					main.town._place(Vector3(6.0, 0, 3.0))
					main.town._process(0.0)
					main.town.interact()
		"gecit2", "konakgorev", "soz":
			main.hero.journey.bosses = ["BOS_001"]
			main.hero.journey.seen = ["ACT_2_OPEN"]
			main.hero.waypoints = ["MAP_009", "MAP_001", "MAP_007", "MAP_011", "MAP_002"]
			main.town.enter(Vector3.INF, "MAP_011")
			main.town.fallen = "MAP_012" if what == "gecit2" else ""
			if what == "gecit2":
				main.town.travel_screen.open()
			elif what == "konakgorev":
				main.town.journal.open("QST_010")
			else:
				main.town._place(Vector3(-4, 0, -1.2))
		"mektup":
			main.hero.journey.letters = ["LETTER_01", "LETTER_02", "LETTER_03", "LETTER_05", "LETTER_07", "LETTER_08", "LETTER_10"]
			main.road.letters.open()
			main.road.letters.pick("LETTER_10")
		"zorluk", "zorluk1", "zorluk3": # Üç teslim denemesi: ikisi açık, yalnız ilki, hepsi.
			main.menu.tiers.open({"zorluk": "kabus" if what == "zorluk3" else "normal", "denemeler": ["normal"] if what == "zorluk1" else (["normal", "kabus"] if what == "zorluk" else ["normal", "kabus", "cehennem"])}, func(_id: String) -> void: pass)
			main.menu.tiers._look(2 if what == "zorluk3" else 1)
		"gecit_z", "kahraman_z", "karakter_z":
			main.hero.attempts = ["normal", "kabus"]
			main.hero.difficulty = "kabus"
			match what:
				"gecit_z": main.town.travel_screen.open()
				"karakter_z":
					main.hero.journey.kat = 12
					ui.get_node("Karakter").toggle()
				"kahraman_z": main.menu._heroes.open()
		"esya15a", "esya15b", "esya15c", "esya15d": # T-F15 eşyaları: çantada simgeler, yanında bir bilgi kutusu.
			var ids := range(181, 216).map(func(k: int) -> String: return "ITM_%d" % k)
			var fresh := func(id: String) -> Dictionary: return {"item": id, "nadirlik": "set" if main.inventory.items[id].has("set") else "benzersiz", "ekler": [], "tanimli": true, "seviye": 30}
			var page: int = ["esya15a", "esya15b", "esya15c", "esya15d"].find(what)
			main.inventory.bag.clear()
			main.inventory.equipped.clear()
			main.hero.level = 45
			main.hero.spent["guc"] = 60
			var worn: Array = [["ITM_185", "ITM_190", "ITM_186", "ITM_187", "ITM_182", "ITM_183", "ITM_181", "ITM_191"], ["ITM_193", "ITM_194", "ITM_195", "ITM_189"], ["ITM_196", "ITM_197", "ITM_198", "ITM_199"], ["ITM_188", "ITM_192", "ITM_184"]][page]
			for id: String in worn:
				main.inventory.equipped[main.inventory.slot_for(fresh.call(id))] = fresh.call(id)
			for id: String in ids.filter(func(i: String) -> bool: return not worn.has(i)).slice([0, 0, 12, 22][page]):
				main.inventory.add(fresh.call(id))
			main.inventory.changed.emit()
			ui.get_node("Envanter").toggle()
			ui.get_node("Envanter").select({"yuva": main.inventory.slot_for(fresh.call(worn[0]))} if page % 2 == 0 else {"sira": 0})
		"tehlike": # Yerdeki uyarılar ve her nadirlikten bir eşya: renk körlüğü kipi açık ve kapalıyken bakılır.
			main.load_map("MAP_009")
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.town._place(main.start_at)
			var s: RefCounted = main.swarm_view.swarm
			var here: Vector3 = main.player.position
			s.Moves.warn(s, s.Moves.AREA, here + Vector3(-4.2, 0, -1.2), Vector2.ONE * 3.4, 0.0, 1.4)
			s.Moves.warn(s, s.Moves.CONE, here + Vector3(4.6, 0, 0.4), Vector2.ONE * 5.0, 0.6, 1.4, {}, Color(0.2, 0, 0))
			s.Moves.path(s, here + Vector3(-2.6, 0, -3.6), Vector3.RIGHT, 5.5, 1.3, 1.4)
			for k in 5:
				main.ground_loot.drop({"tur": "esya", "esya": {"item": ["ITM_001", "ITM_007", "ITM_004", "ITM_020", "ITM_014"][k], "nadirlik": ["siradan", "buyulu", "nadir", "set", "benzersiz"][k], "ekler": [], "tanimli": true}}, here + Vector3(-4.8 + k * 2.4, 0, 2.6 + (k % 2) * 0.9))
		"olum": ui.get_node("Son").open()
		"seviye": main.hero.leveled.emit()
		"boss":
			main.load_map("MAP_008")
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.town._place(Vector3(0, 0, 4))
			main.swarm_view.swarm.awake[0] = 1
			main.player.health.hp *= 0.2

func _close(what: String) -> void:
	main.get_node("Ui").visible = true
	(load("res://game/scripts/ui/pad.gd") as GDScript).active = false
	for map in main.get_node("Ui").get_children():
		if map.get("seen") != null:
			map.visible = false
	if paused and what != "olum":
		main.menu._letter = false
		main.menu._title = false
		main.menu.back()
		if what == "bakim2": # İlk geri yalnız sorudan çıkar.
			main.menu.back()

func _process(_delta: float) -> bool:
	if main == null:
		args = OS.get_cmdline_user_args()
		seed(5)
		var settings: GDScript = load("res://game/scripts/core/settings.gd")
		settings.values["kalite"] = 0.0
		settings.as_phone = args.has("dokun")
		settings.values["yazi"] = 2.0 if args.has("yazi=2") else (1.0 if args.has("yazi=1") else 0.0)
		settings.values["renk_yardimi"] = args.has("renk=1")
		settings.apply()
		TranslationServer.set_locale(settings.LANGUAGE)
		list = ALL if args[0] == "hepsi" else Array(args[0].split(","))
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = args[0] != "baslik"
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	main.touch.visible = args.has("dokun")
	(load("res://game/scripts/ui/item_tip.gd") as GDScript).enabled = not args.has("dokun")
	if n == 3:
		_fill()
		for a in args:
			if a.begins_with("MAP_"):
				main.load_map(a)
				main.town.return_at = Vector3.INF
				main.town._set_zone(false)
				main.town._place(main.start_at)
	if n < 30 and Array(args).any(func(a: String) -> bool: return a.begins_with("MAP_")): # Perde açılış yazısı resmi örtmesin.
		main.road._cues.clear()
		main.road.act_screen.visible = false
		paused = false
	RenderingServer.render_loop_enabled = n - wait > (40 if at < 0 or list[at] not in ["soz", "iz2", "iz3", "soz4", "memur4", "yusuf4", "elif4"] else 230)
	if n < 12:
		return false
	if at < 0 or n - wait >= (46 if at < 0 or list[at] not in ["soz", "iz2", "iz3", "soz4", "memur4", "yusuf4", "elif4"] else 236):
		if at >= 0:
			var path := "%s/%s.png" % [args[1], list[at]]
			root.get_texture().get_image().save_png(path)
			print("VITRIN %s çizim %d" % [path, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
			_close(list[at])
		at += 1
		wait = n
		if at >= list.size():
			quit()
			return true
		_open(list[at])
		if OS.get_environment("KLAVYE") != "": # Klavyenin çerçevesiyle.
			get_first_node_in_group("odak").keys.on = true
	return false
