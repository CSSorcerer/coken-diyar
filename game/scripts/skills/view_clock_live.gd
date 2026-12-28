extends RefCounted
## Saatçi'nin süren parçaları, her kare: giden ve dönen ibre, dişliler, muhafız, kapan, serçeler, ağır akan an, kurulan yay, büyük maşa, yankı. `h`: view_clock.gd.
## Makinelerin hepsi aynı yasayla kıpırdar: tık (yarım saniyede bir, birden), sonra bekler. Kurması azalan yavaşlar ve titrer.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted
var recoil := {} ## Muhafızın yeri -> geri tepme (0-1).
var _yaw := {} ## Muhafızın yeri -> başının yönü.

func draw(delta: float) -> void:
	h.hits.draw(delta)
	_staff()
	var echo := 0.0
	var shot := 0
	for e: Dictionary in h.book.engine.live:
		match e["tur"]:
			"mermi", "ibre":
				_thrown(e, shot)
				shot += 1
			"alan":
				_slow(e, delta)
			"kapan":
				_plate(e)
			"taret":
				_guard(e, delta)
			"yoldas":
				_sparrow(e, delta)
			"kur":
				_winding(e, delta)
			"cark":
				_escapement(e, delta)
			"durus":
				var on: float = clampf(e["left"] / 0.3, 0.0, 1.0)
				h.fx.now(Fx.HEAVY, h.fx.flat(e["pos"], e["yari"] * 2.0), h.COLD, 0.0, on, 0.7)
				h.fx.now(Fx.DIAL, h.fx.flat(e["pos"], e["yari"] * 1.5), h.COLD, 0.983, 0.8 * on)
			"guclen":
				if e["id"] == "SKL_240":
					echo = clampf(e["left"] / 0.4, 0.0, 1.0)
				_boost(e, delta)
	h.ghost.echo = lerpf(h.ghost.echo, echo, minf(delta * 8.0, 1.0))

func tick_of(time: float, rate := 2.0) -> float:
	var x := time * rate
	return (floorf(x) + smoothstep(0.0, 0.28, x - floorf(x))) / rate

# --- Atılanlar ---

func _thrown(e: Dictionary, n: int) -> void:
	var at: Vector3 = e["pos"]
	var way: Vector3 = (e["vel"] as Vector3).normalized()
	var tone: Color = h.tone(e["id"])
	var home: bool = e.has("donus")
	if e["id"] in ["SKL_230", "SKL_233"]:
		var big := 1.15 if e["id"] == "SKL_233" else 0.75
		h.kit.put("disli", Transform3D(Basis(Vector3.UP, h.time * (19.0 if not home else -15.0) + n).scaled(Vector3.ONE * big), at))
		h.fx.now(Fx.SLASH, h.fx.between(at - way * 0.85, at + way * 0.1, 0.34), tone)
		return
	var turn := Basis.looking_at(-way, Vector3.UP) # Modelde uç +Z'dir.
	if home: # Dönerken ucuyla değil, kendi çevresinde döner.
		turn = Basis(Vector3.UP, h.time * -17.0)
	else:
		turn = turn * Basis(Vector3.BACK, h.time * 11.0 + n)
	h.kit.put("ibre", Transform3D(turn.scaled(Vector3.ONE * 1.25), at), Color.WHITE if e["id"] == "SKL_220" else [Color(1.0, 0.75, 1.25), Color(1.3, 1.1, 1.5), Color(1.0, 0.75, 1.25)][n % 3])
	h.fx.now(Fx.SLASH, h.fx.between(at - way * (1.3 if home else 1.7), at + way * 0.45, 0.6), tone, 0.0, 1.0, 0.1 * n)
	h.fx.now(Fx.GLOW, h.fx.flat(at, 1.5), tone, 0.3, 0.6)

## Sarkaç Asa'nın kopan ağırlığı: iki yana salınarak gider, aynı yoldan döner.
func _staff() -> void:
	if not h.main.arsenal_view.arsenal.levels.has("WPN_017"):
		return
	for s: Dictionary in h.main.arsenal_view.arsenal.shots:
		var at: Vector3 = s["pos"]
		var way: Vector3 = (s["vel"] as Vector3).normalized()
		at += way.cross(Vector3.UP) * 0.35 * sin(float(s["left"]) * 12.0)
		h.kit.put("saat", Transform3D((Basis(Vector3.UP, atan2(way.x, way.z)) * Basis(Vector3.RIGHT, 0.9 + 0.35 * sin(h.time * 14.0))).scaled(Vector3.ONE * 0.62), at + Vector3(0, 0.1, 0)))
		h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.5, at, 0.6), h.BRASS)
		h.fx.now(Fx.GLOW, h.fx.flat(at, 1.7), h.BRASS, 0.3, 0.7)

