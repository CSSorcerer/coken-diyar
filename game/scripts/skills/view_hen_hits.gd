extends RefCounted
## Tavuk'un darbeleri: yumurtadan çıkış, gidiş, patlama, çarpma, sönme. `h`: view_hen.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted

func hatch(at: Vector3, unit: String) -> void:
	if unit == "civciv":
		h.shells(at, 2, 1.6, 0.55)
		h.fx.sprite(Fx.GLOW, at + Vector3(0, 0.3, 0), 1.5, 0.35, h.DOWNY)
		h.out().burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 0.25, 0), 2, 1.4, 2.0, 0.13, h.DOWNY, 0.0, 1.5)
		return
	# Old Redcomb: ışık sütunundan iner; ilk ötüşünde yer titrer.
	h.out().fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.2, 2.6, 7.0, Color(h.DAWN, 0.9), 1.0)
	h.fx.sprite(Fx.DAWN, at + Vector3(0, 2.2, -0.8), 8.0, 1.6, h.DAWN)
	h.fx.ground(Fx.PECK, at, 3.4, 2.4, h.DAWN)
	h.fx.ground(Fx.RING, at, 5.0, 0.6, h.GOLD)
	h.tongues(at, 14, 5.0, 0.7)
	h.feathers(at + Vector3(0, 1.6, 0), 12, 3.6, Vector3.ZERO, 0.42)
	h.v._dust(at, 8, 1.6)
	h.stage.flash(at + Vector3(0, 2.0, 0), h.DAWN, 3.2, 0.9, 8.0)
	h.main.camera.shake(0.35)

func leave(at: Vector3, unit: String) -> void:
	var high := 0.3 if unit == "civciv" else 1.4
	for k in 3 if unit == "civciv" else 12:
		h.out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.4, 0.4), high * randf_range(0.4, 1.6), randf_range(-0.4, 0.4)), Vector3(0, randf_range(0.8, 2.0), 0), 1.4, 0.24, 0.06, Color(h.GOLD, 1.0), 1.0, -0.2, 0.4, 3.0)
	h.feathers(at + Vector3(0, high, 0), 1 if unit == "civciv" else 9, 1.4, Vector3.ZERO, 0.16 if unit == "civciv" else 0.4)

func burst(id: String, at: Vector3, radius: float) -> void:
	h.shells(at, 4 if id == "SKL_111" else 6, 3.4)
	h.fx.ground(Fx.RING, at, radius * 2.3, 0.4, h.GOLD)
	h.fx.sprite(Fx.FLASH, at + Vector3(0, 0.6, 0), radius * 1.5, 0.3, h.DOWNY)
	h.fx.ground(Fx.YOLK, at, radius * 1.3, 3.2, h.DAWN) # Sarısı bir süre yerde kalır.
	h.feathers(at + Vector3(0, 0.4, 0), 5, 2.8)
	if id == "SKL_113":
		h.out().burst(Sprites.CLOD, Sprites.TUMBLE, at, 12, 5.0, 6.0, 0.24, Color.WHITE, 0.0, 11.0)
		h.out().mark(Sprites.CRACK, at, radius * 1.4, 9.0, Color(0, 0, 0, 0.75), randf() * TAU)
		h.stage.flash(at + Vector3(0, 0.6, 0), h.GOLD, 4.0, 0.35, 6.0)
	h.v._dust(at, 4, radius * 0.5)
	h.main.camera.shake(0.2 if id == "SKL_113" else 0.13)

func impact(id: String, at: Vector3) -> void:
	h.fx.sprite(Fx.GLOW, at, 1.4, 0.2, h.tone(id))
	if id == "SKL_100":
		h.fx.sprite(Fx.FLASH, at, 1.7, 0.26, h.DAWN)
		h.out().burst(Sprites.PETAL, Sprites.FACE, at, 5, 2.4, 0.8, 0.22, Color(h.GOLD, 1.0), 1.0, 1.0)
		h.scorch(Vector3(at.x, 0, at.z), 0.8)
	elif id == "SKL_120": # Tüy saplanır kalır.
		h.feathers(at, 2, 1.8, Vector3.ZERO, 0.22)
		h.bits.append({"tur": "telek", "at": Vector3(at.x + randf_range(-0.4, 0.4), 0.05, at.z + randf_range(-0.4, 0.4)), "vel": Vector3.ZERO, "left": 3.5, "yaw": randf() * TAU, "yas": 0.0, "dik": true})

func end(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_100":
			if data["neden"] == "bit":
				h.fx.sprite(Fx.GLOW, at, 1.0, 0.3, h.DAWN)
				h.out().burst(Sprites.SPARK, Sprites.FACE, at, 3, 1.2, 0.8, 0.16, Color(h.GOLD, 1.0), 1.0, 2.0)
		"SKL_101", "SKL_107":
			h.scorch(at, h.book.reach(id) * 1.3)
			if h.v.ruin and h.v.ruin.alive:
				h.v.ruin.puffs.smoke(at + Vector3(0, 0.3, 0), 0.6)
			if id == "SKL_107":
				h.tongues(at + Vector3(0, 2.0, 0), 10, 1.4, 0.9)
		"SKL_121":
			h.feathers(at + Vector3(0, 0.5, 0), 5, 2.0)
			h.v._dust(at, 5, 1.0)
		"SKL_114":
			h.feathers(at if at != Vector3.ZERO else h.main.player.position + Vector3(0, 1.0, 0), 6, 1.6)
