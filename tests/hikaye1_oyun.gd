extends SceneTree
## 1. perdenin çevre hikâyelerine yürüyüş (GDD 16, satır 1-6, 45, 46): XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/hikaye1_oyun.gd [-- tohum]
## Gerçek sahnede üç tohum: her hikâyeye karo karo yol aranır, düğmesine basılır ya da vurulur, izi denetlenir. Altın ve mektup defteri şişmez. Kayıt en sonda yeniden okunur.

const ROUNDS := 3
const GRID := 0.4
const Road := preload("res://game/scripts/map/mechanics/tales_road.gd")
const Save := preload("res://game/scripts/core/save.gd")

var main: Node
var n := 0
var wait := 0
var round_ := 0
var step := 0
var fails := 0
var told := {}
var gold := 0
var held := {}
var patience := 0
var reach := {} ## Yürünen noktalar.
var skipped: Array = [] ## Uygun yeri olmayan hikâyeler.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - %s tohum %d: %s" % [main.map_id, main.map_seed, text])

## Girişten kahramanın gövdesiyle varılan noktalar (0,4 m ızgara; sütun, boşluk ve süs daireleri sayılır).
func _reach() -> Dictionary:
	var room: Node3D = main.room
	var from := Vector2i.ZERO
	var free := func(p: Vector2i) -> bool:
		var at: Vector3 = main.start_at + Vector3(p.x, 0, p.y) * GRID
		return room.is_walkable(at) and not room.is_blocked(at) and room.solids.hit(at).is_empty()
	for r in 5: # Giriş süse değiyorsa yanındaki boş nokta.
		if free.call(Vector2i(r, 0)):
			from = Vector2i(r, 0)
			break
	var seen := {from: true}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		var p: Vector2i = open.pop_back()
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			if not seen.has(p + side) and free.call(p + side):
				seen[p + side] = true
				open.append(p + side)
	return seen

## O yere yürünüyorsa gövdenin durabildiği en yakın nokta; değilse sınama kalır.
func _way_to(goal: Vector3, what: String) -> Vector3:
	var best := Vector3.INF
	for p: Vector2i in reach:
		var at: Vector3 = main.start_at + Vector3(p.x, 0, p.y) * GRID
		if best == Vector3.INF or at.distance_squared_to(goal) < best.distance_squared_to(goal):
			best = at
	check(best.distance_to(Vector3(goal.x, best.y, goal.z)) < 0.9, "%s yanına yürünmüyor: %.1f m" % [what, best.distance_to(goal)])
	return best

## Hikâye yerleşmediyse gerçekten uygun yer olmamalı; atlanan sayılır ve sonda yazılır.
func _missing(kind: String, ahead: float) -> void:
	var host: RefCounted = main.traps.land.by["hikaye"]
	check(Road.pick(host, kind, ahead).is_empty(), kind + " varken hikâyesi konmadı")
	skipped.append("%s %d" % [kind, main.map_seed])

func _go(at: Vector3) -> void:
	main.town._place(main.room.nearest_safe(at))

func _enter(id: String) -> void:
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.player.health.setup(1e7)
	_go(main.start_at)
	main.swarm_view.swarm.clear()
	main.get_node("Emanetler")._process(0.01)
	main.traps.land.tick(0.001)
	check(main.room.grid.is_connected_without([] as Array[int]), "yol kopuk")
	reach = _reach()
	for spot: Dictionary in main.traps.land.by["hikaye"].spots:
		check(main.exit_at.distance_to(spot["at"]) > 3.9 and main.start_at.distance_to(spot["at"]) > 3.5, spot["ad"] + " çıkışın ya da geçit taşının dibinde")

func _tale() -> RefCounted:
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	return tale.yard if tale.get("yard") else tale

## Düğmesi olan yere gider, düğmesini görür, basar.
func _touch(tag: String) -> bool:
	var land: RefCounted = main.traps.land.by["hikaye"]
	for spot: Dictionary in land.spots:
		if spot["ad"] != tag or ((spot["hazir"] as Callable).is_valid() and not spot["hazir"].call()):
			continue
		main.town._place(_way_to(spot["at"], tag))
		land.tick(0.001)
		main.town._process(0.0)
		check(main.town.near == "hikaye" and land.close.get("ad", "") == tag, "%s düğmesi: %s %s" % [tag, main.town.near, land.close.get("ad", "")])
		check(main.town.reach.text() != "TALE_%s_DO" % tag, tag + " yazısı")
		if land.close.get("ad", "") == tag:
			main.town.interact()
			_listen()
			return true
	return false

func _listen() -> void:
	told[main.get_node("Emanetler").caption.text] = true

func _said(key: String) -> void:
	check(told.has(tr(key)), "söylenmedi: " + key)

func _land() -> Node3D:
	return main.traps.land

