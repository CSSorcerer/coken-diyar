extends RefCounted
## Sürünün tek yöneticisi (GDD 03, 11): diziler + uzaysal ızgara. Fizik gövdesi yok.

signal struck(pos: Vector3, amount: float)
signal removed(pos: Vector3, data: Dictionary, fell: bool)

const Brain := preload("res://game/scripts/enemies/brain.gd")
const CELL := 2.0
const RADIUS := 0.4
const TOUCH := 0.85 ## Oyuncuya değme mesafesi (merkezden merkeze).
const FALL_TIME := 0.6
const WAKE := 9.0 ## Oyuncu bu kadar yaklaşınca öbek uyanır.
const LEASH := 16.0 ## Bundan uzaklaşınca yerine döner.
const CHAMPION := {"can": 3.0, "hasar": 1.5, "tecrube": 3.0}
const RANKS := [{"can": 1.0, "hasar": 1.0, "tecrube": 1.0}, CHAMPION, {"can": 8.0, "hasar": 1.6, "tecrube": 8.0}]

var defs := {} ## Kimlik -> veri.
var limit := 150
var hp_per_minute := 0.0
var damage_per_minute := 0.0
var ground: Object ## is_walkable / is_blocked / spawn_point.
var rng := RandomNumberGenerator.new()

var pos: Array[Vector3] = []
var hp := PackedFloat32Array()
var kind: Array[String] = []
var falling := PackedFloat32Array() ## > 0: boşluğa düşüyor.
var flash := PackedFloat32Array()
var home: Array[Vector3] = []
var pack := PackedInt32Array() ## -1: öbeksiz, hep uyanık.
var awake := PackedByteArray()
var champion := PackedByteArray() ## Rütbe: 0 sıradan, 1 şampiyon, 2 benzersiz.
var phase := PackedByteArray()
var timer := PackedFloat32Array()
var aim: Array[Vector3] = []
var traits: Array[Array] = []
var title: Array[String] = [] ## Benzersizin adı; değilse "".
var shots: Array[Dictionary] = [] ## Canavar mermileri.

var _cells := {}

func count() -> int:
	return pos.size()

func spawn(id: String, at: Vector3, minutes: float, pack_id := -1, rank := 0) -> bool:
	if count() >= limit:
		return false
	pos.append(at)
	kind.append(id)
	var strength: float = RANKS[rank]["can"]
	hp.append(float(defs[id]["can"]) * strength * (1.0 + hp_per_minute * minutes))
	home.append(at)
	pack.append(pack_id)
	awake.append(1 if pack_id < 0 else 0)
	champion.append(rank)
	phase.append(0)
	timer.append(rng.randf_range(0.3, 1.5))
	aim.append(Vector3.ZERO)
	var gifts: Array = []
	if rank == 2:
		gifts = Brain.TRAITS.duplicate()
		gifts.remove_at(rng.randi_range(0, 2))
	traits.append(gifts)
	title.append(tr("UI_UNIQUE_%d" % rng.randi_range(1, 6)) if rank == 2 else "")
	falling.append(0.0)
	flash.append(0.0)
	return true

## Bölgeye öbek öbek canavar yerleştirir (GDD 03).
func populate(cfg: Dictionary, types: Array, player_pos: Vector3) -> void:
	for p in int(cfg["sayi"]):
		var center: Vector3 = ground.spawn_point(rng, player_pos, cfg["en_az_uzaklik"])
		var id: String = types[rng.randi_range(0, types.size() - 1)]
		var rank := 1 if rng.randf() < float(cfg["sampiyon_sans"]) else 0
		if p < int(cfg.get("benzersiz", 0)):
			rank = 2
		for n in rng.randi_range(int(cfg["boyut"][0]), int(cfg["boyut"][1])):
			var at := center + Vector3(rng.randf_range(-1.6, 1.6), 0, rng.randf_range(-1.6, 1.6))
			if not ground.is_walkable(at) or ground.is_blocked(at):
				at = center
			# Öbeğin ilki şampiyon ya da benzersiz olabilir.
			spawn(id, at, 0.0, p, rank if n == 0 else 0)

## Öbeğin tamamını uyandırır.
func wake(pack_id: int) -> void:
	for i in count():
		if pack[i] == pack_id:
			awake[i] = 1

func _think(i: int, delta: float, player_pos: Vector3) -> void:
	var distance := pos[i].distance_to(player_pos)
	if awake[i] == 0:
		if distance <= WAKE:
			wake(pack[i])
		else:
			walk(i, delta, home[i], 0.6)
	elif distance > LEASH and pack[i] >= 0:
		awake[i] = 0
		phase[i] = 0
	else:
		Brain.act(self, i, delta, player_pos)

