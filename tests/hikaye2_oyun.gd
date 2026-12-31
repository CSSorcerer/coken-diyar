extends SceneTree
## 2. perdenin çevre hikâyeleri baştan sona (GDD 16: 10-21): godot --headless --fixed-fps 60 --script tests/hikaye2_oyun.gd [-- tohum]
## Gerçek sahnede her bölge birkaç tohumla kurulur; kahraman farenin yürüyüşüyle girişten her hikâyeye ve çıkışa gider, düğmeye basar, izi denetlenir (canavarsız).

const ROUNDS := 5
const NEAR := 1.7

var main: Node
var n := 0
var fails := 0
var walked := 0
var met := {} ## Hikâye -> kaç kez denendi.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - %s #%d: %s" % [main.map_id, main.map_seed, text])

## Bir haritayı bildirilen tohumuyla yeniden kurar: `-- MAP_002 974472 [MAP_012 652804 ...]`.
func _again(id: String, wanted: int) -> void:
	for k in 20000000:
		seed(k)
		if randi() % 1000000 == wanted:
			seed(k)
			break
	_region(id)

func _open(id: String) -> void:
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	if id != "MAP_014":
		main.swarm_view.swarm.clear()
	main.get_node("Emanetler")._process(0.01)
	main.traps.land.tick(0.01)

func _host() -> RefCounted:
	return main.traps.land.by["hikaye"]

func _run(time: float) -> void:
	for k in int(time * 60.0):
		main.traps.land.tick(1.0 / 60.0)
		main.get_node("Olaylar").sprites.begin(1.0 / 60.0)
		_host().draw(main.get_node("Olaylar"), 1.0 / 60.0)
		main.get_node("Olaylar").sprites.finish()

func _walk(to: Vector3, near: float) -> bool:
	var p: Node3D = main.player
	main.mouse.goal = to
	main.mouse._held = true
	main.mouse._path_wait = 0.0
	walked += 1
	for k in 60 * 80:
		if Vector2(p.position.x - to.x, p.position.z - to.z).length() <= near:
			return true
		p.steer = Vector2.ZERO
		main.mouse._walk(1.0 / 60.0, 0.05)
		p.step(1.0 / 60.0, p.steer, false)
	return false

