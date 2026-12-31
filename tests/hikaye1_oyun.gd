extends SceneTree
## 1. perdenin çevre hikâyelerine yürüyüş (GDD 16, satır 1-6, 45, 46): XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/hikaye1_oyun.gd
## Gerçek sahnede üç tohum: her hikâyeye karo karo yol aranır, düğmesine basılır ya da vurulur, izi denetlenir. Altın ve mektup defteri şişmez. Kayıt en sonda yeniden okunur.

const ROUNDS := 3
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

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - %s tohum %d: %s" % [main.map_id, main.map_seed, text])

func _way_to(goal: Vector3, what: String) -> void:
	var room: Node3D = main.room
	var from: int = room.tile_at(room.nearest_safe(main.start_at))
	var last: int = room.tile_at(room.nearest_safe(goal))
	var seen := {from: true}
	var open: Array[int] = [from]
	while not open.is_empty() and not seen.has(last):
		for next: int in room.grid.neighbors(open.pop_back()):
			if not seen.has(next) and room.is_walkable(room.tile_center(next)) and not room.is_blocked(room.tile_center(next)):
				seen[next] = true
				open.append(next)
	check(seen.has(last), what + " yanına yol yok")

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

func _tale() -> RefCounted:
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	return tale.yard if tale.get("yard") else tale

## Düğmesi olan yere gider, düğmesini görür, basar.
func _touch(tag: String) -> bool:
	var land: RefCounted = main.traps.land.by["hikaye"]
	for spot: Dictionary in land.spots:
		if spot["ad"] != tag or ((spot["hazir"] as Callable).is_valid() and not spot["hazir"].call()):
			continue
		_way_to(spot["at"], tag)
		_go(spot["at"])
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

func _process(_delta: float) -> bool:
	if main == null:
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 11)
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
			check(main.hero.journey.heard.has("TALE_CIZME"), "çizmeden toz dökülmedi")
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
			check(not tale.tea.is_empty() and not tale.rope.is_empty() and not tale.angel.is_empty(), "mezarlıkta eksik hikâye")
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
			check(_touch("MELEK"), "meleğin düğmesi yok")
			wait = 130
		6:
			var tale := _tale()
			check(tale.rope["kesik"] and tale.rope["dugum"].size() == 9 and tale.rope["dugum"].all(func(d: Dictionary) -> bool: return d["t"] == 1.0), "düğümler dizilmedi")
			check(_touch("IP"), "kesik ipin düğmesi yok")
			_said("TALE_IP_2")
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
			check(not _tale().tomb.is_empty() and _touch("LAHIT"), "lahit yok")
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
			round_ += 1
			if round_ < ROUNDS:
				step = 0
				told.clear()
				return false
			main.class_id = "CHR_001"
			main.save_game()
			var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.read()))
			check((saved["kahraman"]["yolculuk"]["mektup"] as Array).size() == ROUNDS and (saved["kahraman"]["yolculuk"]["soz"] as Array).has("TALE_CAY_NINE"), "kayıt")
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	return false
