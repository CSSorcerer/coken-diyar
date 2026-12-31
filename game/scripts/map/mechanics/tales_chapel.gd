extends RefCounted
## Son Posta kasabasından kalanlar (GDD 16): yosunun yuttuğu şapel çanı (15) ve sır dinleyen çeşme (16). Yerlerini tales_forest.gd seçer.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const WATER := Color(0.45, 0.8, 1.0)
const SPREAD := 3.4 ## Sessiz halkanın vardığı yer (m).
const LIFE := 1.9 ## Halkanın ömrü (sn).
const POOL := 0.53 ## Çeşmenin su yüzü (m).

var t: RefCounted ## tales.gd
var bells: Array[Dictionary] = []
var wells: Array[Dictionary] = []

func raise(what: String, at: Vector3) -> void:
	if what == "CAN":
		_bell(at)
	else:
		_well(at)

func clear() -> void:
	for one in wells:
		if is_instance_valid(one["harf"]):
			one["harf"].queue_free()

# --- 15: çan ---

func _bell(at: Vector3) -> void:
	var body: Dictionary = t.land.prop("MDL_156:can_yosun", at, t.rng.randf_range(-0.3, 0.3), 1.15)
	t.tale.dim(t, body["parca"], 0.75) # Tunç yosunun içinde donuk durur.
	t.land.room.solids.add(at, 0.72)
	var one := {"at": at, "yama": [], "t": -1.0, "sayi": 0}
	for n in 10:
		var spot: Vector3 = at + Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + t.rng.randf() * 0.6) / 10.0) * t.rng.randf_range(1.15, 3.0)
		if t.land.ground(spot):
			var pose := Transform3D(Basis(Vector3.UP, t.rng.randf() * TAU).scaled(Vector3.ONE * t.rng.randf_range(0.8, 1.35)), spot)
			one["yama"].append({"at": spot, "poz": pose, "parca": t.lay("MDL_156:yosun_yama", pose), "kuru": 0.0})
	bells.append(one)
	t.add("CAN", at + Vector3(0, 0, 0.95), func(_s: Dictionary) -> void: _knock(one), func() -> bool: return one["t"] < 0.0)

## Ses çıkmaz: yer titrer, sudaki gibi halkalar yayılır, değdiği yosun kurur.
func _knock(one: Dictionary) -> void:
	if one["t"] >= 0.0:
		return
	one["t"] = 0.0
	one["sayi"] += 1
	t.tell("TALE_CAN_%d" % mini(one["sayi"], 2))
	var s: Node3D = t.land.stage()
	if s:
		s.shaken.emit(0.12)
		s.gust(one["at"], SPREAD, 0.7, LIFE)
		s.puff(one["at"] + Vector3(0, 0.5, 0.3), 3, 0.5, 0.25)

func _ring(one: Dictionary, delta: float) -> void:
	if one["t"] >= 0.0:
		one["t"] += delta
		var reach := SPREAD * sqrt(clampf(float(one["t"]) / LIFE, 0.0, 1.0))
		for patch: Dictionary in one["yama"]:
			if patch["kuru"] == 0.0 and t.land.flat(patch["at"], one["at"]) < reach:
				patch["kuru"] = 0.01
				var s: Node3D = t.land.stage()
				if s:
					s.sprites.burst(Sprites.MOSS, Sprites.TUMBLE, patch["at"] + Vector3(0, 0.1, 0), 2, 0.9, 0.9, 0.16, Color(0.8, 0.75, 0.5), 0.0, 4.0)
		if one["t"] >= LIFE:
			one["t"] = -1.0
			t.land.say("damla", one["at"])
	for patch: Dictionary in one["yama"]:
		if patch["kuru"] > 0.0 and patch["kuru"] < 1.0: # Kurur: söner, büzülür; bir daha yeşermez.
			patch["kuru"] = minf(patch["kuru"] + delta / 1.4, 1.0)
			var k: float = patch["kuru"]
			var pose: Transform3D = patch["poz"]
			patch["parca"]["yer"] = Transform3D(pose.basis * Basis.from_scale(Vector3(1.0 - 0.25 * k, 1.0 - 0.55 * k, 1.0 - 0.25 * k)), pose.origin)
			t.tale.dim(t, patch["parca"], 1.0 - 0.6 * k)

# --- 16: çeşme ---

func _well(at: Vector3) -> void:
	t.land.prop("MDL_156:cesme", at, t.rng.randf_range(-0.15, 0.15), 1.05)
	t.land.room.solids.add(at, 1.0)
	var mark := Label3D.new() # Suda adın baş harfi: yalnız dinlerken görünür.
	var hero: RefCounted = t.land.main.hero
	var name_: String = hero.title if hero.title != "" else t.land.tr(t.land.main.class_id + "_NAME")
	mark.text = name_.left(1).to_upper()
	mark.font_size = 120
	mark.pixel_size = 0.0065
	mark.outline_size = 0
	mark.shaded = false
	mark.rotation = Vector3(-PI * 0.5, 0, 0)
	mark.position = at + Vector3(0.05, POOL + 0.02, 0.5)
	mark.visible = false
	t.land.add_child(mark)
	var one := {"at": at, "harf": mark, "durus": 0.0, "goster": -1.0, "sus": 0.0}
	wells.append(one)
	t.add("CESME", at + Vector3(0, 0, 1.25), func(_s: Dictionary) -> void: _lean(one), func() -> bool: return one["goster"] < 0.0)

