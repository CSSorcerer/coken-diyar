extends RefCounted
## Yaşayan yetenek parçalarının her kare çizimi (engine_live.gd'nin görüntüsü). `v`: view_cast.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const LIGHT := Color(1.0, 0.72, 0.3)
const CHALK := Color(0.72, 0.86, 1.0)

static func draw(v: Node3D, e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	match e["tur"]:
		"mermi":
			var speed: Vector3 = e["vel"]
			if v.book.skills[e["id"]].get("etiket", "") == "koli":
				v.things.put("iade", Transform3D(Basis(Vector3(speed.z, 0, -speed.x).normalized(), e["left"] * -13.0), at))
			else:
				v.fx.now(Fx.SLASH, v.fx.between(at - speed.normalized() * 1.1, at + speed.normalized() * 0.2, 0.5), LIGHT)
				v.fx.now(Fx.GLOW, v.fx.facing(at, 0.8), LIGHT)
		"dusen":
			v.things.put("koli", Transform3D(Basis(Vector3(0.6, 0.3, 0.7).normalized(), e["y"] * 0.9 + at.x), at + Vector3(0, e["y"] + 0.2, 0)))
		"mayin":
			var hurry: float = e["yas"] / v.book.engine.n(e["id"], "sayac")
			var swell := 1.0 + 0.09 * hurry * sin(e["yas"] * (12.0 + 26.0 * hurry))
			v.things.put("kirilgan", Transform3D(Basis(Vector3.UP, at.x).scaled(Vector3.ONE * swell), at))
			v.fx.now(Fx.GLOW, v.fx.facing(at + Vector3(-0.1, 0.55, 0), 0.5 + 0.9 * hurry * absf(sin(v._time * 21.0))), Color(1.0, 0.6, 0.2))
			if randf() < 0.25:
				v._embers(at + Vector3(-0.1, 0.55, 0), 1, 1.1)
		"kapan":
			var drop: float = clampf(e["yas"] / 0.25, 0.0, 1.0)
			var shake: float = 0.16 * maxf(e["sonraki"], 0.0) * sin(v._time * 40.0) if e["yas"] > 0.5 else 0.0
			v.things.put("tabela", Transform3D(Basis(Vector3.UP, 0.25 * sin(at.x)) * Basis(Vector3.RIGHT, shake), at + Vector3(0, (1.0 - drop) * 2.0, 0)))
		"taret":
			var rise: float = clampf(e["yas"] / 0.3, 0.0, 1.0)
			v.things.put("nobet", Transform3D(Basis(Vector3.BACK, 0.03 * sin(v._time * 1.7 + at.x)).scaled(Vector3(1, 0.3 + 0.7 * rise, 1)), at))
			v.fx.now(Fx.GLOW, v.fx.facing(at + Vector3(0, 1.1, 0), 1.5 + 0.12 * sin(v._time * 9.0 + at.z)), LIGHT)
		"cagir":
			v.things.bird(at, e["vel"] if (e["vel"] as Vector3).length() > 0.1 else Vector3.FORWARD, v._time * (26.0 if not e.get("dalis", false) else 6.0) + e["sira"])
		"kanal":
			var hand: Vector3 = v.main.player.position + Vector3(0, 1.15, 0) + e["yon"] * 0.5
			var far: Vector3 = v.main.player.position + e["yon"] * maxf(e["uzun"], 1.0) + Vector3(0, 0.75, 0)
			v.fx.now(Fx.BEAM, v.fx.between(hand, far, v.book.engine.n(e["id"], "genislik") * 2.6), LIGHT)
			v.fx.now(Fx.GLOW, v.fx.facing(hand, 1.5), LIGHT)
			v.fx.now(Fx.GLOW, v.fx.facing(far, 1.8), LIGHT)
		"guclen":
			_boost(v, e)

## Güçlenme sürerken: iade paketleri kahramanın çevresinde döner; Paydos Saati'nde ayağının altı yel gibi.
static func _boost(v: Node3D, e: Dictionary) -> void:
	var hero: Vector3 = v.main.player.position
	for k in int(e["kalkan"]):
		var a: float = v._time * 1.6 + TAU * k / e["kalkan"]
		v.things.put("iade", Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, 0.3 * sin(v._time * 2.0 + k)), hero + Vector3(cos(a) * 0.95, 0.85 + 0.1 * sin(v._time * 3.0 + k), sin(a) * 0.95)))
	if e["hizlanma"] > 0.0 and v.main.player.steer.length() + Input.get_vector("move_left", "move_right", "move_up", "move_down").length() > 0.1:
		var way: Vector3 = Vector3(v.main.player.facing.x, 0, v.main.player.facing.y)
		for side: float in [-0.35, 0.35]:
			var from: Vector3 = hero - way * 1.7 + way.rotated(Vector3.UP, PI / 2.0) * side
			v.fx.now(Fx.SLASH, v.fx.between(from + Vector3(0, 0.45, 0), from + way * 1.5 + Vector3(0, 0.5, 0), 0.3), CHALK, 0.25 + 0.2 * sin(v._time * 14.0 + side * 9.0), 0.8, side)
