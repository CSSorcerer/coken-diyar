extends RefCounted
## Batık Şehir'in dokunulan hikâyeleri (GDD 16): balığın altında bekleyen kedi (35), dalganın rüzgârında durmuş çamaşır (36), burnu parlayan ulak heykeli (37).
## Saat vurunca ipten düşen tek çorap ve posta sarayının Kayıp Eşya dolabı: tales_drawer.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const FISH := "MDL_090:balik"
const DISH := Vector3(-0.42, 0.07, 0.12) ## Kedinin kabı.
const NOSE := Vector3(0.12, 2.62, 0.24)
const LINE := 2.14 ## İpin boyu (m).
const SWING := 2.4 ## Saat vurunca sallanma süresi (sn).

var t: RefCounted ## tales.gd
var cats: Array[Dictionary] = []
var lines: Array[Dictionary] = []
var statues: Array[Dictionary] = []
var drawer := preload("res://game/scripts/map/mechanics/tales_drawer.gd").new()
var wave := preload("res://game/scripts/map/mechanics/tales_wave.gd").new() ## 34: donmuş dalga.

func begin(host: RefCounted) -> void:
	t = host
	for prop: Dictionary in t.props("asili_balik_1"):
		cats.append({"sus": prop, "t": -1.0})
		t.add("KEDI", prop["at"], _feed.bind(cats[-1]), func() -> bool: return cats[0]["t"] < 0.0 and not prop.has("kirik"))
	for prop: Dictionary in t.props("heykel_ulak"):
		statues.append({"sus": prop, "sayi": 0, "parla": 0.0})
		t.add("HEYKEL", prop["at"] + Vector3(0, 0, 0.9), _rub.bind(statues[-1]))
	_hang_washing()
	drawer.begin(t)
	wave.begin(t)

func blow(at: Vector3, radius: float) -> void:
	wave.blow(at, radius)

# --- 36: çamaşır ---

func _hang_washing() -> void:
	var way: Array = t.road()
	for share: float in ([0.3, 0.72] if way.size() > 20 else [0.5]):
		var at: Vector3 = t.corner(way, share, 1.0)
		if at == Vector3.INF:
			continue
		var yaw: float = t.rng.randf_range(-0.3, 0.3)
		t.land.prop("MDL_105:camasir_ip", at, yaw)
		t.land.keep(t.land.room.tile_at(at))
		var pose := Transform3D(Basis(Vector3.UP, yaw), at + Vector3(0, LINE, 0))
		lines.append({"at": at, "poz": pose, "parca": t.lay("MDL_105:camasir", pose, at), "t": 0.0, "mandal": true})
		for end: float in [-1.45, 1.45]:
			t.land.room.solids.add(at + pose.basis * Vector3(end, 0, 0), 0.12)

## Saat vurdu: durmuş rüzgâr bir an geçer, sonra yine durur.
func struck() -> void:
	for line in lines:
		line["t"] = SWING
		t.land.say("camasir_sallanir", line["at"])
		drawer.shed(line["at"])

# --- 35: kedi ---

func _feed(_spot: Dictionary, cat: Dictionary) -> void:
	var prop: Dictionary = cat["sus"]
	if t.beaten():
		t.tell("TALE_KEDI_TOK")
		return
	cat["t"] = 0.0
	cat["balik"] = t.lay(FISH, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.8), t.land.player.position + Vector3(0, 1.0, 0)), prop["at"])
	cat["el"] = t.land.player.position + Vector3(0, 1.0, 0)
	Audio.event("el_surer", prop["at"])

# --- 37: heykel ---

func _rub(_spot: Dictionary, statue: Dictionary) -> void:
	var at: Vector3 = statue["sus"]["at"] + (statue["sus"]["durus"] as Basis) * NOSE
	statue["sayi"] += 1
	statue["parla"] = 1.0
	var s: Node3D = t.land.stage()
	if s:
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, at, 6, 0.9, 0.6, 0.12, Color(1.0, 0.86, 0.5), 1.0, 1.5)
		s.flash(at, Color(1.0, 0.8, 0.45), 1.6, 0.6, 3.5)
	if statue["sayi"] > int(t.cfg["heykel_pul"]):
		t.tell("TALE_HEYKEL_BOS")
		Audio.event("el_surer", at)
		return
	if s: # Pul burundan düşer, taşta seker, kahramanın ayağına yuvarlanır.
		s.sprites.fly(Sprites.COIN, Sprites.TUMBLE, at, Vector3(0.1, 1.2, 1.5), 1.1, 0.16, 0.16, Color.WHITE, 0.0, 7.0, 0.0, 9.0)
	var bag: RefCounted = t.land.main.inventory
	var floor_: Vector3 = statue["sus"]["at"] + Vector3(0.1, 0, 1.7)
	(func() -> void:
		var until := Time.get_ticks_msec() + 750 # Zamanlayıcı değil kare (core/boot.gd _hero_here).
		while Time.get_ticks_msec() < until:
			await (Engine.get_main_loop() as SceneTree).process_frame
		bag.gold += 1
		bag.changed.emit()
		Audio.event("al_altin", floor_)).call()
	t.tell("TALE_HEYKEL_%d" % statue["sayi"])

