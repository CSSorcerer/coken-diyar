extends RefCounted
## Ustabaşı'nın hamleleri, titreyen ray, yürüyen vagon ve bozulan arena (GDD 17). `own`: act3_view.gd. Yalnız vagonlar düğümdür.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Models := preload("res://game/scripts/map/models.gd")
const ICE := Color(0.72, 0.92, 1.0)
const COAL := Color(0.16, 0.15, 0.19)
const OIL := Color(1.0, 0.66, 0.26)
const DANGER := Color(1.0, 0.42, 0.12)

var own: RefCounted: ## Zayıf bağ: o da bunu tutuyor (`works`), yoksa sahne değişince ikisi de bellekte kalır.
	get: return _own.get_ref() if _own else null
var _own: WeakRef
var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var _rails: Array[Dictionary] = [] ## Titreyen hatlar.
var _carts: Array[Dictionary] = [] ## {"vagon": sürünün sözlüğü, "dugum": Node3D, "iz": m}

func start(view: RefCounted) -> void:
	_own = weakref(view)
	s = view.s
	swarm = view.swarm

func enter() -> void:
	_rails.clear()
	for c in _carts:
		c["dugum"].queue_free()
	_carts.clear()

func did(what: String, at: Vector3, data: Dictionary) -> void:
	var out: Sprites = s.sprites
	match what:
		"hamle_alan", "hamle_koni":
			var tone := Color(0.4, 0.75, 1.0) if what == "hamle_koni" else DANGER # Nefesten önce kafesinin lambası maviye döner.
			s.flash(at + Vector3(0, 1.8, 0.6), tone, 4.0, float(data["sure"]), 7.0)
			out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.8, 0.9), Vector3.ZERO, float(data["sure"]), 0.8, 2.2, Color(tone, 0.9), 1.0)
		"hamle_vagon", "hamle_cagir": # Düdüğü yoktur: ağzından yalnız buhar çıkar.
			for n in 4:
				s.later(n * 0.16, func() -> void: out.fly(Sprites.MIST + n % 2, Sprites.FACE, at + Vector3(0.2, 3.1, 0.6), Vector3(0.6, 0.9, 0.9), 1.1, 0.3, 1.4, Color(0.92, 0.97, 1.0, 0.55), 0.2, 0.0, 1.0))
		"hamle_sarkit_yagmuru":
			s.shaken.emit(0.2)
			for n in 8:
				s.later(n * 0.11, own.drip.bind(s.hero() + Vector3(s.rng.randf_range(-4.5, 4.5), 0, s.rng.randf_range(-4.0, 3.0)), 0.5))
		"hamle_hamle": # Ayağını üç kez vurur.
			for n in 3:
				s.later(n * 0.25, func() -> void:
					out.mark(Sprites.CRACK, at, 1.4 + n * 0.5, 6.0, Color(0.85, 0.96, 1.0, 0.8), s.rng.randf() * TAU)
					out.mark(Sprites.PUFFRING, at, 1.0, 0.4, Color(ICE, 0.8), 0.0, 0.2, 2.4)
					s.shaken.emit(0.12 + n * 0.05))
		"omuz":
			s.gust(at, 6.0, 1.2)
			for n in 7:
				s.later(n * 0.09, func() -> void: own.shards(at + (data["yon"] as Vector3) * n * 1.2, 3, 3.0))
		"balyoz":
			own.shards(at, 14, 5.0)
			out.mark(Sprites.CRACK, at, float(data["yari"]) * 2.2, 12.0, Color(0.85, 0.96, 1.0, 0.95), s.rng.randf() * TAU, 0.2)
			out.mark(Sprites.CRACK, at, float(data["yari"]) * 1.4, 0.7, Color(DANGER, 0.9), s.rng.randf() * TAU, 1.0)
			out.burst(Sprites.DROP, Sprites.STREAK, at, 8, 5.0, 0.8, 0.24, Color(0.55, 0.8, 0.95), 0.3, 12.0)
			s.gust(at, 8.0, 1.0)
		"ray_titrer":
			_rails.append({"a": at, "yon": data["yon"], "uzun": data["uzun"], "left": data["sure"], "tam": data["sure"]})
		"vagon_cikar":
			_launch(data["vagon"])
		"vagon_durur":
			own.shards(at, 5, 3.0)
			s.puff(at, 4, 1.2, 0.5, COAL)
		"vagon_carpar":
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.7, 0), 9, 6.0, 0.5, 0.36, Color(1.0, 0.75, 0.35), 1.0, 13.0)
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 6, 4.0, 1.8, 0.2, COAL, 0.0, 12.0)
			s.shaken.emit(0.25)
		"arena":
			_arena(at, data)

