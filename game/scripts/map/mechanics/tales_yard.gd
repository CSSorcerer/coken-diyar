extends RefCounted
## Çöken Mezarlık'ın dokunulan hikâyeleri (GDD 16): yarım mezardaki ılık çay (3), köyün ölçü ipi (4), meleğin elindeki posta kutusu (6).
## tales_road.gd açar. Oynanışı değiştirmez; meleğin mektupları suret sayılır, deftere girmez.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Road := preload("res://game/scripts/map/mechanics/tales_road.gd")
const POCKET := "TALE_CAY_NINE" ## Nine bardağı cebine koydu: kahramanın yolunda bir kez.
const CUP := Vector3(-0.2, 0.09, 0.02)
const TOP := Vector3(0.69, 2.36, 0.0) ## İpin asıldığı kol (direk 1.15 kat büyük).
const TALL := [0.34, 0.56, 0.74, 0.9, 1.02, 1.14, 1.27, 1.42, 1.6] ## Düğümlerin boyu (m).
const BOX := Vector3(0, 1.62, 0.66) ## Kutunun meleğe göre yeri.
const COPIES := 6

var t: RefCounted ## tales.gd
var tea := {} ## {"at", "parca", "hal", "t", "iz"}
var rope := {} ## {"at", "parca", "kesik", "dugum"}
var angel := {} ## {"sus", "kutu", "kapak", "yer", "hal", "t", "zarf"}

func begin(host: RefCounted) -> void:
	t = host
	_tea()
	_rope()
	_angel()

func blow(at: Vector3, radius: float) -> void:
	if not rope.is_empty() and not rope["kesik"] and t.land.flat(at, rope["at"] + Vector3(TOP.x, 0, 0)) < radius + 0.35:
		_cut()
	if not angel.is_empty() and angel["hal"] == "dolu" and t.land.flat(at, angel["sus"]["at"]) < radius + 1.0:
		_spill()

# --- 3: ılık çay ---

func _tea() -> void:
	var at: Vector3 = Road.lot(t, 0.3, 1)
	if at == Vector3.INF:
		return
	var painted: Node3D = t.land.room.painted
	painted.furnish([["aletler", at.x + 0.15, at.z - 0.95, 12.0, 0.9]])
	t.lay("MDL_154:cukur", Transform3D(Basis(Vector3.UP, 0.12), at + Vector3(0, 0.02, 0.05)))
	var gone: bool = _granny() and t.land.main.hero.journey.heard.has(POCKET)
	var pose := Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 1.35), at + CUP)
	tea = {"at": at + CUP, "poz": pose, "hal": "cepte" if gone else "durur", "t": 0.0, "iz": [at + CUP] if gone else []}
	if not gone:
		tea["parca"] = t.lay("MDL_154:bardak", pose)
	t.add("CAY", at + Vector3(0, 0, 0.75), _warm, func() -> bool: return tea["hal"] == "durur" and not _granny())

func _granny() -> bool:
	return t.land.main.class_id == "CHR_004"

## Eller ısınır, bardak yerine değil yanına konur: eski yerinde halkası kalır.
func _warm(_spot: Dictionary) -> void:
	tea["hal"] = "kalkar"
	tea["t"] = 0.0
	t.land.say("cay_bardak", tea["at"])
	t.tell("TALE_CAY_%d" % mini(tea["iz"].size() + 1, 2))

