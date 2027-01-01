extends SceneTree
## Perde 1-2 görevleri gerçek sahnede baştan sona. KAHRAMAN=.. DUNYA=0|1|2 . -- tohum
var main: Node
var n := 0
var bad := 0
func t(k: String) -> String: return TranslationServer.translate(k)
func ck(ok: bool, s: String) -> void:
	if not ok:
		bad += 1
		print("SORUN ", s)
func field(id: String) -> void:
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town.inside = false
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.get_node("Emanetler")._process(0.01)
func hub(id: String) -> void:
	main.town.enter(Vector3.INF, id)
func kill(id: String, rank := 0) -> void:
	var s: RefCounted = main.swarm_view.swarm
	if s.count() >= 149: s.hit(0, 1e9)
	s.spawn(id, main.start_at + Vector3(0, 0, -2), 0.0, -1, rank)
	var i: int = s.count() - 1
	s.mind[i].erase("gizli")
	s.wound(i, 1e12)
func panel_text() -> Array:
	var out: Array = []
	for l: Node in main.town.journal._panel.find_children("*", "Label", true, false): out.append(l.text)
	return out
func near_npc(npc: String) -> bool:
	for p: Dictionary in main.town.people:
		if p["veri"]["id"] == npc:
			main.town._place(p["konum"] + Vector3(0, 0, 1.0))
			main.town._process(0.0)
			return main.town.near == npc
	return false
func talk(npc: String, want: String) -> void:
	ck(near_npc(npc), "%s yaninda durulamadi (%s)" % [npc, main.town.near])
	ck(main.quests.offer_of(npc) == want, "%s sunduğu %s, beklenen %s" % [npc, main.quests.offer_of(npc), want])
	ck(main.town.quest_button.visible, "gorev dugmesi yok " + want)
	main.town.quest_button.pressed.emit()
	if main.town.journal._panel == null:
		ck(false, "gunluk acilmadi " + want); return
	var st: String = main.quests.status(want)
	var words := panel_text()
	if st == "hazir":
		var w: Array = words.filter(func(x: String) -> bool: return x.contains(t(want + "_WAIT")))
		if t(want + "_WAIT") != want + "_WAIT": print("  TESLIM EKRANI %s: %s" % [want, str(w)])
	else:
		print("  ALMA EKRANI %s: %s" % [want, str(words.filter(func(x: String) -> bool: return x.begins_with(t("UI_REWARD"))).slice(0, 1))])
	var g: int = main.inventory.gold; var sp: int = main.hero.skill_points; var ap: int = main.hero.points; var bag: int = main.inventory.bag.size()
	main.town.journal.act()
	paused = false
	if st == "hazir":
		var r: Dictionary = main.quests.defs[want]["odul"]
		var item: String = str(main.inventory.bag.back()) if main.inventory.bag.size() > bag else ""
		print("  ODUL %s altin %d yetenek %d nitelik %d esya %s" % [want, main.inventory.gold - g, main.hero.skill_points - sp, main.hero.points - ap, item.left(140)])
		ck(main.inventory.gold - g == int(r.get("altin", 0)) and main.hero.skill_points - sp == int(r.get("yetenek_puani", 0)) and main.hero.points - ap == int(r.get("nitelik_puani", 0)) and (main.inventory.bag.size() > bag) == (r.has("esya") or r.has("esya_kimlik") or r.has("tas")), "odul farkli " + want)
		ck(main.quests.status(want) == "bitti", "bitmedi " + want)
		main.town._process(0.0)
		ck(main.quests.offer_of(npc) != want, "bitince yine sunuldu " + want)
	else:
		ck(main.quests.status(want) == "aktif" or main.quests.status(want) == "hazir", "alinmadi " + want)
