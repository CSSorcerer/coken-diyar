extends RefCounted
## Tavuk'un savrulan küçük eşyaları: kabuk, telek, sıralı yumurtalar, atılan yumurta. `h`: view_hen.gd (`bits` listesi orada).

const Fx := preload("res://game/scripts/skills/view_fx.gd")

var h: RefCounted
var _time := 0.0

## Savrulan kabuk düşer ve kalır, telek süzülür ya da saplanır, yumurtalar sırayla çatlar.
func draw(delta: float) -> void:
	_time += delta
	for n in range(h.bits.size() - 1, -1, -1):
		if n >= h.bits.size(): # Çatlayan yumurtanın kabukları sınırı aşınca eskiler silinmiş olabilir.
			continue
		var b: Dictionary = h.bits[n]
		b["left"] -= delta
		b["yas"] += delta
		if b["left"] <= 0.0:
			h.bits.remove_at(n)
			if b["tur"] == "yumurta":
				h.shells(b["at"], 2, 2.4, 0.7)
				h.fx.sprite(Fx.FLASH, b["at"] + Vector3(0, 0.3, 0), 1.6, 0.25, h.DOWNY)
				h.fx.ground(Fx.YOLK, b["at"], 1.1, 1.8, h.DAWN)
				if n % 3 == 0:
					h.feathers(b["at"] + Vector3(0, 0.3, 0), 2, 2.0, Vector3.ZERO, 0.2)
			continue
		match b["tur"]:
			"kabuk":
				if b["at"].y > 0.06 or b["vel"].y > 0.0:
					b["vel"].y -= 12.0 * delta
					b["at"] += b["vel"] * delta
					if b["at"].y <= 0.06 and h.main.room.is_walkable(b["at"]):
						b["at"].y = 0.06
						b["vel"] = b["vel"] * 0.35 * Vector3(1, -1, 1)
						b["spin"] *= 0.4
						if b["vel"].y < 0.7:
							b["vel"] = Vector3.ZERO
							b["spin"] = 0.0
					elif b["at"].y < -8.0:
						b["left"] = 0.0
				b["aci"] = float(b.get("aci", 0.0)) + b["spin"] * delta
				h.brood.put("kabuk", Transform3D(Basis(b["axis"], b["aci"]).scaled(Vector3.ONE * b["size"] * clampf(b["left"] * 2.0, 0.01, 1.0)), b["at"]))
			"telek":
				b["at"] += b["vel"] * delta
				b["at"].y = maxf(b["at"].y, 0.04)
				var tilt := Basis(Vector3.RIGHT, -1.15) if b.has("dik") else Basis(Vector3.BACK, 0.5 * sin(b["yas"] * 4.0) * float(b["at"].y > 0.1))
				h.brood.put("tuy", Transform3D((Basis(Vector3.UP, b["yaw"]) * tilt).scaled(Vector3.ONE * clampf(b["left"] * 2.0, 0.01, 1.0)), b["at"]))
			"yumurta":
				var up: float = clampf(b["yas"] / 0.15, 0.1, 1.0)
				h.brood.put("yumurta", Transform3D((Basis(Vector3.UP, b["yaw"]) * Basis(Vector3.BACK, 0.2 * sin(b["yas"] * 45.0))).scaled(Vector3.ONE * up * 1.2), b["at"]))
			"atilan":
				var t: float = clampf(b["yas"] / 0.18, 0.0, 1.0)
				var spot: Vector3 = (b["from"] as Vector3).lerp(b["at"], t) + Vector3(0, sin(t * PI) * 1.2, 0)
				h.brood.put("yumurta", Transform3D(Basis(Vector3.RIGHT, _time * 14.0), spot))
				h.fx.now(Fx.GLOW, h.fx.facing(spot, 0.9), h.DAWN, 0.3)
