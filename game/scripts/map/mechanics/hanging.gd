extends "res://game/scripts/map/mechanics/kind.gd"
## Asılı dalga (GDD 17): şehrin üstüne inerken durmuş su parçası. Altına girince ağırlaşır, iner, savurur ve bütün ateşleri söndürür; canavarı da vurur.
## Hazırlık: gölge koyulaşır, damla sıklaşır. An: iner. Çevre: fener söner, balık sıçrar. İz: yerde ayna. Ses: inleyen su, gövde, köpük, çırpınan kuyruk.
## Dakika hep aynı dakikadır: su birkaç saniye sonra damla damla yerine döner. Yere inen ağır yetenek de dalgayı indirir.

const Status := preload("res://game/scripts/skills/status.gd")
const HANG := 4.7
const FOAM := Color(0.86, 1.0, 0.97)
const DEEP := Color(0.25, 0.8, 0.8)
const DROP_TIME := 0.24
const HEAVY := 0.7 ## Bundan dar darbe (mermi) dalgayı indirmez, yalnız uğuldatır.

var sites: Array[Dictionary] = [] ## {"at", "r", "hal": "" | "uyari" | "iner" | "yerde" | "toplanir", "t", "su", "golge", "titrer"}

func place() -> void:
	paint(land, "asili_su", 1.0)
	paint(land, "birikinti", 2.0)
	for tile in land.pick(rng, int(cfg["sayi"]), 6.0, func(t: int) -> bool: return land.room.grid.neighbors(t).filter(land.free_tile).size() >= 4):
		var at: Vector3 = land.room.tile_center(tile)
		land.keep(tile)
		sites.append({"at": at, "r": float(cfg["yaricap"]), "hal": "", "t": 0.0, "titrer": 0.0, "tohum": rng.randf(), "yon": rng.randf() * TAU,
			"su": put(land, "asili_su", at + Vector3(0, HANG, 0)), "golge": put(land, "birikinti", at + Vector3(0, 0.02, 0)), "balik": fish(land, at)})
		_pose(sites[-1])

func clear() -> void:
	sites.clear()

## Saydam suyun katmanı: ağ bölgenin takımındaki parçadır, boyası aynı atlas.
static func paint(where: Node3D, part: String, kind: float) -> void:
	if where.room.painted == null or where.room.painted.layers._sets.has(part):
		return
	var mat: ShaderMaterial = (load("res://game/scripts/map/air.gd") as GDScript).shader("su")
	var models: GDScript = where.room.painted.layers.Models
	mat.set_shader_parameter("renk", (models.paint("sehir") as ShaderMaterial).get_shader_parameter("renk"))
	mat.set_shader_parameter("tur", kind)
	mat.render_priority = -1 if kind > 1.5 else 1
	where.room.painted.layers.define(part, models.mesh("MDL_090:" + part), mat)

static func put(where: Node3D, part: String, at: Vector3, basis := Basis.IDENTITY) -> Dictionary:
	if where.room.painted == null:
		return {}
	var layers: Node3D = where.room.painted.layers
	return layers.add(part, at, basis, Color(0, 0, 0.01), layers.cell_of(at))

## Takımın tek balığı; görünmezken ufacıktır.
static func fish(where: Node3D, at: Vector3) -> Dictionary:
	if where.room.painted == null:
		return {}
	return where.room.painted.layers.add("balik", at, Basis.from_scale(Vector3.ONE * 0.001), Color.WHITE, where.room.painted.layers.cell_of(at))

static func show(where: Node3D, item: Dictionary, at: Vector3, basis: Basis, tone: Color) -> void:
	if not item.is_empty():
		item["renk"] = tone
		where.room.painted.layers.move(item, Transform3D(basis, at))

func tick(delta: float) -> void:
	for c in sites:
		var near := near_hero(c["at"], 22.0)
		if not near and c["hal"] == "":
			continue
		c["t"] += delta
		c["titrer"] = maxf(c["titrer"] - delta, 0.0)
		match c["hal"]:
			"":
				if land.flat(land.player.position, c["at"]) < c["r"] * 0.8 and not land.player.is_dashing():
					_warn(c, float(cfg["uyari"]))
			"uyari":
				if c["t"] >= c["sure"]:
					_go(c, "iner")
			"iner":
				if c["t"] >= DROP_TIME:
					_land(c)
			"yerde":
				if c["t"] >= float(cfg["kalir"]):
					_go(c, "toplanir")
			"toplanir":
				if c["t"] >= float(cfg["toplanir"]):
					_go(c, "")
		_pose(c)

func _go(c: Dictionary, state: String) -> void:
	c["hal"] = state
	c["t"] = 0.0

func _warn(c: Dictionary, time: float) -> void:
	_go(c, "uyari")
	c["sure"] = time
	land.say("dalga_gerilir", c["at"])