func collect(id: String, count: int) -> void:
	var em: Node = main.get_node("Emanetler")
	for k in count:
		var th: Array = em.things.filter(func(x: Dictionary) -> bool: return x["id"] == id)
		if th.is_empty(): ck(false, "nesne yok %s %d" % [id, k]); return
		main.town._place(th[0]["at"])
		em._process(0.01)
		if th[0]["kullan"]:
			main.town._process(0.0)
			ck(main.town.near == "nesne", "dugme yok %s yerine %s" % [id, main.town.near])
			ck(main.town.reach.text() != id + "_DO", "dugme yazisi yok " + id)
			main.town.interact()
		ck(em.caption.text != "" and not em.caption.text.contains("QST_"), "soz yok %s: %s" % [id, em.caption.text])
		em._process(0.01)
func cnt(id: String) -> int: return main.quests.progress(id)
func rebuild(id: String, other: String) -> void: # yarida cik, baska bolgeye git, don
	hub("")
	main.town.travel(other)
	main.get_node("Emanetler")._process(0.01)
	hub("")
	if id == "MAP_012":
		hub("MAP_011"); main.town._place(main.town.settlement.gate_at); main.town._process(0.0)
		ck(main.town.near == "cikis", "konak kapisi " + main.town.near); main.town.interact()
	else: main.town.travel(id)
	ck(main.map_id == id, "gidilen yer %s yerine %s" % [id, main.map_id])
	main.get_node("Emanetler")._process(0.01)
func run1() -> void:
	var tier: int = main.quests.tier
	var V := {"NPC_002": ["QST_001", "QST_004", "QST_007"], "NPC_001": ["QST_002", "QST_005", "QST_008"], "NPC_003": ["QST_003", "QST_006"]}
	hub("")
	talk("NPC_002", "QST_001"); talk("NPC_001", "QST_002"); talk("NPC_003", "QST_003")
	talk("NPC_002", "QST_004"); talk("NPC_001", "QST_005"); talk("NPC_003", "QST_006")
	talk("NPC_002", "QST_007"); talk("NPC_001", "QST_008")
	field("MAP_012")
	for k in 3: kill("ENM_010")
	print("  QST_001 (mezarlik) 2. perdede 3 oldurme -> ", cnt("QST_001"))
	kill("ENM_003"); ck(cnt("QST_008") == 0, "QST_008 bolge disinda saydi")
	field("MAP_007"); kill("ENM_003"); ck(cnt("QST_008") == 0, "QST_008 mahzende saydi")
	field("MAP_001")
	for k in 7: kill("ENM_003")
	ck(cnt("QST_008") == 7, "QST_008 sayi %d" % cnt("QST_008"))
	kill("ENM_003"); ck(main.quests.status("QST_008") == "hazir", "QST_008 hazir degil")
	for k in 10: kill("ENM_002")
	ck(main.quests.status("QST_003") == "hazir", "QST_003 hazir degil")
	for k in 2: kill("ENM_001", 1)
	kill("ENM_001", 2)
	ck(main.quests.status("QST_002") == "hazir", "QST_002 hazir degil (benzersiz)")
	ck(main.quests.status("QST_001") == "hazir", "QST_001 hazir degil %d" % cnt("QST_001"))
	var c0: int = main.swarm_view.swarm.count()
	collect("QST_006", 1)
	print("  QST_006 bekci ", main.swarm_view.swarm.count() - c0)
	field("MAP_009")
	collect("QST_007", 1)
	rebuild("MAP_009", "MAP_001")
	ck(main.get_node("Emanetler").things.filter(func(x: Dictionary) -> bool: return x["id"] == "QST_007").size() == 2, "donunce QST_007 nesnesi 2 degil")
	collect("QST_007", 2); collect("QST_005", 1)
	hub("")
	talk("NPC_002", "QST_001"); talk("NPC_001", "QST_002"); talk("NPC_003", "QST_003")
	talk("NPC_003", "QST_006"); talk("NPC_001", "QST_008"); talk("NPC_002", "QST_007" if main.quests.state.keys().find("QST_007") < main.quests.state.keys().find("QST_005") else "QST_005")
	talk("NPC_002", "QST_007" if main.quests.status("QST_007") == "hazir" else "QST_005")
	# boss 1
	main.load_map("MAP_008"); main.town._set_zone(false)
	var s: RefCounted = main.swarm_view.swarm
	print("  BOS_001 can %d hasar %.0f" % [s.hp[0], s.damage_of(0)])
	s.wound(s.boss_index(), 1e12)
	ck(main.quests.status("QST_004") == "hazir", "QST_004 hazir degil")
	hub(""); talk("NPC_002", "QST_004")
	for p: String in V: ck(main.quests.offer_of(p) == "", "%s hala is veriyor %s" % [p, main.quests.offer_of(p)])
