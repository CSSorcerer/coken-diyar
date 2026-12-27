extends RefCounted
## Sürünün tek yöneticisi (GDD 03, 11): diziler + uzaysal ızgara. Fizik gövdesi yok.

signal struck(pos: Vector3, amount: float)
signal slammed(pos: Vector3, radius: float)
signal rammed(pos: Vector3, way: Vector3) ## Hücum eden canavar sütuna ya da duvara çarptı.
signal boss_stage(stage: int)
signal removed(pos: Vector3, data: Dictionary, fell: bool)
signal did(what: String, pos: Vector3, data: Dictionary) ## Davranış olayı: ses ve görüntü buna bağlanır (surroundings.gd).

const Brain := preload("res://game/scripts/enemies/brain.gd")
const BossBrain := preload("res://game/scripts/enemies/boss_brain.gd")
const Packs := preload("res://game/scripts/enemies/packs.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const Mind := preload("res://game/scripts/enemies/mind.gd")
const Traits := preload("res://game/scripts/enemies/traits.gd")
const Status := preload("res://game/scripts/skills/status.gd")
const FIELDS := ["pos", "kind", "hp", "falling", "flash", "home", "pack", "awake", "champion", "phase", "timer", "aim", "traits", "title", "look", "fx", "mind"]
const CELL := 2.0
const RADIUS := 0.4
const TOUCH := 0.85 ## Oyuncuya değme mesafesi (merkezden merkeze).
const FALL_TIME := 0.6
const WAKE := 9.0 ## Oyuncu bu kadar yaklaşınca öbek uyanır.
const LEASH := 16.0 ## Bundan uzaklaşınca yerine döner.
const RANKS := [{"can": 1.0, "hasar": 1.0, "tecrube": 1.0}, {"can": 3.0, "hasar": 1.5, "tecrube": 3.0}, {"can": 8.0, "hasar": 1.6, "tecrube": 8.0}]

var defs := {} ## Kimlik -> veri.
var limit := 150
var toughness := 1.0 ## Sıradan canavarların genel can çarpanı (denge.json: dusman_can_carpan); boss etkilenmez.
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
var look: Array[Dictionary] = [] ## Görünüm hafızası (swarm_anim.gd): klip, zaman, yön.
var fx: Array[Dictionary] = [] ## Durum etkileri (skills/status.gd).
var mind: Array[Dictionary] = [] ## Davranış hafızası: sıra, siper, efendi (mind.gd).
var packs := {} ## Öbek -> ortak akıl.
var omens: Array[Dictionary] = [] ## Önceden belli olan küçük darbeler (mind.gd).
var blow := {} ## Son karedeki en ağır darbenin türü ve etkisi (harm.gd).
var hero_way := Vector3.ZERO ## Kahramanın hızı.
var world: RefCounted ## Çevre: mezar, fener, tuzak (surroundings.gd); testte boş.
var shots: Array[Dictionary] = [] ## Canavar mermileri.
var slams: Array[Dictionary] = [] ## Boss darbeleri: uyarı süresi dolunca iner.
var boss_moves := 0
var power := 1.0 ## Bölge gücü: can, hasar, tecrübe çarpanı.

var _cells := {}

func count() -> int: return pos.size()

func spawn(id: String, at: Vector3, _minutes: float, pack_id := -1, rank := 0) -> bool:
	if count() >= limit:
		return false
	pos.append(at)
	kind.append(id)
	hp.append(float(defs[id]["can"]) * float(RANKS[rank]["can"]) * power * (1.0 if defs[id].has("evre_esikleri") else toughness))
	home.append(at)
	pack.append(pack_id)
	awake.append(1 if pack_id < 0 else 0)
	champion.append(rank)
	phase.append(0)
	timer.append(rng.randf_range(0.3, 1.5))
	aim.append(Vector3.ZERO)
	look.append({})
	traits.append(Traits.pick(self, id, rank))
	title.append(Traits.name_for(self, id) if rank == 2 else "")
	fx.append({})
	mind.append({"tam": hp[-1]})
	falling.append(0.0)
	flash.append(0.0)
	return true

## Bölgeye öbek öbek canavar yerleştirir (packs.gd).
func populate(cfg: Dictionary, types: Array, player_pos: Vector3) -> void: Packs.populate(self, cfg, types, player_pos)

## Öbeğin tamamını uyandırır; ses komşu öbeğe de gider (mind.gd).
func wake(pack_id: int) -> void: Mind.wake(self, pack_id)

func _think(i: int, delta: float, player_pos: Vector3) -> void:
	if Status.stopped(fx[i]):
		return
	var distance := pos[i].distance_to(player_pos)
	if awake[i] == 0:
		Mind.sleep(self, i, delta, distance)
	elif distance > LEASH and pack[i] >= 0 and Mind.forgets(self, i):
		awake[i] = 0
		phase[i] = 0
		mind[i].erase("klip")
	elif fx[i].has("korku"):
		walk(i, delta, pos[i] * 2.0 - player_pos, 1.1)
	else:
		if champion[i]:
			Traits.act(self, i, delta, player_pos)
		Brain.act(self, i, delta, player_pos)

## Yürütür, düşürür; oyuncuya değenlerin en yüksek hasarını döndürür.
func tick(delta: float, player_pos: Vector3, _minutes: float) -> float:
	_rebuild_cells()
	Mind.survey(self, delta, player_pos)
	var hit := 0.0
	var i := count() - 1
	while i >= 0:
		flash[i] = maxf(flash[i] - delta, 0.0)
		if falling[i] > 0.0:
			falling[i] -= delta
			pos[i].y -= delta * 9.0
			if falling[i] <= 0.0:
				_remove(i, true)
		elif fx[i].is_empty() or Harm.tick(self, i, delta):
			_think(i, delta, player_pos)
			if not ground.is_walkable(pos[i]) and not defs[kind[i]].has("dusmez"):
				falling[i] = FALL_TIME
			elif pos[i].distance_to(player_pos) <= TOUCH + girth(i):
				hit = Harm.touch(self, i, hit)
		i -= 1
	hit = Brain.move_shots(self, delta, player_pos, hit)
	hit = Harm.heavier(self, hit, BossBrain.move_slams(self, delta, player_pos), {})
	return Mind.move_omens(self, delta, player_pos, hit)

func damage_of(i: int) -> float: return float(defs[kind[i]]["hasar"]) * float(RANKS[champion[i]]["hasar"]) * power * (1.25 if mind[i].has("cosku") else 1.0)

## Gövdenin sıradan canavardan fazlası (boss).
func girth(i: int) -> float: return maxf(float(defs[kind[i]].get("yaricap", RADIUS)) - RADIUS, 0.0)

func walk(i: int, delta: float, goal: Vector3, pace: float) -> void:
	var to := goal - pos[i]
	to.y = 0.0
	var move := Vector3.ZERO
	if to.length() > RADIUS * 1.5:
		var way := to.normalized() if pack[i] < 0 else Mind.around(self, i, to.normalized())
		pace *= Status.pace(fx[i]) * (1.3 if mind[i].has("cosku") else 1.0) * (1.5 if traits[i].has("hizli") else 1.0)
		move = way * float(defs[kind[i]]["hiz"]) * pace * delta
	move += _push(i) * delta * 3.0
	var careful: bool = pack[i] >= 0 and not defs[kind[i]].has("ucar") ## Öbek kendi ayağıyla boşluğa girmez; karo altından düşerse düşer.
	for axis: Vector3 in [Vector3(move.x, 0, 0), Vector3(0, 0, move.z)]:
		if ground.is_walkable(pos[i] + axis) if careful else not ground.is_blocked(pos[i] + axis):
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

func _cell(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CELL), floori(p.z / CELL))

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
		if falling[i] <= 0.0 and not mind[i].has("gizli") and pos[i].distance_to(from) <= range_m:
			found.append(pos[i])
	found.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_squared_to(from) < b.distance_squared_to(from))
	return found.slice(0, n)

