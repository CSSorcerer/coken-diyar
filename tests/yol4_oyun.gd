extends SceneTree
## Gelgit Konağı ve 4. perdenin beş görevi baştan sona: godot --headless --fixed-fps 60 --script tests/yol4_oyun.gd
## Görevler konakta alınır; şehir, ocak ve kule gezilir (haritaları henüz kapalıysa taslaktan), nesneler bulunur, küçük hikâyelere dokunulur, hepsi teslim edilir, kayıt yeniden okunur.
## Canavar ve boss'un kendisi başka işindir: 021'in canavarı ve 024'ün boss'u olayla bildirilir.
## Tohum her koşuda değişir ve düşen satırda yazar; aynı haritalarla yeniden koşmak için sonuna `-- <tohum>` eklenir.
## Kahraman yürütülmez, varacağı yere konur; ama varacağı her yer önce karo karo aranır: yol yoksa sınama kalır.

const Save := preload("res://game/scripts/core/save.gd")
const QUESTS := ["QST_020", "QST_021", "QST_022", "QST_023", "QST_024"]

var main: Node
var n := 0
var wait := 0
var step := 0
var fails := 0
var shown: Array = [] ## Açılan perde ekranları.
var told: Array = []
var pick := 0 ## Bu koşunun tohumu.
var entered := 0
var until := "" ## Bu söz söylenene dek beklenir (en çok `wait` kare); sonda söylenmiş mi diye yine bakılır.
var order := {} ## Önünde durulan ters dönen emir.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - [tohum %d, %s #%d] %s" % [pick, main.map_id, main.map_seed, text])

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

## Sahadaki parçaları toplar ya da kullanır.
func _gather(id: String) -> void:
	for thing: Dictionary in _things(id):
		_go(thing["at"], id)
		main.get_node("Emanetler")._process(0.02)
		if thing["kullan"]:
			check(main.town.reach.find() == "nesne", id + " düğmesi çıkmadı")
			main.get_node("Emanetler").use()
		told.append(main.get_node("Emanetler").caption.text)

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

## Tuzaktan uzak, bandın üstünde durulmayan yığın: ocak yığını kırarsa kâğıt yarıda yanar, bant kahramanı götürür.
func _calm_order(orders: Array) -> Dictionary:
	var best := {}
	var most := 0.0
	for one: Dictionary in orders:
		var stand: Vector3 = main.room.nearest_safe(one["sus"]["at"] + Vector3(0, 0, 1.4))
		var far := 99.0
		for trap: Dictionary in main.traps.list:
			far = minf(far, minf(trap["node"].position.distance_to(stand), trap["node"].position.distance_to(one["sus"]["at"])))
		if far > most and not one["sus"].has("kirik") and not main.room.grid.reserved.has(main.room.tile_at(stand)):
			best = one
			most = far
	print("EMIR tuzağa %.1f m, %d yığın" % [most, orders.size()])
	return best if not best.is_empty() else orders[0]

func _touch(tag: String) -> int:
	var land: RefCounted = main.traps.land.by["hikaye"]
	var used := 0
	for spot: Dictionary in land.spots.filter(func(s: Dictionary) -> bool: return s["ad"] == tag):
		main.town._place(main.room.nearest_safe(spot["at"] + Vector3(0, 0, 0.7)))
		land.tick(0.001)
		for k in 8: # Önünde başka bir hikâye ya da çıkış duruyorsa yanından yaklaşılır; orada gerçekten durulabilmeli.
			var side: Vector3 = spot["at"] + Vector3(0, 0, 0.7).rotated(Vector3.UP, TAU * k / 8.0)
			var lost: bool = not land.close.is_empty() and (land.close["ad"] != tag or main.player.position.distance_to(main.exit_at) < main.player.position.distance_to(spot["at"]))
			if lost and main.room.is_walkable(side) and main.room.solids.hit(side, 0.35).is_empty():
				main.town._place(side)
				land.tick(0.001)
		if land.close.is_empty() or land.close["ad"] != tag:
			continue
		main.town._process(0.0)
		check(main.town.near == "hikaye" and main.town.reach.text() != "TALE_%s_DO" % tag, tag + " düğmesi: " + main.town.near)
		main.town.interact()
		_hear() # Aynı karede başka söz (saat, kahraman) üstüne yazmadan.
		used += 1
	return used

func _draft(id: String) -> void:
	var db: Node = root.get_node("Db")
	if not db.has_id(id):
		(load("res://tools/vitrin_mekanik.gd") as GDScript).draft(id, db)

func _enter(id: String) -> void:
	entered += 1
	seed(pick * 1000 + entered) # Aradaki kareler rastlantı harcar: her haritanın tohumu ayrıca sabitlenir.
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.swarm_view.swarm.clear()
	main.get_node("Emanetler")._process(0.01)