# --- Her kare ---

func tick(delta: float) -> void:
	wave.tick(delta)
	for line in lines:
		if line["t"] <= 0.0:
			continue
		line["t"] = maxf(line["t"] - delta, 0.0)
		var k: float = line["t"] / SWING
		var swing := sin((1.0 - k) * TAU * 2.5) * 0.42 * k
		t.move(line["parca"], (line["poz"] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, swing) * Basis(Vector3.BACK, swing * 0.35), Vector3.ZERO))
		if line["mandal"] and k < 0.6: # Kopan mandal yere düşer: bir daha yerine takılmaz.
			line["mandal"] = false
			var s: Node3D = t.land.stage()
			if s:
				s.sprites.fly(Sprites.CHIP, Sprites.TUMBLE, line["poz"] * Vector3(0.6, 0, 0), Vector3(0.2, 0.4, 0.3), 1.2, 0.1, 0.1, Color(0.8, 0.65, 0.42), 0.0, 6.5, 0.0, 7.0)
	for cat in cats:
		if cat["t"] >= 0.0 and cat["t"] < 100.0:
			_eat(cat, delta)

## Balık kaba konur (yay çizer), kedi eğilip yer, kılçığı kalır. Oyuncuya hiç bakmaz.
func _eat(cat: Dictionary, delta: float) -> void:
	var before: float = cat["t"]
	cat["t"] += delta
	var now: float = cat["t"]
	var prop: Dictionary = cat["sus"]
	var basis: Basis = prop["durus"]
	var dish: Vector3 = prop["at"] + basis * DISH
	var way := clampf(now / 0.55, 0.0, 1.0)
	var at: Vector3 = (cat["el"] as Vector3).lerp(dish, way) + Vector3(0, sin(way * PI) * 0.35, 0)
	var left := clampf(1.0 - (now - 1.2) / 3.2, 0.32, 1.0)
	t.move(cat["balik"], Transform3D(basis.rotated(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, PI * 0.5 * way) * Basis.from_scale(Vector3(0.8, 0.8 * left, 0.8 * left)), at))
	if before < 0.55 and now >= 0.55:
		Audio.event("balik_cirpinir", dish)
	if before < 1.3 and now >= 1.3:
		t.tell("TALE_KEDI")
		Audio.event("kedi_mirlar", prop["at"])
	if now > 1.2 and now < 4.6: # Kedi kaba doğru eğilir, küçük lokmalarla.
		var bow := smoothstep(1.2, 1.7, now) * (1.0 - smoothstep(4.1, 4.6, now)) * (0.09 + 0.02 * sin(now * 13.0))
		t.move(prop["parca"], Transform3D(basis * Basis(Vector3.BACK, bow), prop["at"]))
	if now >= 4.6:
		t.move(prop["parca"], Transform3D(basis, prop["at"]))
		cat["t"] = 100.0
		t.tell("TALE_KEDI_SON")

func draw(s: Node3D, delta: float) -> void:
	drawer.draw(s)
	wave.draw(s)
	for statue in statues: # Okşandıkça parlayan burun: izi kalır.
		statue["parla"] = move_toward(statue["parla"], 0.0, delta * 0.7)
		var at: Vector3 = statue["sus"]["at"] + (statue["sus"]["durus"] as Basis) * NOSE
		if s.seen(at, 13.0):
			var warm := 0.3 + 0.12 * minf(statue["sayi"], 5.0) + float(statue["parla"]) * 0.6
			s.sprites.now(Sprites.SPARK, Sprites.FACE, at, 0.16 + 0.05 * sin(t.clock * 2.0), 0.0, Color(1.0, 0.85, 0.5, warm), 1.0, 0.4)
