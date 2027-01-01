extends SceneTree
## Kahraman ve zorluk değişiminde bellek geri dönmeli (T27): beş kahraman, Normal ile Kâbus arasında, tur tur. Her uğrayışta savaşılır,
## yetenekler basılır, bir boss alanına girilir. İki ölçü: eski sahnenin betikli hiçbir nesnesi kalmaz; ilk iki turdan sonra (önbellek ısınması) sayı ve MB artmaz.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/bellek_oyun.gd` (`-- 12`: 12 tur)

const Save := preload("res://game/scripts/core/save.gd")
const WHO := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]
const ARENAS := ["MAP_001", "MAP_008", "MAP_014", "MAP_018", "MAP_021"]
const WARM := 2 ## Isınma turu.
const MB := 1.5 ## Isınmadan sonraki turların toplamında izin verilen artış; düzeltmeden önce tek değişimin bıraktığı kadar.
const NEW_OBJECTS := 120 ## Sahnenin o anki süsü ve sesi ±40 oynatır; düzeltmeden önce iki tur 700'den çok bırakıyordu.

var laps := 4
var visit := -1
var frame := 0
var fails := 0
var old := {} ## Önceki sahnenin nesneleri: kimlik -> [WeakRef, betik].
var left := {} ## Bırakılmayan betik -> kaç kez.
var marks: Array = [] ## Tur sonu: [nesne, MB].

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - " + what)

## Silinmiş düğüm de gelebilir: `is` onda betik hatası verir, `typeof` vermez.
func _deep(x: Variant) -> bool:
	return typeof(x) in [TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY]

## Sahneden başlayıp betik alanlarından ulaşılan bütün sayımlı nesneler. Kalıcı düğümlere (Audio, Db) geçilmez.
func _gather(scene: Node) -> void:
	old.clear()
	var seen := {}
	var gone := Node.new()
	var todo: Array = [scene, [gone]] # Silinmiş düğüm her koşuda denensin.
	gone.free()
	while todo:
		var v: Variant = todo.pop_back()
		if typeof(v) == TYPE_ARRAY:
			todo.append_array((v as Array).filter(_deep))
		elif typeof(v) == TYPE_DICTIONARY:
			todo.append_array((v as Dictionary).values().filter(_deep))
		elif is_instance_valid(v) and not v is Resource and not v is WeakRef and not seen.has(v.get_instance_id()):
			if v is Node and v != scene and not scene.is_ancestor_of(v):
				continue
			seen[v.get_instance_id()] = true
			var script: Script = v.get_script()
			if script:
				if v is RefCounted:
					old[v.get_instance_id()] = [weakref(v), script.resource_path.get_file()]
				for p: Dictionary in v.get_property_list():
					if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and p["type"] in [TYPE_NIL, TYPE_OBJECT, TYPE_ARRAY, TYPE_DICTIONARY]:
						todo.append(v.get(p["name"]))
			if v is Node:
				todo.append_array(v.get_children(true))

func _measure() -> void:
	var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT)) - old.size() # Sınamanın kendi WeakRef'leri sayılmaz.
	marks.append([objects, OS.get_static_memory_usage() / 1048576.0])
	print("tur %d: %d nesne, %d kaynak, %d düğüm, %.2f MB" % [marks.size(), objects, Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), marks[-1][1]])

func _process(_delta: float) -> bool:
	if visit == -1:
		if OS.get_cmdline_user_args():
			laps = int(OS.get_cmdline_user_args()[0])
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		for id: String in WHO:
			Save.Roster.create("Deneme", id, Save.PATH)
		Save.Roster.select(1, Save.PATH)
		change_scene_to_file("res://game/scenes/main.tscn")
		visit = 0
		return false
	var main: Node = current_scene
	if main == null:
		return false
	paused = false
	if main.road.act_screen._panel:
		main.road.act_screen.close()
	frame += 1
	var book: RefCounted = main.skill_view.book
	var turn := visit % (WHO.size() * 2)
	match frame:
		4:
			for id: int in old:
				if old[id][0].get_ref():
					left[old[id][1]] = int(left.get(old[id][1], 0)) + 1
			old.clear()
			_check(main.class_id == WHO[turn % 5], "sahnede %s" % main.class_id)
			_check(main.hero.difficulty == ("kabus" if turn >= 5 else "normal"), "zorluk %s" % main.hero.difficulty)
			if turn == 0 and visit > 0:
				_measure()
				if marks.size() == laps:
					return _end()
			seed(turn + 1) # Her turda aynı bölge, aynı süs: fark yalnız kalandan gelir.
			main.load_map("MAP_009")
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.player.health.invulnerable = 999.0
			for id: String in book.skills:
				book.ranks[id] = 1
		34:
			main.load_map(ARENAS[turn % 5])
			main.town._set_zone(false)
		60:
			var swarm: RefCounted = main.swarm_view.swarm
			for i in range(swarm.count() - 1, -1, -1):
				swarm.hit(i, 1e9)
		70:
			for kind: RefCounted in main.traps.land.by.values(): # Kahraman hikâyenin dibinde dururken sahne kapanır.
				if "close" in kind and kind.get("spots"):
					kind.close = kind.spots[0]
			_gather(main)
			main.hero.attempts = ["normal", "kabus"]
			main.save_game()
			visit += 1
			frame = 0
			var next := visit % (WHO.size() * 2)
			var select: Control = main.menu._heroes
			select.open()
			select._play(next % 5 + 1, "kabus" if next >= 5 else "normal")
			return false
	if frame > 4 and frame < 60: # Her karede sıradaki yetenek.
		var ids: Array = book.skills.keys().filter(func(id: String) -> bool: return book.skills[id].has("davranis"))
		book.slots[0] = ids[frame % ids.size()]
		book.cooldowns.clear()
		book.vitals.mana = 999.0
		book.use(0, main.player.position, Vector3.FORWARD)
	return false

func _end() -> bool:
	_check(left.is_empty(), "sahne değişince bırakılmayanlar: %s" % left)
	var more: int = marks[-1][0] - marks[WARM - 1][0]
	var mb: float = marks[-1][1] - marks[WARM - 1][1]
	_check(more <= NEW_OBJECTS, "ısınmadan sonra %d nesne arttı" % more)
	_check(mb <= MB, "ısınmadan sonra %.2f MB arttı" % mb)
	print("BELLEK: %d değişim, ısınmadan sonra %+d nesne %+.2f MB, %d hata" % [visit, more, mb, fails])
	quit(1 if fails else 0)
	return true
