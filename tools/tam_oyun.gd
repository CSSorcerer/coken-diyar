extends "res://tools/denge_sefer.gd"
## Baştan sona yürüyen oyun denemesi: bot ışınlanmaz. Kasabada kişilere yürür, görev alır ve verir, geçit taşına ya da kapıya yürür, bölgede görevini yapar,
## merdiveni arar, boss keser, koliyi teslim eder; rastgele anlarda oyunu kapatıp açar ve kaydın aynı kaldığına bakar.
## `XDG_DATA_HOME=<kalıcı klasör> KAHRAMAN=CHR_002 TOHUM=3 KAT=4 godot --headless --fixed-fps 30 --script tools/tam_oyun.gd -- <ağaç> [son bölge sırası] [en çok kare]`
## TERS=1: görev almadan ilk boss'u keser, sonra köye dönüp hepsini alır (boss iki kez kesilir). KAT: hasar ve can katı (hız için; yalnız akış sınanır, denge değil). Aynı klasörle yeniden çalıştırınca kaldığı yerden sürer; bitince "TAM", sorunlar "SORUN" satırıdır.

const SKIP := 260 ## Bu kadar karede kıpırdamayan takılmıştır.

var goal_at := 0
var step_time := 0.0
var most := 40000
var until := 15
var gift := 0.0
var _before := {} ## Yeniden açılırken önceki hâl.
var home := false ## Görev vermek için kasabaya dönülüyor.
var said := {}
var restarts := 0
var next_quit := 0
var count_deaths := 0
var full_tried := {}
var _where := ""
var _stood := Vector3.ZERO
var _stuck := 0
var _entered := 0
var _hunt := 0
var _odd_done := false
var _done_text := ""

func _bad(what: String) -> void:
	var key := what.split(":")[0]
	said[key] = said.get(key, 0) + 1
	if said[key] < 4:
		print("SORUN %s %s%s kare %d %s" % [main.class_id, main.map_id, " (içeride %s)" % main.town.settlement.place if main.town.inside else "", n, what])

func _open() -> bool:
	var args := OS.get_cmdline_user_args()
	tree = args[0]
	until = int(args[1]) if args.size() > 1 else 15
	most = int(args[2]) if args.size() > 2 else most
	gift = float(OS.get_environment("KAT")) if OS.has_environment("KAT") else 3.0
	seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 7)
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	if not FileAccess.file_exists("user://save.json"):
		(load("res://tools/kahraman.gd") as GDScript).pick()
	_boot()
	if OS.has_environment("BASLA") and main.hero.level == 1: # Ortadan başla: geçitler, bosslar, seviye, kuşam.
		stage = int(OS.get_environment("BASLA"))
		_make_up()
		for k in stage + 1:
			if not root.get_node("Db").get_data(ROUTE[k]).has("gecitsiz") and not main.hero.waypoints.has(ROUTE[k]):
				main.hero.waypoints.append(ROUTE[k])
		for k: int in {3: 0, 7: 0, 11: 0, 15: 0}:
			if k < stage:
				main.hero.journey.mark(main.hero.journey.bosses, {3: "BOS_001", 7: "BOS_002", 11: "BOS_003", 15: "BOS_004"}[k])
		for k: int in {4: 0, 8: 0, 12: 0}:
			if k <= stage:
				main.hero.waypoints.append({4: "MAP_011", 8: "MAP_015", 12: "MAP_019"}[k])
		_grow()
		goal_at = _reached()
	next_quit = randi_range(200, 5000)
	return false

func _boot() -> void:
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	_ready_hero()

func _ready_hero() -> void:
	main.mouse.set_process(false)
	main.player.stats.bonus["hasar"] = float(main.player.stats.bonus.get("hasar", 0.0)) + gift
	main.player.stats.bonus["can"] = float(main.player.stats.bonus.get("can", 0.0)) + gift
	main.hero.refresh()
	main.player.health.hp = main.player.health.max_hp
	main.player.health.died.connect(func() -> void:
		count_deaths += 1
		if OS.has_environment("AYRINTI"):
			print("  öldü %d %s %s darbe %s etki %s" % [n, main.map_id, main.player.position, str(main.swarm_view.swarm.blow).left(160), main.player.fx.keys()]))
	wit = Wit.new(main, tree)
	_grow()
	goal_at = _reached()
	_where = ""
	_loot = null
	_left.clear()
	home = false

