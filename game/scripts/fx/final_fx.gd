extends RefCounted
## "Final Notice" güçlerinin görüntüsü ve sesi (GDD 15, 19). Kuralı değiştirmez: combat/powers_final.gd'yi okur, olay atlasıyla çizer (çizim çağrısı eklemez).
## Ortak dil: siyah kenarlı kâğıt. Süresi olan her şeyin çevresinde daralan bir halka vardır; dolunca damga iner, yerde iz kalır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const PAPER := Color(0.96, 0.92, 0.82)
const INK := Color(0.02, 0.02, 0.035)
const LAMP := Color(1.0, 0.76, 0.4)
const RED := Color(0.9, 0.16, 0.1)
const COLD := Color(0.62, 0.74, 0.95)
const MOST := 8 ## Bir karede çizilen ihtar.

var s: Node3D ## Olay sahnesi (stage.gd).
var final: RefCounted
var swarm: RefCounted
var _returns: Array[Dictionary] = [] ## Yerde bekleyen iade damgaları: {"at", "left", "tam"}.

func start() -> void:
	swarm = s.main.swarm_view.swarm

func enter() -> void:
	_returns.clear()

func tick(delta: float) -> void:
	if final == null: # Savaş bizden sonra kurulmuş olabilir.
		var war: Node = s.main.arsenal_view.get_node_or_null("Savas")
		if war == null:
			return
		final = war.powers.final
		final.did.connect(_did)
	if not s.field():
		return
	_notices()
	_ledger()
	_address()
	_doors()
	_sent_back(delta)
	_round()

func _tall(i: int) -> float:
	return 0.75 * float(swarm.look[i].get("size", 1.25))

## Daralan süre halkası: `full` 1'den 0'a iner.
func _clock(at: Vector3, wide: float, full: float, tint: Color, mode := Sprites.FLAT) -> void:
	s.sprites.now(Sprites.RING, mode, at, wide, wide, Color(tint, 0.35), 1.0)
	s.sprites.now(Sprites.RING, mode, at, wide * lerpf(0.25, 1.0, full), wide, Color(tint, 0.95), 1.0)

# --- Sürenler ---

## İhtar: baş üstünde siyah kenarlı zarf; kenarı süre doldukça kızarır, sona doğru titrer.
func _notices() -> void:
	var out: Sprites = s.sprites
	var shown := 0
	for i: int in swarm.count():
		if not swarm.mind[i].has("ihtar") or shown >= MOST or not s.seen(swarm.pos[i], 13.0):
			continue
		shown += 1
		var n: Dictionary = swarm.mind[i]["ihtar"]
		var full := clampf(n["left"] / final._num("son_ihtar", "sure"), 0.0, 1.0)
		var at: Vector3 = swarm.pos[i] + Vector3(0, _tall(i) * 2.0 + 0.55, 0)
		var shake := sin(out.clock * 34.0) * 0.12 * smoothstep(0.35, 0.0, full)
		out.now(Sprites.GLOW, Sprites.FACE, at, 1.5, 1.5, Color(LAMP.lerp(RED, 1.0 - full), 0.55), 1.0)
		out.now(Sprites.ENVELOPE, Sprites.FACE, at, 0.86, 0.86, INK, 0.0, shake)
		out.now(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 0.02, 0.05), 0.66, 0.66, PAPER, 0.75, shake)
		_clock(swarm.pos[i] + Vector3(0, 0.12, 0), 2.3, full, PAPER.lerp(RED, 1.0 - full))

