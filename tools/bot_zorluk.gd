extends SceneTree
## Oyunun kendisinde zorluk denemesi: kaba bir oyuncu bölgeyi baştan sona gezer, dövüşür, iksir içer; ölünce yerinde kalkar ve sayılır.
## `XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_003 godot --headless --fixed-fps 60 --script tools/bot_zorluk.gd -- <normal|kabus|cehennem> <harita> <seviye> <eşya seviyesi> [ağaç] [dakika]`

## ESYA=ITM_181,ITM_189: bu adlı eşyalar da kuşanılır, güçlerinin kaç kez çalıştığı yazılır.
## ATIL=1: bot atılması hazır oldukça en yakındakinin içinden atılır (atılma isteyen güçler için; kıyas koşusunda da verilir). TOHUM=n: başka bir sefer.

const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Outfit := preload("res://tools/kusam.gd")
const Duel := preload("res://tools/denge_dovus.gd")

var main: Node
var args: PackedStringArray
var n := 0
var first := 0
var deaths := 0
var drunk := 0
var lost := 0.0
var worst := 0.0 ## Bir saniyede giden en çok can payı.
var _sec := 0.0
var _hp := 0.0
var _way: Array[Vector3] = []
var _melee := false
var rang := {}
var _least := 9999
var _since := 0 ## 45 sn hiç ölen olmazsa (kopuk adada kalan canavar) biter.

func _process(_delta: float) -> bool:
	if main == null:
		args = OS.get_cmdline_user_args()
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 7)
		Difficulty.now = args[0]
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n == 3:
		_ready_hero()
	if n < 4:
		return false
	main.road._cues.clear() # Hikâye kâğıdı oyunu durdurmasın.
	main.road.act_screen.visible = false
	paused = false
	var health: RefCounted = main.player.health
	lost += maxf(_hp - health.hp, 0.0) / health.max_hp
	_sec += maxf(_hp - health.hp, 0.0) / health.max_hp
	if n % 60 == 0:
		worst = maxf(worst, _sec)
		_sec = 0.0
	_play()
	_hp = health.hp
	var left: int = main.swarm_view.swarm.count()
	if left < _least:
		_least = left
		_since = n
	if left > first * 0.05 and (n - _since < 2700 or first < 5) and n < int(float(args[5]) if args.size() > 5 else 8.0) * 3600:
		return false
	print("BOT %s %s %s sv%s eşya%s: %d canavardan %d kaldı, %.1f dk (son ölen %.1f), ölüm %d, iksir %d, giden can %%%d, en kötü saniye %%%d, sonunda sv%d, altın %d, eşya %d" % [
		args[0], args[1], main.class_id, args[2], args[3], first, left, n / 3600.0, _since / 3600.0, deaths, drunk, roundi(lost * 100), roundi(worst * 100), main.hero.level, main.inventory.gold, main.inventory.bag.size()] + (" güçler %s kemer %d" % [rang, main.inventory.belt_size] if not rang.is_empty() else ""))
	quit()
	return true

