extends RefCounted
## Dönerek hareket eden süsler: önce titrer, sonra ağırlığıyla hızlanarak devrilir; ya da çarpmayla sallanıp durulur.

const NUDGE := 1.5 ## Devrilmeyi başlatan itiş.

var layers: Node3D
var list: Array[Dictionary] = []

## `pivot` çevresinde `way` yönüne `goal` radyana kadar devirir. `wait` boyunca titrer.
func tip(item: Dictionary, pivot: Vector3, way: Vector3, goal: float, wait: float, done: Callable, heavy := 9.0) -> void:
	stop(item)
	list.append({"item": item, "base": item["yer"], "pivot": pivot, "axis": Vector3.UP.cross(way).normalized(), "goal": goal,
		"wait": wait, "angle": 0.0, "speed": 0.0, "heavy": heavy, "done": done, "t": 0.0})

## Devrilmenin süresi (titreme hariç): uyarı şeridi tam çarpmada biter.
static func time(goal: float, heavy := 9.0) -> float:
	var angle := 0.0
	var speed := 0.0
	var t := 0.0
	while angle < goal and t < 5.0:
		speed += (heavy * sin(angle) + NUDGE) / 60.0
		angle += speed / 60.0
		t += 1.0 / 60.0
	return t

## Darbe alan süs sallanır ve biraz eğik kalır (`lean`): hasarı görünür.
func sway(item: Dictionary, pivot: Vector3, way: Vector3, amount: float, time: float, lean := 0.0) -> void:
	if list.any(func(m: Dictionary) -> bool: return is_same(m["item"], item)):
		return
	list.append({"item": item, "base": item["yer"], "pivot": pivot, "axis": Vector3.UP.cross(way).normalized(), "sway": amount, "time": time, "lean": lean, "t": 0.0})

func stop(item: Dictionary) -> void:
	for n in range(list.size() - 1, -1, -1):
		if is_same(list[n]["item"], item):
			layers.move(item, list[n]["base"])
			list.remove_at(n)

func _turn(m: Dictionary, angle: float) -> void:
	var base: Transform3D = m["base"]
	var turn := Basis(m["axis"], angle)
	layers.move(m["item"], Transform3D(turn * base.basis, m["pivot"] + turn * (base.origin - m["pivot"])))

func tick(delta: float) -> void:
	var ended: Array[Dictionary] = []
	for m in list:
		m["t"] += delta
		var t: float = m["t"]
		if m.has("sway"):
			var rest: float = clampf(1.0 - t / m["time"], 0.0, 1.0)
			_turn(m, sin(t * 13.0) * m["sway"] * rest * rest + m["lean"] * (1.0 - rest))
			if rest <= 0.0:
				ended.append(m)
			continue
		if t < m["wait"]:
			_turn(m, sin(t * 61.0) * 0.012 * (0.4 + t / m["wait"]))
			continue
		m["speed"] += (m["heavy"] * sin(m["angle"]) + NUDGE) * delta
		m["angle"] = minf(m["angle"] + m["speed"] * delta, m["goal"])
		_turn(m, m["angle"])
		if m["angle"] >= m["goal"]:
			ended.append(m)
	for m in ended:
		for n in list.size():
			if is_same(list[n], m):
				list.remove_at(n)
				break
		if m.has("done"):
			(m["done"] as Callable).call()