## İmza bekleyen yara: ayak ucunda noktalı imza çizgisi, çevrede dönen fişler. Durunca kalem çizgiyi doldurur.
func _ledger() -> void:
	if final.owed <= 0.0:
		return
	var out: Sprites = s.sprites
	var at: Vector3 = s.hero()
	var full := clampf(final.owed_left / maxf(final._num("imza_bekler", "sure"), 0.1), 0.0, 1.0)
	var slips := clampi(ceili(final.owed / s.main.player.health.max_hp * 12.0), 1, 6)
	for n in slips:
		var a: float = out.clock * 1.5 + TAU * n / slips
		var spot := at + Vector3(cos(a) * 0.95, 1.05 + sin(a * 2.0) * 0.12, sin(a) * 0.95)
		out.now(Sprites.LETTER, Sprites.FACE, spot, 0.46, 0.46, INK, 0.0, a * 0.3)
		out.now(Sprites.LETTER, Sprites.FACE, spot + Vector3(0, 0, 0.04), 0.36, 0.36, PAPER.lerp(RED, (1.0 - full) * 0.8), 0.8, a * 0.3)
	_clock(at + Vector3(0, 0.12, 0), 3.0, full, RED.lerp(PAPER, full))
	var done := clampf(final.pen / maxf(final._num("imza_bekler", "dur"), 0.1), 0.0, 1.0)
	for n in 7: # İmza çizgisi: yazılan yeri parlar.
		var lit := float(n) / 7.0 < done
		out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(-0.9 + n * 0.3, 0.14, 1.15), 0.34, 0.34, Color(LAMP if lit else PAPER, 1.0 if lit else 0.4), 1.0)
	if done > 0.0:
		out.now(Sprites.FEATHER, Sprites.FACE, at + Vector3(-0.9 + done * 1.8, 0.4 + absf(sin(out.clock * 22.0)) * 0.08, 1.15), 0.62, 0.62, Color.WHITE, 0.6, 0.6)

## Eski adres: siyah kenarlı zarf, kahramanın solgun gölgesi ve süre halkası.
func _address() -> void:
	if swarm.decoy == Vector3.INF:
		return
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.decoy
	var full := clampf(final.hidden / maxf(final._num("adressiz", "sure"), 0.1), 0.0, 1.0)
	out.now(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 0.95, 0), 1.9, 1.9, Color(COLD, 0.5 + 0.15 * sin(out.clock * 9.0)), 1.0)
	var sway := sin(out.clock * 3.0) * 0.12
	out.now(Sprites.BEAM, Sprites.STAND, at, 0.7, 4.4, Color(COLD, 0.85), 1.0) # Kalabalığın üstünden de görünsün.
	out.now(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 2.75, 0), 1.0, 1.0, INK, 0.0, sway)
	out.now(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 2.77, 0.05), 0.78, 0.78, COLD.lightened(0.4), 0.8, sway)
	_clock(at + Vector3(0, 0.12, 0), 2.6, full, COLD)
	out.now(Sprites.RING, Sprites.FLAT, s.hero() + Vector3(0, 0.12, 0), 1.5, 1.5, Color(COLD, 0.45), 1.0, out.clock)

## Çalınan kapı: canavarın başında bir ya da iki tokmak izi; üçüncüsünün yeri boş durur.
func _doors() -> void:
	if not final._doors:
		return
	var out: Sprites = s.sprites
	for i: int in swarm.count():
		var calls := int(swarm.mind[i].get("kapi", 0))
		if calls == 0 or not s.seen(swarm.pos[i], 13.0):
			continue
		var at: Vector3 = swarm.pos[i] + Vector3(0, _tall(i) * 2.0 + 0.45, 0)
		for n in 3:
			var spot := at + Vector3((n - 1) * 0.36, 0, 0)
			out.now(Sprites.GLOW, Sprites.FACE, spot, 0.5, 0.5, Color(LAMP, 0.9 if n < calls else 0.0), 1.0)
			out.now(Sprites.COIN, Sprites.FACE, spot, 0.3, 0.3, Color(1.3, 1.0, 0.6) if n < calls else Color(0.12, 0.1, 0.1), 0.5 if n < calls else 0.0)
		out.now(Sprites.RING, Sprites.FLAT, swarm.pos[i] + Vector3(0, 0.12, 0), 1.7, 1.7, Color(LAMP, 0.3 * calls), 1.0)

## İade: yerde dönerek kapanan damga; kalkanın ayağında mühür kalır.
func _sent_back(delta: float) -> void:
	var out: Sprites = s.sprites
	for n in range(_returns.size() - 1, -1, -1):
		var r := _returns[n]
		r["left"] -= delta
		if r["left"] <= 0.0:
			_returns.remove_at(n)
			continue
		var full: float = r["left"] / r["tam"]
		out.now(Sprites.SIGIL, Sprites.FLAT, r["at"] + Vector3(0, 0.13, 0), 2.6, 2.6, Color(RED, 1.0 - full * 0.6), 1.0, full * 4.0)
		_clock(r["at"] + Vector3(0, 0.12, 0), 3.4, full, RED)
		out.now(Sprites.ENVELOPE, Sprites.FACE, r["at"] + Vector3(0, 0.3 + (1.0 - full) * 1.2, 0), 0.8, 0.8, PAPER, 0.8, full * 9.0)
	if final.p.has("geri_doner"):
		for i: int in swarm.count():
			if swarm.mind[i].has("iade") and s.seen(swarm.pos[i], 13.0):
				out.now(Sprites.SIGIL, Sprites.FLAT, swarm.pos[i] + Vector3(0, 0.13, 0), 2.4, 2.4, Color(RED, 0.75), 1.0, out.clock * 0.4)

