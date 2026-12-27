extends Node3D
## Toz, duman ve korlar: tek MultiMesh, sınırlı sayı. Dolunca en eskisi yerini verir.

const Air := preload("res://game/scripts/map/air.gd")

var cap := 40
var tone := Color("8a90a8") ## Bölgenin toz rengi.
var rng := RandomNumberGenerator.new()
var list: Array[Dictionary] = []
var _mm: MultiMesh

func setup(most: int, dust: Color) -> void:
	cap = most
	tone = dust
	list.clear()
	if _mm == null:
		var quad := QuadMesh.new()
		quad.material = Air.shader("puf")
		_mm = MultiMesh.new()
		_mm.transform_format = MultiMesh.TRANSFORM_3D
		_mm.use_colors = true
		_mm.use_custom_data = true
		_mm.mesh = quad
		var node := MultiMeshInstance3D.new()
		node.multimesh = _mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		node.sorting_offset = 4.0
		add_child(node)
	_mm.instance_count = cap
	_mm.visible_instance_count = 0

func _add(at: Vector3, speed: Vector3, life: float, from: float, to: float, alpha: float, color: Color, ember := 0.0, pull := 0.0) -> void:
	if list.size() >= cap:
		list.pop_front()
	list.append({"at": at, "vel": speed, "t": 0.0, "life": life, "from": from, "to": to, "alpha": alpha, "color": color, "ember": ember, "pull": pull, "seed": rng.randf()})

## Yayılan toz bulutu. `way` verilirse o yöne sürüklenir.
func dust(at: Vector3, count: int, wide: float, way := Vector3.ZERO, alpha := 0.5) -> void:
	for n in count:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + rng.randf()) / count)
		var speed := out * wide * rng.randf_range(0.5, 1.1) + way * wide + Vector3(0, rng.randf_range(0.2, 0.9), 0)
		_add(at + out * 0.25 + Vector3(0, 0.25, 0), speed, rng.randf_range(1.0, 2.1), wide * 0.6, wide * rng.randf_range(1.4, 2.0), alpha * rng.randf_range(0.7, 1.0), tone.lightened(rng.randf_range(0.0, 0.18)))

## Yukarıdan sızan ince toz.
func trickle(at: Vector3) -> void:
	_add(at, Vector3(rng.randf_range(-0.15, 0.15), -3.4, 0), 1.1, 0.35, 1.0, 0.42, tone)

## Sönen mumun, devrilen fenerin dumanı.
func smoke(at: Vector3, alpha := 0.4) -> void:
	_add(at, Vector3(rng.randf_range(-0.1, 0.25), rng.randf_range(0.6, 0.95), 0), rng.randf_range(1.3, 2.0), 0.14, 0.75, alpha, tone.lerp(Color("5a5560"), 0.6))

## Kor ve kıvılcım: kısa, sıcak, yere düşer.
func embers(at: Vector3, count: int, power: float) -> void:
	for n in count:
		var out := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU) * power * rng.randf_range(0.2, 1.0)
		_add(at, out + Vector3(0, power * rng.randf_range(0.5, 1.2), 0), rng.randf_range(0.5, 1.3), 0.15, 0.05, 1.0, Color(1.0, rng.randf_range(0.35, 0.65), 0.12), 1.0, 7.0)

func tick(delta: float) -> void:
	var n := 0
	for k in range(list.size() - 1, -1, -1):
		var p := list[k]
		p["t"] += delta
		if p["t"] >= p["life"]:
			list.remove_at(k)
	for p in list:
		var t: float = p["t"] / p["life"]
		var v: Vector3 = p["vel"]
		if p["ember"] > 0.0:
			v.y -= p["pull"] * delta
			if p["at"].y < 0.08 and v.y < 0.0:
				v = Vector3(v.x * 0.5, v.y * -0.4, v.z * 0.5)
		else:
			v *= maxf(1.0 - 2.2 * delta, 0.0)
		p["vel"] = v
		p["at"] += v * delta
		var wide := lerpf(p["from"], p["to"], sqrt(t))
		var alpha: float = p["alpha"] * (1.0 - t * t if p["ember"] > 0.0 else smoothstep(0.0, 0.06, t) * (1.0 - t) * (1.0 - t * 0.4))
		_mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * wide), p["at"]))
		_mm.set_instance_color(n, p["color"])
		_mm.set_instance_custom_data(n, Color(alpha, p["seed"], p["ember"], t))
		n += 1
	if _mm:
		_mm.visible_instance_count = n
