extends RefCounted
## Kaçak Vagon (TRP_013, GDD 17): hattın bir ucundan öbürüne gidip gelir, yükünü hiç bırakamaz. `w`: traps.gd.
## Uyarıda ray titrer ve bütün hat turuncu yanar; vagon önündekini savurur. Makas çevrilirse (`kapali`) olduğu uçta kalır.

const Models := preload("res://game/scripts/map/models.gd")
const Marks := preload("res://game/scripts/wreck/marks.gd")
const REACH := 26.0
const BODY := 1.05 ## Vagonun yarı boyu.
const WIDE := 0.85

static func add(w: Node3D, id: String, line: Dictionary, offset: float) -> Dictionary:
	var data: Dictionary = w.defs[id]
	var node := Models.build(data["model"], data["parca"])
	var side := Vector3(-line["yon"].z, 0, line["yon"].x) * -1.35
	var middle: int = line["karo"][line["karo"].size() / 2]
	var spot: Vector3 = w.room.tile_center(middle) + side
	for tile: int in line["karo"]: # Makas hattın yanında, açık bir yerdedir.
		if w.room.is_walkable(spot):
			break
		spot = w.room.tile_center(tile) + side
	node.position = spot
	w.add_child(node)
	var part: Node3D = node.get_child(1)
	var trap := {"id": id, "tile": middle, "node": node, "part": part, "time": offset, "phase": "", "wait": 0.0, "hat": line, "bas": 0, "yol": 0.0}
	w.list.append(trap)
	_place(trap)
	return trap

static func _long(trap: Dictionary) -> float:
	return (trap["hat"]["a"] as Vector3).distance_to(trap["hat"]["b"]) - 1.6

## Vagonun yeri: `yol` metre, `bas` hangi uçtan kalktığı.
static func cart_at(trap: Dictionary) -> Vector3:
	var line: Dictionary = trap["hat"]
	return (line["a"] as Vector3) + (line["yon"] as Vector3) * (0.8 + (trap["yol"] if trap["bas"] == 0 else _long(trap) - trap["yol"]))

static func way(trap: Dictionary) -> Vector3:
	return trap["hat"]["yon"] * (1.0 if trap["bas"] == 0 else -1.0)

static func _place(trap: Dictionary, shake := 0.0) -> void:
	var go := way(trap)
	trap["part"].position = cart_at(trap) - trap["node"].position + Vector3(0, absf(shake), 0)
	trap["part"].rotation = Vector3(shake * 0.8, atan2(-go.z, go.x), shake * 0.5)

static func _near(w: Node3D, trap: Dictionary) -> bool:
	var a: Vector3 = trap["hat"]["a"]
	var go: Vector3 = trap["hat"]["yon"]
	var along: float = clampf((w.player.position - a).dot(go), 0.0, _long(trap))
	return w._flat(a + go * along, w.player.position) < 14.0

static func tick(w: Node3D, trap: Dictionary, delta: float, data: Dictionary) -> void:
	trap["node"].visible = true
	if trap.has("kapali") and trap["phase"] == "":
		trap["node"].get_child(0).rotation.y = lerp_angle(trap["node"].get_child(0).rotation.y, PI, delta * 3.0)
		return
	match trap["phase"]:
		"":
			if not _near(w, trap):
				return
			trap["time"] += delta
			if trap["time"] >= float(data["aralik"]) - float(data["uyari"]):
				trap["phase"] = "kuruldu"
				trap["time"] = 0.0
				_warn(w, trap, data)
		"kuruldu":
			trap["time"] += delta
			_place(trap, 0.03 * sin(trap["time"] * 61.0) * trap["time"])
			w.Fx.rail_shiver(w, trap)
			if trap["time"] >= float(data["uyari"]):
				trap["phase"] = "cikti"
				trap["time"] = 0.0
				trap["vurulan"] = []
				w._fire(trap, cart_at(trap))
		"cikti":
			trap["yol"] = minf(trap["yol"] + float(data["hiz"]) * delta * w.land.drag(cart_at(trap)) * minf(0.35 + trap["time"] * 2.0, 1.0), _long(trap))
			trap["time"] += delta
			_place(trap, 0.025 * sin(trap["time"] * 47.0))
			_ram(w, trap, data)
			w.Fx.rail_run(w, trap, delta)
			if trap["yol"] >= _long(trap):
				w.Fx.rail_stop(w, trap)
				trap["phase"] = ""
				trap["time"] = 0.0
				trap["yol"] = 0.0
				trap["bas"] = 1 - trap["bas"]
				_place(trap)

static func _warn(w: Node3D, trap: Dictionary, data: Dictionary) -> void:
	var from := cart_at(trap)
	w.stirred.emit(from, trap["id"], {"sure": data["uyari"], "yon": way(trap), "uzun": _long(trap)})
	w.land.say("ray_titrer", from)
	var ruin: Node3D = w.land.ruin()
	if ruin:
		var go := way(trap)
		var time: float = float(data["uyari"]) + _long(trap) / float(data["hiz"])
		ruin.marks.add(Marks.STRIP, from + go * _long(trap) * 0.5, Vector2(1.5, _long(trap)), time, atan2(go.x, go.z) + PI)

## Önündekini gittiği yöne ve yana savurur; her geçişte bir kez vurur.
static func _ram(w: Node3D, trap: Dictionary, data: Dictionary) -> void:
	var at := cart_at(trap)
	var go := way(trap)
	var cross := Vector3(-go.z, 0, go.x)
	var hits := func(pos: Vector3) -> bool: return absf((pos - at).dot(go)) < BODY + 0.3 and absf((pos - at).dot(cross)) < WIDE
	if hits.call(w.player.position) and w._can_hurt() and w.player.health.invulnerable <= 0.0:
		w.hurt_hero(data)
		var out: float = signf((w.player.position - at).dot(cross))
		w.player.push = (go * 0.6 + cross * (out if out != 0.0 else 1.0)) * float(data["savurma"])
		w.land.say("vagon_carpar", at)
	var s: RefCounted = w.swarm
	for i in range(s.count() - 1, -1, -1):
		if not s.awake[i] or s.falling[i] > 0.0 or not hits.call(s.pos[i]) or trap["vurulan"].any(func(m: Dictionary) -> bool: return is_same(m, s.mind[i])):
			continue
		trap["vurulan"].append(s.mind[i])
		var out: Vector3 = go * 0.7 + cross * (1.3 if (s.pos[i] - at).dot(cross) >= 0.0 else -1.3)
		if s.girth(i) <= 0.0 and not s.ground.is_blocked(s.pos[i] + out):
			s.pos[i] += out
		w.land.say("vagon_carpar", at)
		w.hurt_monster(i, data)
