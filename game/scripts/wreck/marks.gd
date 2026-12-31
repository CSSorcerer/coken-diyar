extends Node3D
## Yere vuran işaretler: düşen parçanın büyüyen gölgesi, devrilme şeridi, toz halkası, yanık izi. Tek çizim.

const Air := preload("res://game/scripts/map/air.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
enum { SHADOW, SCORCH, RING, STRIP }
const HEIGHT := 0.11 ## Karoların en yüksek köşesinin üstü.
const COOL := 7.0 ## Yanığın koru bu sürede söner.

var cap := 24
var room: Node3D
var rng := RandomNumberGenerator.new()
var list: Array[Dictionary] = []
var _mm: MultiMesh

func setup(tiles: Node3D, most: int) -> void:
	room = tiles
	cap = most
	list.clear()
	if _mm == null:
		var quad := PlaneMesh.new()
		quad.size = Vector2.ONE
		quad.material = Legible.ground(Air.shader("leke"))
		_mm = MultiMesh.new()
		_mm.transform_format = MultiMesh.TRANSFORM_3D
		_mm.use_colors = true
		_mm.use_custom_data = true
		_mm.mesh = quad
		var node := MultiMeshInstance3D.new()
		node.multimesh = _mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		add_child(node)
	_mm.instance_count = cap + 24
	_mm.visible_instance_count = 0

## `area`: en ve boy (m). `yaw`: şeridin yönü. `life` dolunca silinir; yanık kalıcıdır.
func add(type: int, at: Vector3, area: Vector2, life: float, yaw := 0.0, color := Color.WHITE) -> void:
	if type == SCORCH:
		var old := -1
		var scorches := 0
		for n in range(list.size() - 1, -1, -1):
			if list[n]["type"] == SCORCH:
				scorches += 1
				old = n
		if scorches >= cap:
			list.remove_at(old)
	elif list.size() >= _mm.instance_count:
		return
	list.append({"type": type, "at": Vector3(at.x, HEIGHT, at.z), "area": area, "life": life, "yaw": yaw, "t": 0.0, "seed": rng.randf(), "color": color})

func tick(delta: float) -> void:
	for k in range(list.size() - 1, -1, -1):
		var m := list[k]
		m["t"] += delta
		if m["type"] == SCORCH:
			# İz karosuyla birlikte gider.
			if not (room.is_walkable(m["at"]) or room.is_blocked(m["at"])):
				list.remove_at(k)
		elif m["t"] >= m["life"]:
			list.remove_at(k)
	for n in mini(list.size(), cap + 24):
		var m := list[n]
		var t: float = m["t"] / m["life"]
		_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, m["yaw"]) * Basis.from_scale(Vector3(m["area"].x, 1, m["area"].y)), m["at"]))
		_mm.set_instance_color(n, m["color"])
		_mm.set_instance_custom_data(n, Color(m["type"], minf(t, 1.0), m["seed"], 1.0))
	if _mm:
		_mm.visible_instance_count = mini(list.size(), _mm.instance_count)
