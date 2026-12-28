extends RefCounted
## Şövalye'nin darbeleri: yere inen alan, çarpma, açılan zırhın patlaması, sönme. `h`: view_frost.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted

func start(id: String, at: Vector3, radius: float) -> void:
	match id:
		"SKL_144":
			for k in 11:
				var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 11.0 + randf() * 0.2)
				h.larder.spike(at + way * radius * randf_range(0.8, 0.98), randf_range(0.55, 0.95), 0.025 * k, 5.4, way * 0.3)
			h.fx.ground(Fx.RING, at, radius * 2.2, 0.5, h.COLD)
			h.rime(at, radius * 2.1, 9.0)
		"SKL_147": # Derin Kış: kapak ardına kadar açılır; kış zaten oradaydı.
			h.fx.ground(Fx.RING, at, radius * 2.4, 0.9, h.SNOW)
			h.fx.sprite(Fx.FLASH, at + Vector3(0, 1.4, 0), radius * 1.3, 0.5, h.COLD, 0.7)
			for k in 16:
				var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 16.0 + randf() * 0.15)
				h.larder.spike(at + way * radius * (0.92 if k % 2 == 0 else 0.6), randf_range(0.8, 1.6), 0.04 * k, 5.0, way * 0.35)
			h.rime(at, radius * 2.2, 12.0)
			h.stage.flash(at + Vector3(0, 2.2, 0), h.COLD, 4.5, 1.4, radius * 2.4)
			h.stage.gust(at, radius * 2.6, 1.7, 1.2)
			h.main.camera.shake(0.4)
		"SKL_164":
			h.larder.shards(at + Vector3(0, 0.2, 0), 5, 3.0, 0.5)
			h.fx.ground(Fx.RING, at, radius * 2.1, 0.45, h.ROT)
			h.fx.ground(Fx.YOLK, at, radius * 1.5, 4.8, Color(0.45, 0.62, 0.16))
			h.out().burst(Sprites.DROP, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), 8, 3.6, 1.4, 0.18, Color(0.7, 0.35, 0.8), 0.0, 9.0)
			h.say("SKL_164_patla", at)
			h.main.camera.shake(0.14)

func impact(id: String, at: Vector3) -> void:
	match id:
		"SKL_143":
			h.larder.shards(at, 2, 2.6, 0.5)
			h.fx.sprite(Fx.GLOW, at, 1.2, 0.2, h.COLD)
			h.rime(Vector3(at.x, 0, at.z), 1.1, 3.5)
		"SKL_161": # Konserve: tok ses, soyulan etiket.
			h.fx.sprite(Fx.FLASH, at, 1.5, 0.18, h.ENAMEL)
			h.glints(at, 5, 3.6, h.WARM)
			h.out().burst(Sprites.LETTER, Sprites.TUMBLE, at, 1, 2.0, 3.0, 0.2, Color(1.0, 0.7, 0.6), 0.0, 3.0)
			h.main.camera.shake(0.07)
		"SKL_150":
			h.slam(at, 1.1)
			h.larder.add({"tur": "kapi", "yaw": h.main.player.rotation.y - 2.2, "donus": 1.9, "sure": 0.16, "size": 1.35, "left": 0.3})
		"SKL_156":
			h.fx.sprite(Fx.FLASH, at, 1.6, 0.2, h.ENAMEL)
			h.larder.shards(at, 2, 2.4, 0.4)

## Sıkı Kapalı açılınca: içeride birikmiş soğuk bir anda çıkar.
func burst(at: Vector3, radius: float) -> void:
	h.rig().next_clip = "open"
	h.rig().cast()
	h.fx.ground(Fx.RING, at, radius * 2.4, 0.5, h.SNOW)
	h.fx.ground(Fx.ICE, at, radius * 2.2, 1.8, h.COLD)
	h.fx.sprite(Fx.FLASH, at + Vector3(0, 1.0, 0), radius * 1.5, 0.35, h.COLD)
	for k in 12:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 12.0)
		h.larder.spike(at + way * radius * randf_range(0.55, 0.95), randf_range(0.7, 1.2), 0.02 * k, 1.1, way * 0.45)
	h.fog(at, 8, radius * 0.7)
	h.stage.flash(at + Vector3(0, 1.4, 0), h.COLD, 4.0, 0.6, radius * 2.6)
	h.stage.gust(at, radius * 2.6, 1.5)
	h.main.camera.shake(0.32)

