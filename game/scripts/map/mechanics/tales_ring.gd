extends RefCounted
## Okuma Halkası'nın kırk dinleyicisi (GDD 16: 21). Her mantar bir taburede oturur, yüzü sahneye dönüktür. Parşömen Ana okurken hepsi ona eğilir;
## kitap kapanınca sırayla kalkıp giderler, geriye devrik tabureler kalır. Dövüşe karışmaz: çarpmaz, dövüş alanına taşmaz.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const KINDS := ["mantar_0", "mantar_2", "mantar_3"]
const NEAR := 2.8 ## Oturma halkaları (arena_groups.gd): merkezden metre değil karo × 2.
const FAR := 12.4
const LIFT := 0.16 ## Tabure dinleyiciyi bu kadar kaldırır.
const BOW := 0.42 ## En çok eğilme (rad).

var t: RefCounted ## tales.gd
var told: Array[String] = []
var seats: Array[Dictionary] = []
var bow := 0.0
var left := -1.0 ## Boss yenildiğinden beri geçen süre; -1 yenilmedi.
var _shown := 0.0
var _met := false

func begin(host: RefCounted) -> void:
	t = host
	for kind: String in KINDS:
		for prop: Dictionary in t.props(kind):
			var far := Vector2(prop["at"].x, prop["at"].z).length()
			if far < NEAR * 2.0 or far > FAR or not prop.has("parca"):
				continue
			var stool := Transform3D(Basis(Vector3.UP, t.rng.randf() * TAU).scaled(Vector3.ONE * 1.35), prop["at"] + Vector3(0, -0.22, 0))
			seats.append({"sus": prop, "at": prop["at"], "poz": stool, "tabure": t.lay("MDL_156:tabure", stool, prop["at"]), "ayar": t.rng.randf_range(0.75, 1.15), "gec": t.rng.randf() * 0.25, "devrik": t.rng.randf_range(-PI, PI), "git": -1.0})
			_sit(seats[-1], 0.0, Vector3.ZERO)
	seats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["at"] as Vector3).length() > (b["at"] as Vector3).length()) # En arkadakiler önce kalkar.
	if not seats.is_empty():
		told.append("TABURE")

func _alive(seat: Dictionary) -> bool:
	return not seat["sus"].has("kirik") and t.land.ground(seat["at"])

## Dinleyicinin duruşu: `share` kadar `to`ya eğik.
func _sit(seat: Dictionary, share: float, to: Vector3) -> void:
	var prop: Dictionary = seat["sus"]
	var way: Vector3 = (to - (seat["at"] as Vector3)) * Vector3(1, 0, 1)
	var tilt := Basis.IDENTITY
	if share > 0.001 and way.length() > 0.2:
		tilt = Basis(Vector3.UP.cross(way.normalized()), BOW * share * float(seat["ayar"]))
	t.move(prop["parca"], Transform3D(tilt * (prop["durus"] as Basis), (seat["at"] as Vector3) + Vector3(0, LIFT, 0)))

func tick(delta: float) -> void:
	if seats.is_empty():
		return
	var swarm: RefCounted = t.land.swarm
	var boss: int = swarm.boss_index()
	if boss >= 0:
		_met = true
	if left < 0.0:
		if boss < 0 and _met:
			left = 0.0
			t.tell("TALE_TABURE")
		var reads: bool = boss >= 0 and swarm.mind[boss].has("okur")
		bow = move_toward(bow, 1.0 if reads else 0.0, delta * (1.6 if reads else 0.8))
		if bow > 0.0 and absf(bow - _shown) + (0.02 if bow == 1.0 else 0.0) > 0.015: # Okurken hepsi sayfayla birlikte hafifçe sallanır.
			_shown = bow
			for seat in seats:
				if _alive(seat):
					_sit(seat, smoothstep(float(seat["gec"]), 0.75 + float(seat["gec"]), bow) * (0.93 + 0.07 * sin(t.clock * 2.1 + float(seat["ayar"]) * 9.0)), swarm.pos[boss] if boss >= 0 else Vector3.ZERO)
		elif bow == 0.0 and _shown > 0.0:
			_shown = 0.0
			for seat in seats:
				if _alive(seat):
					_sit(seat, 0.0, Vector3.ZERO)
		return
	if left > 9.0:
		return
	left += delta
	for n in seats.size():
		var seat := seats[n]
		if seat["git"] < 0.0 and left > 1.2 + n * 0.09:
			seat["git"] = 0.0
			if not seat["sus"].has("kirik") and n % 5 == 0:
				t.land.say("sapka_adim", seat["at"])
		if seat["git"] >= 0.0 and seat["git"] < 1.0:
			_leave(seat, delta)

## Kalkar, toprağa karışır; taburesi arkasından devrilir ve öyle kalır.
func _leave(seat: Dictionary, delta: float) -> void:
	seat["git"] = minf(float(seat["git"]) + delta / 0.8, 1.0)
	if not t.land.ground(seat["at"]):
		return
	var k: float = seat["git"]
	var prop: Dictionary = seat["sus"]
	if not prop.has("kirik"):
		var hop := sin(minf(k * 2.0, 1.0) * PI) * 0.3
		t.move(prop["parca"], Transform3D((prop["durus"] as Basis) * Basis.from_scale(Vector3.ONE * maxf(1.0 - smoothstep(0.35, 0.95, k), 0.001)), (seat["at"] as Vector3) + Vector3(0, LIFT + hop - 0.2 * k, 0)))
	var fall := smoothstep(0.3, 0.9, k)
	var pose: Transform3D = seat["poz"]
	var axis := Vector3.RIGHT.rotated(Vector3.UP, seat["devrik"])
	t.move(seat["tabure"], Transform3D(Basis(axis, 1.5 * fall) * pose.basis, (seat["at"] as Vector3) + Vector3(0, lerpf(-0.22, 0.26, fall), 0)))
	if k >= 1.0:
		if not prop.has("kirik"): # Kalkanın yerinde vurulacak bir şey kalmaz.
			t.land.room.painted.layers.remove(prop["parca"])
			prop["kirik"] = true
		var s: Node3D = t.land.stage()
		if s:
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, seat["at"] + Vector3(0, 0.3, 0), 2, 0.7, 0.9, 0.1, Color(0.5, 0.85, 1.0), 1.0, -0.5)

func draw(_s: Node3D, _delta: float) -> void:
	pass
