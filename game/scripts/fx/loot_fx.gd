extends RefCounted
## Ganimetin görüntüsü (GDD 15): kavisle düşer, seker, türüne göre ses çıkarır, nadirliği kadar ışır; alınınca çantaya akar.
## Ne düştüğü ve kimin aldığı ground_loot.gd'dedir. Parça türü başına tek çizim.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const ARC := 0.42
const HOPS := [[0.0, 0.42, 1.0], [0.42, 0.24, 0.2], [0.66, 0.14, 0.06]] ## [başlangıç, süre, yükseklik]
const REST := 0.8
const SIZE := 1.4 ## Telefonda seçilsin.
const COINS := [3, 5, 8]
const VOICE := {"altin": "altin", "iksir": "iksir", "tomar": "kagit", "donus": "kagit", "esya": "esya"}
const BAG := Vector3(0, 1.05, 0)

var s: Node3D
var loot: Node3D
var _layers := {} ## Parça -> MultiMesh.
var _used := {}
var _root := Node3D.new()
var _bagging: Array[Dictionary] = [] ## Çantaya akanlar.

func start() -> void:
	loot = s.main.ground_loot
	s.add_child(_root)
	for part: String in ["altin", "iksir", "iksir_mana", "tomar", "tomar_donus", "cikin"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = Models.lit("MDL_035:" + part)
		mm.instance_count = 32
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		_root.add_child(node)
		node.name = part
		_layers[part] = mm
	loot.taken.connect(_taken)

func enter() -> void:
	_bagging.clear()

func tick(delta: float) -> void:
	_root.visible = s.field()
	if not s.field():
		return
	for part: String in _layers:
		_used[part] = 0
	for drop: Dictionary in loot.drops:
		_show(drop, delta)
	for n in range(_bagging.size() - 1, -1, -1):
		_fill(n, delta)
	for part: String in _layers:
		_layers[part].visible_instance_count = _used[part]
		(_root.get_node(part) as Node3D).visible = _used[part] > 0

func _put(part: String, at: Transform3D) -> void:
	var mm: MultiMesh = _layers[part]
	var n: int = _used[part]
	if n >= 256:
		return
	if n >= mm.instance_count:
		mm.instance_count = n + 32 # Sayı değişince eskiler silinir; bir sonraki karede hepsi yazılır.
	_used[part] = n + 1
	mm.set_instance_transform(n, at)
	mm.set_instance_color(n, Color.WHITE)

func _show(drop: Dictionary, delta: float) -> void:
	var node: Node3D = drop["node"]
	var at: Vector3 = node.position
	var before: float = drop["yas"]
	drop["yas"] = before + delta
	var t: float = drop["yas"]
	if not s.seen(at, 18.0):
		return
	var from: Vector3 = drop["cikis"]
	var turn: float = drop["yon"]
	var spot := at
	if t < REST:
		spot = from.lerp(at, minf(t / ARC, 1.0))
		for hop: Array in HOPS:
			if t >= hop[0] and t < hop[0] + hop[1]:
				var u: float = (t - hop[0]) / hop[1]
				spot.y += sin(u * PI) * hop[2] * 1.3 + (1.0 - u) * (0.5 if hop[0] == 0.0 else 0.0)
	var spin := maxf(REST - t, 0.0) / REST
	var pose := Basis(Vector3.UP, turn + spin * 5.0) * Basis(Vector3.RIGHT, spin * spin * 9.0)
	_put(drop["parca"], Transform3D(pose.scaled(Vector3.ONE * SIZE), spot))
	if before < ARC and t >= ARC:
		_touch_down(drop, at)
	if t < ARC:
		s.sprites.now(Sprites.GLOW, Sprites.FACE, spot, 0.9, 0.9, Color(drop["renk"], 0.4), 1.0)
		return
	_shine(drop, at, t)

func _touch_down(drop: Dictionary, at: Vector3) -> void:
	var kind: String = drop["veri"]["tur"]
	var out: Sprites = s.sprites
	s.puff(at, 2, 0.6, 0.35)
	s.say(VOICE[kind] + "_duser")
	if drop.get("etiket"):
		drop["etiket"].visible = true
	if kind == "altin":
		out.burst(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 0.15, 0), COINS[Settings.quality()], 2.4, 1.1, 0.24, Color.WHITE, 0.0, 12.0)
	if drop["sinif"] >= 3: # Set ve benzersiz: ışık yerden fışkırır.
		out.mark(Sprites.RING, at, 0.5, 0.7, Color(drop["renk"], 1.0), 0.0, 1.0, 6.0)
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.4, 0), Vector3.ZERO, 0.4, 0.8, 3.4, Color(drop["renk"], 0.9), 1.0)
		s.flash(at + Vector3(0, 1.0, 0), drop["renk"], 4.0, 0.9, 6.0)
		s.gust(at, 4.0, 0.7)
		s.say("degerli_duser")

