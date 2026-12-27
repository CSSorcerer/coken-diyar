extends RefCounted
## Silahlar kendiliğinden ateş eder. Davranış silah verisindeki `tur` ile seçilir.

const Stats := preload("res://game/scripts/player/stats.gd")
const HIT_RADIUS := 0.65
const HEIGHT := 0.8

var stats := Stats.new()
var swarm: RefCounted
var defs := {} ## Silah kimliği -> veri.
var levels := {} ## Silah kimliği -> seviye.
var shots: Array[Dictionary] = []
var _cooldowns := {}

func give(id: String) -> void:
	levels[id] = mini(int(levels.get(id, 0)) + 1, max_level(id))

func max_level(id: String) -> int:
	return (defs[id]["seviyeler"] as Array).size() + 1

## Seviye satırları sırayla temel veriye uygulanır.
func weapon(id: String) -> Dictionary:
	var out: Dictionary = (defs[id] as Dictionary).duplicate()
	for i in int(levels.get(id, 1)) - 1:
		out.merge(defs[id]["seviyeler"][i], true)
	return out

func tick(delta: float, from: Vector3) -> void:
	for id: String in levels:
		var w := weapon(id)
		_cooldowns[id] = maxf(float(_cooldowns.get(id, 0.0)) - delta, 0.0)
		if _cooldowns[id] > 0.0 or w.get("tur", "") != "mermi":
			continue
		if _shoot(w, from):
			_cooldowns[id] = stats.value("bekleme", w["bekleme"])
	_move_shots(delta)

## En yakın hedeflere birer mermi; hedef azsa hepsi en yakınlara döner.
func _shoot(w: Dictionary, from: Vector3) -> bool:
	var targets: Array[Vector3] = swarm.nearest(from, stats.value("alan", w["menzil"]), int(w["adet"]))
	if targets.is_empty():
		return false
	for n in int(w["adet"]):
		var to := targets[n % targets.size()] - from
		to.y = 0.0
		# Aynı hedefe gidenler hafif yelpaze olur.
		var dir := to.normalized().rotated(Vector3.UP, 0.15 * (n / targets.size()))
		shots.append({
			"pos": from + Vector3(0, HEIGHT, 0),
			"vel": dir * float(w["mermi_hizi"]),
			"damage": stats.value("hasar", w["hasar"]),
			"left": stats.value("alan", w["menzil"]) * 1.3 / float(w["mermi_hizi"]),
		})
	return true

func _move_shots(delta: float) -> void:
	var i := shots.size() - 1
	while i >= 0:
		var s := shots[i]
		s["pos"] += s["vel"] * delta
		s["left"] -= delta
		var target: int = swarm.first_within(s["pos"], HIT_RADIUS)
		if target >= 0:
			swarm.hit(target, s["damage"])
		if target >= 0 or s["left"] <= 0.0:
			shots.remove_at(i)
		i -= 1