func _pose(c: Dictionary) -> void:
	var r: float = c["r"]
	var t: float = c["t"]
	var high := HANG + 0.12 * sin(t * 0.8 + c["tohum"] * 6.0)
	var wide := 1.0
	var tall := 1.0
	var dark := 0.0
	var mirror := 0.0
	var stir: float = 0.12 + 0.6 * c["titrer"]
	match c["hal"]:
		"uyari":
			var k: float = clampf(t / c["sure"], 0.0, 1.0)
			dark = k
			stir += 0.7 * k
			high -= 0.75 * k * k
			tall = 1.0 + 0.55 * k * k
			wide = 1.0 - 0.12 * k
		"iner":
			var k: float = clampf(t / DROP_TIME, 0.0, 1.0)
			dark = 1.0
			stir = 1.0
			high = lerpf(HANG - 0.75, 0.35, k * k)
			tall = 1.5 - 0.9 * k
			wide = 0.88 + 0.35 * k
		"yerde":
			mirror = 1.0
			tall = maxf(0.6 - t * 3.0, 0.0)
			wide = 1.23 + t
			high = 0.2
		"toplanir":
			var k: float = clampf(t / float(cfg["toplanir"]), 0.0, 1.0)
			mirror = 1.0 - k
			tall = smoothstep(0.15, 1.0, k)
			wide = tall
	var turn := Basis(Vector3.UP, c["yon"])
	show(land, c["su"], c["at"] + Vector3(0, high, 0), turn.scaled(Vector3(r * wide, r * tall, r * wide) if tall > 0.02 else Vector3.ONE * 0.001), Color(dark, minf(stir, 1.0), c["tohum"]))
	var spread: float = r * (0.95 if mirror < 0.5 else minf(1.0 + t * 0.1, 1.12))
	show(land, c["golge"], c["at"] + Vector3(0, 0.05, 0), turn.scaled(Vector3(spread, 1.0, spread)), Color(dark, mirror, c["tohum"]))

	_flop(c)

## Suyla gelen balık taşta çırpınır; su geri dönünce onunla gider.
func _flop(c: Dictionary) -> void:
	if (c["balik"] as Dictionary).is_empty():
		return
	var t: float = c["t"]
	if c["hal"] != "yerde": # Suyun içinde ağır ağır döner.
		var high: float = (c["su"]["yer"] as Transform3D).origin.y
		var near: float = smoothstep(0.4, 1.0, t / float(cfg["toplanir"])) if c["hal"] == "toplanir" else 1.0
		var way: float = c["yon"] + Time.get_ticks_msec() * 0.0004
		land.room.painted.layers.move(c["balik"], Transform3D(Basis(Vector3.UP, way).scaled(Vector3.ONE * maxf(1.5 * near, 0.001)), c["at"] + Vector3(sin(way) * 0.9, high + 0.9, cos(way) * 0.9)))
		return
	var beat := t * 5.2
	var hop: float = absf(sin(beat)) * maxf(0.75 - t * 0.13, 0.12)
	var basis := Basis(Vector3.UP, c["yon"] + floorf(beat / PI) * 1.9) * Basis.from_euler(Vector3(1.35, 0, sin(beat * 2.0) * 0.5))
	land.room.painted.layers.move(c["balik"], Transform3D(basis.scaled(Vector3.ONE * 1.15), c["at"] + Vector3(0.7, 0.14 + hop, 0.5)))

func _land(c: Dictionary) -> void:
	_go(c, "yerde")
	var at: Vector3 = c["at"]
	var r: float = c["r"]
	land.say("dalga_iner", at)
	land.say("balik_cirpinir", at + Vector3(0.6, 0, 0.4))
	land.did.emit("dalga_indi", at, {"yari": r})
	var hero: Node3D = land.player
	if land.flat(hero.position, at) < r:
		Status.end(hero.fx, "yanik")
		if not hero.is_dashing():
			if hero.health.invulnerable <= 0.0:
				hero.health.damage(float(cfg["hasar"]) * land.swarm.damage_power, 0.6)
			hero.push = _away(hero.position, at) * float(cfg["savurma"])
	var s: RefCounted = land.swarm
	for i: int in range(s.count() - 1, -1, -1):
		if s.falling[i] > 0.0 or land.flat(s.pos[i], at) >= r:
			continue
		Status.end(s.fx[i], "yanik")
		var to: Vector3 = s.pos[i] + _away(s.pos[i], at) * 1.4
		if s.boss_index() != i and land.ground(to) and not land.room.is_blocked(to):
			s.pos[i] = to
		s.hit(i, float(cfg["canavar"]) * s.power)
	_quench(at, r)
	_splash(at, r)

func _away(from: Vector3, at: Vector3) -> Vector3:
	var way := Vector3(from.x - at.x, 0, from.z - at.z)
	return way.normalized() if way.length() > 0.1 else Vector3.BACK

## Suyun değdiği fener ve mum söner; yerdeki süs ıslanıp sarsılır.
func _quench(at: Vector3, r: float) -> void:
	var w: Node3D = land.ruin()
	if w == null:
		return
	for prop: Dictionary in w.breakables.near(at, r + 0.4):
		if w.breakables.gap(prop, at) > r:
			continue
		match w.breakables.kind_of(prop):
			"fener":
				w.breakables.douse(prop, 0.5)
			"mumlar":
				w.breakables.snuff(prop)
	w.breakables.strike(at, r * 0.7, float(cfg["guc"]), Vector3.INF, true)
	w.shake.emit(0.34)