func _start() -> void:
	for id: String in ["MAP_004", "MAP_005", "MAP_006"]:
		_draft(id)
	main.player.health.setup(1e7)
	main.hero.journey.bosses = ["BOS_001", "BOS_002", "BOS_003"]
	main.hero.waypoints = ["MAP_009", "MAP_011", "MAP_015"]
	main.town.travel("MAP_019")

func _listen() -> void:
	var screen: Control = main.road.act_screen
	if screen._panel:
		shown.append(screen._key)
		screen.close()
	_hear()

func _hear() -> void:
	var text: String = main.get_node("Emanetler").caption.text
	if text != "" and (told.is_empty() or told[-1] != text):
		told.append(text)

func _process(_delta: float) -> bool:
	if main == null:
		var args := OS.get_cmdline_user_args()
		pick = int(args[0]) if not args.is_empty() else int(Time.get_unix_time_from_system() * 1000.0) % 1000000
		print("TOHUM %d" % pick)
		seed(pick)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	_listen()
	if until != "" and told.has(tr(until)):
		until = ""
		wait = mini(wait, 150)
	if n < 4 or wait > 0:
		wait -= 1
		return false
	step += 1
	var q: RefCounted = main.quests
	var things: Node3D = main.get_node("Emanetler")
	match step:
		1:
			_start()
			wait = 90
		2:
			check(main.town.settlement.place == "MAP_019" and shown.has("ACT_4_OPEN") and main.hero.waypoints.has("MAP_019"), "konak açılmadı: %s %s" % [main.town.settlement.place, str(shown)])
			var ids: Array = main.town.people.map(func(p: Dictionary) -> String: return p["veri"]["id"])
			for npc: String in ["NPC_009", "NPC_010", "NPC_012", "NPC_011", "NPC_004"]:
				check(ids.has(npc), npc + " konakta değil")
			var life: Array = main.town.settlement.find_children("Canlar", "", true, false)
			check(life.size() == 1 and not life[0].visible, "çanlar erken asılmış")
			for npc: String in ["NPC_009", "NPC_010", "NPC_011"]:
				_talk(npc)
			for id: String in QUESTS:
				check(q.status(id) == "aktif", id + " alınmadı: " + q.status(id))
			_talk("NPC_012")
			main.town.interact()
			check(main.road.letters._panel != null, "Gece Memuru mektup defterini açmadı")
			main.road.letters.close()
			_go(main.town.settlement.gate_at, "kapı")
			check(main.town.near == "cikis" and main.town.next_place() == "MAP_004", "konağın kapısı")
			wait = 5
		3: # Başka tohumlarda da her nesneye yer bulunur ve yanına varılır.
			for k in 4:
				for row: Array in [["MAP_004", "QST_020", 5], ["MAP_006", "QST_022", 6], ["MAP_005", "QST_023", 3]]:
					_enter(row[0])
					var found := _things(row[1])
					check(found.size() == row[2], "%s tohum %d: %s %d tane" % [row[0], main.map_seed, row[1], found.size()])
					for thing: Dictionary in found:
						_way_to(main.room.nearest_safe(thing["at"] + Vector3(0, 0, 0.9 if row[1] == "QST_022" else 0.0)), row[1])
			_enter("MAP_004")
			wait = 5
		4:
			check(_things("QST_020").size() == 5, "çan sayısı %d" % _things("QST_020").size())
			_gather("QST_020")
			check(q.status("QST_020") == "hazir", "çanlar bitmedi: %d" % q.progress("QST_020"))
			check(_touch("KEDI") == 1 and _touch("HEYKEL") >= 1, "kedi ya da heykel yok")
			check(main.traps.land.by["hikaye"].tale.lines.size() >= 1, "çamaşır yok")
			main.traps.land.by["hikaye"].strike()
			for k in 8:
				q.on_kill("ENM_031", false)
			check(q.status("QST_021") == "hazir", "sahte fenerler")
			wait = 60 * 6
		5:
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(tale.cats[0]["t"] == 100.0 and tale.lines[0]["t"] == 0.0 and not tale.lines[0]["mandal"], "kedi yemedi ya da ip durmadı: %s %s" % [tale.cats[0]["t"], tale.lines[0]["t"]])
			_enter("MAP_006")
			wait = 5
		6:
			check(_things("QST_022").size() == 6, "ocak ağzı %d" % _things("QST_022").size())
			_gather("QST_022")
			check(q.status("QST_022") == "hazir", "ocak ağızları bitmedi: %d" % q.progress("QST_022"))
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(tale.orders.size() >= 1 and tale.pictures.size() == 3, "emir %d, resim %d" % [tale.orders.size(), tale.pictures.size()])
			check(_touch("RESIM") == 1, "düşmüş resim asılmadı")
			order = _calm_order(tale.orders)
			main.town._place(main.room.nearest_safe(order["sus"]["at"] + Vector3(0, 0, 1.4)))
			until = "TALE_EMIR" # Resmin sözü biter, emrinki ondan sonra gelir.
			wait = 60 * 40
		7:
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(order["t"] == 1.0 and tale.pictures[0]["hal"] == "asili", "emir dönmedi ya da resim asılmadı: %s %s, uzaklık %.1f, kırık %s" % [order["t"], tale.pictures[0]["hal"], Vector2(order["sus"]["at"].x - main.player.position.x, order["sus"]["at"].z - main.player.position.z).length(), order["sus"].has("kirik")])
			order["sus"]["kirik"] = true
			tale._ash = false
			main.traps.land.by["kul_yagmuru"]._left = 3.0
			until = "LETTER_20" # Yanan emrin sözü, okunan sözün bitmesini bekler.
			wait = 60 * 20
		8:
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(main.hero.journey.letters.has("LETTER_20") and tale.pictures.any(func(p: Dictionary) -> bool: return p["hal"] == "yerde"), "yanan emir okunmadı ya da külde resim düşmedi")
			_enter("MAP_005")
			wait = 5
		9:
			var clocks: Array = things.spots.regulators()
			check(clocks.size() == 3 and _things("QST_023").size() == 3, "regülatör %d, görev %d" % [clocks.size(), _things("QST_023").size()])
			var break_: GDScript = load("res://game/scripts/wreck/breakables.gd")
			check(clocks.all(func(c: Dictionary) -> bool: return break_.kind_of(c) == ""), "regülatör kırılıyor")
			var one: Dictionary = _things("QST_023")[0]
			_go(one["at"], "regülatör")
			things._process(0.02)
			things.use()
			check(q.progress("QST_023") == 1 and not main.traps.land.by["durus"].shut, "ilk regülatör")
			_enter("MAP_005") # Yarım bırakıp dönünce kalan iki tanesi durur.
			wait = 5
		10:
			check(_things("QST_023").size() == 2, "dönünce kalan regülatör %d" % _things("QST_023").size())
			_gather("QST_023")
			check(q.status("QST_023") == "hazir" and main.traps.land.by["durus"].shut and main.traps.haste == 1.5, "kule nefes almadı")
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(_touch("ZIL") == 1 and tale.prints.size() > 30, "zil ya da ayak izi yok: %d iz" % tale.prints.size())
			for k in 7:
				_touch("NUMARA")
			check(tale.machines.all(func(m: Dictionary) -> bool: return m["sayi"] == 6 and m["fis"].size() == 6), "numaratör rulosu")
			main.town._place(main.room.nearest_safe(tale.prints[tale.prints.size() / 2]["at"]))
			until = "TALE_IZ" # Makinenin sözü biter, ayak izininki ondan sonra gelir.
			wait = 60 * 40
		11:
			var tale: RefCounted = main.traps.land.by["hikaye"].tale
			check(tale.prints.any(func(p: Dictionary) -> bool: return p["nem"] == 0.0) and tale.prints.any(func(p: Dictionary) -> bool: return p["nem"] == 1.0), "ayak izleri kurumadı")
			main.hero.journey.mark(main.hero.journey.bosses, "BOS_004")
			q.on_boss("BOS_004")
			check(q.status("QST_024") == "hazir", "son teslimat")
			main.town.enter(Vector3.INF, "MAP_019")
			wait = 5
		12:
			for npc: String in ["NPC_009", "NPC_010"]:
				_talk(npc)
			for id: String in QUESTS:
				check(q.status(id) == "bitti", "%s bitmedi: %s" % [id, q.status(id)])
			main.town._place(Vector3(-4.2, 0, -5.4))
			wait = 60 * 4
		13:
			var life: Node3D = main.town.settlement.find_children("Canlar", "", true, false)[0].get_parent()
			check(life.get_node("Canlar").visible and life._letters.visible and life._since < 20.0, "çanlar asılmadı ya da çalmadı")
			_enter("MAP_005")
			check(main.traps.land.by["durus"].shut and _things("QST_023").is_empty(), "biten görev kulede kalmadı")
			main.save_game()
			var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.read()))
			check(saved["kahraman"]["gorevler"]["QST_023"]["durum"] == "bitti" and saved["kahraman"]["yolculuk"]["konak"] == "MAP_019", "kayıt")
			for key: String in ["QST_020_FOUND_5", "QST_022_FOUND_6", "QST_023_FOUND_3", "TALE_KEDI", "TALE_KEDI_SON", "TALE_EMIR", "LETTER_20", "TALE_RESIM_1", "TALE_NUMARA_BOS", "TALE_IZ"]:
				check(told.has(tr(key)), "söylenmedi: " + key)
			check(main.hero.journey.heard.has("TALE_IZ"), "ayak izinin sözü")
		14:
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	return false
