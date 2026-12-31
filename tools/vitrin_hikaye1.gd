extends SceneTree
## 1. perdenin çevre hikâyelerinin resimleri: tools/vitrin_hikaye1.sh <hikâye,...> <klasör>. Hikâyeler: cizme tas (MAP_009) | cay ip melek (MAP_001) | lahit (MAP_007) | pul mektup (MAP_001).
## Her hikâyeden iki resim: dokunmadan önce ve izi. YAKIN=9 uzaklığı, KAHRAMAN=CHR_004 kahramanı değiştirir.

const MAP := {"cizme": "MAP_009", "tas": "MAP_009", "lahit": "MAP_007"}

var main: Node
var n := 0
var turn := 0
var at := Vector3.ZERO

func _names() -> PackedStringArray:
	return OS.get_cmdline_user_args()[0].split(",")

func _near(where: Vector3, off: Vector3) -> void:
	at = where
	main.town._place(main.room.nearest_safe(where + off))

func _open(what: String) -> void:
	if OS.has_environment("HARITA_TOHUM"):
		seed(int(OS.get_environment("HARITA_TOHUM")))
	main.load_map(MAP.get(what, "MAP_001"))
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.player.health.setup(1e6)
	main.swarm_view.swarm.clear()
	main.get_node("Emanetler")._process(0.01)
	main.traps.land.tick(0.01)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false

func _tale() -> RefCounted:
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	return tale.yard if tale.get("yard") else tale

func _pillar() -> Dictionary:
	for p: Dictionary in main.traps.land.by["hikaye"].props("sutun"):
		if main.room.is_walkable(p["at"] + Vector3(0, 0, 2)) and main.room.is_walkable(p["at"] + Vector3(2, 0, 0)):
			return p
	return {}

func _step(what: String) -> void:
	var tale := _tale()
	var ruin: Node3D = main.traps.land.ruin()
	match "%s%d" % [what, n]:
		"cizme2": _near(tale.gap + Vector3(-2.6, 0, 0), Vector3(-0.4, 0, 1.6))
		"cizme90": tale._stand()
		"cizme100":
			for boot: Dictionary in tale.boots.slice(8):
				tale._tip(boot, 1.0, absf(boot["at"].x - tale.boots[8]["at"].x) * 0.16)
		"tas2": _near(tale.stone["at"], Vector3(1.7, 0, 0.9))
		"tas90": ruin.breakables.hit(tale.stone["tas"], 999.0, Vector3(0.3, 0, -1))
		"cay2": _near(tale.tea["at"], Vector3(1.3, 0, 1.5) if main.class_id != "CHR_004" else Vector3(0.6, 0, 2.6))
		"cay90":
			if main.class_id != "CHR_004": tale._warm({})
			else: main.town._place(tale.tea["at"] + Vector3(0.5, 0, 1.5))
		"ip2": _near(tale.rope["at"] + Vector3(0.4, 0, 0), Vector3(1.9, 0, 0.9))
		"ip90": tale.blow(tale.rope["at"] + Vector3(0.69, 0, 0), 0.4)
		"melek2": _near(tale.angel["sus"]["at"], Vector3(1.6, 0, 2.1))
		"melek90": tale.blow(tale.angel["sus"]["at"], 0.4)
		"lahit2": _near(tale.tomb["sus"]["at"], Vector3(1.4, 0, 1.7))
		"lahit50", "lahit80": tale._knock()
		"pul2":
			var p := _pillar()
			_near(p["at"], Vector3(2.6, 0, 2.6))
			ruin.stamps.odds = 1.0
			ruin.breakables.hit(p, 999.0, Vector3(-1, 0, 0.2))
		"pul205": ruin.stamps.poke(ruin.stamps.list[0]["at"], 1.0)
		"mektup2":
			_near(main.start_at + Vector3(6, 0, 0), Vector3.ZERO)
			main.get_node("Emanetler").drop_letter("LETTER_01", main.room.nearest_safe(main.player.position + Vector3(1.8, 0, 0.2)))
		"mektup100":
			at = main.get_node("Emanetler").things[0]["at"]
			main.town._place(at)

func _shots(what: String) -> Array:
	if what == "cay" and main.class_id == "CHR_004":
		return [118, 185]
	return {"lahit": [48, 178], "pul": [200, 260], "mektup": [122, 168], "melek": [85, 190]}.get(what, [85, 185])

func _process(_delta: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	if turn >= _names().size():
		quit()
		return true
	var what := _names()[turn]
	n += 1
	if n == 1:
		_open(what)
		return false
	_step(what)
	main.player.visible = true
	paused = false # Yeni kahramanın açılış sayfası sahneyi durdurmasın.
	var far := float(OS.get_environment("YAKIN")) if OS.has_environment("YAKIN") else 0.0
	var cam: Camera3D = main.camera
	cam.set_process(far == 0.0)
	if far > 0.0:
		cam.global_position = at + Vector3(0.1, 0.62, 0.78).normalized() * far + Vector3(0, 0.7, 0)
		cam.look_at(at + Vector3(0.1, 0.8, 0))
	var shots := _shots(what)
	RenderingServer.render_loop_enabled = shots.any(func(k: int) -> bool: return n >= k - 3 and n <= k) # Ara kareler çizilmez: hızlı.
	if not n in shots:
		return false
	var path := "%s/%s_%d.png" % [OS.get_cmdline_user_args()[1], what, shots.find(n) + 1]
	root.get_texture().get_image().save_png(path)
	print("VITRIN " + path)
	if n == shots[-1]:
		turn += 1
		n = 0
	return false