func _lean(one: Dictionary) -> void:
	one["goster"] = 0.0
	one["sus"] = 9.0
	t.land.say("damla", one["at"])
	t.tell("SIGN_04")

## Son alınan görevin sözü; hiç görev yoksa çeşmenin kendi cümlesi.
func _secret() -> String:
	var q: RefCounted = t.land.main.quests
	var last := ""
	for id: String in q.state:
		if q.status(id) in ["aktif", "hazir"] or last == "" or not q.status(last) in ["aktif", "hazir"]:
			last = id
	for tail: String in ["_TALK", "_WAIT"]:
		if last != "" and t.land.tr(last + tail) != last + tail:
			return t.land.tr(last + tail)
	return t.land.tr("TALE_CESME_BOS")

func _listen(one: Dictionary, delta: float) -> void:
	one["sus"] = maxf(one["sus"] - delta, 0.0)
	var near: bool = t.land.flat(one["at"], t.land.player.position) < 2.5
	one["durus"] = one["durus"] + delta if near else 0.0
	if one["durus"] > 1.6 and one["sus"] <= 0.0: # Yanında duranın son işini mırıldanır.
		one["sus"] = 24.0
		one["goster"] = 0.0
		t.land.say("fisilti", one["at"])
		t.land.main.get_node("Emanetler").tell(t.land.tr("TALE_CESME") % _secret())
	if one["goster"] >= 0.0:
		one["goster"] += delta / 3.4
		if one["goster"] >= 1.0:
			one["goster"] = -1.0
		var mark: Label3D = one["harf"]
		mark.visible = one["goster"] >= 0.0
		var k := sin(clampf(one["goster"], 0.0, 1.0) * PI)
		mark.modulate = Color(0.85, 0.97, 1.0, k)
		mark.scale = Vector3(1.0 + 0.06 * sin(t.clock * 5.0), 1.0 + 0.06 * sin(t.clock * 4.1 + 1.0), 1.0)

# --- Her kare ---

func blow(at: Vector3, radius: float) -> void:
	for one in bells:
		if t.land.flat(one["at"], at) < radius + 0.7:
			_knock(one)

func tick(delta: float) -> void:
	for one in bells:
		if t.near_hero(one["at"], 14.0):
			_ring(one, delta)
	for one in wells:
		if t.near_hero(one["at"], 12.0):
			_listen(one, delta)

func draw(s: Node3D, delta: float) -> void:
	for one in bells:
		if one["t"] < 0.0 or not s.seen(one["at"], 14.0):
			continue
		for n in 3:
			var k := float(one["t"]) / LIFE - n * 0.16
			if k > 0.0:
				s.sprites.now(Sprites.RIPPLE, Sprites.FLAT, one["at"] + Vector3(0, 0.13 + 0.01 * n, 0), SPREAD * 2.0 * sqrt(minf(k, 1.0)), 0.0, Color(WATER, 0.75 * (1.0 - minf(k, 1.0))), 0.8, 0.0)
	for one in wells:
		if not s.seen(one["at"], 13.0):
			continue
		var wake: float = sin(clampf(one["goster"], 0.0, 1.0) * PI) if one["goster"] >= 0.0 else 0.0
		var pool: Vector3 = one["at"] + Vector3(0, POOL, 0.35)
		s.sprites.now(Sprites.GLOW, Sprites.FLAT, pool + Vector3(0, 0.03, 0), 1.5 + 0.3 * wake, 0.0, Color(WATER, 0.25 + 0.06 * sin(t.clock * 1.4) + 0.25 * wake), 1.0, 0.0)
		var k := fposmod(t.clock * 0.45, 1.0)
		s.sprites.now(Sprites.RIPPLE, Sprites.FLAT, pool + Vector3(0, 0.02, 0), 0.25 + 1.1 * k, 0.0, Color(WATER, 0.5 * (1.0 - k)), 0.6, 0.0)
		if wake > 0.2 and s.rng.randf() < delta * 5.0: # Fısıltı kulağa doğru harf harf çıkar.
			s.sprites.fly(Sprites.RUNE + s.rng.randi_range(0, 1), Sprites.FACE, pool + Vector3(s.rng.randf_range(-0.4, 0.4), 0.05, 0), Vector3(0, 0.55, -0.12), 1.5, 0.16, 0.1, Color(WATER, 0.9), 1.0)