func _story(spot: Dictionary) -> void:
	var tag: String = spot["ad"]
	var tale: RefCounted = _host().tale
	met[tag] = met.get(tag, 0) + 1
	var there := _walk(spot["at"], NEAR)
	if not there: # Arada mantar kalabilir; oyunda önemli olan düğmenin çıkmasıdır.
		_host().tick(0.001)
		there = _host().close.get("ad", "") == tag
	check(there, "%s yanına yürünemedi %s, kahraman %s" % [tag, spot["at"], main.player.position])
	if not there:
		main.town._place(main.room.nearest_safe(spot["at"]))
	_host().tick(0.001)
	if tag != "KUTU" or not _host().close.is_empty(): # Yakında başka düğme varsa en yakın olan çıkar.
		check(not _host().close.is_empty(), tag + " düğmesi çıkmadı")
	main.town._process(0.0)
	if _host().close.get("ad", "") == tag and main.town.near == "hikaye":
		check(main.town.reach.text() != "TALE_%s_DO" % tag, tag + " düğme yazısı yok")
		main.town.interact()
	else:
		spot["is"].call(spot)
	var said: String = main.get_node("Emanetler").caption.text
	check(said != "" and not said.begins_with("TALE_"), "%s sözü yok: %s" % [tag, said])
	match tag:
		"KUTU":
			check(tale.boxes.any(func(b: Dictionary) -> bool: return b["kopuk"]), "mantar kopmadı")
		"PENCERE":
			_run(1.0)
			check(tale.windows.any(func(w: Dictionary) -> bool: return w["perde"] == 1.0 and w["kumas"].size() == 2 and (w["lamba"].is_empty() or w["lamba"]["guc"] < 0.2)), "perde kapanmadı %s" % str(tale.windows.map(func(w: Dictionary) -> Array: return [w["perde"], w["kumas"].size(), w["lamba"].get("guc", -1)])))
		"ARABA":
			var one: Dictionary = tale.carts.filter(func(c: Dictionary) -> bool: return c["hiz"] > 5.0)[0]
			var before: Vector3 = one["zarf"][0]["at"]
			_run(12.0)
			check(one["aci"] > 6.0 and one["hiz"] < 9.0, "teker dönmedi: %.1f" % one["aci"])
			check(one["zarf"].any(func(z: Dictionary) -> bool: return z["at"] != before) and one["zarf"].all(func(z: Dictionary) -> bool: return z["at"].distance_to(one["at"]) < 7.0), "zarflar")
		"LEVHA":
			var one: Dictionary = tale.parts[0].trees[0]
			var old: Array = one["levha"].map(func(b: Dictionary) -> float: return b["son"])
			_run(26.0)
			check(one["levha"].any(func(b: Dictionary) -> bool: return b["ters"]), "köy levhası ters dönmedi")
			check(range(8).filter(func(k: int) -> bool: return old[k] == one["levha"][k]["son"]).size() >= 4, "levhalar yerinde durmuyor")
		"ASIK":
			var one: Dictionary = tale.parts[0].lovers[0]
			_run(2.0)
			check(one["kosu"] < 0.0 and one["kesik"] < 0.0, "zarf karşıya varmadı")
			main.traps.land.blow(one["at"] + Vector3(-0.8, 0, 0), 0.35)
			_run(5.0)
			check(one["guc"] == [0.0, 0.0] and one["hangi"] == 0, "biri kesilince öbürü sönmedi %s" % str(one["guc"]))
		"UYUYAN":
			var one: Dictionary = tale.parts[0].sleepers[0]
			_run(4.0)
			check(one["uyanik"] == 9.0 and one.has("iz") and one["kalkan"].has("silik"), "uyuyan dağılmadı")
		"CAN":
			var one: Dictionary = tale.parts[1].bells[0]
			_run(5.0)
			check(one["t"] < 0.0 and one["yama"].size() >= 4 and one["yama"].all(func(p: Dictionary) -> bool: return p["kuru"] == 1.0), "yosun kurumadı")
		"CESME":
			var one: Dictionary = tale.parts[1].wells[0]
			_run(1.7)
			check(one["harf"].visible and one["harf"].text.length() == 1, "suda harf yok")
			_run(13.0)
			check(main.get_node("Emanetler").caption.text.begins_with(tr("TALE_CESME").left(20)), "çeşme mırıldanmadı: " + main.get_node("Emanetler").caption.text)
		"BOY":
			_run(1.0)
			check(tale.board["isik"].min() > 0.8 and tale.board["t"] == 1.0 and main.hero.journey.heard.has("TALE_BOY"), "çizikler parlamadı ya da boy yazılmadı")

func _region(id: String) -> void:
	_open(id)
	var tale: RefCounted = _host().tale
	check(tale.told.size() >= (1 if id == "MAP_013" else 3), "az hikâye: " + str(tale.told))
	var done := {}
	for spot: Dictionary in _host().spots.duplicate():
		if not done.has(spot["ad"]) and (not spot["hazir"].is_valid() or spot["hazir"].call()): # Boyu yazılan bir daha ölçülmez.
			done[spot["ad"]] = true
			_story(spot)
	check(_walk(main.exit_at, 1.9), "hikâyeler çıkışın yolunu kesti")

