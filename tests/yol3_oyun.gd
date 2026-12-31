extends SceneTree
## 3. perdenin baştan sona yürüyüşü: godot --headless --fixed-fps 60 --script tests/yol3_oyun.gd
## Okuma Halkası'nda boss ölür, perde kapanır, Kuyubaşı Konağı açılır; beş görev alınır, dört bölge geçilir, her görev teslim edilir, kayıt yeniden okunur.
## Kahraman yürütülmez, varacağı yere konur; ama varacağı her yer önce karo karo aranır: yol yoksa sınama kalır.

const Save := preload("res://game/scripts/core/save.gd")
const Acts := preload("res://game/scripts/core/acts.gd")

var main: Node
var n := 0
var wait := 0
var step := 0
var fails := 0
var shown: Array = [] ## Açılan perde ekranları.
var told: Array = []

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

## Girişten o yere yürünür mü?
func _way_to(goal: Vector3, what: String) -> void:
	var room: Node3D = main.town.current_floor()
	var from: int = room.tile_at(room.nearest_safe(Vector3.ZERO if main.town.inside else main.start_at))
	var seen := {from: true}
	var open: Array[int] = [from]
	var last: int = room.tile_at(goal)
	while not open.is_empty() and not seen.has(last):
		for next: int in room.grid.neighbors(open.pop_back()):
			if not seen.has(next) and room.is_walkable(room.tile_center(next)) and not room.is_blocked(room.tile_center(next)):
				seen[next] = true
				open.append(next)
	check(seen.has(last), "%s: %s yanına yol yok %s" % [main.map_id, what, goal])

func _go(at: Vector3, what: String) -> void:
	_way_to(at, what)
	main.town._place(at)
	main.town._process(0.0)

func _slay() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	for i in range(swarm.count() - 1, -1, -1):
		if i < swarm.count():
			swarm.hit(i, 1e9)

func _descend(to: String) -> void:
	_go(main.town.settlement.gate_at if main.town.inside else main.exit_at, "çıkış")
	check(main.town.near == "cikis" and main.town.next_place() == to, "çıkış %s yerine %s" % [to, main.town.next_place()])
	main.town.interact()
	check((main.town.settlement.place if main.town.inside else main.map_id) == to, to + " açılmadı")

func _things(id: String) -> Array:
	return main.get_node("Emanetler").things.filter(func(t: Dictionary) -> bool: return t["id"] == id)

## Haritaların ~%2'sinde makas çıkışın dibine düşer: başında durulunca düğme onundur, merdivene geçilince çıkışın.
func _beside_exit(id: String) -> void:
	var real: Vector3 = main.exit_at
	var at: Vector3 = _things(id)[0]["at"]
	main.exit_at = at + Vector3(1.35, 0, 0)
	main.town._place(at)
	main.get_node("Emanetler")._process(0.02)
	check(main.town.reach.find() == "nesne", id + ": çıkışın dibinde düğmesi çıkmadı")
	main.town._place(main.exit_at)
	main.get_node("Emanetler")._process(0.02)
	check(main.town.reach.find() == "cikis", "merdivenin başında çıkış düğmesi çıkmadı")
	main.exit_at = real

## Sahadaki parçaları toplar ya da kullanır.
func _gather(id: String) -> void:
	for thing: Dictionary in _things(id):
		_go(thing["at"], id)
		main.get_node("Emanetler")._process(0.02)
		if thing["kullan"]:
			check(main.town.reach.find() == "nesne", id + " düğmesi çıkmadı")
			main.get_node("Emanetler").use()

func _talk(npc: String) -> void:
	for person: Dictionary in main.town.people:
		if person["veri"]["id"] == npc:
			_go(main.town.settlement.floor_room.nearest_safe(person["konum"] + Vector3(0, 0, 1.4)), npc)
	check(main.town.near == npc, npc + " yanına varılmadı: " + main.town.near)
	main.road._process(0.02)
	for turn in 8:
		var id: String = main.quests.offer_of(npc)
		if id == "":
			return
		if main.quests.status(id) == "yok":
			main.quests.accept(id)
		else:
			check(main.quests.turn_in(id, main.hero, main.inventory, main.loot), id + " teslim edilmedi")

func _start() -> void:
	main.player.health.setup(1e7)
	main.hero.journey.bosses = ["BOS_001"]
	main.hero.waypoints = ["MAP_009", "MAP_011"]
	main.quests.accept("QST_014")
	main.load_map("MAP_014")
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)

