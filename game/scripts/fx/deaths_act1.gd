extends RefCounted
## Birinci perdenin yeni canavarlarının ölümü (deaths.gd çağırır): Geri Dönen, Yasçı, Mektup Güveleri. `s`: olay sahnesi (stage.gd).

const Sprites := preload("res://game/scripts/fx/sprites.gd")

static func returned(s: Node3D, at: Vector3, size: float) -> void:
	var out: Sprites = s.sprites
	out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 5, 2.8, 3.4, 0.22, Color.WHITE, 0.0, 13.0)
	out.burst(Sprites.BONE, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 2, 2.6, 3.4, 0.24, Color.WHITE, 0.0, 12.0)
	# Teslim edemediği mektup elinden düşer, yerde kalır.
	out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 0.9 * size, 0), Vector3(s.rng.randf_range(-0.8, 0.8), 2.0, s.rng.randf_range(-0.8, 0.8)), 2.6, 0.34, 0.34, Color.WHITE, 0.0, 4.0, 0.8)
	s.later(0.35, func() -> void:
		s.puff(at, 3, 0.9, 0.4)
		out.mark(Sprites.CRACK, at, 1.3 * size, 7.0, Color(0.0, 0.0, 0.0, 0.55), s.rng.randf() * TAU))

## Mumları tek tek söner; son dumanla birlikte örtüsünün içinden kendi sesi çıkar gider.
static func mourner(s: Node3D, at: Vector3, size: float) -> void:
	var out: Sprites = s.sprites
	for n in 3:
		s.later(0.12 + n * 0.16, func() -> void:
			var spot := at + Vector3(s.rng.randf_range(-0.4, 0.4), 1.1 * size, s.rng.randf_range(-0.4, 0.4))
			out.fly(Sprites.GLOW, Sprites.FACE, spot, Vector3.ZERO, 0.22, 0.7, 0.2, Color(1.0, 0.75, 0.35, 0.8), 1.0)
			out.fly(Sprites.MIST, Sprites.FACE, spot, Vector3(0, 0.8, 0), 1.3, 0.2, 0.6, Color(0.6, 0.58, 0.7, 0.35), 0.0, 0.0, 0.7))
	out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 4, 2.0, 2.6, 0.34, Color(0.5, 0.46, 0.62), 0.0, 4.0, Vector3.ZERO, 2.0)
	out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 0.9, 0), Vector3(0, 1.6, 0), 2.0, 0.8 * size, 1.7 * size, Color(0.62, 0.55, 1.0, 0.8), 1.0, 0.0, 1.0, 0.3)

static func moths(s: Node3D, at: Vector3) -> void:
	s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 5, 2.2, 2.2, 0.2, Color(1.0, 0.94, 0.8), 0.0, 2.4, Vector3.ZERO, 2.2)
	s.sprites.burst(Sprites.PETAL, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 5, 2.6, 1.6, 0.14, Color(0.72, 0.62, 0.5), 0.0, 1.6, Vector3.ZERO, 2.2)