func run2() -> void:
	hub("MAP_011")
	talk("NPC_005", "QST_010"); talk("NPC_005", "QST_013"); talk("NPC_005", "QST_014")
	talk("NPC_006", "QST_011"); talk("NPC_006", "QST_012"); talk("NPC_011", "QST_025")
	ck(main.quests.offer_of("NPC_005") == "", "NPC_005 fazladan " + main.quests.offer_of("NPC_005"))
	field("MAP_012"); collect("QST_010", 2)
	rebuild("MAP_012", "MAP_002")
	var em: Node = main.get_node("Emanetler")
	ck(em.lit.size() == 2, "donunce yanan fener %d" % em.lit.size())
	ck(em.things.filter(func(x: Dictionary) -> bool: return x["id"] == "QST_010").size() == 3, "donunce sonuk fener")
	collect("QST_010", 3)
	for k in 4: kill("ENM_011")
	field("MAP_002"); collect("QST_011", 3); collect("QST_025", 1)
	rebuild("MAP_002", "MAP_012"); ck(em.things.filter(func(x: Dictionary) -> bool: return x["id"] == "QST_025").is_empty(), "pul iki kez")
	collect("QST_011", 3)
	for k in 4: kill("ENM_011", k % 3)
	ck(main.quests.status("QST_012") == "hazir", "QST_012 %d" % cnt("QST_012"))
	field("MAP_001"); collect("QST_025", 1)
	field("MAP_013"); collect("QST_013", 1)
	main.load_map("MAP_014"); main.town._set_zone(false)
	var s: RefCounted = main.swarm_view.swarm
	print("  BOS_002 can %d hasar %.0f" % [s.hp[0], s.damage_of(0)])
	s.wound(s.boss_index(), 1e12)
	ck(main.quests.status("QST_014") == "hazir", "QST_014 hazir degil")
	hub("MAP_011")
	for q: String in ["QST_010", "QST_013", "QST_014"]: talk("NPC_005", q)
	for q: String in ["QST_011", "QST_012"]: talk("NPC_006", q)
	ck(cnt("QST_025") == 2, "QST_025 sayi %d" % cnt("QST_025"))
	var o: String = main.quests.offer_of("NPC_005")
	ck(o == ("QST_031" if main.quests.tier > 0 else ""), "QST_031 sunumu tier %d: %s" % [main.quests.tier, o])
	if main.quests.tier > 0:
		ck(not main.hero.waypoints.has("MAP_031"), "tas erken acik")
		talk("NPC_005", "QST_031"); main.road._process(0.01)
		ck(main.hero.waypoints.has("MAP_031"), "tas acilmadi")
		main.town.travel("MAP_031")
		s = main.swarm_view.swarm
		print("  BOS_006 can %d" % s.hp[0])
		s.wound(s.boss_index(), 1e12)
		ck(main.quests.status("QST_031") == "hazir", "QST_031 hazir degil")
		hub("MAP_011"); talk("NPC_005", "QST_031")
func _process(_d: float) -> bool:
	if main == null:
		var a := OS.get_cmdline_user_args()
		seed(int(a[0]) if a.size() else 3)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	paused = false
	main.road._cues.clear()
	main.player.health.setup(1e7)
	if n == 5:
		print("ZORLUK ", main.hero.difficulty, " tier ", main.quests.tier)
		run1()
	if n == 20: run2()
	if n == 40:
		print("BITTI sorun ", bad)
		quit()
		return true
	return false
