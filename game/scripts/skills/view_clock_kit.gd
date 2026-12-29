extends "res://game/scripts/skills/view_brood.gd"
## MDL_116: Saatçi'nin kurdukları: serçe (iskeletli), muhafız, kapan, büyük maşa, ibre, dişli, köstekli saat, ana yay. Poz ve MultiMesh düzeni view_brood.gd'nindir.
## `bits`: sıçrayan dişli ve havada açılan saat. Dişli rastgele süs değildir: kırılan ya da sökülen her makineden dökülür, sahibi geçince rafına döner.

const UNITS_ := {"serce": 6}
const THINGS := {"kule_ayak": 4, "kule_bas": 4, "anahtar": 4, "kapan_taban": 6, "kapan_kapak": 6, "yay": 6, "cark": 1, "kol": 1, "masa": 1, "ibre": 14, "disli": 48, "saat": 3, "akrep": 3, "yelkovan": 3, "zemberek": 3}
const MOST := 40
const HOME := 1.6 ## Bu yakınlıktaki dişli sahibine uçar.

var bits: Array[Dictionary] = []

func _ready() -> void:
	build("MDL_116", UNITS_, THINGS, {"serce": 0.5})

func cogs(at: Vector3, count: int, power: float, way := Vector3.ZERO, size := 0.7) -> void:
	for k in count:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + randf() * 0.8) / count)
		bits.append({"tur": "disli", "yas": 0.0, "at": at + side * 0.1, "vel": (side + way * 1.4) * power * randf_range(0.4, 0.9) + Vector3(0, power * randf_range(0.8, 1.3), 0), "left": randf_range(1.8, 3.2), "spin": randf_range(6.0, 16.0), "axis": Vector3(randf() - 0.5, 0.3, randf() - 0.5).normalized(), "size": size * randf_range(0.5, 1.2), "aci": randf() * TAU})
	while bits.size() > MOST:
		bits.pop_front()

## Havada açılan köstekli saat. `from` -> `to`: yelkovanın tur sayısı; `on_hero`: kahramanla gider.
func watch(at: Vector3, size: float, life: float, from: float, to: float, on_hero := false) -> void:
	bits.append({"tur": "saat", "yas": 0.0, "at": at, "left": life, "sure": life, "size": size, "bas": from, "son": to, "us": on_hero})

func draw(delta: float, ground: Object, hero: Vector3, face: Basis) -> void:
	for n in range(bits.size() - 1, -1, -1):
		var b := bits[n]
		b["left"] -= delta
		b["yas"] += delta
		if b["left"] <= 0.0:
			bits.remove_at(n)
		elif b["tur"] == "disli":
			_fly(b, delta, ground, hero)
		else:
			var k: float = b["yas"] / b["sure"]
			var up: float = (1.0 - pow(1.0 - minf(b["yas"] / 0.18, 1.0), 3.0)) * clampf(b["left"] / 0.2, 0.02, 1.0)
			dial((hero if b["us"] else Vector3.ZERO) + b["at"] + Vector3(0, 0.05 * sin(b["yas"] * 5.0), 0), b["size"] * up, face, lerpf(b["bas"], b["son"], k * k * (3.0 - 2.0 * k)))

## Kadranı kameraya bakan saat; ibreler saniye saniye sıçrar. Modelde kadran +Y, on ikisi -Z'dir.
func dial(at: Vector3, size: float, face: Basis, turns: float) -> void:
	var stand := (face * Basis(Vector3.RIGHT, PI / 2.0)).scaled_local(Vector3.ONE * size)
	put("saat", Transform3D(stand, at), Color(1.5, 1.4, 1.2))
	var stepped := floorf(turns * 60.0) / 60.0
	put("yelkovan", Transform3D(stand * Basis(Vector3.UP, -TAU * stepped), at))
	put("akrep", Transform3D(stand * Basis(Vector3.UP, -TAU * stepped / 12.0), at))

func _fly(b: Dictionary, delta: float, ground: Object, hero: Vector3) -> void:
	var at: Vector3 = b["at"]
	if b["yas"] > 0.7 and at.distance_to(hero + Vector3(0, 0.6, 0)) < HOME + (2.0 if b.has("don") else 0.0): # Rafına döner.
		b["don"] = true
		at = at.lerp(hero + Vector3(0, 1.1, 0), minf(delta * 9.0, 1.0))
		b["at"] = at
		b["left"] = minf(b["left"], 0.35)
	elif at.y > 0.05 or b["vel"].y > 0.0:
		b["vel"].y -= 15.0 * delta
		at += b["vel"] * delta
		if at.y <= 0.05 and ground.is_walkable(at):
			at.y = 0.05
			b["vel"] = b["vel"] * 0.42 * Vector3(1, -1, 1)
			if b["vel"].y < 0.7:
				b["vel"] = Vector3.ZERO
				b["spin"] = 0.0
				b["axis"] = Vector3.UP
		elif at.y < -8.0:
			b["left"] = 0.0
		b["at"] = at
	b["aci"] += b["spin"] * delta
	put("disli", Transform3D(Basis(b["axis"], b["aci"]).scaled(Vector3.ONE * b["size"] * clampf(b["left"] * 2.5, 0.01, 1.0)), at))
