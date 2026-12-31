extends SceneTree
## Son Posta Müdürü'nün oyun içi dövüşü, baştan teslimin sonuna:
## KAHRAMAN=CHR_002 XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/boss4_oyun.gd -- [ağaç] [deneme 0-2] [son]
## Bütün oyun açıktır; bot koşar, atılır, vurur, altın çembere girer. Müdür diz çökünce yanına yürür, koliyi verir, hikâyeyi okur, kapanışı bekler.

const Last := preload("res://game/scripts/enemies/last_master.gd")
const TREES := {"CHR_001": "teslimat", "CHR_002": "safak", "CHR_003": "kapak", "CHR_004": "kurek"}
const LEVEL := 24
const GEAR := 2.3 ## tools/denge_dovus.gd LATE3 eğimi.

var main: Node
var n := 0
var tree := ""
var attempt := 0
var ending := "teslim"
var fails := 0
var seen := {}
var stages: Array = []
var at_stage := {}
var knelt := 0
var over := 0
var closed := 0
var taken := {}
var last_hp := 0.0
var fell := 0
var pages := 0
var floor_left := []
var strike := {} ## Darbenin adı -> kaç kez değdi.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _start() -> void:
	var args := OS.get_cmdline_user_args()
	tree = args[0] if args.size() > 0 and args[0] != "-" else TREES[main.class_id]
	attempt = int(args[1]) if args.size() > 1 else 0
	ending = args[2] if args.size() > 2 else "teslim"
	var swarm: RefCounted = main.swarm_view.swarm
	if not swarm.defs.has("ENM_037"): # 4. bölümün canavarları ayrı dalda açılır.
		var body: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/enemies/ENM_037.json"))
		body.erase("hamleler")
		swarm.defs["ENM_037"] = body
	main.load_map("MAP_021")
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.road._cues.clear()
	main.road.last_post.forced = attempt
	swarm.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: seen[what] = seen.get(what, 0) + 1)
	swarm.boss_stage.connect(func(k: int) -> void:
		stages.append(k)
		at_stage[k] = n / 60)
	swarm.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: over = n if d["id"] == "BOS_004" else over)
	main.hero.level = LEVEL
	main.hero.points = (LEVEL - 1) * 5
	for k in main.hero.points:
		main.hero.spend(["canlilik", "ceviklik", "enerji"][k % 3])
	var gear := {"savunma": 24.0, "silah_hasari": 6.2, "zehir_hasar": 6.5, "isik_hasar": 6.0, "ates_hasar": 4.5, "buz_hasar": 0.5, "hasar": 0.15, "can": 0.36, "yetenek_hasar": 0.11}
	for key: String in gear:
		gear[key] *= GEAR
	main.player.stats.gear = gear
	main.hero.refresh()
	var plan: Dictionary = (load("res://tools/denge_dovus.gd") as GDScript).get_script_constant_map()
	var book: RefCounted = main.skill_view.book
	book.ranks.clear()
	main.hero.skill_points = LEVEL - 1
	for turn in 30:
		for id: String in plan["BUILDS"][tree]:
			book.learn(id)
	var ready: Array = (plan["SLOTS"][tree] as Array).filter(func(id: String) -> bool: return book.ranks.get(id, 0) > 0)
	for k in ready.size():
		book.assign(ready[k], k)
	main.player.health.mana = main.player.health.max_mana

