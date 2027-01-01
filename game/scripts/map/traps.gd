extends Node3D
## Bölgenin tuzakları (GDD 07). Yalnız oyuncunun yakınındakiler çalışır; canavara da zarar verir.
## Her tuzağın kuralı verisindeki `davranis` alanıdır: basinca | dongu | salinim | ray. Parçaları `model` ve `parca`, hareketi `oynama` söyler (traps_show.gd).

signal sprung ## Diken çıktı, alev parladı ya da çan vurdu.
signal fired(at: Vector3, id: String, tile: int) ## Aynı an, yeriyle: çevre tepki verir (wreck/ruin.gd).

signal stirred(at: Vector3, id: String, data: Dictionary) ## Uyarı başladı: toprak kabarır, kapak tıkırdar, mektup söner.

const Post := preload("res://game/scripts/map/traps_post.gd")
const Rail := preload("res://game/scripts/map/traps_rail.gd")
const Show := preload("res://game/scripts/map/traps_show.gd")
const Fx := preload("res://game/scripts/map/traps_fx.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const Mechanics := preload("res://game/scripts/map/mechanics/mechanics.gd")
const Models := preload("res://game/scripts/map/models.gd")
const ACTIVE_RANGE := 16.0
const HALF := 0.95 ## Tuzak karosunun yarısı.
const INVULN := 0.6
const REST := 1.6 ## `dinlen` yazmayan tuzak bu sürede yeniden kurulur.
const WARN := 0.8 ## Alevden önceki parlama.
const SWING := 1.05 ## Çanın en büyük açısı (radyan).
const ARM := 2.0
const TOP := 0.65 ## Vuran parçanın dışarıda kaldığı en uzun süre.

var defs := {} ## TRP kimliği -> veri.
var room: Node3D
var player: Node3D
var swarm: RefCounted
var list: Array[Dictionary] = []
var letters: Array[Dictionary] = [] ## Uçan yanan mektuplar (TRP_005).
var haste := 1.0 ## Üç regülatör durunca tuzaklar yarı hızlanır (mechanics/halt.gd).
var types: Array = [] ## Bölgenin tuzak türleri.
var land := Mechanics.new() ## Bölge mekaniği: tuzakla birlikte durur ve gizlenir.

func _init() -> void:
	land.traps = self
	add_child(land)

func build(rows: Array, kinds: Array, seed_value: int) -> void:
	for trap in list:
		trap["node"].free()
	list.clear()
	letters.clear()
	haste = 1.0
	types = kinds
	land.room = room
	land.player = player
	land.swarm = swarm
	var tiles := kinds.filter(func(id: String) -> bool: return defs[id]["davranis"] != "ray") # Vagonun yeri hattır (mechanics/rails.gd).
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in rows.size():
		for x in (rows[y] as String).length():
			if (rows[y] as String)[x] != "T" or tiles.is_empty():
				continue
			var tile: int = y * (rows[y] as String).length() + x
			var id: String = tiles[rng.randi_range(0, tiles.size() - 1)]
			var turned := rng.randf() < 0.5
			if room.grid.protected.has(tile) or land.main and _flat(room.tile_center(tile), land.main.start_at) < float(defs[id].get("yaricap", HALF)) + 1.0: # Bölgeye tuzağın içinde girilmez.
				continue
			add(id, tile, turned, rng.randf_range(0.0, 3.0))

func add(id: String, tile: int, turned: bool, offset: float) -> Dictionary:
	var data: Dictionary = defs[id]
	var node := Models.build(data["model"], data["parca"])
	node.position = room.tile_center(tile)
	node.rotation.y = PI / 2 if turned and not data.has("yuz") else 0.0
	add_child(node)
	list.append({"id": id, "tile": tile, "node": node, "part": node.get_child(1), "time": offset, "phase": "", "wait": 0.0})
	if data.has("mermi_hizi"):
		Post.placed(self, list[-1])
	Show.pose(self, list[-1], data, 0.0)
	return list[-1]

## Ray tuzağı bir hatta kurulur (mechanics/rails.gd).
func add_line(id: String, line: Dictionary, offset: float) -> Dictionary:
	return Rail.add(self, id, line, offset)

## Görev kapattı (QST_016): o türün bütün tuzakları, `tile` verilirse yalnız biri susar.
func close(id: String, tile := -1) -> void:
	for trap in list:
		if trap["id"] == id and (tile < 0 or trap["tile"] == tile):
			trap["kapali"] = true

func _process(delta: float) -> void:
	Post.fly(self, delta)
	for trap in list:
		if trap.has("hat"):
			Rail.tick(self, trap, delta, defs[trap["id"]])
			continue
		var node: Node3D = trap["node"]
		# Karosu düşen tuzak da gider.
		node.visible = room.is_walkable(node.position)
		if node.visible and node.position.distance_to(player.position) <= ACTIVE_RANGE:
			_tick(trap, delta * haste)

func _tick(trap: Dictionary, delta: float) -> void:
	var data: Dictionary = defs[trap["id"]]
	var at: Vector3 = trap["node"].position
	trap["wait"] = maxf(trap["wait"] - delta, 0.0)
	if not trap.has("kapali"):
		match data["davranis"]:
			"basinca":
				_pressed(trap, delta, data, at)
			"dongu":
				if data.has("mermi_hizi"):
					Post.tick(self, trap, delta, data, at)
				else:
					_cycle(trap, delta, data, at)
			"salinim":
				trap["time"] = fmod(trap["time"] + delta, float(data["periyot"]))
				_swing(trap, data)
	Show.pose(self, trap, data, delta)

## Basınca kurulur, `gecikme` sonra vurur, sonra dinlenir.
func _pressed(trap: Dictionary, delta: float, data: Dictionary, at: Vector3) -> void:
	trap["time"] -= delta
	if trap["phase"] == "" and _someone_on(at):
		_arm(trap, data, at, data["gecikme"])
	elif trap["phase"] == "kuruldu" and trap["time"] <= 0.0:
		var rest: float = data.get("dinlen", REST)
		trap["phase"] = "cikti"
		trap["time"] = minf(rest, TOP) if data.has("dinlen") else rest
		_fire(trap, at)
		_strike(at, data)
		if data.has("kaygan"):
			land.slick(at, data["kaygan"][0], data["kaygan"][1])
	elif trap["phase"] == "cikti" and trap["time"] <= 0.0:
		trap["phase"] = "dinlen" if data.has("dinlen") else ""
		trap["time"] = maxf(float(data.get("dinlen", 0.0)) - TOP, 0.0)
	elif trap["phase"] == "dinlen" and trap["time"] <= 0.0:
		trap["phase"] = ""

func _arm(trap: Dictionary, data: Dictionary, at: Vector3, time: float) -> void:
	trap["phase"] = "kuruldu"
	trap["time"] = time
	stirred.emit(at, trap["id"], {"sure": time, "yari": data.get("yaricap", HALF)})
	Fx.stirred(self, trap["id"], at, time, data)

## Kendi saatiyle çalışır: `aralik`ın sonunda `aktif` süre vurur, `uyari` önceden belli eder.
func _cycle(trap: Dictionary, delta: float, data: Dictionary, at: Vector3) -> void:
	var before: float = trap["time"]
	trap["time"] = fmod(before + delta, float(data["aralik"]))
	var quiet: float = float(data["aralik"]) - float(data["aktif"])
	if data.has("uyari") and before < quiet - float(data["uyari"]) and trap["time"] >= quiet - float(data["uyari"]):
		stirred.emit(at, trap["id"], {"sure": data["uyari"], "yari": data.get("yaricap", HALF)})
		Fx.stirred(self, trap["id"], at, data["uyari"], data)
	if before < quiet and trap["time"] >= quiet:
		_fire(trap, at)
	if trap["time"] >= quiet and trap["wait"] <= 0.0:
		trap["wait"] = 0.5
		_strike(at, data)

func _fire(trap: Dictionary, at: Vector3) -> void:
	sprung.emit()
	fired.emit(at, trap["id"], trap["tile"])
	Fx.fired(self, trap["id"], at, defs[trap["id"]])

func _angle(trap: Dictionary) -> float:
	return sin(TAU * trap["time"] / float(defs[trap["id"]]["periyot"])) * SWING

## Çan yalnız alçaktan geçerken vurur; vurduğunu gittiği yöne savurur.
func _swing(trap: Dictionary, data: Dictionary) -> void:
	var angle := _angle(trap)
	if absf(angle) > 0.6:
		return
	var axis: Vector3 = trap["node"].basis.x
	var bell: Vector3 = trap["node"].position + axis * sin(angle) * ARM
	var way := axis * signf(cos(TAU * trap["time"] / float(data["periyot"])))
	if _flat(player.position, bell) < 0.85 and _can_hurt():
		if player.health.damage(float(data["hasar"]) * swarm.damage_power, INVULN): # Kaçınan savrulmaz.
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

## Kahramanın darbesi değdi: patlak mantar (`vurunca`) boşa patlar, üstünde kimse yoksa kimseye dokunmaz.
func poke(at: Vector3, radius: float) -> void:
	for trap in list:
		if trap["phase"] == "" and defs[trap["id"]].has("vurunca") and trap["node"].visible and _flat(trap["node"].position, at) < radius + 0.4:
			_arm(trap, defs[trap["id"]], trap["node"].position, defs[trap["id"]]["vurunca"])

## Tuzağın yakını mı? Zıplatan şapka buraya indirmez.
func danger(at: Vector3) -> bool:
	return list.any(func(trap: Dictionary) -> bool: return not trap.has("hat") and _flat(trap["node"].position, at) < float(defs[trap["id"]].get("yaricap", HALF)) + 0.4)

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _on_tile(pos: Vector3, at: Vector3) -> bool:
	return absf(pos.x - at.x) <= HALF and absf(pos.z - at.z) <= HALF

## `yaricap` yazılıysa daire, yoksa karo.
func _reached(pos: Vector3, at: Vector3, data: Dictionary) -> bool:
	return _flat(pos, at) <= float(data["yaricap"]) if data.has("yaricap") else _on_tile(pos, at)

## Atılırken tuzağın üstünden geçilir.
func _can_hurt() -> bool:
	return not player.is_dashing()

func _someone_on(at: Vector3) -> bool:
	if _on_tile(player.position, at) and _can_hurt():
		return true
	for i in swarm.count():
		if swarm.awake[i] and not swarm.mind[i].has("havada") and _on_tile(swarm.pos[i], at):
			return true
	return false

func _strike(at: Vector3, data: Dictionary) -> void:
	if _reached(player.position, at, data):
		var fresh: bool = _can_hurt() and player.health.invulnerable <= 0.0
		hurt_hero(data)
		if fresh and data.has("savurma"):
			player.push = _out(player.position, at) * float(data["savurma"])
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.awake[i] and swarm.falling[i] <= 0.0 and _reached(swarm.pos[i], at, data):
			if data.has("savurma") and swarm.boss_index() != i and not room.is_blocked(swarm.pos[i] + _out(swarm.pos[i], at)):
				swarm.pos[i] += _out(swarm.pos[i], at)
			hurt_monster(i, data)

## Merkezden dışarı.
func _out(pos: Vector3, at: Vector3) -> Vector3:
	var way := Vector3(pos.x - at.x, 0, pos.z - at.z)
	return way.normalized() if way.length() > 0.1 else Vector3.BACK

func hurt_hero(data: Dictionary) -> void:
	if not _can_hurt() or player.health.invulnerable > 0.0:
		return
	if not player.health.damage(float(data["hasar"]) * swarm.damage_power, INVULN, false, data.get("tur", "fiziksel")):
		return
	for kind: String in data.get("etki", {}):
		player.afflict(kind, float(data["etki"][kind][0]) * (swarm.damage_power if Harm.Status.rules()[kind].has("tur") else 1.0), float(data["etki"][kind][1]))

func hurt_monster(i: int, data: Dictionary) -> void:
	for kind: String in data.get("etki", {}):
		Harm.afflict(swarm, i, kind, float(data["etki"][kind][0]) * swarm.power, float(data["etki"][kind][1]))
	swarm.hit(i, float(data["hasar"]) * swarm.power, data.get("tur", "fiziksel"))