## Son sefer: ayak altında akan mesai saati. Kapanınca gişe kepengi gibi kara halka.
func _round() -> void:
	if final.term == 0 or final.term == 3:
		return
	var out: Sprites = s.sprites
	var at: Vector3 = s.hero() + Vector3(0, 0.12, 0)
	var late: bool = final.term == 2
	var full := clampf(final.term_left / maxf(final._num("son_sefer", "gecikme" if late else "sure"), 0.1), 0.0, 1.0)
	if late:
		out.now(Sprites.MIST, Sprites.FLAT, at, 3.4, 3.4, Color(INK, 0.8), 0.0, out.clock * 0.3)
		_clock(at, 2.6, full, COLD.darkened(0.35))
		return
	_clock(at, 3.4, full, LAMP.lerp(RED, smoothstep(0.3, 0.0, full)))
	var way := Vector3.RIGHT.rotated(Vector3.UP, full * TAU + PI * 0.5) # Yelkovan bir turda süreyi bitirir.
	out.now(Sprites.TRAIL, Sprites.STREAK, at + way * 0.8, 1.9, 1.0, Color(LAMP.lightened(0.3), 1.0), 1.0, 0.0, way)
	if s.rng.randf() < 0.12:
		out.fly(Sprites.SPARK, Sprites.FACE, at + way * 1.5, Vector3(0, 1.3, 0), 0.7, 0.24, 0.05, Color(LAMP, 1.0), 1.0)

# --- Olaylar ---

func _say(event: String, at: Vector3) -> void:
	s.main.get_node("/root/Audio").event(event, at)