## Boss'lara göre sıradaki bölge.
func _reached() -> int:
	var best := 0
	if OS.has_environment("TERS") and main.hero.journey.bosses.has("BOS_001"): # Görevleri boss'tan sonra alır; ilk perde baştan yürünür.
		for k in 4:
			if not QUESTS[ROUTE[k]].all(func(id: String) -> bool: return main.quests.status(id) == "bitti"):
				return k
	for k in ROUTE.size():
		if main.hero.waypoints.has(ROUTE[k]):
			best = maxi(best, k)
	for k: int in {3: "BOS_001", 7: "BOS_002", 11: "BOS_003"}:
		if main.hero.journey.bosses.has({3: "BOS_001", 7: "BOS_002", 11: "BOS_003"}[k]):
			best = maxi(best, k + 1)
	return best

func _process(delta: float) -> bool:
	step_time = delta
	if main == null and _before.is_empty():
		return _open()
	n += 1
	if not _before.is_empty(): # Yeni sahne kuruldu mu?
		if current_scene != null and not is_instance_valid(main) and current_scene.is_node_ready():
			main = current_scene
			_compare(_before)
			_before = {}
			_ready_hero()
		return false
	if n % 400 == 0 and OS.has_environment("AYRINTI"):
		var b: int = main.swarm_view.swarm.boss_index()
		print("  .. %d %s içeride %s hedef %s sv%d %s can %d/%d%s" % [n, main.map_id, main.town.inside, ROUTE[mini(goal_at, 15)], main.hero.level, main.player.position, main.player.health.hp, main.player.health.max_hp, " boss %d/%d" % [main.swarm_view.swarm.hp[b], main.swarm_view.swarm.mind[b]["tam"]] if b >= 0 else ""])
	if n >= most:
		return _finish("süre doldu")
	if _screens():
		return false
	if _done_text != "":
		return _finish(_done_text)
	t += 1
	if n >= next_quit and n % 7 == 0:
		next_quit = n + randi_range(2500, 7000)
		_restart()
		return false
	_watch()
	if main.hero.skill_points > 0 or main.hero.points > 0:
		_grow()
	if main.town.inside:
		_in_town()
	else:
		_in_field()
	return false

func _finish(why: String) -> bool:
	main.save_game()
	print("TAM %s %s: %s · %s sv%d altın %d · %d ölüm, %d açılış, görev %s · düğüm %d nesne %d bellek %.0f MB · sorun %s" % [main.class_id, tree, why, main.map_id, main.hero.level, main.inventory.gold, count_deaths, restarts,
		", ".join(main.quests.state.keys().map(func(q: String) -> String: return q.right(2) + ":" + String(main.quests.status(q)).left(1))), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), OS.get_static_memory_usage() / 1048576.0, str(said)])
	quit()
	return true

func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		root.push_input(e)

## Açık ekranlar: insan gibi kapatır. true: oyun duraklıyor.
func _screens() -> bool:
	if not paused:
		return false
	var end: Control = main.get_node("Ui/Son")
	if end.visible:
		end._retry()
		_shop()
		return true
	var tale: Control = main.road.last_post.screen
	if tale._panel:
		if n % 20 == 0:
			if tale._choosing:
				tale._buttons[0].pressed.emit()
			else:
				_key(KEY_SPACE)
		return true
	if main.road.act_screen._panel:
		if n % 40 == 0:
			_key(KEY_SPACE)
		return true
	var seals: Control = main.road.office.closing
	if seals._panel: # Yirmi dördüncü mektup.
		_key(KEY_SPACE)
		if seals._button.visible:
			seals._button.pressed.emit()
			main.road.letters.close()
		return true
	if main.town.journal._panel or main.town.travel_screen._panel or main.town.screen._panel:
		_stuck += 1
		if _stuck == 400:
			_bad("kapanmayan ekran: görev %s yol %s dükkân %s" % [main.town.journal._panel, main.town.travel_screen._panel, main.town.screen._panel])
			main.town.journal.close()
		return true
	_stuck += 1
	if _stuck == 600:
		_bad("oyun duraklamış kaldı: %s" % str(main.get_node("Ui").get_children().filter(func(c: Node) -> bool: return c.get("_panel") != null).map(func(c: Node) -> String: return (c.get_script() as Script).resource_path)))
		paused = false
	return true