func _drink(delta: float) -> void:
	var here: Vector3 = t.land.player.position
	if tea["hal"] == "durur" and _granny() and t.land.flat(here, tea["at"]) < 2.1:
		tea["hal"] = "cebe"
		tea["t"] = 0.0
		tea["iz"].append(tea["at"])
		t.land.say("cay_bardak", tea["at"])
		t.land.main.hero.journey.mark(t.land.main.hero.journey.heard, POCKET)
		t.tell(POCKET)
		t.land.main.save_game()
	var pose: Transform3D = tea["poz"]
	if tea["hal"] == "kalkar":
		tea["t"] = minf(tea["t"] + delta / 1.5, 1.0)
		var k: float = tea["t"]
		var shift := Vector3(0.24 if tea["iz"].size() % 2 == 0 else -0.24, 0, 0.0)
		t.move(tea["parca"], Transform3D(pose.basis, pose.origin + shift * smoothstep(0.3, 1.0, k) + Vector3(0, 0.75 * sin(PI * clampf(k * 1.02, 0.0, 1.0)), 0)))
		if k >= 1.0:
			if tea["iz"].size() < 2:
				tea["iz"].append(tea["at"])
			tea["poz"] = Transform3D(pose.basis, pose.origin + shift)
			tea["at"] += shift
			tea["hal"] = "durur"
			t.land.say("cay_bardak", tea["at"])
	elif tea["hal"] == "cebe": # Bardak eline kalkar, cebinde kaybolur.
		tea["t"] = minf(tea["t"] + delta / 1.1, 1.0)
		var k: float = smoothstep(0.0, 1.0, tea["t"])
		t.move(tea["parca"], Transform3D(pose.basis.scaled(Vector3.ONE * (1.0 - 0.75 * smoothstep(0.65, 1.0, k))), pose.origin.lerp(here + Vector3(0.12, 0.85, 0.2), k) + Vector3(0, 0.7 * sin(PI * k), 0)))
		if tea["t"] >= 1.0:
			tea["hal"] = "cepte"
			t.land.room.painted.layers.remove(tea["parca"])
			t.land.say("el_surer", here)
			var s: Node3D = t.land.stage()
			if s:
				s.sprites.burst(Sprites.GLOW, Sprites.FACE, here + Vector3(0.12, 0.9, 0.3), 4, 0.5, 0.9, 0.2, Color(1.0, 0.68, 0.32, 0.8), 1.0, -0.6)

# --- 4: ölçü ipi ---

func _rope() -> void:
	var at: Vector3 = Road.lot(t, 0.55, 2)
	if at == Vector3.INF:
		return
	at += Vector3(-0.7, 0, -0.45)
	t.land.prop("MDL_154:ip_direk", at, 0.0, 1.15)
	t.land.room.solids.add(at, 0.2)
	rope = {"at": at, "kesik": false, "t": 0.0, "dugum": [], "parca": t.lay("MDL_154:ip", Transform3D(Basis.from_scale(Vector3.ONE * 1.15), at + TOP))}
	t.add("IP", at + Vector3(0.75, 0, 0.75), func(_s: Dictionary) -> void:
		t.land.say("ip_gerilir", at)
		t.tell("TALE_IP_2" if rope["kesik"] else "TALE_IP"))

## İp kopar: düğümler asıldıkları boydan düşer, yere boy sırasıyla dizilir. En yenisi kahramanınki.
func _cut() -> void:
	rope["kesik"] = true
	t.land.room.painted.layers.remove(rope["parca"])
	t.land.say("ip_kopar", rope["at"])
	t.tell("TALE_IP_KESIK")
	for n in TALL.size():
		var from: Vector3 = rope["at"] + Vector3(TOP.x, 0.12 + TALL[n] * 1.15, 0.0)
		var to: Vector3 = rope["at"] + Vector3(-0.72 + n * 0.36, 0.03, 0.78 + 0.05 * sin(n * 1.9))
		var yaw: float = t.rng.randf_range(-0.25, 0.25)
		rope["dugum"].append({"bas": from, "son": to, "yaw": yaw, "t": -0.05 * n, "parca": t.lay("MDL_154:dugum", Transform3D(Basis(Vector3.UP, yaw), from))})
	var s: Node3D = t.land.stage()
	if s:
		s.sprites.burst(Sprites.STRING, Sprites.TUMBLE, rope["at"] + TOP - Vector3(0, 0.15, 0), 3, 1.0, 1.0, 0.22, Color(0.85, 0.75, 0.55), 0.0, 6.0)