## Yürütür, düşürür; oyuncuya değenlerin en yüksek hasarını döndürür.
func tick(delta: float, player_pos: Vector3, minutes: float) -> float:
	_rebuild_cells()
	var hit := 0.0
	var i := count() - 1
	while i >= 0:
		flash[i] = maxf(flash[i] - delta, 0.0)
		if falling[i] > 0.0:
			falling[i] -= delta
			pos[i].y -= delta * 9.0
			if falling[i] <= 0.0:
				_remove(i, true)
		else:
			_think(i, delta, player_pos)
			if not ground.is_walkable(pos[i]):
				falling[i] = FALL_TIME
			elif pos[i].distance_to(player_pos) <= TOUCH:
				hit = maxf(hit, damage_of(i) * (1.0 + damage_per_minute * minutes))
		i -= 1
	return maxf(hit, Brain.move_shots(self, delta, player_pos))

func damage_of(i: int) -> float:
	return float(defs[kind[i]]["hasar"]) * float(RANKS[champion[i]]["hasar"])

func walk(i: int, delta: float, goal: Vector3, pace: float) -> void:
	var to := goal - pos[i]
	to.y = 0.0
	var move := Vector3.ZERO
	if to.length() > RADIUS * 1.5:
		move = to.normalized() * float(defs[kind[i]]["hiz"]) * (1.5 if traits[i].has("hizli") else 1.0) * pace * delta
	move += _push(i) * delta * 3.0
	for axis: Vector3 in [Vector3(move.x, 0, 0), Vector3(0, 0, move.z)]:
		if not ground.is_blocked(pos[i] + axis):
			pos[i] += axis

## Komşu hücrelerdekilerden uzaklaşma.
func _push(i: int) -> Vector3:
	var out := Vector3.ZERO
	var c := _cell(pos[i])
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for j: int in _cells.get(Vector2i(x, y), []):
				if j == i or j >= count():
					continue
				var away := pos[i] - pos[j]
				away.y = 0.0
				var d := away.length()
				if d < RADIUS * 2.0:
					out += away / d * (RADIUS * 2.0 - d) if d > 0.001 else Vector3(rng.randf() - 0.5, 0, rng.randf() - 0.5)
	return out

func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))

func _rebuild_cells() -> void:
	_cells.clear()
	for i in count():
		var c := _cell(pos[i])
		if not _cells.has(c):
			_cells[c] = []
		_cells[c].append(i)

## `range` içindeki en yakın `n` düşmanın konumu (düşenler hariç).
func nearest(from: Vector3, range_m: float, n: int) -> Array[Vector3]:
	var found: Array[Vector3] = []
	for i in count():
		if falling[i] <= 0.0 and pos[i].distance_to(from) <= range_m:
			found.append(pos[i])
	found.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_squared_to(from) < b.distance_squared_to(from))
	return found.slice(0, n)

## Yatayda `radius` içindeki ilk düşman; yoksa -1.
func first_within(at: Vector3, radius: float) -> int:
	for i in count():
		if falling[i] <= 0.0 and Vector2(pos[i].x - at.x, pos[i].z - at.z).length() <= radius:
			return i
	return -1

func hit(i: int, amount: float) -> void:
	if traits[i].has("zirhli"):
		amount *= 0.6
	hp[i] -= amount
	flash[i] = 0.1
	if pack[i] >= 0:
		wake(pack[i])
	struck.emit(pos[i], amount)
	if hp[i] <= 0.0:
		_remove(i, false)

## Yarıçap içindeki her canavara vurur.
func damage_area(at: Vector3, radius: float, amount: float) -> void:
	var points: Array[Vector3] = [at]
	damage_points(points, radius, amount)

## Noktalardan herhangi birine yakın olan her canavar bir kez hasar alır.
func damage_points(points: Array[Vector3], radius: float, amount: float) -> void:
	var i := count() - 1
	while i >= 0:
		if falling[i] <= 0.0:
			for p in points:
				if Vector2(pos[i].x - p.x, pos[i].z - p.z).length() <= radius:
					hit(i, amount)
					break
		i -= 1

## Son elemanı boşalan yere taşır; dolaşan kod sondan başa gitmeli.
func _remove(i: int, fell: bool) -> void:
	var at := pos[i]
	var data: Dictionary = defs[kind[i]]
	if champion[i]:
		data = data.duplicate()
		data["tecrube"] *= RANKS[champion[i]]["tecrube"]
		data["sampiyon"] = true
		data["benzersiz"] = champion[i] == 2
		if traits[i].has("atesli") and not fell:
			Brain.burst(self, i)
	var last := count() - 1
	pos[i] = pos[last]
	kind[i] = kind[last]
	hp[i] = hp[last]
	falling[i] = falling[last]
	flash[i] = flash[last]
	home[i] = home[last]
	pack[i] = pack[last]
	awake[i] = awake[last]
	champion[i] = champion[last]
	phase[i] = phase[last]
	timer[i] = timer[last]
	aim[i] = aim[last]
	traits[i] = traits[last]
	title[i] = title[last]
	pos.resize(last)
	kind.resize(last)
	hp.resize(last)
	falling.resize(last)
	flash.resize(last)
	home.resize(last)
	pack.resize(last)
	awake.resize(last)
	champion.resize(last)
	phase.resize(last)
	timer.resize(last)
	aim.resize(last)
	traits.resize(last)
	title.resize(last)
	removed.emit(Vector3(at.x, 0.0, at.z), data, fell)