# --- Kayıt ---

static func _norm(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)

func _state() -> Dictionary:
	var out := Save.snapshot(main.hero, main.inventory, main.skill_view.book, "x", main.stash, main.quests.state).duplicate(true)
	var k: Dictionary = out["kahraman"]
	for id: String in k["gorevler"]:
		k["gorevler"][id].erase("kalan")
	return k

func _restart() -> void:
	main.save_game()
	_before = _state()
	paused = false
	reload_current_scene() # Oyunun kendi yeniden açılışı (kahraman, zorluk değişimi) budur.
	restarts += 1

func _compare(before: Dictionary) -> void:
	var after := _state()
	for key: String in before:
		if key in ["yolculuk"]:
			for part: String in before[key]:
				if part not in ["konak", "emanet", "emanet_altin", "ekran"] and _norm(before[key][part]) != _norm(after[key][part]):
					_bad("kayıt farkı yolculuk.%s: %s -> %s" % [part, _norm(before[key][part]).left(200), _norm(after[key][part]).left(200)])
		elif key == "yetenekler":
			for id: String in before[key]:
				if int(before[key][id]) != int(after[key].get(id, 0)):
					_bad("kayıt farkı yetenek: " + id)
		elif _norm(before[key]) != _norm(after[key]):
			_bad("kayıt farkı %s: %s -> %s" % [key, _norm(before[key]).left(260), _norm(after[key]).left(260)])

# --- Gözcü ---

func _watch() -> void:
	var p: Node3D = main.player
	var h: RefCounted = p.health
	var s: RefCounted = main.swarm_view.swarm
	if not p.position.is_finite() or is_nan(h.hp) or is_nan(h.mana) or h.hp > h.max_hp + 0.5:
		_bad("bozuk kahraman: %s can %s/%s mana %s" % [p.position, h.hp, h.max_hp, h.mana])
	if main.inventory.gold < 0 or main.hero.skill_points < 0 or main.hero.points < 0 or main.hero.xp < 0.0:
		_bad("eksi sayı: %s %s %s" % [main.inventory.gold, main.hero.skill_points, main.hero.points])
	var place := "%s|%s|%s" % [main.town.inside, main.town.settlement.place if main.town.inside else main.map_id, main.map_seed]
	if place != _where:
		_where = place
		_entered = n
		_stuck = 0
		_hunt = n
		_loot = null
		_least = s.count()
		_left.clear()
		wit.survey()
	if n % 30 == 0:
		if Wit.flat(_stood, p.position) < 0.4:
			_stuck += 30
		else:
			_stuck = 0
			_stood = p.position
	if main.town.inside:
		return
	if n % 30 == 0:
		var seen: Dictionary = wit.survey()
		if main.exit_at != Vector3.INF and not seen.has(main.room.tile_at(main.exit_at)) and main.room.is_solid(p.position):
			_bad("çıkışa yol yok: %s çıkış %s kahraman %s" % [main.map_seed, main.exit_at, p.position])
		for i: int in s.count():
			if not s.pos[i].is_finite() or is_nan(s.hp[i]):
				_bad("bozuk canavar: %s" % s.kind[i])
			elif s.falling[i] <= 0.0 and main.room.outside(s.pos[i]):
				_bad("harita dışında canavar: %s %s" % [s.kind[i], s.pos[i]])
			elif not wit.reachable(s.pos[i]):
				s.mind[i]["_uzak"] = int(s.mind[i].get("_uzak", 0)) + 1
				if s.mind[i]["_uzak"] == 40:
					_bad("ulaşılmaz canavar: %s %s %s" % [s.kind[i], s.pos[i], str(s.mind[i]).left(120)])
			else:
				s.mind[i].erase("_uzak")

func _walk(to: Vector3) -> void:
	var p: Node3D = main.player
	p.steer = Vector2.ZERO
	main.mouse.goal = to
	main.mouse._held = true # Vardı sayıp durmasın.
	main.mouse._walk(1.0 / Engine.physics_ticks_per_second if step_time == 0.0 else step_time, 0.05) # Farenin kendi yürüyüşü.
	if _stuck >= SKIP:
		_bad("yürürken takıldı: %s -> %s yön %s yakın %s" % [p.position, to, p.steer, main.town.near])
		_stuck = 0
		main.town._place(to if main.town.current_floor().is_walkable(to) else main.town.current_floor().nearest_safe(to))