func end(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_143":
			if data["neden"] == "bit":
				h.larder.shards(Vector3(at.x, 0.2, at.z), 1, 1.4, 0.45)
		"SKL_161":
			h.larder.shards(Vector3(at.x, 0.3, at.z), 1, 1.8, 0.8, "konserve") # Yerde yuvarlanır kalır.
		"SKL_144", "SKL_147":
			h.fog(at, 5, h.book.reach(id) * 0.7)
			h.out().mark(Sprites.RIPPLE, at, h.book.reach(id) * 0.9, 4.0, Color(0.6, 0.8, 1.0, 0.4), 0.0, 0.0, 1.5)
		"SKL_150":
			h.slam(at + Vector3(h.main.player.facing.x, 0, h.main.player.facing.y) * 0.6, 1.0)
			h.larder.add({"tur": "kapi", "yaw": h.main.player.rotation.y - 2.6, "donus": 2.2, "sure": 0.15, "size": 1.35, "left": 0.3})
		"SKL_166":
			h.warmth(at, 8)
			h.out().fly(Sprites.WISP, Sprites.FACE, at + Vector3(0, 0.5, 0), Vector3(0, 0.6, 0), 1.6, 0.5, 1.2, Color(0.8, 0.78, 0.74, 0.5), 0.0, 0.0, 0.4)
		"SKL_157":
			h.fx.ground(Fx.RING, at, 4.0, 0.6, h.WARM)

func nova(id: String, at: Vector3, data: Dictionary) -> void:
	var wide: float = data["yari"] * 2.0
	var way: Vector3 = data["yon"]
	match id:
		"SKL_140": # Ayaz Savuruş: geniş soğuk yay, ucunda donan yer.
			h.arc(at, way, data["yari"], data["koni"], h.COLD, 0.34, 1.9)
			h.arc(at, way, data["yari"] * 0.72, data["koni"], h.SNOW, 0.24, 0.9)
			for k in 5:
				var spot: Vector3 = at + way.rotated(Vector3.UP, data["koni"] * (k - 2) / 2.4) * data["yari"] * 0.85
				h.larder.spike(spot, randf_range(0.45, 0.8), 0.05 * k, 0.7, way * 0.35)
				h.rime(spot, 1.5, 4.0)
			h.glints(at + way + Vector3(0, 0.8, 0), 8, 5.0)
			h.fog(at + way * 1.4, 3, 0.9, way * 2.0)
			h.main.camera.shake(0.12)
		"SKL_146": # Tuzla Buz: tek tok vuruş; soğuk olan her şey ses verir.
			for k in 2:
				h.fx.ground(Fx.TOLL, at, wide * (1.0 + 0.25 * k), 0.5 + 0.2 * k, h.SNOW, 0.7)
			h.fx.ground(Fx.ICE, at, wide * 1.1, 1.2, h.COLD)
			h.out().mark(Sprites.CRACK, at, wide * 0.8, 9.0, Color(0.5, 0.75, 1.0, 0.8), randf() * TAU, 0.4)
			h.larder.shards(at + Vector3(0, 0.3, 0), 9, 5.0, 0.8)
			h.stage.flash(at + Vector3(0, 1.2, 0), h.COLD, 3.0, 0.4, wide)
			h.stage.gust(at, wide * 1.2, 1.3)
			h.main.camera.shake(0.3)
		"SKL_153": # Tangırtı: raflar sallanır, konserveler zıplar, ses halka halka gider.
			for k in 4:
				h.stage.later(0.09 * k, func() -> void: h.fx.ground(Fx.TOLL, at, wide * (0.7 + 0.15 * k), 0.55, h.ENAMEL, 0.6))
			h.larder.shards(at + Vector3(0, 1.2, 0), 3, 2.4, 0.7, "konserve")
			h.fx.sprite(Fx.PLATE, at + Vector3(0, 1.0, 0), 3.0, 0.5, h.ENAMEL)
			h.v._dust(at, 7, 1.6)
			h.main.camera.shake(0.28)
		"SKL_154": # Ardına Kadar: kapı menteşesinden çıkar gibi tam bir daire çizer.
			var yaw := atan2(-way.z, way.x)
			for k in 3:
				h.larder.add({"tur": "kapi", "yaw": yaw - 0.35 * k, "donus": TAU, "sure": 0.34, "size": data["yari"] * 1.05 * (1.0 - 0.06 * k), "left": 0.42 - 0.03 * k})
			h.fx.ground(Fx.RING, at, wide * 1.25, 0.4, h.ENAMEL)
			h.fx.ground(Fx.RING, at, wide * 0.8, 0.5, h.COLD)
			for k in 10:
				var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 10.0)
				h.out().fly(Sprites.TRAIL, Sprites.STREAK, at + side + Vector3(0, 0.7, 0), side * 6.5 + Vector3(0, 1.4, 0), 0.38, 1.3, 0.7, Color(h.SNOW, 0.8), 1.0, 0.0, 2.4)
			h.v._dust(at, 9, data["yari"] * 0.6)
			h.stage.flash(at + Vector3(0, 1.4, 0), h.WARM, 2.6, 0.4, wide)
			h.stage.gust(at, wide * 1.4, 1.6)
			h.main.camera.shake(0.26)