func _ring() -> void:
	_open("MAP_014")
	var tale: RefCounted = _host().tale
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	check(tale.seats.size() >= 34 and boss >= 0, "dinleyici %d, boss %d" % [tale.seats.size(), boss])
	var still: Transform3D = tale.seats[0]["sus"]["parca"]["yer"]
	swarm.mind[boss]["okur"] = true
	_run(1.5)
	var bent: Transform3D = tale.seats[0]["sus"]["parca"]["yer"]
	check(tale.bow == 1.0 and bent.basis.y.angle_to(still.basis.y) > 0.15 and bent.basis.y.angle_to(still.basis.y) < 0.6, "okurken eğilmediler")
	check((bent.basis.y * Vector3(1, 0, 1)).dot(swarm.pos[boss] - tale.seats[0]["at"]) > 0.0, "sahneye değil arkaya eğildiler")
	swarm.mind[boss].erase("okur")
	_run(1.6)
	check((tale.seats[0]["sus"]["parca"]["yer"] as Transform3D).basis.y.angle_to(still.basis.y) < 0.02, "doğrulmadılar")
	swarm.clear()
	_run(9.5)
	check(tale.seats.all(func(s: Dictionary) -> bool: return s["git"] == 1.0 and s["sus"].has("kirik")), "dinleyiciler gitmedi")
	check(tale.seats.all(func(s: Dictionary) -> bool: return absf((s["tabure"]["yer"] as Transform3D).basis.y.normalized().y) < 0.3), "tabureler devrilmedi")

func _boots() -> Node3D:
	return main.town.settlement.find_children("Cizmeler", "", true, false)[0]

func _process(_delta: float) -> bool:
	if main == null:
		var word := Array(OS.get_cmdline_user_args())
		seed(int(word[0]) if not word.is_empty() else 5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if main.road.act_screen._panel:
		main.road.act_screen.close()
	main.player.health.setup(1e7)
	var args := OS.get_cmdline_user_args()
	if args.size() > 1:
		if n == 3:
			for k in range(0, args.size(), 2):
				_again(args[k], int(args[k + 1]))
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
		return false
	if n >= 3 and n < 3 + ROUNDS * 2:
		_region("MAP_012" if n % 2 else "MAP_002")
	elif n == 3 + ROUNDS * 2:
		_region("MAP_013")
		main.quests.accept("QST_013") # On ikinci ulak bulunur, fener konur; dönünce ikisi de oradadır.
		main.get_node("Emanetler")._process(0.01)
		var things: Node = main.get_node("Emanetler")
		main.town._place(things.things[0]["at"] + Vector3(0, 0, 1.2))
		things._process(0.01)
		things.use()
		check(main.quests.progress("QST_013") == 1, "ulak bulunmadı")
		_region("MAP_013")
		check(_host().tale.told.has("ULAK") and _host().props("yol_isigi").size() == 1, "dönünce fener yok")
		check(not _host().tale.board["boy"].is_empty(), "dönünce boy çiziği yok")
		_ring()
	elif n == 5 + ROUNDS * 2:
		main.town.enter(Vector3.INF, "MAP_011")
	elif n == 9 + ROUNDS * 2:
		check(_boots()._pair.size() == 2 and not _boots().gone, "çizmeler kapıda değil")
		check(_boots()._cut["kapi"].get_surface_count() > 0 and (_boots()._cut["cizme"] as Array).all(func(m: Mesh) -> bool: return m.get_aabb().size.y > 0.25 and m.get_aabb().size.y < 0.5), "çizme kapıdan ayrılmadı %s" % str(_boots()._cut["cizme"].map(func(m: Mesh) -> AABB: return m.get_aabb())))
		main.quests.state["QST_013"] = {"durum": "bitti", "sayi": 1}
	elif n == 9 + ROUNDS * 2 + 60 * 8:
		check(_boots().gone and _boots()._pair.is_empty() and main.town.settlement.signs.any(func(s: Dictionary) -> bool: return s["anahtar"] == "SIGN_BOOTS_GONE"), "çizmeler kalkmadı")
		main.town.enter(Vector3.INF, "")
		main.town.enter(Vector3.INF, "MAP_011")
	elif n == 12 + ROUNDS * 2 + 60 * 8:
		check(_boots().gone and _boots().get_child_count() == 1, "dönünce yalnız gölge kalmalı")
		for tag: String in ["KUTU", "PENCERE", "ARABA", "LEVHA", "ASIK", "UYUYAN", "CAN", "CESME", "BOY", "ULAK"]:
			check(met.has(tag), tag + " hiçbir tohumda çıkmadı")
		print("HIKAYE2: %d yürüyüş, %s" % [walked, str(met)])
		print("SONUC: %d hata" % fails)
		quit(1 if fails else 0)
		return true
	return false