## Yatayda `radius` içindeki ilk düşman; yoksa -1.
func first_within(at: Vector3, radius: float) -> int:
	for i in count():
		if falling[i] <= 0.0 and Vector2(pos[i].x - at.x, pos[i].z - at.z).length() <= radius + girth(i) and not mind[i].has("gizli"):
			return i
	return -1

## `type`: fiziksel, isik, ates, buz, zehir.
func hit(i: int, amount: float, type := "fiziksel") -> void:
	amount = Harm.dealt(self, i, amount, type)
	hp[i] -= amount
	flash[i] = 0.1
	if pack[i] >= 0:
		wake(pack[i])
	struck.emit(pos[i], amount)
	if hp[i] <= 0.0:
		_remove(i, false)

## Yarıçap içindeki her canavara vurur.
func damage_area(at: Vector3, radius: float, amount: float, type := "fiziksel") -> void:
	damage_points([at] as Array[Vector3], radius, amount, type)

## Noktalardan herhangi birine yakın olan her canavar bir kez hasar alır.
func damage_points(points: Array[Vector3], radius: float, amount: float, type := "fiziksel") -> void:
	var i := count() - 1
	while i >= 0:
		if falling[i] <= 0.0:
			for p in points:
				if Vector2(pos[i].x - p.x, pos[i].z - p.z).length() <= radius + girth(i):
					hit(i, amount, type)
					break
		i -= 1

## Son elemanı boşalan yere taşır; dolaşan kod sondan başa gitmeli.
func _remove(i: int, fell: bool) -> void:
	var at := pos[i]
	var data: Dictionary = defs[kind[i]].merged({"look": look[i], "etkiler": fx[i].keys(), "boy": mind[i].get("boy", 1.0)})
	data["tecrube"] *= RANKS[champion[i]]["tecrube"] * power
	if champion[i]:
		data["sampiyon"] = true
		data["benzersiz"] = champion[i] == 2
	var heirs := Traits.dying(self, i, fell)
	var last := count() - 1
	for field: String in FIELDS:
		var values: Variant = get(field)
		values[i] = values[last]
		values.resize(last)
		set(field, values)
	Traits.split(self, heirs)
	removed.emit(Vector3(at.x, 0.0, at.z), data, fell)

## Bölge değişince her şey silinir.
func clear() -> void:
	for field: String in FIELDS:
		var values: Variant = get(field)
		values.clear()
		set(field, values)
	for list: Variant in [shots, slams, omens, packs]:
		list.clear()
	boss_moves = 0

## Boss'un sırası; yoksa -1.
func boss_index() -> int: return kind.find("BOS_001")
