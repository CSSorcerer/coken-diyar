extends "res://game/scripts/map/mechanics/kind.gd"
## Bant (GDD 17): okunmayan mektupları ocağa taşır, üstündekini de. Akış yönü bacaya doğrudur; ona karşı yürümek yavaş, onunla yürümek hızlıdır. Canavar da taşınır: tuzağa çeviren kazanır.
## Hazırlık: makara gıcırdar. An: yük kayar. Çevre: uçtaki mektup ocağa düşüp parlar. İz: ayak izin senden uzaklaşır. Ses: zincir.

const FIRE := Color(1.0, 0.5, 0.14)
const HOT := Vector3(-0.42, 0.42, 0) ## Bacanın ağzı, uç parçasına göre (akış +X).

var lines: Array[Dictionary] = [] ## {"a": başlangıç, "way", "len", "yuk": [süs], "s": kayma (0-2), "iz": [], "karo"}
var _creak := 0.0

func place() -> void:
	for n in int(cfg["sayi"]):
		var run := _pick()
		if run.is_empty():
			return
		_lay(run["karo"], run["way"])

## Yolun dışında kalmayan, iki ucu açık düz koşu; öbür bantlardan en az üç karo uzak.
func _pick() -> Dictionary:
	var grid: RefCounted = land.room.grid
	var found: Array[Dictionary] = []
	var most: int = int(cfg["boy"][1])
	for way: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN]:
		for start: int in grid.state.size():
			var cells: Array[int] = []
			var at := Vector2i(start % grid.width, start / grid.width)
			while cells.size() < most and at.x >= 0 and at.y >= 0 and at.x < grid.width and at.y < grid.height and land.free_tile(at.y * grid.width + at.x):
				cells.append(at.y * grid.width + at.x)
				at += way
			if cells.size() < int(cfg["boy"][0]):
				continue
			var middle: Vector3 = land.room.tile_center(cells[cells.size() / 2])
			if lines.any(func(l: Dictionary) -> bool: return land.flat(middle, l["orta"]) < 11.0):
				continue
			if _open_sides(cells, way):
				found.append({"karo": cells, "way": way})
	return {} if found.is_empty() else found[rng.randi_range(0, found.size() - 1)]

## Bandın iki yanı da yürünür: üstünden geçmek seçimdir, zorunluluk değil.
func _open_sides(cells: Array[int], way: Vector2i) -> bool:
	var grid: RefCounted = land.room.grid
	var step: int = grid.width if way.x else 1
	for side: int in [step, -step]:
		var good := 0
		for tile in cells:
			var next := tile + side
			if next >= 0 and next < grid.state.size() and grid.state[next] == land.TileGrid.SAGLAM:
				good += 1
		if good < cells.size():
			return false
	return true

func _lay(cells: Array[int], way: Vector2i) -> void:
	var go := Vector3(way.x, 0, way.y)
	var yaw := atan2(-go.z, go.x)
	var from: Vector3 = land.room.tile_center(cells[0]) - go * 0.55
	var to: Vector3 = land.room.tile_center(cells[-1]) + go * 0.55
	var costs := {}
	for n in cells.size():
		land.keep(cells[n], true)
		costs[cells[n]] = float(cfg["yol_agirlik"])
		if n > 0 and n < cells.size() - 1:
			land.prop("bant", land.room.tile_center(cells[n]), yaw)
	land.prop("bant", land.room.tile_center(cells[0]) + go * 0.35, yaw)
	land.prop("bant", land.room.tile_center(cells[-1]) - go * 0.35, yaw)
	land.prop("bant_kaynak", from, yaw)
	land.prop("bant_bas", to, yaw)
	var line := {"a": from + go * 0.3, "way": go, "len": from.distance_to(to) - 0.55, "yuk": [], "s": rng.randf_range(0.0, 2.0), "iz": [], "karo": cells, "orta": (from + to) * 0.5, "bas": to, "yaw": yaw, "adim": 0.0}
	for n in ceili(line["len"] / 2.0) + 1:
		line["yuk"].append(land.prop("bant_yuk", line["a"], yaw))
	lines.append(line)
	land.cost("bant%d" % lines.size(), costs)
	_slide(line)

func clear() -> void:
	lines.clear()

## Yük iki uçta kısalarak kaynaktan doğar, bacanın içinde biter.
func _slide(line: Dictionary) -> void:
	if land.room.painted == null:
		return
	for n: int in line["yuk"].size():
		var middle: float = line["s"] + (n - 1) * 2.0 + 1.0
		var back := clampf(middle - 1.0, 0.0, line["len"])
		var front := clampf(middle + 1.0, 0.0, line["len"])
		var size := maxf((front - back) * 0.5, 0.001)
		var thing: Dictionary = line["yuk"][n]
		var at: Vector3 = line["a"] + (line["way"] as Vector3) * (back + front) * 0.5
		land.room.painted.layers.move(thing["parca"], Transform3D(Basis(Vector3.UP, line["yaw"]) * Basis.from_scale(Vector3(size, 1.0 if size > 0.01 else 0.001, 1.0)), at + Vector3(0, 0.02 if size > 0.01 else -0.4, 0)))

