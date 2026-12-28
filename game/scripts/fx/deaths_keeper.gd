extends RefCounted
## Mezar Bekçisi'nin ağır, sahneli ölümü (yaklaşık 6 sn). `own`: deaths.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")

## Zaman -> olan şey. Diz çöker, gömdükleri tek tek çıkar, feneri düşer, küreği saplanır, toprağa döner.
static func run(own: RefCounted, delta: float) -> void:
	var s: Node3D = own.s
	var _boss: Dictionary = own._boss
	var before: float = _boss["t"]
	_boss["t"] += delta
	var t: float = _boss["t"]
	var at: Vector3 = _boss["at"]
	var d: Dictionary = _boss["d"]
	var out: Sprites = s.sprites
	var hit := func(moment: float) -> bool: return before < moment and t >= moment
	if hit.call(0.02):
		s.flash(at + Vector3(0, 2.0, 0), Color("ffd36b"), 5.0, 0.8, 9.0)
		out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 2, 0), 10, 6.0, 0.9, 0.5, Color(1, 0.85, 0.5, 1), 1.0, 8.0)
		s.gust(at, 7.0, 0.8, 1.2)
	for n in 9: # Her ruh bir mezardır: küreğiyle gömdüğü herkes çıkıp gider.
		if hit.call(0.7 + n * 0.42):
			var turn := n * 2.4
			var from := at + Vector3(cos(turn), 0.3, sin(turn)) * (0.5 + n * 0.16)
			out.fly(Sprites.SOUL, Sprites.FACE, from, Vector3(cos(turn) * 0.7, 2.3, sin(turn) * 0.5), 2.6, 0.55, 1.35, Color(0.62, 0.95, 1.0, 0.85), 1.0, 0.0, 0.5, 0.25, 0.0)
			out.mark(Sprites.RING, from, 0.5, 0.8, Color(0.6, 0.95, 1.0, 0.6), 0.0, 1.0, 3.0)
			s.flash(from + Vector3(0, 0.8, 0), Color(0.5, 0.85, 1.0), 2.0, 0.4, 4.5)
			s.say("ruh")
	if hit.call(1.6): # Feneri elinden düşer; bir süre daha yanar.
		own._cool(own.shed(d, "fener", at, 1.2, 1.4), 3.6)
		s.shaken.emit(0.25)
	if hit.call(2.7):
		own.shed(d, "kurek", at, 1.5, 4.0, true)
		s.puff(at, 8, 2.0, 0.5)
		s.shaken.emit(0.35)
	for n in 6:
		if hit.call(1.0 + n * 0.6): # Dökülen toprak.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 1.8 - n * 0.2, 0), 3, 2.2, 6.0, 0.3, Color.WHITE, 0.0, 11.0)
			out.burst(Sprites.BONE, Sprites.TUMBLE, at + Vector3(0, 1.4, 0), 1, 2.4, 8.0, 0.4, Color.WHITE, 0.0, 11.0)
	if hit.call(4.6): # Gövde toprağa döner: geriye kendi mezarı kalır.
		d["sakla"] = 0.0
		own.shed(d, "kafa", at, 0.8, 2.6)
		own.shed(d, "etek", at, 1.2, 1.8)
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.8, 0), Vector3.ZERO, 0.4, 1.5, 5.5, Color(0.7, 1.0, 0.9, 0.9), 1.0)
		out.mark(Sprites.PUFFRING, at, 2.0, 1.1, Color(s.dust_tone(), 0.7), 0.0, 0.0, 4.0)
		out.mark(Sprites.CRACK, at, 5.0, 12.0, Color(0, 0, 0, 0.8))
		out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.4, 0), 14, 4.6, 9.0, 0.36, Color.WHITE, 0.0, 12.0)
		out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.6, 0), 8, 1.6, 3.4, 0.2, Color(0.75, 0.95, 1.0, 0.8), 1.0, -0.5)
		s.flash(at + Vector3(0, 1.4, 0), Color(0.6, 1.0, 0.85), 6.0, 1.2, 10.0)
		s.gust(at, 11.0, 1.0, 1.4)
		if s.wreck.alive:
			s.wreck.puffs.dust(at, 9, 2.4, Vector3.ZERO, 0.6)
			for n in 5:
				s.wreck.trace("toz_yigini", at + Vector3(cos(n * 1.3), 0, sin(n * 1.3)) * (0.7 if n else 0.0), n * 2.0, 1.2, true)
		s.shaken.emit(0.6)
		s.say("olum_mezar")
	if t > 6.0:
		_boss.clear()
