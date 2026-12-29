extends SceneTree
## Gerçek sahnede bölge denemesi (GDD 14): bot öbekten öbeğe gider, tuzak, mekanik ve düşen karo iş başındadır.
## `XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_002 godot --headless --fixed-fps 60 --script tools/denge_gezi.gd -- MAP_004 [ağaç] [dövüş saniyesi]`
## Yazar: dakikada kesilen, kaybedilen can (tam canın katı), iksir ve ölüm; benzersizler çıkarılır (az ölçümü bozarlar). Ağaçlar, eşya eğimi ve kaba akıl tools/denge_dovus.gd ile aynıdır; karşılaştırma içindir.

const Fights := preload("res://tools/denge_dovus.gd")
const PLAN := {"MAP_002": [12, 1.1], "MAP_013": [14, 1.3], "MAP_016": [16, 1.5], "MAP_003": [17, 1.6], "MAP_017": [18, 1.7], "MAP_004": [20, 1.9], "MAP_006": [22, 2.0], "MAP_005": [23, 2.1]}
const WORN := {"savunma": 24.0, "silah_hasari": 6.2, "zehir_hasar": 6.5, "isik_hasar": 6.0, "ates_hasar": 4.5, "buz_hasar": 0.5, "hasar": 0.15, "can": 0.36, "yetenek_hasar": 0.11}
const FIRST := {"CHR_001": "fener", "CHR_002": "safak", "CHR_003": "soguk", "CHR_004": "kurek"}

