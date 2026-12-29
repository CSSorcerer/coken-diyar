extends RefCounted
## Kulenin saatten çıkanlarının ölümü (deaths_act4.gd çağırır): yayı boşalan tazı, ibresi titreyen düellocu, askısından kayan üniforma.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const BRASS := Color(1.0, 0.78, 0.42)
const CLOTH := Color(0.52, 0.54, 0.62)

## Tıkırdak: yayı boşalır, kendi çevresinde döner, dişlilerini savurur; son tık bir an gecikir.
static func hound(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 1.3
	for n in 7:
		s.later(n * 0.11, func() -> void:
			var a: float = n * 1.9
			out.burst(Sprites.COIN if n % 2 else Sprites.COIN_EDGE, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 1, 0.4, 5.0, 0.18, BRASS, 0.12, 12.0, Vector3(cos(a), 0.2, sin(a)) * 3.4)
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.4, 0), 2, 3.8, 0.35, 0.26, Color(BRASS, 1.0), 1.0, 12.0, Vector3(cos(a), 0, sin(a)))
			out.mark(Sprites.RING, at, 1.0 + n * 0.12, 0.3, Color(BRASS, 0.5), a, 1.0, 1.3))
	s.later(0.3, func() -> void:
		own.shed(d, "anahtar", at, 2.2, 3.2)
		own.shed(d, "kulak", at, 1.8, 2.6, true))
	s.later(0.9, func() -> void:
		out.mark(Sprites.MIST, at, 1.7, 18.0, Color(0.03, 0.022, 0.02, 0.8), s.rng.randf() * TAU) # Yağ.
		s.puff(at, 3, 1.0, 0.4))
	s.later(1.6, func() -> void: # Künyesi parlar: iyi köpek.
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0.1, 0.25, 0.3), Vector3.ZERO, 0.5, 0.15, 0.6, Color(1.0, 0.92, 0.7, 0.9), 1.0)
		s.say("son_tik"))

## Saniye Kolu: ibre yere saplanır ve titrer; kadranında altmışıncı çentik yanar. Dakika bir kez ilerler gibi olur.
static func duelist(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 1.6
	own.shed(d, "sarkac", at, 1.8, 2.0)
	s.later(0.55, func() -> void:
		out.burst(Sprites.SPARK, Sprites.STREAK, at, 10, 5.4, 0.5, 0.34, Color(1.0, 0.95, 0.85), 1.0, 13.0)
		out.mark(Sprites.CRACK, at, 1.8, 14.0, Color(0, 0, 0, 0.7), s.rng.randf() * TAU)
		s.puff(at, 3, 1.0, 0.45)
		s.shaken.emit(0.14))
	for n in 6: # Titreyen çelik: gittikçe sönen halkalar.
		s.later(0.6 + n * 0.16, func() -> void: out.mark(Sprites.RIPPLE, at, 0.5, 0.45, Color(BRASS, 0.7 - n * 0.1), 0.0, 1.0, 3.4 - n * 0.35))
	for n in 12: # Kadran yere düşer: on iki çentik sırayla yanar, sonuncusu en parlak.
		s.later(0.7 + n * 0.07, func() -> void:
			var a := -PI * 0.5 + TAU * (n + 1) / 12.0
			out.mark(Sprites.SPARK, at + Vector3(cos(a), 0, sin(a)) * 1.3, 0.55 if n == 11 else 0.3, 1.9 - n * 0.07, Color(BRASS, 1.0), a, 1.0))
	s.later(1.55, s.say.bind("altmis"))

## İmzasız: askısından kayar; içi boş üniforma kendi üstüne çöker, düğmeleri yuvarlanır. İmzalanmamış kâğıdı en son iner.
static func uniform(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.3
	own.shed(d, "kasket", at, 0.8, 2.0)
	own.shed(d, "canta", at, 1.2, 1.4)
	s.later(0.3, func() -> void:
		out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 3, 1.6, 3.6, 0.32, CLOTH, 0.0, 5.0, Vector3.ZERO, 1.4)
		out.burst(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 0.7, 0), 5, 2.6, 5.0, 0.12, BRASS, 0.2, 11.0)
		s.puff(at, 3, 0.9, 0.35))
	s.later(0.6, func() -> void: out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.4, 0), Vector3(0.3, 0.4, 0.2), 3.4, 0.3, 0.3, Color(1, 1, 1), 0.1, 1.2, 1.8, 2.0))