func _splash(at: Vector3, r: float) -> void:
	var s: Node3D = land.stage()
	if s == null or not s.seen(at, 20.0):
		return
	s.gust(at, r * 2.4, 1.3)
	s.flash(at + Vector3(0, 1.2, 0), DEEP, 2.6, 0.4, r * 2.2)
	for n in 12: # Halka olup kalkan su dilleri
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + rng.randf() * 0.6) / 12.0)
		s.sprites.fly(Sprites.TONGUE + n % 2, Sprites.FACE, at + way * r * 0.55 + Vector3(0, 0.35, 0), way * r * 1.5 + Vector3(0, 2.6, 0), 0.6, 1.3, 1.9, Color(FOAM, 0.75), 0.35, 6.0, 1.4)
	s.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.7, 0), 12, 6.5, 0.9, 0.16, FOAM, 0.6, 9.0)
	s.puff(at, 6, r * 0.7, 0.4, Color(0.8, 1.0, 0.97))
	s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, 0.16, 0), Vector3.ZERO, 0.55, 1.2, r * 2.7, FOAM, 0.5)
	s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 3, 3.6, 2.2, 0.3, Color(0.8, 0.9, 0.86), 0.05, 3.0, Vector3.ZERO, 1.4) # Suyun taşıdığı mektuplar

## Ağır darbe dalgayı erken indirir; yanan şey altında kısa süre bekler ve söner.
func blow(at: Vector3, radius: float) -> void:
	for c in sites:
		if c["hal"] != "" or land.flat(at, c["at"]) >= c["r"] * 0.7:
			continue
		if radius >= HEAVY:
			_warn(c, float(cfg["erken"]))
		elif c["titrer"] <= 0.0:
			c["titrer"] = 1.0
			_drip(c)

func affects(at: Vector3) -> Dictionary:
	for c in sites:
		if c["hal"] in ["uyari", "iner"] and land.flat(at, c["at"]) < c["r"]:
			return {"dalga": true}
	return {}

func _drip(c: Dictionary) -> void:
	var s: Node3D = land.stage()
	if s == null:
		return
	var a := rng.randf() * TAU
	var spot: Vector3 = c["at"] + Vector3(cos(a), 0, sin(a)) * c["r"] * 0.75 * sqrt(rng.randf())
	s.sprites.fly(Sprites.DROP, Sprites.STREAK, spot + Vector3(0, HANG - 0.7, 0), Vector3(0, -1.0, 0), 0.72, 0.2, 0.2, FOAM, 0.7, 13.0)
	s.later(0.72, func() -> void: s.sprites.fly(Sprites.RIPPLE, Sprites.FLAT, spot + Vector3(0, 0.14, 0), Vector3.ZERO, 0.6, 0.15, 0.8, FOAM, 0.6))

func draw(s: Node3D, delta: float) -> void:
	for c in sites:
		if not s.seen(c["at"], 18.0):
			continue
		var at: Vector3 = c["at"]
		var r: float = c["r"]
		c["damla"] = float(c.get("damla", 0.0)) - delta
		match c["hal"]:
			"", "uyari":
				var k: float = clampf(c["t"] / c["sure"], 0.0, 1.0) if c["hal"] == "uyari" else 0.0
				if c["damla"] <= 0.0:
					c["damla"] = rng.randf_range(1.1, 2.4) if k == 0.0 else lerpf(0.22, 0.05, k)
					_drip(c)
				if k > 0.0: # Turuncu halka: tehlikenin rengi. Dıştan içe kapanır.
					s.sprites.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.15, 0), r * 2.1, 0.0, Color(1.0, 0.55, 0.16, 0.45 + 0.5 * k), 0.8)
					s.sprites.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.15, 0), r * 2.1 * (1.0 - k), 0.0, Color(1.0, 0.62, 0.2, 0.7), 0.8)
			"yerde":
				if c["damla"] <= 0.0:
					c["damla"] = 0.5
					s.sprites.fly(Sprites.RIPPLE, Sprites.FLAT, at + Vector3(rng.randf_range(-1, 1), 0.14, rng.randf_range(-1, 1)) * Vector3(r * 0.6, 1, r * 0.6), Vector3.ZERO, 0.9, 0.2, 1.3, FOAM, 0.4)
			"toplanir":
				if c["damla"] <= 0.0: # Damlalar geri çıkar: dakika yeniden başlıyor.
					c["damla"] = 0.05
					var a := rng.randf() * TAU
					var out: float = r * sqrt(rng.randf()) * 0.9
					s.sprites.fly(Sprites.DROP, Sprites.STREAK, at + Vector3(cos(a) * out, 0.15, sin(a) * out), Vector3(0, 4.6, 0), 0.9, 0.16, 0.16, FOAM, 0.7)