## Tur bitti: sıradaki tohum ya da son sayım.
func _round_ends() -> bool:
	round_ += 1
	if round_ < ROUNDS:
		step = 0
		told.clear()
		return false
	main.class_id = "CHR_001"
	main.save_game()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.read()))
	check((saved["kahraman"]["yolculuk"]["mektup"] as Array).size() == ROUNDS and (saved["kahraman"]["yolculuk"]["soz"] as Array).has("TALE_CAY_NINE"), "kayıt")
	print("SONUC: %d hata, yeri olmayan: %s" % [fails, str(skipped)])
	quit(1 if fails else 0)
	return true

func _process(_delta: float) -> bool:
	if main == null:
		seed(int(OS.get_cmdline_user_args()[0]) if not OS.get_cmdline_user_args().is_empty() else 11)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	_listen()
	main.swarm_view.swarm.clear()
	if n < 4 or wait > 0:
		wait -= 1
		return false
	step += 1
	match step:
		1:
			_enter("MAP_009")
			var tale := _tale()
			check(tale.boots.size() == 24 and not tale.stone.is_empty(), "çizme %d" % tale.boots.size())
			gold = main.inventory.gold
			_touch("CIZME")
			_said("TALE_CIZME_1")
			check(tale.stood, "on üçüncü yerin izi")
			wait = 60
		2:
			var tale := _tale()
			check(tale.shed > 0, "çizmeden toz dökülmedi")
			if not main.hero.journey.heard.has("TALE_CIZME") and patience < 900: # Kendiliğinden söz ekrandakinin bitmesini bekler.
				patience += 1
				step -= 1
				return false
			patience = 0
			check(main.hero.journey.heard.has("TALE_CIZME"), "çizmenin sözü bekledikten sonra da gelmedi")
			main.town._place(tale.boots[0]["at"] + Vector3(-0.8, 0, 0.5))
			main.player.step(1.0 / 60.0, Vector2.RIGHT, true) # Yanlarından koşar.
			check(main.player.is_dashing(), "atılmadı")
			wait = 200
		3:
			var tale := _tale()
			check(tale.boots.filter(func(b: Dictionary) -> bool: return b["aci"] == tale.FLAT).size() >= 20, "koşunca çizmeler devrilmedi: %d" % tale.boots.filter(func(b: Dictionary) -> bool: return b["aci"] == tale.FLAT).size())
			check(_touch("TAS"), "taşın düğmesi yok")
			_said("SIGN_03")
			main.town._place(tale.stone["mum"]["at"] + Vector3(-1.2, 0, 0.8))
			tale.tick(0.0001)
			main.player.position += Vector3(0.1, 0, 0)
			tale.tick(1.0 / 60.0)
			check((tale.stone["egim"] as Vector2).x > 0.001, "geçince mum eğilmedi")
			_land().ruin().breakables.hit(tale.stone["tas"], 999.0, Vector3.FORWARD)
			wait = 80
		4:
			var tale := _tale()
			check(tale.stone["zarf"].get("t", 0.0) == 1.0 and _touch("TAS_ZARF"), "kırılan taşın altından zarf çıkmadı")
			_said("TALE_TAS_KIRIK")
			_said("TALE_TAS_ZARF")
			main.class_id = "CHR_004" if round_ == 1 else "CHR_001"
			_enter("MAP_001")
			tale = _tale()
			check(not tale.tea.is_empty() and not tale.rope.is_empty(), "mezarlıkta eksik hikâye")
			if tale.angel.is_empty():
				_missing("melek", 1.55)
			held = {"mektup": main.hero.journey.letters.duplicate(), "iz": tale.tea["iz"].size()}
			_way_to(tale.tea["at"], "çay")
			if round_ == 1:
				_go(tale.tea["at"] + Vector3(0.3, 0, 1.4))
			else:
				check(_touch("CAY"), "çayın düğmesi yok")
			wait = 110
		5:
			var tale := _tale()
			check(tale.tea["iz"].size() == 1 and tale.tea["hal"] == ("cepte" if round_ == 1 else "durur"), "bardak: %s, %d halka" % [tale.tea["hal"], tale.tea["iz"].size()])
			_said("TALE_CAY_NINE" if round_ == 1 else "TALE_CAY_1")
			check(main.hero.journey.heard.has("TALE_CAY_NINE") == (round_ >= 1), "bardağın kaydı")
			if round_ == 1:
				check(not _touch("CAY"), "cepteki bardağın düğmesi kaldı")
			check(_touch("IP"), "ipin düğmesi yok")
			_said("TALE_IP")
			_land().blow(tale.rope["at"] + Vector3(0.69, 0, 0), 0.4)
			if not tale.angel.is_empty():
				check(_touch("MELEK"), "meleğin düğmesi yok")
			wait = 130
		6:
			var tale := _tale()
			check(tale.rope["kesik"] and tale.rope["dugum"].size() == 9 and tale.rope["dugum"].all(func(d: Dictionary) -> bool: return d["t"] == 1.0), "düğümler dizilmedi")
			check(_touch("IP"), "kesik ipin düğmesi yok")
			_said("TALE_IP_2")
			if not tale.angel.is_empty():
				check(tale.angel["zarf"].size() == 6 and tale.angel["zarf"].all(func(z: Dictionary) -> bool: return z["t"] == 1.0 and _land().ground(z["son"])), "zarflar yere inmedi")
				check(_touch("SURET"), "suret okunmadı")
				check(range(1, 7).any(func(k: int) -> bool: return told.has(tr("LETTER_0%d" % k))), "suretin sözü")
			check(main.hero.journey.letters == held["mektup"], "suret mektup defterine girdi")
			check(main.inventory.gold == gold, "hikâyeler altın verdi: %d" % (main.inventory.gold - gold))
			# 45: sütun yıkılır, pul çıkar, vurulur, toplanır.
			var ruin: Node3D = _land().ruin()
			ruin.stamps.odds = 1.0
			for prop: Dictionary in main.traps.land.by["hikaye"].props("sutun_kirik") + main.traps.land.by["hikaye"].props("sutun"):
				if ruin.stamps.list.is_empty():
					_go(main.start_at)
					ruin.breakables.hit(prop, 999.0, Vector3.RIGHT)
			wait = 200
		7:
			var stamps: RefCounted = _land().ruin().stamps
			check(stamps.list.size() >= 1, "sütunun altından pul çıkmadı")
			if not stamps.list.is_empty():
				reach = _reach() # Yıkılan sütun ve kırılan süsler yolu değiştirdi.
				_way_to(stamps.list[0]["at"], "pul")
				stamps.poke(stamps.list[0]["at"], 0.3)
			wait = 60
		8:
			var stamps: RefCounted = _land().ruin().stamps
			if not stamps.list.is_empty():
				check(stamps.list[0]["yuz"], "pulun yüzü üstte kalmadı")
				held["pul"] = stamps.list.size()
				gold = main.inventory.gold
				main.town._place(stamps.list[0]["at"])
			wait = 10
		9:
			var picked: int = int(held.get("pul", 0)) - _land().ruin().stamps.list.size()
			check(picked >= 1 and main.inventory.gold == gold + picked, "pul tek altın etmeli: %d pul, %d altın" % [picked, main.inventory.gold - gold])
			check(range(1, 4).any(func(k: int) -> bool: return told.has(tr("TALE_PUL_%d" % k))), "pulun sözü")
			# 46: kesilenin yanında kalan mektup.
			_go(main.start_at)
			held["id"] = main.road.next_letter()
			main.get_node("Emanetler").drop_letter(held["id"], main.room.nearest_safe(main.player.position + Vector3(2.4, 0, 0)))
			wait = 20
		10:
			var letters: Array = main.get_node("Emanetler").things.filter(func(x: Dictionary) -> bool: return x["id"] == held["id"])
			check(letters.size() == 1, "mektup yerde değil")
			if letters.size() == 1:
				_go(letters[0]["at"])
			wait = 3
		11:
			var found: RefCounted = main.get_node("Olaylar").parts["found"]
			check(found._motes.size() == 1, "mektubun yeşil zerresi çıkmadı")
			check(main.hero.journey.letters.size() == held["mektup"].size() + 1 and main.hero.journey.letters.has(held["id"]), "okunan mektup deftere girmedi")
			wait = 110
		12:
			check(main.get_node("Olaylar").parts["found"]._motes.is_empty(), "zerre altına dönüp koliye girmedi")
			_enter("MAP_007")
			if _tale().tomb.is_empty():
				_missing("lahit", 1.15)
				step = 16
				return _round_ends()
			check(_touch("LAHIT"), "lahdin düğmesi yok")
			_said("SIGN_15")
			check(_tale().tomb["cevap"] < 0.0, "tek vuruşa cevap geldi")
			wait = 10
		13:
			check(_touch("LAHIT") and _tale().tomb["cevap"] >= 0.0, "ikinci vuruş")
			wait = 70
		14:
			check(not told.has(tr("TALE_LAHIT_1")) or round_ > 0, "cevap erken geldi")
			wait = 60
		15:
			_said("TALE_LAHIT_1")
			check(_tale().tomb["toz"], "lahdin tozu yerde kalmadı")
			_land().ruin().breakables.hit(_tale().tomb["sus"], 999.0, Vector3.FORWARD)
			wait = 50
		16:
			check(_tale().tomb["devrik"] == 1.0, "kırılan lahdin kartı düşmedi")
			_said("TALE_LAHIT_BOS")
			return _round_ends()
	return false