func _flat(to: Vector3) -> float:
	return Wit.flat(main.player.position, to)

# --- Kasaba ---

func _in_town() -> void:
	main.arsenal_view.mouse_attack = false
	if n - _entered < 20:
		return
	if n - _entered == 20:
		_shop()
		if main.inventory.portals < 3 and main.inventory.gold > 200:
			Trade.buy(main.inventory, "donus", _prices())
	if n - _entered > 5000:
		_bad("kasabada kaldı: hedef %s yakın %s" % [ROUTE[mini(goal_at, 15)], main.town.near])
		_done_text = "kasabada kaldı"
	var q: RefCounted = main.quests
	if OS.has_environment("TERS") and main.hero.journey.bosses.has("BOS_001") and _reached() < 4:
		goal_at = _reached()
		if main.town.settlement.place != "": # Köye dön: işler orada.
			_walk(main.town.waypoint_at)
			if main.town.near == "gecit":
				main.town.travel_screen.go("")
			return
	for person: Dictionary in main.town.people if not OS.has_environment("TERS") or main.hero.journey.bosses.has("BOS_001") else []:
		var npc: String = person["veri"]["id"]
		var offer: String = q.offer_of(npc)
		if offer == "":
			continue
		if main.town.near != npc:
			_walk(person["konum"] + Vector3(0, 0, 1.0) if _flat(person["konum"]) > 1.3 else person["konum"])
			if _flat(person["konum"]) < 1.2 and main.town.near != npc:
				_bad("kişiye konuşulamıyor: %s yakın %s" % [npc, main.town.near])
				person["konum"] = Vector3(999, 0, 999)
			return
		_talk(offer)
		return
	home = false
	if q.state.values().any(func(st: Dictionary) -> bool: return st.has("bos") and st["durum"] == "aktif") and main.town.settlement.hearth != Vector3.INF:
		_walk(main.town.settlement.hearth)
		return
	if main.town.return_at != Vector3.INF:
		main.town.use_portal()
		return
	if goal_at > 15:
		if OS.has_environment("DEVAM") and main.hero.difficulty == "normal":
			_after_the_end()
		else:
			_done_text = "oyun bitti"
		return
	if main.hero.difficulty != "normal" and goal_at > int(OS.get_environment("DEVAM")):
		_done_text = "oyun bitti"
		return
	var want: String = ROUTE[goal_at]
	var gate: String = main.town.next_place() if main.town.settlement.place != "" else ""
	if gate == want:
		_walk(main.town.settlement.gate_at)
		if main.town.near == "cikis":
			main.town.interact()
		return
	# Geçit taşı: hedefe en yakın bilinen durak.
	var stop := ""
	for k in range(goal_at, -1, -1):
		if main.town.travel_screen.known(ROUTE[k]) and not root.get_node("Db").get_data(ROUTE[k]).has("gecitsiz"):
			stop = ROUTE[k]
			break
	var hub: String = {4: "MAP_011", 8: "MAP_015", 12: "MAP_019"}.get(goal_at, "")
	if hub != "" and main.town.travel_screen.known(hub):
		stop = hub
	elif stop == "":
		_bad("gidilecek geçit yok: " + want)
		_done_text = "yol yok"
		return
	_walk(main.town.waypoint_at)
	if main.town.near == "gecit":
		main.town.interact()
		if main.town.travel_screen._panel:
			main.town.travel_screen.go(stop)

## Oyun bitti (DEVAM=<Kâbus'ta oynanacak son bölge sırası>): memurun görevi, dairenin ilk katı, dönüş, ödül, sonra konaktan Kâbus'a geçiş.
func _after_the_end() -> void:
	var q: RefCounted = main.quests
	if main.hero.journey.kat == 0:
		_walk(main.town.waypoint_at)
		if main.town.near == "gecit":
			if q.status("QST_026") != "aktif" or not main.town.travel_screen.stops(4).has("MAP_020"):
				if main.town.settlement.place != "MAP_019":
					main.town.travel_screen.go("MAP_019")
					return
				_bad("daireye yol açılmadı: " + q.status("QST_026"))
				_done_text = "daire kapalı"
				return
			main.town.travel_screen.go("MAP_020")
		return
	if main.town.settlement.place != "MAP_019": # Yeniden açılışta köyde uyanılır; memur konaktadır.
		_walk(main.town.waypoint_at)
		if main.town.near == "gecit":
			main.town.travel_screen.go("MAP_019")
		return
	if q.status("QST_026") == "hazir":
		_bad("memur koliyi almıyor: ")
	if main.hero.attempts != ["normal", "kabus"]:
		_bad("Kâbus açılmadı: %s" % str(main.hero.attempts))
		_done_text = "Kâbus yok"
		return
	main.save_game()
	_before = _state()
	_before["zorluk"] = "kabus"
	for own: String in ["gorevler", "gecitler", "sifirlandi", "yolculuk"]: # Bunlar her denemede baştan başlar.
		_before.erase(own)
	main.town.travel_screen.open()
	main.town.travel_screen._open_tiers()
	main.menu.tiers._go(1)
	print("  Kâbus'a geçildi, kare ", n)