# --- Ağır akan an ---

func _slow(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	if e.has("iz"): # Atlanan saniyenin yeri: kurumayan bir basım.
		h.fx.now(Fx.DIAL, h.fx.flat(at, 2.3), h.COLD, 0.983, 0.6 * clampf(e["left"], 0.0, 1.0))
		return
	var wide: float = h.book.reach(e["id"]) * 2.0
	var on: float = clampf(e["yas"] / 0.35, 0.0, 1.0) * clampf(e["left"] / 0.5, 0.0, 1.0)
	h.fx.now(Fx.HEAVY, h.fx.flat(at, wide), h.COLD, 0.0, on, fmod(absf(at.x) * 0.31, 1.0))
	h.fx.now(Fx.DIAL, h.fx.flat(at, wide * 0.8), h.COLD, 0.25 + tick_of(e["yas"], 1.0) / 60.0, 0.55 * on) # Saniyesi bir saniyeden uzun.
	if randf() < delta * 5.0: # Kalkan toz havada kalır.
		h.out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * wide * 0.46 + Vector3(0, randf_range(0.2, 1.6), 0), Vector3(0, 0.05, 0), 2.2, 0.13, 0.09, Color(h.COLD, 0.9), 1.0)

# --- Kurulanlar ---

func trap(at: Vector3, tall: float, lean: float, glow: float) -> void:
	h.kit.put("kapan_taban", Transform3D(Basis(Vector3.UP, at.x * 3.0).scaled(Vector3.ONE * 1.15), at))
	var tilt := Basis(Vector3.BACK, lean)
	h.kit.put("yay", Transform3D(tilt * Basis.from_scale(Vector3(1.15, tall * 0.22, 1.15)), at + Vector3(0, 0.03, 0)))
	h.kit.put("kapan_kapak", Transform3D(tilt * Basis.from_scale(Vector3.ONE * 1.15), at + tilt * Vector3(0, 0.05 + tall * 0.21, 0)))
	if glow > 0.0:
		h.fx.now(Fx.GEAR, h.fx.flat(at, 1.9), h.BRASS, tick_of(h.time) * 0.06, glow)

func _plate(e: Dictionary) -> void:
	var down: float = clampf(e["yas"] / 0.35, 0.0, 1.0) # Kurulurken plaka bastırılır.
	trap(e["pos"], lerpf(1.6, 0.35, down) + 0.03 * sin(h.time * 3.0), 0.0, (0.35 + 0.2 * sin(h.time * 2.0)) * clampf(e["left"] / 0.4, 0.0, 1.0) * down)

