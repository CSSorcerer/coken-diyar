extends SceneTree
## Bütün yetenekler gerçek sahnede, en zor anlarda (hata taraması): bölgenin kenarında, deliğe doğru, ölürken, kapıdan geçerken, donarken, bölge silinirken.
## Her denemeden sonra kahramana ödünç verilen geri alınmış olmalı: hız, stat, taşınma, konum; ışıklar ve parçalar kalmamalı; hasar sonlu olmalı.
## `XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_002 godot --headless --fixed-fps 60 --script tests/yetenek_oyun.gd [-- <kare> <seviye 1|0 en üst> [yetenek]]`

const CASES := ["duz", "kenar", "delik", "olum", "kapi", "donuk", "silinir"]
var main: Node
var n := 0
var fails := {}
var ids: Array = []
var at := 0
var case := 0
var t := 0
var span := 70
var rank := 0
var done := 0
var hurt := {}

func _bad(what: String) -> void:
	var key := "%s: %s %s" % [ids[at], CASES[case], what]
	if not fails.has(key):
		fails[key] = true
		print("  - " + key)

func _process(_delta: float) -> bool:
	if main == null:
		var args := OS.get_cmdline_user_args()
		span = int(args[0]) if args.size() > 0 else span
		rank = int(args[1]) if args.size() > 1 else 0
		seed(4)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	main.road._cues.clear()
	if n == 4:
		var book: RefCounted = main.skill_view.book
		main.hero.level = 40
		for id: String in book.skills:
			if book.skills[id]["tur"] == "aktif":
				ids.append(id)
			book.raise(id, 1 if rank == 1 else int(book.skills[id]["en_cok"]))
		if OS.get_cmdline_user_args().size() > 2:
			ids = [OS.get_cmdline_user_args()[2]]
		main.hero.refresh()
		main.mouse.set_process(false)
		main.load_map("MAP_001")
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
	var end: Control = main.get_node("Ui/Son")
	if end.visible: # Öldü: ekrandan döner, sahaya iner.
		end._retry()
		end.visible = false
	paused = false
	t += 1
	if t == 1:
		_place()
	elif t == 3:
		_cast()
	elif t == 9:
		_trouble()
	elif t >= span:
		_check()
		t = 0
		case += 1
		done += 1
		if case >= CASES.size():
			case = 0
			at += 1
		if at >= ids.size():
			print("YETENEK %s: %d deneme, %d sorun" % [main.class_id, done, fails.size()])
			quit(1 if fails.size() > 0 else 0)
			return true
	return false

func _place() -> void:
	var p: Node3D = main.player
	var s: RefCounted = main.swarm_view.swarm
	if main.town.inside:
		main.town.leave()
	s.clear()
	main.skill_view.book.clear()
	p.health.max_hp = 500.0
	p.health.hp = 500.0
	p.health.invulnerable = 0.0
	p.fx.clear()
	p.steer = Vector2.ZERO
	var spot: Vector3 = main.room.nearest_safe(Vector3.ZERO)
	if CASES[case] == "kenar":
		spot = main.room.nearest_safe(Vector3(-999, 0, -999))
	main.town._place(spot)
	for k in 5:
		var where: Vector3 = main.room.nearest_safe(spot + Vector3(2.0, 0, 0).rotated(Vector3.UP, k * 1.2))
		s.spawn("ENM_001", where, 0.0, -1, k % 3)
	if CASES[case] == "duz":
		s.spawn("BOS_001", main.room.nearest_safe(spot + Vector3(3, 0, 2)), 0.0)

func _cast() -> void:
	var book: RefCounted = main.skill_view.book
	var p: Node3D = main.player
	book.cooldowns.clear()
	p.health.mana = p.health.max_mana
	if main.skill_view.resource:
		main.skill_view.resource.add_soil(20)
	book.slots[0] = ids[at]
	var out := Vector3(-6, 0, -6) if CASES[case] == "kenar" else Vector3(5, 0, 1)
	book.aim = p.position + out
	if CASES[case] == "delik": # Nişan yerindeki ve altındaki karolar düşer.
		for near: Vector3 in [p.position + out, p.position + out * 0.5]:
			var tile: int = main.room.tile_at(near)
			main.room.grid.state[tile] = main.room.grid.DUSUYOR
			main.room.grid.time_left[tile] = 0.01
			main.room.grid.active[tile] = true
	hurt = {}
	for i: int in main.swarm_view.swarm.count():
		hurt[i] = main.swarm_view.swarm.hp[i]
	if not book.use(0, p.position, Vector3(p.facing.x, 0, p.facing.y)):
		_bad("kullanılamadı (mana %s / %s)" % [p.health.mana, book.mana_of(ids[at])])

func _trouble() -> void:
	var p: Node3D = main.player
	match CASES[case]:
		"olum":
			p.health.invulnerable = 0.0
			p.health.damage(1e6, 0.0, true)
		"kapi":
			main.town.enter(p.position)
		"donuk":
			p.afflict("donma", 1.0, 1.0)
		"silinir":
			main.load_map("MAP_001")
			main.town._place(main.start_at)
		"delik":
			var tile: int = main.room.tile_at(p.position)
			main.room.grid.state[tile] = main.room.grid.DUSUYOR
			main.room.grid.time_left[tile] = 0.01
			main.room.grid.active[tile] = true

func _check() -> void:
	var p: Node3D = main.player
	var h: RefCounted = p.health
	var s: RefCounted = main.swarm_view.swarm
	var book: RefCounted = main.skill_view.book
	for i: int in s.count():
		if is_nan(s.hp[i]) or not s.pos[i].is_finite():
			_bad("canavar bozuldu: %s %s" % [s.hp[i], s.pos[i]])
	if is_nan(h.hp) or is_nan(h.mana) or not p.position.is_finite() or h.hp > h.max_hp + 0.5:
		_bad("kahraman bozuldu: can %s mana %s yer %s" % [h.hp, h.mana, p.position])
	if h.hp <= 0.0 and not main.get_node("Ui/Son").visible:
		_bad("ölü ama ekran yok")
	if not main.town.inside and not main.room.is_walkable(p.position) and not p.is_dashing():
		_bad("boşlukta duruyor %s" % p.position)
	if main.town.current_floor().is_blocked(p.position):
		_bad("duvarın içinde %s" % p.position)
	book.clear()
	for stat: String in book.stats.brief:
		if absf(book.stats.brief[stat]) > 0.001:
			_bad("geri alınmayan artış %s %s" % [stat, book.stats.brief[stat]])
			book.stats.brief[stat] = 0.0
	if absf(p.haste) > 0.001 or p.carried:
		_bad("hız %s taşınıyor %s" % [p.haste, p.carried])
		p.haste = 0.0
		p.carried = false
	if s.world and s.world.beacons.size() > 0:
		_bad("sönmeyen ışık %d" % s.world.beacons.size())
		s.world.beacons.clear()
	for e: Dictionary in book.engine.live:
		if not book.engine.Kinds.stays(e):
			_bad("kalan parça " + String(e["tur"]))