## Dairenin katı: kesilir, merdivene gidilir, koli alınıp çıkılır.
func _in_office() -> void:
	var office: Node = main.road.office
	var i: int = wit.prey()
	if not office.cleared:
		if i >= 0:
			_fight(i)
		return
	if office.screen._panel:
		return
	main.arsenal_view.mouse_attack = false
	_walk(main.exit_at)
	if main.town.near == "cikis":
		main.town.interact()
		if office.screen._panel == null:
			_bad("kat ekranı açılmadı: ")
			_done_text = "kat"
			return
		var gold: int = main.inventory.gold
		var due: int = int(office.parcel["altin"])
		office.screen._act(office.leave)
		if main.town.settlement.place != "MAP_019" or not main.town.inside or main.inventory.gold < gold + due:
			_bad("koli teslim edilmedi: %d + %d -> %d" % [gold, due, main.inventory.gold])

func _talk(id: String) -> void:
	var q: RefCounted = main.quests
	main.town.journal.open(id)
	if main.town.journal._panel == null:
		return
	var turning: bool = q.status(id) == "hazir"
	var gives: bool = turning and ["esya", "tas", "esya_kimlik"].any(func(k: String) -> bool: return q.defs[id]["odul"].has(k))
	if gives and not full_tried.has(id): # Dolu çantayla ödül: hiçbir şey değişmemeli.
		full_tried[id] = true
		var kept: Array = main.inventory.bag.duplicate(true)
		while main.inventory.add({"item": "ITM_080", "nadirlik": "tas", "ekler": [], "tanimli": true} if main.inventory.items.has("ITM_080") else main.loot.make_gem("tas")):
			pass
		var was := [main.inventory.gold, main.hero.skill_points, main.hero.points]
		main.town.journal.act()
		if was != [main.inventory.gold, main.hero.skill_points, main.hero.points] or q.status(id) != "hazir" or main.town.journal._panel == null:
			_bad("dolu çanta ödülü: " + id)
		main.inventory.bag.assign(kept)
		main.inventory.changed.emit()
	main.town.journal.act()
	if turning and q.status(id) != ("yok" if q.defs[id].has("tekrar") else "bitti"):
		_bad("görev teslim edilemedi: %s çanta %d" % [id, main.inventory.bag.size()])
		main.town.journal.close()
		_shop()

# --- Bölge ---