func line_at(at: Vector3) -> Dictionary:
	for line in lines:
		var off: Vector3 = at - line["a"]
		var along := off.dot(line["way"])
		if along > 0.0 and along < line["len"] and absf((off - (line["way"] as Vector3) * along).length()) < float(cfg["en"]):
			return line
	return {}

func affects(at: Vector3) -> Dictionary:
	var line := line_at(Vector3(at.x, 0, at.z))
	return {} if line.is_empty() else {"bant": (line["way"] as Vector3) * float(cfg["hiz"])}

func _push(at: Vector3, delta: float) -> Vector3:
	var line := line_at(Vector3(at.x, 0, at.z))
	if line.is_empty():
		return Vector3.ZERO
	var ahead: Vector3 = at + (line["way"] as Vector3) * 0.4
	return (line["way"] as Vector3) * float(cfg["hiz"]) * delta if land.ground(ahead) and not land.room.is_blocked(ahead) else Vector3.ZERO

func stride(at: Vector3, move: Vector2, delta: float, rush: bool) -> Vector2:
	if rush:
		return move
	var push := _push(at, delta)
	return move + Vector2(push.x, push.z)

func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	return move if s.girth(i) > 0.0 or s.defs[s.kind[i]].has("ucar") else move + _push(s.pos[i], delta)

func tick(delta: float) -> void:
	_creak -= delta
	var hero: Vector3 = land.player.position
	for line in lines:
		var before: float = line["s"]
		line["s"] = fposmod(before + float(cfg["hiz"]) * delta, 2.0)
		if not near_hero(line["orta"], 22.0):
			continue
		_slide(line)
		if line["s"] < before:
			_burn(line)
		if _creak <= 0.0 and near_hero(line["orta"], 13.0):
			_creak = 1.9
			land.say("bant_zincir", line["orta"])
		if is_same(line_at(Vector3(hero.x, 0, hero.z)), line): # Ayak izi bandın üstünde kalır ve gider.
			line["adim"] -= delta
			if line["adim"] <= 0.0:
				line["adim"] = float(cfg["iz_ara"])
				line["yan"] = not line.get("yan", false)
				line["iz"].append({"at": Vector3(hero.x, 0.16, hero.z) + (line["way"] as Vector3).cross(Vector3.UP) * (0.12 if line["yan"] else -0.12), "yaw": atan2(land.player.facing.x, land.player.facing.y)})
		for n in range(line["iz"].size() - 1, -1, -1):
			line["iz"][n]["at"] += (line["way"] as Vector3) * float(cfg["hiz"]) * delta
			if ((line["iz"][n]["at"] as Vector3) - line["a"]).dot(line["way"]) > line["len"]:
				line["iz"].remove_at(n)

## Bir yük daha ocağa düştü.
func _burn(line: Dictionary) -> void:
	var s: Node3D = land.stage()
	var at: Vector3 = line["bas"] + Basis(Vector3.UP, line["yaw"]) * HOT
	if near_hero(at, 14.0):
		land.say("mektup_yanar", at)
	if s == null or not s.seen(at, 15.0):
		return
	s.flash(at, FIRE, 2.4, 0.5, 5.0)
	s.sprites.burst(Sprites.SPARK, Sprites.FACE, at, 6, 2.4, 0.9, 0.1, FIRE, 1.0, -1.5, Vector3(0, 1.6, 0))
	s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), -(line["way"] as Vector3) * 0.6 + Vector3(0, 1.9, 0), 1.6, 0.24, 0.05, Color(1.0, 0.6, 0.25), 0.8, -0.4, 1.0, 4.0) # Biri dumanla kaçar, havada biter.
	s.puff(at + Vector3(0, 1.3, 0), 2, 0.4, 0.3, Color(0.2, 0.17, 0.18))

func draw(s: Node3D, _delta: float) -> void:
	for line in lines:
		var mouth: Vector3 = line["bas"] + Basis(Vector3.UP, line["yaw"]) * HOT
		if not s.seen(line["orta"], 18.0):
			continue
		var beat: float = 0.75 + 0.25 * sin(line["s"] * PI) * sin(line["s"] * 23.0)
		s.sprites.now(Sprites.GLOW, Sprites.FACE, mouth, 1.7 * beat, 0.0, Color(FIRE, 0.55), 1.0)
		s.sprites.now(Sprites.GLOW, Sprites.FLAT, mouth * Vector3(1, 0, 1) - (line["way"] as Vector3) * 0.7 + Vector3(0, 0.2, 0), 2.0 * beat, 0.0, Color(FIRE, 0.4), 1.0)
		for print_: Dictionary in line["iz"]:
			s.sprites.now(Sprites.SOLE, Sprites.FLAT, print_["at"], 0.3, 0.0, Color(0.05, 0.04, 0.04, 0.7), 0.0, print_["yaw"])