func _arena(at: Vector3, data: Dictionary) -> void:
	var dark: bool = data["tur"] == "karanlik"
	s.gust(at, 16.0, 1.4, 1.6)
	s.shaken.emit(0.5)
	if dark: # Lambasını avucuyla kapatır: ışık parmaklarının arasından süzülür, sonra gölün lambaları peş peşe kararır.
		s.sprites.fly(Sprites.RAYS, Sprites.FACE, at + Vector3(0, 1.8, 0.8), Vector3.ZERO, 1.2, 4.0, 0.6, Color(OIL, 0.8), 1.0)
		return
	for n in 18: # Gölün altından gelen su ve kırık buz: çatlak ortadan kenara koşar.
		var a := n * 2.4
		s.later(0.1 + n * 0.07, func() -> void:
			var spot := at + Vector3(cos(a), 0, sin(a)) * (2.0 + n * 0.45)
			s.sprites.mark(Sprites.CRACK, spot, 2.6, 10.0, Color(0.85, 0.96, 1.0, 0.9), a)
			s.sprites.burst(Sprites.DROP, Sprites.STREAK, spot, 3, 5.0, 0.8, 0.22, Color(0.55, 0.8, 0.95), 0.3, 11.0))

func tick(delta: float) -> void:
	for n in range(_rails.size() - 1, -1, -1):
		var r := _rails[n]
		r["left"] -= delta
		if r["left"] <= 0.0:
			_rails.remove_at(n)
			continue
		if s.rng.randf() < 0.5: # Titreyen ray çakıl zıplatır; yaklaştıkça sıklaşır.
			var spot: Vector3 = r["a"] + (r["yon"] as Vector3) * s.rng.randf() * float(r["uzun"])
			if s.seen(spot, 13.0):
				s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, spot, 1, 1.6, 0.5, 0.1, Color(0.7, 0.75, 0.8), 0.0, 12.0)
	_drive()
	var boss: int = swarm.boss_index()
	if boss >= 0 and swarm.kind[boss] == "BOS_003" and swarm.phase[boss] > 1 and s.rng.randf() < 0.35 and swarm.Act3.exposed(swarm, boss):
		var lamp: Dictionary = swarm.world.light_near(swarm.pos[boss], 6.0)
		if not lamp.is_empty(): # Yaktığın lamba onu tutar: ışık kafesine akar, orada daha çok acır.
			s.sprites.fly(Sprites.PETAL, Sprites.FACE, lamp["yer"], (swarm.pos[boss] + Vector3(0, 1.8, 0) - lamp["yer"]) * 1.4, 0.7, 0.22, 0.12, Color(OIL, 1.0), 1.0)

# --- Vagon ---

func _launch(cart: Dictionary) -> void:
	var move: Dictionary = cart["veri"]
	var node: Node3D = Models.build(move["model"], [move["parca"]]) if ResourceLoader.exists("res://assets/models/%s.glb" % move["model"]) else Node3D.new()
	for piece: Node3D in node.get_children():
		piece.transform = Transform3D.IDENTITY
	var way: Vector3 = cart["yon"]
	node.rotation.y = atan2(-way.z, way.x)
	node.position = cart["a"]
	s.add_child(node)
	_carts.append({"vagon": cart, "dugum": node, "iz": 0.0})

func _drive() -> void:
	for n in range(_carts.size() - 1, -1, -1):
		var c := _carts[n]
		var cart: Dictionary = c["vagon"]
		var node: Node3D = c["dugum"]
		if cart.has("bitti"):
			node.queue_free()
			_carts.remove_at(n)
			continue
		var at: Vector3 = swarm.Act3.Carts.at(cart)
		node.position = at + Vector3(0, 0.03 * absf(sin(float(cart["yol"]) * 3.1)), 0)
		node.rotation.x = 0.03 * sin(float(cart["yol"]) * 2.3)
		if float(cart["yol"]) - float(c["iz"]) > 0.9: # Kömür dökülür, teker kıvılcım atar.
			c["iz"] = cart["yol"]
			var out: Sprites = s.sprites
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.15, 0), 3, 3.4, 0.45, 0.3, Color(1.0, 0.75, 0.35), 1.0, 11.0, -(cart["yon"] as Vector3))
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 1, 1.8, 2.4, 0.15, COAL, 0.0, 12.0)
			out.mark(Sprites.MIST, at, 0.9, 7.0, Color(0.02, 0.02, 0.03, 0.6), s.rng.randf() * TAU)
			if s.seen(at, 9.0):
				s.shaken.emit(0.05)