## Damga iner: kâğıt saçılır, halka açılır, yerde mürekkep izi kalır.
func _stamp(at: Vector3, tint: Color, wide: float, papers: int) -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.8, 0), Vector3.ZERO, 0.2, 1.0, wide, Color(tint, 1.0), 1.0)
	out.mark(Sprites.PUFFRING, at, 0.8, 0.45, Color(tint, 1.0), 0.0, 1.0, wide)
	out.mark(Sprites.SIGIL, at, wide * 0.75, 6.0, Color(INK, 0.9), s.rng.randf() * 0.6 - 0.3)
	out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), papers, 3.0, 1.4, 0.28, PAPER, 0.2, 5.0, Vector3.ZERO, 1.6)
	s.flash(at + Vector3(0, 1.0, 0), tint, 2.6, 0.35)

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if at == Vector3.INF:
		at = s.hero()
	if not s.field() or not s.seen(at, 16.0):
		return
	var out: Sprites = s.sprites
	match what:
		"ihtar":
			_say("son_ihtar", at)
			out.fly(Sprites.SIGIL, Sprites.FACE, at + Vector3(0, 1.0, 0), Vector3.ZERO, 0.3, 1.5, 0.6, Color(PAPER, 1.0), 1.0, 0.0, 0.0, 0.0, 0.2)
		"tahsil":
			_say("son_tahsil", at)
			_stamp(at, RED, 3.0, 5)
			s.gust(at, 3.0, 0.6)
			s.shaken.emit(0.1)
		"devir": # Zarf komşuya uçar.
			_say("son_devir", at)
			var way: Vector3 = data["yer"] - at
			out.fly(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 1.0, 0), way / 0.35, 0.35, 0.7, 0.7, PAPER, 0.8, 0.0, 0.0, 9.0)
			out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 1.0, 0), way / 0.35, 0.35, 1.4, 1.4, Color(LAMP, 0.9), 1.0)
		"hukumsuz": # Kâğıt yırtılır, isli iner.
			_say("son_hukumsuz", at)
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.8, 0), 4, 1.6, 1.2, 0.24, Color(0.3, 0.28, 0.28), 0.0, 5.0, Vector3.ZERO, 1.4)
			s.puff(at + Vector3(0, 1.4, 0), 2, 0.6, 0.5, Color(INK, 1.0))
		"yazilir":
			_say("son_yazilir", at)
			out.fly(Sprites.RUNE, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.4, 0.4), 1.5, 0), Vector3(0, 0.8, 0), 0.7, 0.5, 0.3, Color(RED, 1.0), 1.0)
		"silinir": # Ölenden kahramana bir çizik.
			out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 0.9, 0), (s.hero() - at) / 0.3, 0.3, 1.2, 0.6, Color(LAMP, 0.9), 1.0)
		"imza":
			_say("son_imza", at)
			_stamp(at, LAMP, 2.6, 4)
		"vade":
			_say("son_vade", at)
			_stamp(at, RED, 3.6, 8)
			s.shaken.emit(0.3)
		"adressiz":
			_say("son_adressiz", at)
			out.mark(Sprites.PUFFRING, at, 1.0, 0.5, Color(COLD, 1.0), 0.0, 1.0, 2.6)
			out.burst(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 4, 2.4, 1.6, 0.3, PAPER, 0.2, 4.0, Vector3.ZERO, 1.4)
			out.mark(Sprites.SOLE, at, 0.6, 6.0, Color(INK, 0.8))
		"adres_belli":
			_say("son_adres", at)
			out.fly(Sprites.RING, Sprites.FACE, at + Vector3(0, 1.0, 0), Vector3.ZERO, 0.35, 2.6 if data.has("vurdu") else 1.4, 0.5, Color(COLD.lightened(0.3), 1.0), 1.0)
			if data.has("vurdu"):
				s.flash(at + Vector3(0, 1.0, 0), COLD, 3.0, 0.4)
				out.mark(Sprites.SIGIL, at, 1.8, 5.0, Color(INK, 0.85))
		"calinir":
			_say("son_calinir", at)
			for n in int(data["kez"]):
				out.fly(Sprites.RING, Sprites.FACE, at + Vector3(0, 1.0, 0.2), Vector3.ZERO, 0.25 + n * 0.12, 0.4, 1.7 + n * 0.5, Color(LAMP, 1.0), 1.0)
			s.puff(at, 2, 0.6, 0.4)
		"acilir": # Kapı içeri açılır: ışık yere dik dörtgen düşer.
			_say("son_acilir", at)
			out.fly(Sprites.PORTAL, Sprites.FACE, at + Vector3(0, 1.1, 0), Vector3.ZERO, 0.5, 1.0, 2.5, Color(LAMP, 0.6), 1.0, 0.0, 0.0, 0.0, 0.0)
			if not data["ilk"]: # Parıltı ve sarsıntı bir kez: kalabalıkta ekran ağarmasın.
				out.mark(Sprites.SIGIL, at, 2.0, 6.0, Color(INK, 0.85))
				return
			_stamp(at, LAMP, 2.8, 3)
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 6, 4.0, 0.9, 0.24, Color(0.5, 0.34, 0.2), 0.0, 10.0)
			s.gust(at, 3.6, 0.9)
			s.shaken.emit(0.18)
		"iade":
			_say("son_iade", at)
			_returns.append({"at": at, "left": data["sure"], "tam": data["sure"]})
		"iade_kalkar":
			_say("son_iade_kalkar", at)
			_stamp(at, RED, 3.4, 6)
			s.puff(at, 5, 1.2, 0.5)
			s.shaken.emit(0.12)
		"sefer":
			_say("son_sefer", at)
			out.mark(Sprites.PUFFRING, s.hero(), 0.8, 0.5, Color(LAMP, 1.0), 0.0, 1.0, 4.0)
			s.flash(s.hero() + Vector3(0, 1.0, 0), LAMP, 2.6, 0.5)
			s.lamp_boost = 1.4
		"sefer_gecikti":
			_say("son_gecikti", at)
			_stamp(at, COLD.darkened(0.3), 2.8, 3)
			s.puff(at, 4, 1.0, 0.5, Color(INK, 1.0))
		"sefer_bitti":
			_say("son_bitti", at)
			out.mark(Sprites.RING, at, 1.0, 0.5, Color(PAPER, 0.8), 0.0, 1.0, 2.6)