func _hang(delta: float) -> void:
	rope["t"] += delta
	if not rope["kesik"]:
		if t.land.flat(rope["at"], t.land.player.position) > 20.0:
			return
		var k: float = rope["t"] # Yavaş rüzgâr, arada bir kabarır.
		var push := 0.5 + 0.5 * sin(k * 0.37)
		t.move(rope["parca"], Transform3D((Basis(Vector3.BACK, sin(k * 1.35) * 0.13 * push + 0.03) * Basis(Vector3.RIGHT, sin(k * 0.9 + 1.0) * 0.1 * push)).scaled(Vector3.ONE * 1.15), rope["at"] + TOP))
		return
	for knot: Dictionary in rope["dugum"]:
		if knot["t"] >= 1.0:
			continue
		var before: float = knot["t"]
		knot["t"] = minf(knot["t"] + delta / 0.62, 1.0)
		var k: float = clampf(knot["t"], 0.0, 1.0)
		var at := (knot["bas"] as Vector3).lerp(knot["son"], k)
		at.y = lerpf(knot["bas"].y, knot["son"].y, k * k) + 0.25 * sin(k * PI)
		t.move(knot["parca"], Transform3D(Basis(Vector3.UP, float(knot["yaw"]) + (1.0 - k) * 2.5) * Basis(Vector3.RIGHT, (1.0 - k) * 1.4) * Basis.from_scale(Vector3.ONE * 1.15), at))
		if before < 1.0 and knot["t"] >= 1.0:
			var s: Node3D = t.land.stage()
			if s:
				s.puff(at, 1, 0.25, 0.25)

# --- 6: meleğin posta kutusu ---

## Yola en yakın sağlam melek; bölgede yoksa hikâye de yoktur.
func _angel() -> void:
	var best := {}
	var way: Array = t.road()
	var cost := INF
	for prop: Dictionary in t.props("melek"):
		var front: Vector3 = prop["at"] + Vector3(0, 0, 2.0)
		if not t.land.ground(front) or not t._open_front(t.land.room.tile_at(front)):
			continue
		var gap: float = way.reduce(func(low: float, at: Vector3) -> float: return minf(low, t.land.flat(at, front)), INF)
		if t.land.room.painted.lanterns.any(func(lamp: Dictionary) -> bool: return t.land.flat(lamp["yer"], front) < 2.2): # Fener direği kutuyu örtmesin.
			gap += 8.0
		if gap < cost:
			cost = gap
			best = prop
	if best.is_empty():
		return
	var pose := Transform3D((best["durus"] as Basis), best["at"] + (best["durus"] as Basis) * BOX)
	angel = {"sus": best, "poz": pose, "hal": "dolu", "t": 0.0, "zarf": [], "kutu": t.lay("MDL_154:kutu", pose, best["at"]), "kapak": t.lay("MDL_154:kapak", pose * Transform3D(Basis.IDENTITY, Vector3(0, 0.42, -0.17)), best["at"])}
	t.add("MELEK", best["at"] + Vector3(0, 0, 1.55), func(_s: Dictionary) -> void: _spill(), func() -> bool: return angel["hal"] == "dolu")

func _spill() -> void:
	angel["hal"] = "acik"
	var from: Vector3 = angel["poz"] * Vector3(0, 0.42, 0.1)
	t.land.say("isik_tahtaya", from)
	t.land.say("mektup_sacilir", from)
	t.tell("TALE_MELEK")
	for n in COPIES:
		var to := _floor(n)
		var slip := {"no": n + 1, "bas": from, "son": to, "t": -0.09 * n, "yaw": t.rng.randf_range(-0.9, 0.9), "parca": t.lay("MDL_153:zarf", Transform3D(Basis.from_scale(Vector3.ONE * 0.01), from), to)}
		angel["zarf"].append(slip)
		t.add("SURET", to, func(_s: Dictionary) -> void:
			t.land.say("mektup_sacilir", to)
			t.tell("LETTER_0%d" % int(slip["no"])), func() -> bool: return slip["t"] >= 1.0)
	var s: Node3D = t.land.stage()
	if s:
		s.shaken.emit(0.06)
		s.puff(from, 4, 0.5, 0.35)
		s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, from, 5, 1.6, 1.6, 0.24, Color.WHITE, 0.0, 3.5, Vector3(0, 0, 0.6))

## Zarfın düşeceği yer: meleğin önünde yelpaze; boşluğa ve dolu yere düşmez.
func _floor(n: int) -> Vector3:
	var base: Vector3 = angel["sus"]["at"]
	for near: float in [1.0, 0.8, 0.6]:
		var at := base + Vector3((n - 2.5) * 0.62 * near, 0.03, 1.35 + (0.55 if n % 2 else 0.0) + t.rng.randf_range(-0.08, 0.08))
		if t.land.ground(at) and not t.land.room.is_blocked(at):
			return at
	return base + Vector3((n - 2.5) * 0.2, 0.03 + n * 0.01, 1.4)

