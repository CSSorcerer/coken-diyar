extends SceneTree
## Uzun deneme: gerçek sahnede kahraman bölgeyi dolaşır, bütün yetenekleri sırayla kullanır. Hata ve mantık süresi yazar.
## `godot --headless --fixed-fps 60 --quit-after 9000 --script tools/dayanim.gd -- MAP_001`

var main: Node
var n := 0
var ids: Array = []
var worst := 0.0
var total := 0.0
var seen := {}
var killed := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(9)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var hero: Node3D = main.player
	var swarm: RefCounted = main.swarm_view.swarm
	var book: RefCounted = main.skill_view.book
	if n == 3:
		main.load_map(OS.get_cmdline_user_args()[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		swarm.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: seen[what] = seen.get(what, 0) + 1)
		swarm.removed.connect(func(_a: Vector3, _d: Dictionary, _f: bool) -> void: killed += 1)
		for id: String in book.skills:
			book.raise(id, 2)
			if book.skills[id]["tur"] == "aktif":
				ids.append(id)
	if n < 4:
		return false
	hero.health.setup(1000.0)
	hero.health.setup_mana(500.0, 0.0)
	if n % 240 == 5 and swarm.count() > 0: # Sıradaki öbeğin yanına.
		hero.position = main.room.nearest_safe(swarm.pos[swarm.rng.randi_range(0, swarm.count() - 1)] + Vector3(3, 0, 2))
	if n % 40 == 0:
		book.slots[0] = ids[(n / 40) % ids.size()]
		book.cooldowns.clear()
		main.skill_view.use(0)
	hero.steer = Vector2.RIGHT.rotated(n * 0.02) * 0.6
	var from := Time.get_ticks_usec()
	swarm.tick(0.0, hero.position, 0.0) # Yalnız ölçmek için: süre akmaz.
	var ms := (Time.get_ticks_usec() - from) / 1000.0
	worst = maxf(worst, ms)
	total += ms
	if n < 6000:
		return false
	print("DAYANIM %s: ölen %d, kalan %d, mantık ort %.2f ms en çok %.2f ms, olaylar %s" % [main.map_id, killed, swarm.count(), total / n, worst, str(seen)])
	quit()
	return true