func _ready_hero() -> void:
	var hero: RefCounted = main.hero
	hero.difficulty = args[0]
	Difficulty.now = args[0]
	main.swarm_view.swarm.defs.merge(Difficulty.quicken(root.get_node("Db").all("BOS_")), true)
	hero.level = int(args[2])
	hero.points = (hero.level - 1) * 5
	for k in hero.points:
		hero.spend(["ceviklik", "canlilik", "enerji"][k % 3])
	hero.skill_points = hero.level - 1
	var book: RefCounted = main.skill_view.book
	var tree: String = args[4] if args.size() > 4 else {"CHR_001": "fener", "CHR_002": "safak", "CHR_003": "soguk", "CHR_004": "kurek"}[main.class_id]
	while hero.skill_points > 0:
		var any := false
		for id: String in Duel.BUILDS[tree]:
			any = book.learn(id) or any
		if not any:
			break
	var ready: Array = Duel.SLOTS[tree].filter(func(id: String) -> bool: return book.ranks.get(id, 0) > 0)
	for k in 4:
		book.slots[k] = ready[k] if k < ready.size() else ""
	var worn: RefCounted = Outfit.bag(root.get_node("Db"), main.class_id, int(args[3]))
	main.inventory.equipped = worn.equipped
	for id: String in OS.get_environment("ESYA").split(",", false):
		var named := {"item": id, "nadirlik": "benzersiz", "ekler": [], "tanimli": true, "seviye": int(args[3])}
		main.inventory.equipped[main.inventory.slot_for(named)] = named
	hero.spent["guc"] = 200
	var late: RefCounted = main.arsenal_view.get_node("Savas").powers.late if main.arsenal_view.has_node("Savas") else null
	if late:
		late.whispered.connect(func(_a: Vector3, _n: int) -> void: rang["fisilti"] = rang.get("fisilti", 0) + 1)
		late.parted.connect(func(_a: Vector3) -> void: rang["su"] = rang.get("su", 0) + 1)
		late.chimed.connect(func() -> void: rang["ceyrek"] = rang.get("ceyrek", 0) + 1)
		main.arsenal_view.get_node("Savas").powers.final.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: rang[what] = rang.get(what, 0) + 1)
		late.grown.connect(func(_s: int) -> void: rang["zarf"] = rang.get("zarf", 0) + 1)
	main.inventory.belt.assign(["can", "can", "can", "mana"])
	main.inventory.changed.emit()
	hero.refresh()
	var health: RefCounted = main.player.health
	health.hp = health.max_hp
	health.mana = health.max_mana
	for link: Dictionary in health.died.get_connections():
		health.died.disconnect(link["callable"])
	health.died.connect(func() -> void:
		deaths += 1
		(func() -> void:
			health.hp = health.max_hp
			health.mana = health.max_mana
			health.invulnerable = 3.0
			main.player.set_physics_process(true)
			main.player.set_process(true)).call_deferred())
	_melee = main.class_id in ["CHR_003", "CHR_004"]
	main.load_map(args[1])
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	first = main.swarm_view.swarm.count()
	_hp = health.hp

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _play() -> void:
	var p: Node3D = main.player
	var s: RefCounted = main.swarm_view.swarm
	var health: RefCounted = p.health
	if health.hp < health.max_hp * 0.45 and n % 30 == 0 and main.inventory.drink("can", health, main.potion_rules["can"]):
		drunk += 1
	if health.mana < health.max_mana * 0.2 and n % 30 == 0:
		main.inventory.drink("mana", health, main.potion_rules["mana"])
	var near: Array[Vector3] = s.nearest(p.position, 200.0, 1)
	if near.is_empty():
		return
	var gap := _flat(near[0], p.position)
	var reach: float = 1.9 if _melee else 6.0
	main.arsenal_view.mouse_attack = gap < 8.0
	var out := Vector2(p.position.x - near[0].x, p.position.z - near[0].z).normalized()
	var way := Vector2.ZERO
	if gap > reach:
		way = _toward(near[0])
	elif not _melee and gap < 2.6:
		way = out.rotated(0.6)
	for o: Dictionary in s.omens + s.slams: # Yerdeki işaretten çıkar.
		var off: Vector3 = p.position - o["pos"]
		if Vector2(off.x, off.z).length() < float(o.get("yari", o.get("radius", 1.0))) + 0.4:
			way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2.DOWN
	if way != Vector2.ZERO and main.room.is_blocked(p.position + Vector3(way.x, 0, way.y) * 0.8):
		way = _toward(near[0])
	p.steer = way
	if OS.has_environment("ATIL") and p.cooldown_left <= 0.0 and gap < 3.6 and n % 12 == 0:
		var goal: Vector3 = p.position - Vector3(out.x, 0, out.y) * p.dash_distance
		if main.room.is_solid(goal) and not main.room.is_blocked(goal):
			p.face(-out)
			p.step(0.0, Vector2.ZERO, true)
	if gap < 8.0 and n % 36 == 0:
		p.face(-out)
		for slot in 4:
			var id: String = main.skill_view.book.slots[slot]
			if id == "" or float(main.skill_view.book.cooldowns.get(id, 0.0)) > 0.0:
				continue
			main.skill_view.use(slot)
			if float(main.skill_view.book.cooldowns.get(id, 0.0)) > 0.0: # Tek seferde bir yetenek.
				break

## Sağlam karolardan en kısa yol; yarım saniyede bir yenilenir.
func _toward(goal: Vector3) -> Vector2:
	var p: Vector3 = main.player.position
	if n % 30 == 0 or _way.is_empty():
		var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
		f.grid = main.room.grid
		f._find_path(main.room.tile_at(p), main.room.tile_at(main.room.nearest_safe(goal)))
		_way.clear()
		for at: Vector2i in f.walk.slice(1):
			_way.append(main.room.tile_center(at.y * f.grid.width + at.x))
	while not _way.is_empty() and _flat(_way[0], p) < 0.5:
		_way.pop_front()
	var to: Vector3 = _way[0] if not _way.is_empty() else goal
	return Vector2(to.x - p.x, to.z - p.z).normalized()
