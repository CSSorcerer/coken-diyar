extends "res://tools/denge_gezi.gd"
## Ses gezisi: bot bölgeleri gezip dövüşür, bütün yetenekleri sırayla kullanır, her bölgeden sonra köye döner. Tek başına
## bir şey ölçmez; tools/ses/gunluk.sh ses günlüğü tutan kopyada koşturur. KAHRAMAN=CHR_002 ... -- <bölge başına sn> MAP_009 MAP_001 ...

var maps: Array = []
var each := 30.0
var at_map := -1
var since := 0
var skills: Array = []
var turn := 0
var kinds: Array = []

func _process(_delta: float) -> bool:
	if main == null:
		var args := OS.get_cmdline_user_args()
		who = OS.get_environment("KAHRAMAN") if OS.has_environment("KAHRAMAN") else "CHR_001"
		build = FIRST.get(who, "saniye")
		each = float(args[0])
		maps = args.slice(1)
		seed(11)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	if n == 4:
		_begin()
	paused = false
	since += 1
	var part := since / 60.0
	if at_map < 0 or part > each + 8.0:
		at_map += 1
		if at_map >= maps.size():
			print("SES GEZİSİ %s bitti: %d bölge, kesilen %d" % [who, maps.size(), killed])
			quit()
			return true
		_enter(maps[at_map])
	elif part > each:
		if not main.town.inside: # Köyde 8 sn: dövüş müziği bitmeli, bölgenin sesleri susmalı.
			main.player.steer = Vector2.ZERO
			main.arsenal_view.mouse_attack = false
			main.town.enter()
		main.player.steer = Vector2(0, 1).rotated(part * 1.5)
	else:
		_fight(part)
	return false

func _begin() -> void:
	_dress([24, 1.6])
	var b: RefCounted = main.skill_view.book
	for id: String in b.skills:
		if b.skills[id].get("kahraman", "CHR_001") == who or b.skills[id].get("sahip", "") == who or id in _own():
			b.ranks[id] = maxi(int(b.ranks.get(id, 0)), 3)
			if b.skills[id].get("tur", "") != "pasif":
				skills.append(id)
	main.swarm_view.swarm.removed.connect(func(_a: Vector3, _d: Dictionary, fell: bool) -> void: killed += int(not fell))
	main.road._cues.clear()
	main.mouse.set_process(false)
	main.player.health.cheat = func() -> void: main.player.health.hp = 0.01

func _own() -> Array:
	var out: Array = []
	for name_: String in {"CHR_001": ["fener", "teslimat", "yol"], "CHR_002": ["safak", "kulucka", "tuy"], "CHR_003": ["soguk", "kapak", "kiler"], "CHR_004": ["kurek", "gomu", "eski"], "CHR_005": ["saniye", "zemberek", "keske"]}[who]:
		out.append_array(Fights.BUILDS[name_])
	return out

func _enter(map: String) -> void:
	since = 0
	print("BÖLGE ", Engine.get_process_frames(), " ", map)
	main.load_map(map)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.road._cues.clear()
	var s: RefCounted = main.swarm_view.swarm
	target = -1
	if s.boss_index() < 0: # Bölgenin bütün canavarları yanı başında: hepsinin sesi çıksın.
		var list: Array = (root.get_node("/root/Db").read_json("res://data/maps/%s.json" % map) as Dictionary).get("dusmanlar", [])
		for k in list.size():
			var id: String = list[k] if list[k] is String else String((list[k] as Dictionary).get("id", ""))
			if s.defs.has(id):
				s.spawn(id, main.room.nearest_safe(main.start_at + Vector3(5, 0, 0).rotated(Vector3.UP, k * 0.9)), 0.0)

func _fight(_part: float) -> void:
	var hero: Node3D = main.player
	var h: RefCounted = hero.health
	if h.hp < h.max_hp * 0.05:
		h.hp = h.max_hp
	h.mana = h.max_mana
	_step(hero, main.swarm_view.swarm)
	if since % 50 == 0 and not skills.is_empty():
		var i := _nearest(hero.position, 14.0)
		if i >= 0:
			var b: RefCounted = main.skill_view.book
			var id: String = skills[turn % skills.size()]
			turn += 1
			b.slots[0] = id
			b.cooldowns[id] = 0.0
			b.use(0, hero.position, (main.swarm_view.swarm.pos[i] - hero.position).normalized())