func _guard(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var up: float = 1.0 - pow(1.0 - clampf(e["yas"] / 0.3, 0.0, 1.0), 3.0)
	var worn: float = clampf(e["left"] / 3.0, 0.0, 1.0) # Son üç saniyede başı düşer, sesi yavaşlar.
	recoil[at] = move_toward(float(recoil.get(at, 0.0)), 0.0, delta * 5.0)
	var near: Array[Vector3] = h.book.swarm.nearest(at, h.book.engine.n(e["id"], "menzil_ates"), 1)
	var want: float = atan2(near[0].x - at.x, near[0].z - at.z) if not near.is_empty() else float(_yaw.get(at, 0.0)) + 0.4 * sin(tick_of(h.time, 1.0))
	_yaw[at] = lerp_angle(float(_yaw.get(at, want)), want, minf(delta * (4.0 + 9.0 * worn), 1.0))
	var size := 1.25 * up
	h.kit.put("kule_ayak", Transform3D(Basis(Vector3.UP, at.x).scaled(Vector3.ONE * size), at))
	var head := Basis(Vector3.UP, _yaw[at]) * Basis(Vector3.RIGHT, 0.45 * (1.0 - worn) - 0.28 * recoil[at] + 0.02 * sin(h.time * 31.0) * (1.0 - worn))
	var spot: Vector3 = at + Vector3(0, 0.55 * size + 0.02 * absf(sin(tick_of(h.time) * PI)), 0) - Vector3(sin(_yaw[at]), 0, cos(_yaw[at])) * 0.09 * recoil[at]
	h.kit.put("kule_bas", Transform3D(head.scaled(Vector3.ONE * size), spot))
	h.kit.put("anahtar", Transform3D((head * Basis(Vector3.BACK, tick_of(h.time, 3.0) * lerpf(0.6, 4.0, worn))).scaled(Vector3.ONE * size), spot + head * Vector3(0, 0.16, -0.17) * size))
	h.fx.now(Fx.GLOW, h.fx.facing(spot + head * Vector3(0, 0.2, 0.2) * size, 0.8 + 0.6 * recoil[at]), h.BRASS, 0.1, up * (0.4 + 0.6 * worn))
	h.fx.now(Fx.GEAR, h.fx.flat(at, 1.7), h.BRASS, tick_of(h.time) * 0.05, 0.3 * up)
	if recoil.size() > 12:
		recoil.clear()
		_yaw.clear()

## Büyük Maşa'nın kolu: çark arada durur, kol vuruşa doğru hızlanıp tam vuruşta yerine gelir.
func arm_angle(e: Dictionary) -> float:
	var beat: float = h.book.engine.n(e["id"], "ara")
	var k: float = clampf(1.0 - e["sonraki"] / (beat * 0.62), 0.0, 1.0)
	return PI * (float(e["vurus"]) + k * k * k)

func _escapement(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var reach: float = h.book.reach(e["id"])
	var up: float = 1.0 - pow(1.0 - clampf(e["yas"] / 0.55, 0.0, 1.0), 3.0)
	var sink: float = 1.0 - clampf(e["left"] / 0.5, 0.0, 1.0)
	var beat: float = h.book.engine.n(e["id"], "ara")
	var angle := arm_angle(e)
	var step_: float = float(e["vurus"]) + smoothstep(0.0, 0.18, beat - e["sonraki"])
	var base := at - Vector3(0, 1.4 * (1.0 - up) + 1.6 * sink, 0)
	h.kit.put("cark", Transform3D(Basis(Vector3.UP, -step_ * TAU / 18.0).scaled(Vector3(1.35, 1.25, 1.35)), base))
	var size := reach / 2.35
	h.kit.put("kol", Transform3D(Basis(Vector3.UP, angle).scaled(Vector3(size * lerpf(0.2, 1.0, up), 1.8, size)), base + Vector3(0, 0.95, 0)))
	var rock: float = 0.30 * cos(PI * step_)
	h.kit.put("masa", Transform3D((Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, rock)).scaled(Vector3.ONE * 1.15), base + Vector3(0, 1.95, 0)))
	var rush: float = clampf(1.0 - e["sonraki"] / (beat * 0.62), 0.0, 1.0)
	h.fx.now(Fx.SWEEP, h.fx.flat(at, reach * 2.05), h.STEEL.lerp(h.BRASS, 0.35), fposmod(-angle / TAU, 1.0), up * (1.0 - sink) * (0.25 + 0.75 * rush * rush))
	h.fx.now(Fx.HALO, h.fx.flat(at, reach * 2.0), h.BRASS, 0.0, 0.45 * up * (1.0 - sink))
	h.fx.now(Fx.GLOW, h.fx.facing(base + Vector3(0, 1.75, 0), 1.6), h.BRASS, 0.0, up)
	if randf() < delta * 5.0:
		h.sparks(base + Vector3(0, 1.8, 0), 1, h.BRASS)

## Teneke serçe: kalıcıdır; kurması bitince düşer, altı saniye sonra yeniden kurulur.
func _sparrow(e: Dictionary, delta: float) -> void:
	if e["hal"] == "yumurta": # Yerde yatan oyuncak: anahtarı kendi kendine döner.
		h.kit.put("anahtar", Transform3D(Basis(Vector3.UP, tick_of(e["yas"], 3.0) * 3.0).scaled(Vector3.ONE * 0.8), (e["pos"] as Vector3) + Vector3(0, 0.15, 0)))
		h.fx.now(Fx.GEAR, h.fx.flat(e["pos"], 1.1), h.BRASS, tick_of(h.time) * 0.06, 0.4)
		return
	var clip := "idle"
	var time: float = e["omur"] + 0.37 * e["sira"]
	var high := 1.35 + 0.14 * sin(h.time * 2.1 + e["sira"] * 2.0)
	match e["hal"]:
		"dogus":
			high *= clampf(e["yas"] / 0.55, 0.0, 1.0)
		"olu":
			clip = "die"
			time = e["yas"]
		"vur":
			clip = "attack"
			time = e["yas"]
			high = lerpf(high, 0.85, sin(PI * clampf(e["yas"] / 0.45, 0.0, 1.0)))
		_:
			if e["yuru"] > 0.4:
				clip = "run"
			elif e["omur"] - float(e.get("vuruldu", -9.0)) < 0.3:
				clip = "hit"
				time = e["omur"] - e["vuruldu"]
	if e.get("klip", "") != clip:
		e["onceki"] = e.get("klip", clip)
		e["onceki_an"] = e.get("klip_an", time)
		e["klip"] = clip
		e["gecis"] = 0.0
	e["klip_an"] = time
	e["gecis"] = minf(e.get("gecis", 0.0) + delta * 8.0, 1.0)
	var tint: Color = Color(4.0, 5.0, 6.0, 0) if e["omur"] - float(e.get("vuruldu", -9.0)) < 0.08 else [Color(1, 1, 1, 0), Color(1.15, 1.0, 0.86, 0), Color(0.9, 1.0, 1.15, 0)][e["sira"] % 3]
	var at: Vector3 = e["pos"] + Vector3(0, high, 0)
	h.kit.unit("serce", Transform3D(Basis(Vector3.UP, e["yaw"]).scaled(Vector3.ONE * 1.75), at), clip, time, e["onceki"], e["onceki_an"], e["gecis"], tint)
	h.fx.now(Fx.GLOW, h.fx.facing(at, 0.9), h.BRASS, 0.2, 0.55)
	h.fx.now(Fx.SHADE, h.fx.flat(e["pos"], 0.8), Color.BLACK, 0.0, 0.6)

# --- Kendi üstündekiler ---

## Kurulan yay: göğsünün önünde daralır, sıkıştıkça titrer ve parlar; yerde gideceği yol görünür.
func _winding(e: Dictionary, delta: float) -> void:
	h.rig().held_clip = "wind"
	var hero: Vector3 = h.main.player.position
	var way: Vector3 = e["yon"]
	var power: float = e["guc"]
	h.main.player.face(Vector2(way.x, way.z))
	var at := hero + way * 0.75 + Vector3(0, 1.15, 0)
	var size := lerpf(1.5, 0.75, power) * (1.0 + 0.04 * power * sin(h.time * 70.0))
	h.kit.put("zemberek", Transform3D((h.fx._face * Basis(Vector3.RIGHT, PI / 2.0) * Basis(Vector3.UP, -tick_of(e["yas"], 7.0) * 5.0)).scaled_local(Vector3.ONE * size), at))
	h.fx.now(Fx.GLOW, h.fx.facing(at, 1.0 + 2.0 * power), h.BRASS.lerp(Color(1.0, 0.95, 0.8), power), 0.0, 0.4 + 0.6 * power)
	h.fx.now(Fx.GEAR, h.fx.flat(hero, lerpf(3.6, 2.0, power)), h.BRASS, -tick_of(e["yas"], 7.0) * 0.3, 0.3 + 0.7 * power)
	var long: float = h.book.stats.value("alan", float(h.book.skills[e["id"]]["birak"]["uzunluk"]))
	for side: float in [-0.8, 0.8]:
		var off := way.cross(Vector3.UP) * side + Vector3(0, 0.14, 0)
		h.fx.now(Fx.SLASH, h.fx.between(hero + off + way * 0.8, hero + off + way * lerpf(2.0, long, power), 0.16), h.BRASS, 0.2, 0.35 + 0.5 * power)
	if power >= 1.0 and randf() < delta * 20.0:
		h.sparks(at, 1, h.BRASS, Vector3.UP)

func _boost(e: Dictionary, delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var fade: float = clampf(e["left"] / 0.4, 0.0, 1.0)
	match e["id"]:
		"SKL_226": # Ödünç Zaman: ayağının altındaki ibre hızlı döner; ardında kendi hâlleri kalır. Sonuna doğru kadran kızarır.
			var due: float = clampf(1.5 - e["left"], 0.0, 1.0)
			h.fx.now(Fx.DIAL, h.fx.flat(hero, 2.8), h.COLD.lerp(Color(1.0, 0.4, 0.3), due), fposmod(h.time * 1.6, 1.0), 0.85 * fade)
			if h.main.player.steer.length() + Input.get_vector("move_left", "move_right", "move_up", "move_down").length() > 0.1:
				var way := Vector3(h.main.player.facing.x, 0, h.main.player.facing.y)
				for side: float in [-0.35, 0.35]:
					var from: Vector3 = hero - way * 1.9 + way.cross(Vector3.UP) * side
					h.fx.now(Fx.SLASH, h.fx.between(from + Vector3(0, 0.5, 0), from + way * 1.7 + Vector3(0, 0.55, 0), 0.32), h.COLD, 0.2 + 0.2 * sin(h.time * 14.0 + side * 9.0), 0.9, side)
				if randf() < delta * 7.0:
					h.ghost.leave(0.3, h.COLD)
		"SKL_240":
			h.fx.now(Fx.REWIND, h.fx.flat(hero, 2.6), h.SORRY, 0.5 + 0.2 * sin(h.time * 1.3), 0.5 * fade)
		"SKL_247":
			h.fx.now(Fx.DIAL, h.fx.flat(hero, 3.0), h.BRASS, 0.967, 0.8 * fade)
			h.fx.now(Fx.HALO, h.fx.flat(hero, 3.6), h.BRASS, 0.0, 0.8 * fade)
			if randf() < delta * 8.0:
				h.motes(hero, 1, h.BRASS, 0.6)