func _in_field() -> void:
	var s: RefCounted = main.swarm_view.swarm
	var q: RefCounted = main.quests
	var at: int = ROUTE.find(main.map_id)
	if t % 20 == 0:
		while main.ground_loot.nearest_item(2.4) >= 0 and main.inventory.bag.size() < 24:
			if not main.ground_loot.pick(main.ground_loot.nearest_item(2.4)):
				_wear(true)
				break
		_wear(main.inventory.bag.size() > 14)
	if t % 60 == 1:
		wit.survey()
	if n - _entered > 22000:
		_bad("bölge bitmiyor: hedef %s, canavar %d, görev %s" % [ROUTE[mini(goal_at, 15)], s.count(), str(q.state).left(300)])
		_done_text = "bölge bitmedi"
		return
	if main.road.office.n > 0:
		_in_office()
		return
	var post: Node3D = main.road.last_post
	var boss: int = s.boss_index()
	if main.map_id == "MAP_021" and boss >= 0 and s.mind[boss].has("diz"):
		if post.state == post.OFFERED:
			_walk(s.pos[boss] + Vector3(0, 0, 1.1))
			if main.town.near == "nesne":
				main.town.interact()
		else:
			main.player.steer = Vector2.ZERO
		return
	# Yakındaki uyanık canavar önce.
	var i: int = wit.prey()
	if boss >= 0:
		i = boss
	var gap: float = _flat(s.pos[i]) if i >= 0 else INF
	if i >= 0 and gap < 9.0 and wit.reachable(s.pos[i]) or boss >= 0:
		_fight(i)
		return
	main.arsenal_view.mouse_attack = false
	# Hazır görev varsa kapıyla dön (bir tanesi yolda bırakılır: yarım bırakıp dönme de sınanır).
	if not home and main.inventory.portals > 0 and n - _entered > 300 and _ready_here() and not main.road.office.n > 0:
		home = true
		main.town.use_portal()
		return
	var things: Node = main.get_node("Emanetler")
	for thing: Dictionary in things.things:
		if thing.has("_atla"):
			continue
		if not wit.reachable(thing["at"]):
			_bad("görev nesnesine yol yok: %s %s" % [thing["id"], thing["at"]])
			thing["_atla"] = true
			continue
		if _flat(thing["at"]) < 1.0:
			thing["_yanda"] = int(thing.get("_yanda", 0)) + 1
			if main.town.near == "nesne":
				main.town.interact()
				return
			if thing["_yanda"] > 200:
				_bad("nesne alınmıyor: %s yakın %s" % [thing["id"], main.town.near])
				thing["_atla"] = true
		_walk(thing["at"])
		return
	if i >= 0 and _wanted_kills() and wit.reachable(s.pos[i]) and n - _hunt < 9000:
		_fight(i)
		return
	if main.exit_at == Vector3.INF:
		if i >= 0:
			_fight(i)
		elif n - _entered > 1500 and main.road._open_at < 0.0 and main.town.next_place() == "":
			_bad("çıkış açılmadı: ")
			_done_text = "çıkış yok"
		else:
			main.player.steer = Vector2.ZERO
			_stuck = 0
		return
	if at == goal_at:
		goal_at += 1
	_walk(main.exit_at)
	if main.town.near == "cikis":
		if goal_at > 15 and not OS.has_environment("DEVAM"):
			_done_text = "oyun bitti"
		main.town.interact()

func _fight(i: int) -> void:
	var s: RefCounted = main.swarm_view.swarm
	if s.count() < _least:
		_least = s.count()
		_hunt = n
	if _flat(s.pos[i]) <= 6.0:
		_stuck = 0
	if _flat(s.pos[i]) > 9.0 and wit.reachable(s.pos[i]):
		main.arsenal_view.mouse_attack = false
		_walk(s.pos[i])
		return
	wit.play(i)
	if _stuck >= SKIP and _flat(s.pos[i]) > 6.0:
		_bad("canavara yürürken takıldı: %s -> %s %s · etki %s yön %s taşınıyor %s basılır %s hız %s akıl %s" % [main.player.position, s.kind[i], s.pos[i], main.player.fx.keys(), main.player.steer, main.player.carried, main.room.is_walkable(main.player.position), main.player.haste, str(s.mind[i]).left(200)])
		_stuck = 0
		main.town._place(main.room.nearest_safe(s.pos[i]))
	if n - _hunt == 3600 and s.boss_index() < 0:
		_bad("öldürülemeyen canavar: %s %s can %s akıl %s" % [s.kind[i], s.pos[i], s.hp[i], str(s.mind[i]).left(200)])
		s.hp[i] = 1.0

## Bu bölgede kesmekle biten bir görev sürüyor mu?
func _wanted_kills() -> bool:
	var q: RefCounted = main.quests
	var here: Array = root.get_node("Db").get_data(main.map_id).get("dusmanlar", [])
	return q.state.keys().any(func(id: String) -> bool:
		var goal: String = q.defs[id].get("dusurur", q.defs[id]["hedef"])
		return q.status(id) == "aktif" and (q.maps_of(id).is_empty() or q.maps_of(id).has(main.map_id)) and (goal in ["", "sampiyon"] or here.has(goal)) and not String(goal).begins_with("BOS_"))

func _ready_here() -> bool:
	return main.quests.state.keys().any(func(id: String) -> bool: return main.quests.status(id) == "hazir") and not _wanted_kills() and main.get_node("Emanetler").things.is_empty()
