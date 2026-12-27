extends Node3D
## Bölgenin tuzakları (GDD 07). Yalnız oyuncunun yakınındakiler çalışır; canavara da zarar verir.

signal sprung ## Diken çıktı, alev parladı ya da çan vurdu.
signal fired(at: Vector3, id: String, tile: int) ## Aynı an, yeriyle: çevre tepki verir (wreck/ruin.gd).

signal stirred(at: Vector3, id: String, data: Dictionary) ## Uyarı başladı: toprak kabarır, kapak tıkırdar, mektup söner.

const Act1 := preload("res://game/scripts/map/traps_act1.gd")
const Models := preload("res://game/scripts/map/models.gd")
const PARTS := {"TRP_001": ["plaka", "diken"], "TRP_002": ["catlak", "alev"], "TRP_003": ["can_direk", "can"]} ## MDL_036; ikincisi oynar.
const ACTIVE_RANGE := 16.0
const HALF := 0.95 ## Tuzak karosunun yarısı.
const INVULN := 0.6
const REST := 1.6 ## Diken inince yeniden kurulma süresi.
const WARN := 0.8 ## Alevden önceki parlama.
const SWING := 1.05 ## Çanın en büyük açısı (radyan).
const ARM := 2.0

var defs := {} ## TRP kimliği -> veri.
var room: Node3D
var player: Node3D
var swarm: RefCounted
var list: Array[Dictionary] = []
var letters: Array[Dictionary] = [] ## Uçan yanan mektuplar (TRP_005).

func build(rows: Array, types: Array, seed_value: int) -> void:
	for trap in list:
		trap["node"].free()
	list.clear()
	letters.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in rows.size():
		for x in (rows[y] as String).length():
			if (rows[y] as String)[x] != "T" or types.is_empty():
				continue
			var tile: int = y * (rows[y] as String).length() + x
			var id: String = types[rng.randi_range(0, types.size() - 1)]
			var turned := rng.randf() < 0.5
			if room.grid.protected.has(tile):
				continue
			add(id, tile, turned, rng.randf_range(0.0, 3.0))

func add(id: String, tile: int, turned: bool, offset: float) -> void:
	var node := Models.build("MDL_036", PARTS[id]) if PARTS.has(id) else Models.build(Act1.MODEL, Act1.PARTS[id])
	node.position = room.tile_center(tile)
	node.rotation.y = PI / 2 if turned else 0.0
	add_child(node)
	var part: Node3D = node.get_child(1)
	list.append({"id": id, "tile": tile, "node": node, "part": part, "time": offset, "phase": "", "wait": 0.0})
	Act1.placed(self, list[-1])
	_show(list[-1], 0.0)

func _process(delta: float) -> void:
	Act1.fly(self, delta)
	for trap in list:
		var node: Node3D = trap["node"]
		# Karosu düşen tuzak da gider.
		node.visible = room.is_walkable(node.position)
		if node.visible and node.position.distance_to(player.position) <= ACTIVE_RANGE:
			_tick(trap, delta)

func _tick(trap: Dictionary, delta: float) -> void:
	var data: Dictionary = defs[trap["id"]]
	var at: Vector3 = trap["node"].position
	trap["wait"] = maxf(trap["wait"] - delta, 0.0)
	match trap["id"]:
		"TRP_001":
			trap["time"] -= delta
			if trap["phase"] == "" and _someone_on(at):
				trap["phase"] = "kuruldu"
				trap["time"] = data["gecikme"]
			elif trap["phase"] == "kuruldu" and trap["time"] <= 0.0:
				trap["phase"] = "cikti"
				trap["time"] = REST
				_fire(trap, at)
				_strike_tile(at, data["hasar"])
			elif trap["phase"] == "cikti" and trap["time"] <= 0.0:
				trap["phase"] = ""
		"TRP_002":
			var before: float = trap["time"]
			trap["time"] = fmod(before + delta, float(data["aralik"]))
			var quiet: float = float(data["aralik"]) - float(data["aktif"])
			if before < quiet and trap["time"] >= quiet:
				_fire(trap, at)
			if trap["time"] >= quiet and trap["wait"] <= 0.0:
				trap["wait"] = 0.5
				_strike_tile(at, data["hasar"], "ates")
		"TRP_003":
			trap["time"] = fmod(trap["time"] + delta, float(data["periyot"]))
			_swing(trap, data)
		_:
			Act1.tick(self, trap, delta, data, at)
	_show(trap, delta)

