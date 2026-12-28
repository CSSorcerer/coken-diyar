extends "res://game/scripts/skills/view_brood.gd"
## MDL_115: Nine'nin ruhları (alayın fenercisi, gömdüğü komşular) ve eşyaları. Poz ve MultiMesh düzeni view_brood.gd'nindir.
## `bits`: sıçrayan kesek, uzanan el, açan papatya, uzatılan çay. Yerde kalan her şey bir anlam taşır: papatya yatanın üstünde açar.

const GHOSTS := {"fenerci": 4, "komsu_a": 5, "komsu_b": 5, "komsu_c": 5}
const THINGS := {"eller": 16, "mum": 6, "tas": 3, "set": 6, "kesek": 40, "kanat": 28, "cay": 2, "cicek": 24}
const FACES := ["komsu_a", "komsu_b", "komsu_c"] ## "kalabalik" sırayla bunlardır.
const MOST := 80

var bits: Array[Dictionary] = []

func _ready() -> void:
	build("MDL_115", GHOSTS, THINGS, {"fenerci": 0.55, "komsu_a": 0.55, "komsu_b": 0.55, "komsu_c": 0.55})

func add(bit: Dictionary) -> void:
	bit["yas"] = 0.0
	bits.append(bit)
	while bits.size() > MOST:
		bits.pop_front()

## Kürekten ya da yarılan yerden sıçrayan kesekler.
func clods(at: Vector3, count: int, power: float, way := Vector3.ZERO, size := 1.0) -> void:
	for k in count:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + randf() * 0.8) / count)
		add({"tur": "kesek", "at": at + side * 0.15, "vel": (side + way * 1.4) * power * randf_range(0.4, 0.9) + Vector3(0, power * randf_range(0.8, 1.3), 0), "left": randf_range(1.4, 2.8), "spin": randf_range(4.0, 12.0), "axis": Vector3(randf() - 0.5, 0.3, randf() - 0.5).normalized(), "size": size * randf_range(0.5, 1.25), "aci": randf() * TAU})

func hand(at: Vector3, yaw: float, wait := 0.0, life := 1.2, size := 1.0) -> void:
	add({"tur": "el", "at": Vector3(at.x, 0, at.z), "yaw": yaw, "bekle": wait, "left": wait + life, "size": size})

func flower(at: Vector3, wait := 0.0, life := 9.0) -> void:
	add({"tur": "cicek", "at": Vector3(at.x, 0, at.z), "yaw": randf() * TAU, "bekle": wait, "left": wait + life, "size": randf_range(0.8, 1.25)})

func draw(delta: float, ground: Object, hero: Vector3) -> void:
	for n in range(bits.size() - 1, -1, -1):
		var b := bits[n]
		b["left"] -= delta
		b["yas"] += delta
		if b["left"] <= 0.0:
			bits.remove_at(n)
			continue
		var t: float = b["yas"] - float(b.get("bekle", 0.0))
		var out: float = clampf(b["left"] / 0.35, 0.01, 1.0)
		match b["tur"]:
			"kesek":
				_fly(b, delta, ground)
			"el": # Uzanır, yoklar, kavrar; sonra geri çekilir.
				if t > 0.0:
					var up: float = minf(1.0 - pow(1.0 - minf(t / 0.22, 1.0), 3.0), out)
					var sway := Basis.from_euler(Vector3(0.35 * sin(t * 5.0 + b["yaw"]) + 0.25, b["yaw"], 0.18 * sin(t * 7.0)))
					put("eller", Transform3D(sway.scaled_local(Vector3.ONE * b["size"]), b["at"] - Vector3(0, 0.62 * (1.0 - up) * b["size"], 0)))
			"cicek":
				if t > 0.0:
					var grow: float = minf(1.0 - pow(1.0 - minf(t / 0.6, 1.0), 3.0), out)
					put("cicek", Transform3D((Basis(Vector3.BACK, 0.08 * sin(b["yas"] * 1.7 + b["yaw"])) * Basis(Vector3.UP, b["yaw"])).scaled_local(Vector3.ONE * b["size"] * grow), b["at"]))
			"cay": # Bardağı ağır ağır kaldırır, içer, indirir.
				var lift: float = 1.0 - pow(1.0 - minf(t / 0.4, 1.0), 2.0)
				var size: float = b["size"] * minf(t / 0.15, 1.0) * clampf(b["left"] / 0.2, 0.02, 1.0)
				put("cay", Transform3D((Basis(Vector3.RIGHT, 0.4) * Basis(Vector3.UP, t * 0.7)).scaled_local(Vector3.ONE * size), hero + b["yer"] + Vector3(0, 0.8 + 0.75 * lift + 0.03 * sin(t * 5.0), 0)))

func _fly(b: Dictionary, delta: float, ground: Object) -> void:
	var at: Vector3 = b["at"]
	if at.y > 0.06 or b["vel"].y > 0.0:
		b["vel"].y -= 14.0 * delta
		at += b["vel"] * delta
		if at.y <= 0.06 and ground.is_walkable(at):
			at.y = 0.06
			b["vel"] = b["vel"] * 0.3 * Vector3(1, -1, 1)
			b["spin"] *= 0.4
			if b["vel"].y < 0.8:
				b["vel"] = Vector3.ZERO
				b["spin"] = 0.0
		elif at.y < -8.0:
			b["left"] = 0.0
		b["at"] = at
	b["aci"] += b["spin"] * delta
	put("kesek", Transform3D(Basis(b["axis"], b["aci"]).scaled(Vector3.ONE * b["size"] * clampf(b["left"] * 1.6, 0.01, 1.0)), at))