## Işığın miktarı nadirliği söyler: sıradan yok gibi, büyülü yumuşak, nadir ışınlı, set ve benzersiz ince sütunlu.
func _shine(drop: Dictionary, at: Vector3, t: float) -> void:
	var out: Sprites = s.sprites
	var tint: Color = drop["renk"]
	var rise := smoothstep(ARC, ARC + 0.5, t)
	var breath := 0.82 + 0.18 * sin(t * 2.6 + drop["yon"])
	if drop["veri"]["tur"] == "altin": # Dağılan paralar yığının çevresinde yatar.
		for n in COINS[Settings.quality()]:
			if t > REST and s.seen(at, 11.0):
				var a: float = drop["yon"] + n * 2.4
				out.now(Sprites.COIN, Sprites.FLAT, at + Vector3(cos(a), 0, sin(a)) * (0.32 + 0.09 * n) + Vector3(0, 0.12, 0), 0.24, 0.24, Color(1.0, 0.95, 0.8), 0.0, a)
	var rank: int = drop["sinif"]
	if rank < 0:
		if fmod(t + drop["yon"], 3.0) < 0.35: # Arada bir parlar: gözden kaçmasın.
			out.now(Sprites.SPARK, Sprites.FACE, at + Vector3(0.05, 0.32, 0), 0.5, 0.5, Color(tint.lightened(0.4), sin(fmod(t + drop["yon"], 3.0) / 0.35 * PI)), 1.0, t)
		return
	out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.1, 0), 1.9, 1.9, Color(tint, [0.16, 0.8, 0.6, 0.75, 0.75][rank] * breath * rise), 1.0)
	if rank >= 2:
		out.now(Sprites.RAYS, Sprites.FLAT, at + Vector3(0, 0.14, 0), 2.1, 2.1, Color(tint, 0.6 * breath * rise), 1.0, t * 0.35)
	if rank >= 3:
		var tall := 4.6 * rise
		out.now(Sprites.BEAM, Sprites.STAND, at, 1.0, tall, Color(tint, 1.0 * breath), 1.0)
		out.now(Sprites.BEAM, Sprites.STAND, at, 0.4 + 0.08 * sin(t * 3.1), tall * 0.75, Color(tint.lightened(0.5), 0.8), 1.0)
		if drop.get("damga", false): # Siyah kenarlı zarf gibi: ışığın iki yanı kara, tabanında ağır dönen damga.
			for side: float in [-0.42, 0.42]:
				out.now(Sprites.BEAM, Sprites.STAND, at + Vector3(side, 0, 0.02), 0.34, tall * 0.92, Color(0.01, 0.01, 0.02, 0.95 * breath), 0.0)
			out.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.15, 0), 2.5, 2.5, Color(0.01, 0.01, 0.02, 0.95 * rise), 0.0, t * -0.2)
			out.now(Sprites.SIGIL, Sprites.FACE, at + Vector3(0, 1.75 + sin(t * 1.7) * 0.06, 0.05), 0.8, 0.8, Color(1.0, 0.95, 0.85, 0.95 * rise), 1.0, 0.2)
		if s.rng.randf() < 0.05:
			out.fly(Sprites.SPARK, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.3, 0.3), 0.2, 0), Vector3(0, 1.1, 0), 1.8, 0.24, 0.06, Color(tint.lightened(0.3), 1.0), 1.0, 0.0, 0.2, 2.0)