func _pour(delta: float) -> void:
	if angel["hal"] == "dolu":
		if angel["sus"].has("kirik") or angel["sus"].has("yikiliyor"):
			_spill()
		return
	if angel["sus"].has("kirik") and not angel.has("dustu"): # Melek yıkıldı: kutu kaidesinin önüne düşer.
		angel["dustu"] = true
		var low := Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.35), angel["sus"]["at"] + Vector3(-0.55, 0.08, 0.95))
		angel["poz"] = low
		t.move(angel["kutu"], low)
	if angel["t"] < 1.0 or angel.has("dustu"):
		angel["t"] = minf(angel["t"] + delta / 0.5, 1.0)
		var k: float = angel["t"]
		t.move(angel["kapak"], angel["poz"] * Transform3D(Basis(Vector3.RIGHT, -1.9 * k - 0.2 * sin(k * PI * 3.0) * (1.0 - k)), Vector3(0, 0.42, -0.17)))
	for slip: Dictionary in angel["zarf"]:
		if slip["t"] >= 1.0:
			continue
		slip["t"] = minf(slip["t"] + delta / 1.25, 1.0)
		var k: float = clampf(slip["t"], 0.0, 1.0)
		var at := (slip["bas"] as Vector3).lerp(slip["son"], smoothstep(0.0, 1.0, k))
		at.y = lerpf(slip["bas"].y, slip["son"].y, k * k) + 0.7 * sin(minf(k * 1.4, 1.0) * PI) * (1.0 - k * 0.4)
		var sway := sin(k * 13.0) * 0.8 * (1.0 - k)
		t.move(slip["parca"], Transform3D((Basis(Vector3.UP, float(slip["yaw"]) * k) * Basis(Vector3.BACK, sway) * Basis(Vector3.RIGHT, sway * 0.7)).scaled(Vector3.ONE * lerpf(0.5, 1.0, minf(k * 4.0, 1.0))), at + Vector3(sway * 0.12, 0, 0)))

# --- Her kare ---

func tick(delta: float) -> void:
	if not tea.is_empty() and tea["hal"] != "cepte":
		_drink(delta)
	if not rope.is_empty():
		_hang(delta)
	if not angel.is_empty():
		_pour(delta)

func draw(s: Node3D, delta: float) -> void:
	if not tea.is_empty() and s.seen(tea["at"], 14.0):
		for ring: Vector3 in tea["iz"]: # Bardağın ıslak halkası.
			s.sprites.now(Sprites.RING, Sprites.FLAT, ring + Vector3(0, 0.03, 0), 0.5, 0.0, Color(1.0, 0.72, 0.42, 0.75), 0.45, 0.0)
		if tea["hal"] == "durur":
			s.sprites.now(Sprites.GLOW, Sprites.FACE, tea["at"] + Vector3(0, 0.3, 0.05), 0.95 + 0.06 * sin(t.clock * 2.0), 0.0, Color(1.0, 0.62, 0.28, 0.45), 1.0, 0.0)
			if s.rng.randf() < delta * 3.0:
				s.sprites.fly(Sprites.GHOST, Sprites.FACE, tea["at"] + Vector3(s.rng.randf_range(-0.05, 0.05), 0.5, 0), Vector3(s.rng.randf_range(-0.08, 0.08), 0.42, 0), 1.7, 0.2, 0.5, Color(0.95, 0.95, 1.0, 0.4), 0.5, 0.0, 0.0, s.rng.randf_range(-0.5, 0.5), s.rng.randf_range(-0.3, 0.3))
	if not angel.is_empty() and angel["hal"] == "dolu" and s.seen(angel["sus"]["at"], 14.0): # Ağzı dolu kutu, içinden solgun ışık.
		s.sprites.now(Sprites.GLOW, Sprites.FACE, angel["poz"] * Vector3(0, 0.34, 0.24), 0.8 + 0.07 * sin(t.clock * 1.7), 0.0, Color(1.0, 0.8, 0.48, 0.4), 1.0, 0.0)