func _fire(trap: Dictionary, at: Vector3) -> void:
	sprung.emit()
	fired.emit(at, trap["id"], trap["tile"])

func _angle(trap: Dictionary) -> float:
	return sin(TAU * trap["time"] / float(defs["TRP_003"]["periyot"])) * SWING

## Çan yalnız alçaktan geçerken vurur; vurduğunu gittiği yöne savurur.
func _swing(trap: Dictionary, data: Dictionary) -> void:
	var angle := _angle(trap)
	if absf(angle) > 0.6:
		return
	var axis: Vector3 = trap["node"].basis.x
	var bell: Vector3 = trap["node"].position + axis * sin(angle) * ARM
	var way := axis * signf(cos(TAU * trap["time"] / float(data["periyot"])))
	if _flat(player.position, bell) < 0.85 and _can_hurt():
		player.health.damage(float(data["hasar"]) * swarm.power, INVULN)
		player.push = way * float(data["savurma"])
		_fire(trap, bell)
	if trap["wait"] > 0.0:
		return
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.awake[i] and swarm.falling[i] <= 0.0 and _flat(swarm.pos[i], bell) < 0.85:
			trap["wait"] = 0.5
			if swarm.boss_index() != i and not room.is_blocked(swarm.pos[i] + way):
				swarm.pos[i] += way
			swarm.hit(i, float(data["hasar"]) * swarm.power)

func _show(trap: Dictionary, delta: float) -> void:
	var part: Node3D = trap["part"]
	match trap["id"]:
		"TRP_001":
			var goal: float = {"": -0.82, "kuruldu": -0.62, "cikti": 0.0}[trap["phase"]]
			part.position.y = goal if delta == 0.0 else move_toward(part.position.y, goal, delta * (9.0 if goal == 0.0 else 2.5))
		"TRP_002":
			var data: Dictionary = defs["TRP_002"]
			var quiet: float = float(data["aralik"]) - float(data["aktif"])
			var high := 0.0
			if trap["time"] >= quiet:
				high = 1.0 + 0.15 * sin(trap["time"] * 23.0)
			elif trap["time"] >= quiet - WARN:
				high = 0.18 + 0.05 * sin(trap["time"] * 40.0)
			part.visible = high > 0.0
			part.scale = Vector3(1.0, maxf(high, 0.01), 1.0)
		"TRP_003":
			part.rotation.z = _angle(trap)
		_:
			Act1.show(self, trap, delta, defs[trap["id"]])

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _on_tile(pos: Vector3, at: Vector3) -> bool:
	return absf(pos.x - at.x) <= HALF and absf(pos.z - at.z) <= HALF

## Atılırken tuzağın üstünden geçilir.
func _can_hurt() -> bool:
	return not player.is_dashing()

func _someone_on(at: Vector3) -> bool:
	if _on_tile(player.position, at) and _can_hurt():
		return true
	for i in swarm.count():
		if swarm.awake[i] and _on_tile(swarm.pos[i], at):
			return true
	return false

func _strike_tile(at: Vector3, amount: float, element := "fiziksel") -> void:
	if _on_tile(player.position, at) and _can_hurt():
		player.health.damage(amount * swarm.power, INVULN, false, element)
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.awake[i] and swarm.falling[i] <= 0.0 and _on_tile(swarm.pos[i], at):
			swarm.hit(i, amount * swarm.power, element)