func _process(_delta: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var screen: Control = main.road.act_screen
	if screen._panel: # Perde ekranı: okundu, geçildi.
		shown.append(screen._key)
		screen.close()
	for text: String in [main.get_node("Emanetler").caption.text]:
		if text != "" and (told.is_empty() or told[-1] != text):
			told.append(text)
	if n < 4 or wait > 0:
		wait -= 1
		return false
	step += 1
	var q: RefCounted = main.quests
	match step:
		1: _start()
		2:
			_slay()
			wait = 60 * 11
		3:
			check(shown.has("ACT_2_CLOSE") and main.road.way_on() == "MAP_015", "2. perde kapanmadı: %s" % str(shown))
			_descend("MAP_015")
			wait = 90
		4:
			check(shown.has("ACT_3_OPEN") and main.hero.journey.hub == "MAP_015" and main.hero.waypoints.has("MAP_015"), "3. perde açılmadı: %s" % str(shown))
			for npc: String in ["NPC_007", "NPC_008", "NPC_011"]:
				_talk(npc)
			for id: String in ["QST_015", "QST_016", "QST_017", "QST_018", "QST_019"]:
				check(q.status(id) == "aktif", id + " alınmadı")
			wait = 5
		5:
			check(main.road.soup._bowl != null, "tas kahramanın elinde değil")
			_descend("MAP_016")
			wait = 5
		6:
			check(not main.town._has_waypoint(), "Ayaz Yolu'nda geçit taşı yok")
			for k in 6:
				_slay()
			wait = 5
		7:
			_gather("QST_015")
			_descend("MAP_003")
			wait = 5
		8:
			check(main.hero.waypoints.has("MAP_003"), "Buz Madeni taşı")
			var rails: Array = main.get_node("Emanetler").spots.rails()
			check(_things("QST_016").size() == 3 and not rails.is_empty(), "makaslar: %d, hat %d" % [_things("QST_016").size(), rails.size()])
			_beside_exit("QST_016")
			_gather("QST_016")
			check(q.status("QST_016") == "hazir" and rails.all(func(r: Dictionary) -> bool: return r.has("kapali")), "makaslar vagonu durdurmadı")
			wait = 5
		9:
			_slay()
			wait = 5
		10:
			_gather("QST_015")
			_descend("MAP_017")
			wait = 10
		11:
			check(main.road.soup.visible and main.traps.land.by.has("soguk") and main.traps.land.by["soguk"].soup, "tas ayazı durdurmuyor")
			var h: RefCounted = main.player.health
			h.invulnerable = 0.0
			h.damage(h.max_hp * 0.3, 0.5, true)
			wait = 5
		12:
			check(q.state["QST_018"].has("bos") and not main.traps.land.by["soguk"].soup and _things("QST_018").size() <= 1, "ağır darbe çorbayı dökmedi")
			_slay()
			main.town.enter(main.player.position)
			_go(main.town.settlement.floor_room.nearest_safe(main.town.settlement.hearth + Vector3(0, 0, 1.6)), "ocak")
			wait = 5
		13:
			check(q.carried() == "QST_018", "ocak tası doldurmadı")
			main.town.leave()
			wait = 10
		14:
			_gather("QST_015")
			check(_things("QST_018").size() == 1, "sofra yok")
			_gather("QST_018")
			check(q.status("QST_018") == "hazir", "çorba sofraya konmadı")
			_descend("MAP_018")
			wait = 5
		15:
			_slay()
			wait = 60 * 11
		16:
			check(shown.has("ACT_3_CLOSE") and main.hero.journey.bosses.has("BOS_003") and q.status("QST_019") == "hazir", "3. perde kapanmadı: %s" % str(shown))
			check(main.road.way_on() == "" or Acts.is_open(root.get_node("Db"), 4), "kapalı 4. perdeye yol")
			main.town.enter()
			check(main.town.settlement.place == "MAP_015", "arenadan konağa dönülür")
			# Rastgele düşenler (plaka, kanarya) bitene dek maden yeniden gezilir.
			while q.status("QST_015") == "aktif" and wait < 40 or q.status("QST_017") == "aktif" and wait < 40:
				wait += 1
				main.town.travel("MAP_003" if wait % 2 else "MAP_017")
				main.get_node("Emanetler")._process(0.02)
				_slay()
				_gather("QST_015")
			print("DURAK: plaka ve kanarya için %d tur daha" % wait)
			check(wait <= 6, "plaka ve kanarya için çok tur gerekti: %d" % wait)
			main.town.enter()
			wait = 5
		17:
			for npc: String in ["NPC_007", "NPC_008"]:
				_talk(npc)
			for id: String in ["QST_015", "QST_016", "QST_017", "QST_018", "QST_019"]:
				check(q.status(id) == "bitti", "%s bitmedi: %s" % [id, q.status(id)])
			# Biten makas görevi yeni kurulan madende de vagonu kapalı tutar.
			main.town.travel("MAP_003")
			main.get_node("Emanetler")._process(0.02)
			check(main.get_node("Emanetler").spots.rails().all(func(r: Dictionary) -> bool: return r.has("kapali")), "vagonlar geri geldi")
			main.save_game()
			var saved: Dictionary = Save.read()
			var journey: RefCounted = (load("res://game/scripts/core/journey.gd") as GDScript).new()
			journey.unpack(JSON.parse_string(JSON.stringify(saved))["kahraman"].get("yolculuk", {}))
			check(journey.bosses == main.hero.journey.bosses and journey.seen.has("ACT_3_CLOSE"), "kayıt: %s" % str(journey.bosses))
			for key: String in ["QST_018_START", "QST_018_SPILL", "QST_018_REFILL", "QST_016_FOUND_3"]:
				check(told.has(tr(key)), "söylenmedi: " + key)
		18:
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	return false
