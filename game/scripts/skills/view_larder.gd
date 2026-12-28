extends Node3D
## MDL_117: Buzdolabı Şövalyesi'nin eşyaları (buz küpü, kıymık, sarkıt, konserve, kavanoz, tabak, kapağı, kupa, sofra, kapı).
## Her parça tek MultiMesh: ekranda yokken çizim harcamaz. `bits`: savrulan, süzülen, sallanan kısa ömürlüler.

const Models := preload("res://game/scripts/map/models.gd")
const PARTS := {"buz_kupu": 24, "kiymik": 48, "sarkit": 40, "konserve": 8, "kavanoz": 3, "tabak": 3, "kapak_t": 3, "kupa": 2, "sofra": 2, "kapi": 6}
const GROW := {"buz_kupu": 1.0, "konserve": 1.35, "kavanoz": 1.4}
const MOST := 70

var bits: Array[Dictionary] = []
var _sets := {}
var _used := {}

func _ready() -> void:
	for part: String in PARTS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = Models.mesh("MDL_117:" + part)
		mm.instance_count = PARTS[part]
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		add_child(node)
		_sets[part] = mm

func begin() -> void:
	for part: String in PARTS:
		_used[part] = 0

func put(part: String, where: Transform3D, tint := Color.WHITE) -> void:
	var n: int = _used[part]
	if n >= int(PARTS[part]):
		return
	_used[part] = n + 1
	(_sets[part] as MultiMesh).set_instance_transform(n, where.scaled_local(Vector3.ONE * float(GROW.get(part, 1.0))))
	(_sets[part] as MultiMesh).set_instance_color(n, tint)

func flush() -> void:
	for part: String in PARTS:
		(_sets[part] as MultiMesh).visible_instance_count = _used[part]

func add(bit: Dictionary) -> void:
	bit["yas"] = 0.0
	bits.append(bit)
	while bits.size() > MOST:
		bits.pop_front()

## Kırılan buz ya da eşya: sıçrar, yere değince kalır, sonra erir.
func shards(at: Vector3, count: int, power: float, size := 1.0, part := "kiymik") -> void:
	for k in count:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + randf() * 0.8) / count)
		add({"tur": "savrulan", "parca": part, "at": at, "vel": way * power * randf_range(0.5, 1.0) + Vector3(0, power * randf_range(0.6, 1.1), 0), "left": randf_range(1.6, 3.2), "spin": randf_range(5.0, 13.0), "axis": Vector3(randf() - 0.5, 0.4, randf() - 0.5).normalized(), "size": size * randf_range(0.55, 1.1), "aci": randf() * TAU})

## Yerden biten buz: `wait` sonra çıkar, `life` kadar durur, geri çekilir.
func spike(at: Vector3, size: float, wait := 0.0, life := 1.2, lean := Vector3.ZERO) -> void:
	add({"tur": "sarkit", "at": Vector3(at.x, 0, at.z), "size": size, "bekle": wait, "left": wait + life, "sure": life, "yaw": randf() * TAU, "lean": lean})

func draw(delta: float, ground: Object, hero: Vector3) -> void:
	for n in range(bits.size() - 1, -1, -1):
		var b := bits[n]
		b["left"] -= delta
		b["yas"] += delta
		if b["left"] <= 0.0:
			bits.remove_at(n)
			continue
		match b["tur"]:
			"savrulan":
				_fly(b, delta, ground)
			"sarkit":
				var t: float = b["yas"] - b["bekle"]
				if t > 0.0:
					var up: float = minf(1.0 - pow(1.0 - minf(t / 0.12, 1.0), 3.0) + 0.12 * exp(-t * 9.0) * sin(t * 40.0), clampf(b["left"] / 0.35, 0.02, 1.2))
					var turn := Basis(Vector3.UP, b["yaw"])
					if (b["lean"] as Vector3).length() > 0.01:
						turn = Basis(Vector3.UP.cross(b["lean"]).normalized(), (b["lean"] as Vector3).length()) * turn
					put("sarkit", Transform3D(turn.scaled_local(Vector3(b["size"], b["size"] * up, b["size"])), b["at"]))
			"kapi": # Kapının hayali: menteşesi kahramanda; `sure` içinde `yon`dan `tur_aci` kadar döner.
				var t: float = clampf(b["yas"] / b["sure"], 0.0, 1.0)
				var ease_: float = 1.0 - pow(1.0 - t, 2.2)
				var fade: float = clampf(b["left"] * 6.0, 0.05, 1.0)
				put("kapi", Transform3D(Basis(Vector3.UP, b["yaw"] + b["donus"] * ease_).scaled_local(Vector3(b["size"], minf(b["size"], 1.3) * fade, 1.2)), hero + Vector3(0, 0.1, 0)), Color(0.85, 0.95, 1.1))
			"sunulan": # Kahramanın önünde yükselen tabak ya da kupa; kapağı varsa açılır.
				var t: float = b["yas"]
				var up: float = 1.0 + 0.55 * (1.0 - pow(1.0 - minf(t / 0.35, 1.0), 2.0)) + 0.03 * sin(t * 5.0)
				var size: float = b["size"] * minf(t / 0.16, 1.0) * clampf(b["left"] / 0.2, 0.02, 1.0)
				var at: Vector3 = hero + b["yer"] + Vector3(0, up, 0)
				var tilt := Basis(Vector3.RIGHT, 0.45)
				put(b["parca"], Transform3D((tilt * Basis(Vector3.UP, t * 0.8)).scaled_local(Vector3.ONE * size), at))
				if b.has("kapak"):
					var lift: float = clampf((t - 0.3) / 0.35, 0.0, 1.0)
					put("kapak_t", Transform3D((tilt * Basis(Vector3.BACK, 0.7 * lift)).scaled_local(Vector3.ONE * size), at + tilt * Vector3(0.35 * lift, 0.02 + 0.75 * lift, 0)))
			"atilan": # Kavanoz: elden kavisle gider.
				var t: float = clampf(b["yas"] / b["sure"], 0.0, 1.0)
				put(b["parca"], Transform3D(Basis(Vector3.RIGHT, b["yas"] * 15.0), (b["from"] as Vector3).lerp(b["at"], t) + Vector3(0, sin(t * PI) * 1.3, 0)))

func _fly(b: Dictionary, delta: float, ground: Object) -> void:
	var at: Vector3 = b["at"]
	if at.y > 0.05 or b["vel"].y > 0.0:
		b["vel"].y -= 13.0 * delta
		at += b["vel"] * delta
		if at.y <= 0.05 and ground.is_walkable(at):
			at.y = 0.05
			b["vel"] = b["vel"] * 0.4 * Vector3(1, -1, 1)
			b["spin"] *= 0.45
			if b["vel"].y < 0.8:
				b["vel"] = Vector3.ZERO
				b["spin"] = 0.0
		elif at.y < -8.0:
			b["left"] = 0.0
		b["at"] = at
	b["aci"] += b["spin"] * delta
	put(b["parca"], Transform3D(Basis(b["axis"], b["aci"]).scaled(Vector3.ONE * b["size"] * clampf(b["left"] * 1.6, 0.01, 1.0)), at))