func _process(_delta: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n == 3:
		_start()
	if n < 5:
		return false
	var hero: Node3D = main.player
	var swarm: RefCounted = main.swarm_view.swarm
	if last_hp > hero.health.hp:
		var who: int = stages.size() + 1
		taken[who] = taken.get(who, 0.0) + (last_hp - hero.health.hp) / hero.health.max_hp
	hero.health.hp = hero.health.max_hp # Bot ölmez; aldığı hasar sayılır.
	last_hp = hero.health.hp
	Input.action_release("dash")
	var boss: int = swarm.boss_index()
	if knelt == 0 and boss >= 0 and not swarm.mind[boss].has("diz"):
		_fight(hero, swarm, boss)
	elif over == 0:
		_deliver(hero, swarm, boss)
	else:
		return _after(hero, swarm)
	if n == 60 * 420:
		var grid: RefCounted = main.room.grid
		var things: Array = main.get_node("Emanetler").things.map(func(thing: Dictionary) -> String: return "%s %s" % [thing["id"], thing["at"]])
		print("KİLİT kahraman %s boss %s yakın '%s' nesneler %s" % [hero.position, swarm.pos[boss] if boss >= 0 else "-", main.town.near, things])
		for y in 15:
			print("".join(range(15).map(func(x: int) -> String: return str(grid.state[y * 15 + x]))))
	if n > 60 * 420:
		check(false, "%d sn'de bitmedi (can %.0f, durum %d)" % [n / 60, swarm.hp[boss] if boss >= 0 else 0.0, main.road.last_post.state])
		return _end()
	return false

func _fight(hero: Node3D, swarm: RefCounted, boss: int) -> void:
	var book: RefCounted = main.skill_view.book
	var close: bool = main.class_id in ["CHR_003", "CHR_004"]
	var to: Vector3 = swarm.pos[boss] - hero.position
	var far := 1.9 if close else 6.0
	var way := Vector2(to.x, to.z).normalized() * (0.9 if to.length() > far else (-0.8 if to.length() < far - 2.0 and not close else 0.0))
	var dash := false
	for sign: Dictionary in swarm.signs: # Yelpazenin çizgisinden yana.
		var off: Vector3 = hero.position - sign["pos"]
		var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
		if sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.5 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5:
			way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
	for o: Dictionary in swarm.omens:
		var off: Vector3 = hero.position - o["pos"]
		if off.length() < float(o["yari"]) + 0.5 and float(o["left"]) < 0.75: # İnsan gibi: gecikerek kaçar.
			way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2.DOWN
			dash = float(o["left"]) < 0.25
	var b: Dictionary = swarm.packs.get(Last.KEY, {})
	if not (b.get("guvenli", {}) as Dictionary).is_empty() and hero.position.distance_to(b["guvenli"]["pos"]) > 2.0:
		var home: Vector3 = b["guvenli"]["pos"] - hero.position
		way = Vector2(home.x, home.z).normalized()
	for hand: Dictionary in b.get("kol", []):
		var gap := fposmod(Last.angle_of(hero.position) - float(hand["aci"]), TAU)
		var out := Vector2(hero.position.x, hero.position.z).length()
		if hand["bek"] <= 0.0 and gap < 0.45 and out > 1.4 and out < 9.8: # Üstünden atılır; atılma hazır değilse önünden kaçar.
			var along: Vector3 = Last.way(float(hand["aci"]) + PI * 0.5)
			var ready: bool = hero.cooldown_left <= 0.0
			way = Vector2(along.x, along.z) * (-1.0 if ready else 1.0)
			dash = ready and gap * out < 1.5
	var step := hero.position + Vector3(way.x, 0, way.y) * 1.3
	if not main.room.is_solid(step) or main.room.is_blocked(step): # Kıyıda ve çatlakta: ortaya döner.
		way = Vector2(-hero.position.x, -hero.position.z).normalized()
	hero.steer = way.rotated(0.4 * sin(n * 0.011))
	if dash and hero.steer != Vector2.ZERO:
		hero.face(hero.steer)
		Input.action_press("dash")
	fell += int(not main.room.is_walkable(hero.position) and not hero.is_dashing())
	main.arsenal_view.arsenal.aim = swarm.pos[boss]
	main.arsenal_view.mouse_attack = true
	if n % 36 == 0:
		book.aim = swarm.pos[boss]
		for slot in 4:
			if book.use(slot, hero.position, to.normalized()):
				break
	if stages.size() == 3 and floor_left.size() < 1 and n / 60 > int(at_stage[4]) + 8:
		floor_left.append(Array(main.room.grid.state).count(0))
		if floor_left[0] > 44:
			var grid: RefCounted = main.room.grid
			for y in 15:
				print("".join(range(15).map(func(x: int) -> String: return "%d%s" % [grid.state[y * 15 + x], "p" if grid.protected.has(y * 15 + x) else " "])))
			check(false, "cam kırılmadı: %d karo" % floor_left[0])

func _deliver(hero: Node3D, swarm: RefCounted, boss: int) -> void:
	var post: Node3D = main.road.last_post
	if knelt == 0:
		knelt = n
		check(swarm.shots.is_empty() and swarm.omens.is_empty(), "diz çökünce mermiler inmeli")
	main.arsenal_view.mouse_attack = false
	var screen: Control = post.screen
	if screen._panel:
		if screen._shut >= 0: # Son sayfa bir kare sonra kapanır (0.22.2): ikinci kez okunmuş sayılmasın.
			return
		if screen._choosing and screen._t > 1.0:
			screen.pick(ending)
		elif screen.done():
			pages += 1
			screen.skip()
		elif screen._t > 2.0:
			screen.skip()
		return
	if boss < 0:
		return
	var to: Vector3 = swarm.pos[boss] + Vector3(0, 0, 0.9) - hero.position
	hero.steer = Vector2(to.x, to.z).normalized() if to.length() > 0.8 else Vector2.ZERO
	var next := _step_to(swarm.pos[boss] + Vector3(0, 0, 0.9))
	if to.length() > 2.0 and next != Vector3.INF: # Kırık camın çevresinden dolaşır.
		hero.steer = Vector2(next.x - hero.position.x, next.z - hero.position.z).normalized()
	if post.state == post.OFFERED and main.town.near == "nesne":
		main.town.interact()
		check(main.town.talk_button.text != "", "teslim düğmesi boş")

## Hedefe giden karo yolunun ilk adımı; yol yoksa INF.
func _step_to(goal: Vector3) -> Vector3:
	var room: Node3D = main.room
	var end: int = room.tile_at(main.player.position)
	var from := {room.tile_at(goal): -1}
	var open: Array[int] = [room.tile_at(goal)]
	while not open.is_empty() and not from.has(end):
		var tile: int = open.pop_front()
		for near: int in room.grid.neighbors(tile):
			if not from.has(near) and room.is_walkable(room.tile_center(near)):
				from[near] = tile
				open.append(near)
	return room.tile_center(from[end]) if from.get(end, -1) >= 0 else Vector3.INF

func _after(hero: Node3D, _swarm: RefCounted) -> bool:
	hero.steer = Vector2.ZERO
	if main.road.act_screen._panel and closed == 0:
		closed = n
	if main.road.act_screen._panel and n > closed + 120:
		main.road.act_screen.close()
	if n < over + 60 * 16:
		return false
	var journey: RefCounted = main.hero.journey
	check(stages == [2, 3, 4], "evreler: %s" % str(stages))
	for kind: String in ["yelpaze", "alan", "isinlan_vur", "cagir", "ibre_supur", "zaman_dur", "geri_sar"]:
		check(seen.has("hamle_" + kind), "hamle görülmedi: " + kind)
	check(closed > over + 60 * 5, "kapanış ekranı sahneyi kesti: %.1f sn" % ((closed - over) / 60.0))
	check(journey.bosses.has("BOS_004") and journey.deneme == attempt + 1, "kayda geçmedi")
	check(journey.son == (ending if attempt == 2 else ""), "son yanlış: " + journey.son)
	check(pages == 4, "okunan sayfa: %d" % pages)
	check(main.room.is_walkable(hero.position), "kahraman boşlukta")
	check(main.ground_loot.drops.size() > 0, "ganimet düşmedi")
	check(main.road.last_post._open >= 1.0, "kapı açılmadı")
	print("MÜDÜR %s %s: %.0f sn sürdü (evreler %s), hasar %s, düşme %d kare, kalan karo %s, kapanış +%.1f sn" % [main.class_id, tree, knelt / 60.0, str(at_stage), str(taken), fell, str(floor_left), (closed - over) / 60.0])
	print("     olaylar %s" % str(seen))
	return _end()

func _end() -> bool:
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true
