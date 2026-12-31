extends RefCounted
## Yeraltı Mezarı'nın hikâyesi (GDD 16, satır 5): kapağına içeriden vurulmuş lahit, yanında "Please knock" kartı. İki kez vurana bir vuruşla cevap verilir.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const LID := 1.0 ## Kapağın boyu (m).
const WAIT := 1.35 ## Cevaptan önceki sessizlik (sn).
const HOP := 0.5 ## Kapağın sıçrayışı (sn).

var t: RefCounted ## tales.gd
var tomb := {} ## {"sus", "iz", "kart", "sayi", "ara", "cevap", "sicra", "toz"}

func begin(host: RefCounted) -> void:
	t = host
	var way: Array = t.road()
	var cost := INF
	for prop: Dictionary in t.props("lahit"): # Yola en yakın, önü açık sağlam lahit.
		var front: Vector3 = prop["at"] + Vector3(0, 0, 2.0)
		if not t.land.ground(front) or not t._open_front(t.land.room.tile_at(front)):
			continue
		var gap: float = way.reduce(func(low: float, at: Vector3) -> float: return minf(low, t.land.flat(at, front)), INF)
		if gap < cost:
			cost = gap
			tomb["sus"] = prop
	if tomb.is_empty():
		return
	var at: Vector3 = tomb["sus"]["at"]
	var basis: Basis = tomb["sus"]["durus"]
	var lid := Transform3D(basis * Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3(0.62, 1.0, 0.42)), at + basis * Vector3(0.45, LID, 0.02))
	var card := Transform3D(basis * Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, 1.12) * Basis.from_scale(Vector3.ONE * 1.35), at + basis * Vector3(-0.5, 0.56, 0.62))
	tomb.merge({"iz": t.lay("MDL_038:catlak_1", lid, at), "iz_poz": lid, "kart": t.lay("MDL_154:kart", card, at), "kart_poz": card, "sayi": 0, "ara": 0.0, "cevap": -1.0, "sicra": 0.0, "toz": false, "devrik": 0.0})
	t.add("LAHIT", at + Vector3(0, 0, 1.15), func(_s: Dictionary) -> void: _knock(), func() -> bool: return tomb["cevap"] < 0.0 and tomb["sicra"] <= 0.0 and not tomb["sus"].has("kirik"))

func blow(at: Vector3, radius: float) -> void:
	if not tomb.is_empty() and tomb["ara"] <= 0.0 and tomb["cevap"] < 0.0 and tomb["sicra"] <= 0.0 and not tomb["sus"].has("kirik") and t.land.flat(at, tomb["sus"]["at"]) < radius + 0.95:
		_knock()

func _knock() -> void:
	tomb["ara"] = 0.35
	tomb["sayi"] += 1
	var at: Vector3 = tomb["sus"]["at"] + Vector3(0, LID, 0.45)
	t.land.say("lahde_vurulur", at)
	var s: Node3D = t.land.stage()
	if s:
		s.puff(at, 2, 0.3, 0.35)
	if tomb["sayi"] % 2 == 0:
		tomb["cevap"] = WAIT
	elif tomb["sayi"] == 1:
		t.tell("SIGN_15")

## İçeriden tek vuruş: kapak kalkıp oturur, aralığından toz üfler, tozu yerde kalır.
func _answer() -> void:
	tomb["sicra"] = HOP
	var at: Vector3 = tomb["sus"]["at"]
	t.land.say("lahit_cevap", at)
	t.tell("TALE_LAHIT_%d" % mini(tomb["sayi"] / 2, 3))
	var s: Node3D = t.land.stage()
	if s:
		s.shaken.emit(0.12)
		s.gust(at, 5.0, 0.5, 0.6)
		s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, LID, 0), Vector3.ZERO, 0.7, 0.8, 3.2, Color(0.75, 0.88, 0.84, 0.6), 0.2)
		for side: float in [-0.8, -0.3, 0.3, 0.8]:
			s.puff(at + Vector3(side, 0.85, 0.5), 2, 0.4, 0.45, Color(0, 0, 0, 0), Vector3(0, 0, 0.6))
	var ruin: Node3D = t.land.ruin()
	if ruin:
		ruin.debris.scatter(at + Vector3(0, LID, 0.5), 5, 1.6, Vector3(0, 0, 0.6), 0.45, 0.5)
	if not tomb["toz"]:
		tomb["toz"] = true
		for x: float in [-0.55, 0.6]:
			t.lay("MDL_038:toz_yigini_%d" % int(x > 0.0), Transform3D(Basis(Vector3.UP, x * 3.0).scaled(Vector3(0.8, 0.7, 0.6)), at + Vector3(x, 0.02, 0.85)), at + Vector3(0, 0, 1.9))

func tick(delta: float) -> void:
	if tomb.is_empty():
		return
	tomb["ara"] -= delta
	var prop: Dictionary = tomb["sus"]
	if prop.has("kirik"): # Kırılırsa içi boştur; kart yere düşer.
		if tomb["devrik"] == 0.0:
			t.land.room.painted.layers.remove(tomb["iz"])
			t.tell("TALE_LAHIT_BOS")
		if tomb["devrik"] < 1.0:
			tomb["devrik"] = minf(tomb["devrik"] + delta / 0.6, 1.0)
			var low := Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 1.35), prop["at"] + Vector3(-0.6, 0.05, 1.25))
			t.move(tomb["kart"], (tomb["kart_poz"] as Transform3D).interpolate_with(low, pow(tomb["devrik"], 2.0)))
		return
	if tomb["cevap"] >= 0.0:
		tomb["cevap"] -= delta
		if tomb["cevap"] < 0.0:
			_answer()
	if tomb["sicra"] > 0.0:
		tomb["sicra"] = maxf(tomb["sicra"] - delta, 0.0)
		var k: float = 1.0 - tomb["sicra"] / HOP
		var up := absf(sin(k * PI * 2.0)) * 0.09 * (1.0 - k)
		var tilt := Basis(Vector3.BACK, sin(k * PI * 3.0) * 0.03 * (1.0 - k))
		t.move(prop["parca"], Transform3D(tilt * (prop["durus"] as Basis), prop["at"] + Vector3(0, up, 0)))
		t.move(tomb["iz"], Transform3D((tomb["iz_poz"] as Transform3D).basis, (tomb["iz_poz"] as Transform3D).origin + Vector3(0, up, 0)))

func draw(s: Node3D, _delta: float) -> void:
	if not tomb.is_empty() and not tomb["sus"].has("kirik") and s.seen(tomb["sus"]["at"], 12.0): # Karta yakındaki mumun ışığı vurur.
		s.sprites.now(Sprites.GLOW, Sprites.FACE, (tomb["kart_poz"] as Transform3D).origin + Vector3(0, 0.05, 0.12), 0.95, 0.0, Color(1.0, 0.82, 0.5, 0.28 + 0.05 * sin(t.clock * 2.2)), 1.0, 0.0)