var main: Node
var n := 0
var who := "CHR_001"
var build := ""
var goal := 180.0
var killed := 0
var packs := 0
var lost := 0.0
var deaths := 0
var drunk := 0
var potions := 4
var fight := 0 ## Dövüşte geçen kare.
var last_hp := 0.0
var target := -1
var by := {} ## Can kaybettiren tür -> pay.

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		who = OS.get_environment("KAHRAMAN") if OS.has_environment("KAHRAMAN") else "CHR_001"
		build = args[1] if args.size() > 1 and args[1] != "" else FIRST[who]
		goal = float(args[2]) if args.size() > 2 else 180.0
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 11)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 3:
		return false
	var hero: Node3D = main.player
	var s: RefCounted = main.swarm_view.swarm
	if n == 3:
		_dress(PLAN[args[0]])
		main.load_map(args[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		for i in range(s.count() - 1, -1, -1):
			if s.champion[i] == 2:
				s._remove(i, true)
		s.removed.connect(func(_a: Vector3, _d: Dictionary, fell: bool) -> void: killed += int(not fell))
		main.ground_loot.set_process(false) # Yerden alınan eşya deneme eşyasını bozmasın.
		main.road._cues.clear() # Açılış ekranı oyunu durdurmasın.
		main.mouse.set_process(false) # Yürüten ve vuran bottur.
		hero.health.cheat = func() -> void: hero.health.hp = 0.01 # Düşme ekranı oyunu durdurmasın: ölümü aşağıda sayılır.
		last_hp = hero.health.hp
		return false
	var h: RefCounted = hero.health
	if last_hp > h.hp:
		lost += (last_hp - h.hp) / h.max_hp
		var near := _nearest(hero.position, 30.0)
		var name_: String = s.kind[near] if near >= 0 else "?"
		if s.blow.get("tur", "") == "ates":
			name_ += "*"
		by[name_] = by.get(name_, 0.0) + (last_hp - h.hp) / h.max_hp
	if h.hp <= h.max_hp * 0.02:
		deaths += 1
		h.hp = h.max_hp
		h.invulnerable = 1.5
		potions = 4
	elif h.hp < h.max_hp * 0.45 and potions > 0:
		potions -= 1
		drunk += 1
		h.heal(h.max_hp * 0.4)
	last_hp = h.hp
	_step(hero, s)
	last_hp = maxf(h.hp, last_hp)
	if fight / 60.0 < goal and n < 40000:
		return false
	var mins := maxf(fight / 3600.0, 0.01)
	print("GEZI %s sv%d %s %-9s %3.1f dk  öbek %2d  dakikada: kesilen %5.1f  can kaybı %%%3d  iksir %4.1f  ölüm %.2f  %s" % [args[0], main.hero.level, who, build, mins, packs, killed / mins, roundi(lost / mins * 100.0), drunk / mins, deaths / mins, _worst(mins)])
	quit()
	return true

func _worst(mins: float) -> String:
	var keys := by.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return by[a] > by[b])
	return " ".join(keys.slice(0, 5).map(func(k: String) -> String: return "%s %%%d" % [k, roundi(by[k] / mins * 100.0)]))

func _dress(plan: Array) -> void:
	var gear := {}
	for key: String in WORN:
		gear[key] = WORN[key] * plan[1]
	var h: RefCounted = main.hero
	h.level = plan[0]
	h.points = (int(plan[0]) - 1) * 5
	for k in h.points:
		h.spend(["ceviklik", "canlilik", "enerji"][k % 3])
	h.skill_points = int(plan[0]) - 1
	var b: RefCounted = main.skill_view.book
	while h.skill_points > 0:
		var any := false
		for id: String in Fights.BUILDS[build]:
			any = b.learn(id) or any
		if not any:
			for id: String in ["SKL_022", "SKL_031", "SKL_030", "SKL_042", "SKL_051"] if who == "CHR_001" else []:
				any = b.learn(id) or any
		if not any:
			break
	var ready: Array = Fights.SLOTS.get(build, []).filter(func(id: String) -> bool: return b.ranks.get(id, 0) > 0)
	for k in ready.size():
		b.assign(ready[k], k)
	main.player.stats.gear = gear
	h.refresh()
	main.player.health.hp = main.player.health.max_hp
	main.player.health.mana = main.player.health.max_mana

func _nearest(from: Vector3, reach: float) -> int:
	var s: RefCounted = main.swarm_view.swarm
	var best := -1
	for i: int in s.count():
		if s.falling[i] <= 0.0 and s.pos[i].distance_to(from) < reach:
			best = i
			reach = s.pos[i].distance_to(from)
	return best

func _step(hero: Node3D, s: RefCounted) -> void:
	hero.steer = Vector2.ZERO
	main.arsenal_view.mouse_attack = false
	var i := _nearest(hero.position, 15.0)
	if i < 0 or fight - target > 60 * 40: # Öbek bitti (ya da takıldı): sıradakinin yanına.
		if i >= 0 and target >= 0:
			for k in range(s.count() - 1, -1, -1):
				if s.pos[k].distance_to(hero.position) < 15.0:
					s._remove(k, true)
		if target >= 0:
			packs += 1
		target = fight
		potions = mini(potions + 1, 4)
		var next := _nearest(hero.position, 500.0)
		if next < 0:
			goal = 0.0
			return
		for k in 24:
			var at: Vector3 = s.pos[next] + Vector3.RIGHT.rotated(Vector3.UP, k * 0.9) * (8.0 - k * 0.15)
			if main.room.is_walkable(at) and not main.room.is_blocked(at) and s.Brain.sees(s, at, s.pos[next]):
				main.town._place(at)
				break
			if k == 23:
				main.town._place(main.room.nearest_safe(s.pos[next]))
		return
	fight += 1
	var tank: bool = who in ["CHR_003", "CHR_004"]
	var out: Vector3 = hero.position - s.pos[i]
	var gap := out.length()
	var way := Vector2.ZERO
	if gap > 6.5 or s.mind[i].has("gizli"):
		var go: Vector3 = main.mouse.PathFinder.next_point(main.room, hero.position, s.pos[i]) - hero.position
		way = Vector2(go.x, go.z).normalized()
	elif tank:
		way = -Vector2(out.x, out.z).normalized() if gap > 1.9 else Vector2.ZERO
	elif gap < 2.0:
		way = Vector2(out.x, out.z).normalized().rotated(0.6)
	# Tepkisi insan gibi gecikir: uyarının son yarısında kaçar.
	for o: Dictionary in s.omens:
		var off: Vector3 = hero.position - o["pos"]
		if off.length() < float(o["yari"]) + 0.4 and float(o["left"]) < 0.6:
			way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2(0, 1)
	for sign: Dictionary in s.signs:
		if float(sign["left"]) > float(sign["tam"]) * 0.6:
			continue
		var off: Vector3 = hero.position - sign["pos"]
		var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
		if (sign["tur"] == 8.0 and off.length() < sign["alan"].x * 0.55) or (sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.4 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5):
			way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
	if way != Vector2.ZERO and not main.room.is_walkable(hero.position + Vector3(way.x, 0, way.y) * 0.8):
		way = way.rotated(1.6) if main.room.is_walkable(hero.position + Vector3(way.rotated(1.6).x, 0, way.rotated(1.6).y) * 0.8) else Vector2.ZERO
	hero.steer = way
	main.arsenal_view.mouse_attack = gap < 7.0 and (way == Vector2.ZERO or n % 60 < 30)
	if gap < 7.0 and n % 36 == 0:
		if way == Vector2.ZERO:
			hero.face(Vector2(-out.x, -out.z).normalized())
		for slot in 4:
			if main.skill_view.book.use(slot, hero.position, -out.normalized()):
				break