func _taken(drop: Dictionary) -> void:
	var at: Vector3 = drop["node"].position
	var kind: String = drop["veri"]["tur"]
	if kind == "altin":
		var count := clampi(2 + int(drop["veri"]["miktar"]) / 4, 4, [5, 8, 12][Settings.quality()])
		for n in count:
			var a := n * 2.4
			_bagging.append({"parca": "", "from": at + Vector3(cos(a), 0.05, sin(a)) * 0.45, "t": -n * 0.03, "life": 0.3, "son": n == count - 1, "ses": "altin"})
	else:
		_bagging.append({"parca": drop["parca"], "from": at, "t": 0.0, "life": 0.28, "son": true, "ses": VOICE[kind]})
	s.puff(at, 1, 0.4, 0.25)
	if drop["sinif"] >= 3:
		_treasure(drop["renk"])

## Yerden kalkar, sırttaki çantaya kavisle girer.
func _fill(n: int, delta: float) -> void:
	var b := _bagging[n]
	b["t"] += delta
	var t: float = b["t"] / b["life"]
	if t < 0.0:
		return
	var goal: Vector3 = s.hero() + BAG
	if t >= 1.0:
		if b["son"]:
			s.sprites.fly(Sprites.SPARK, Sprites.FACE, goal, Vector3.ZERO, 0.25, 0.8, 0.3, Color(1.0, 0.85, 0.5, 0.9), 1.0, 0.0, 0.0, 5.0)
			s.say(b["ses"] + "_alinir")
		_bagging.remove_at(n)
		return
	var at := (b["from"] as Vector3).lerp(goal, t * t) + Vector3(0, sin(t * PI) * 0.7, 0)
	if b["parca"] == "":
		s.sprites.now(Sprites.COIN if sin(b["t"] * 40.0) > 0.0 else Sprites.COIN_EDGE, Sprites.FACE, at, 0.24, 0.24, Color(1.2, 1.1, 0.9), 0.0, t * 3.0)
	else:
		_put(b["parca"], Transform3D(Basis(Vector3.UP, t * 6.0).scaled(Vector3.ONE * SIZE * (1.0 - t * 0.6)), at))

## Benzersiz ve set: Kurye durur, fenerini kaldırıp bulduğuna bakar.
func _treasure(tint: Color) -> void:
	var out: Sprites = s.sprites
	s.main.player.get_node("Model").salute()
	s.lamp_boost = 2.0
	out.fly(Sprites.CREST, Sprites.FACE, s.hero() + Vector3(0, 2.6, 0), Vector3(0, 0.35, 0), 1.5, 1.0, 1.7, Color(tint, 1.0), 1.0, 0.0, 0.6, 0.0, 0.0)
	out.fly(Sprites.RAYS, Sprites.FACE, s.hero() + Vector3(0, 2.6, 0), Vector3(0, 0.35, 0), 1.3, 1.4, 2.8, Color(tint, 0.6), 1.0, 0.0, 0.6, 0.5)
	for n in 8:
		var a := n * 0.785
		out.fly(Sprites.SPARK, Sprites.FACE, s.hero() + Vector3(cos(a) * 0.8, 0.3, sin(a) * 0.8), Vector3(-cos(a) * 0.4, 1.7, -sin(a) * 0.4), 1.2, 0.3, 0.06, Color(tint.lightened(0.3), 1.0), 1.0, 0.0, 0.4, 3.0)
	s.say("degerli_alinir")
