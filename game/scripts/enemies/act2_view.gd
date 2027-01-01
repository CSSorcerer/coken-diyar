extends RefCounted
## 2. bölüm canavarlarının ve Parşömen Ana'nın yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i dinler, bulutu,
## uçan sayfayı ve çağrının rüzgârını her karede çizer. Bütün resimler olay atlasındadır (fx/sprites.gd): çizim çağrısı eklemez.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const SPORE := Color(0.86, 0.8, 0.36) ## Spor: zehir ama tehlike turuncusu değil.
const WORD := Color(0.4, 0.74, 1.0) ## Gömülü mektubun mavisi.
const WARM := Color(1.0, 0.66, 0.28) ## Yaşayanın kehribarı; Ödünç Ses ödünç alır.
const DANGER := Color(1.0, 0.42, 0.12)
const MIST_PER_CLOUD := [4, 6, 9]

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var _calls: Array[Dictionary] = [] ## Süren çağrılar: kâğıt ve yaprak çağırana akar.
var _line: Label3D ## Ödünç Ses'in sözü başının üstünde.
var _line_left := 0.0
var _speaker := Vector3.ZERO
var _said := 0

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)
	_said = s.rng.randi_range(0, 3)

func enter() -> void:
	_calls.clear()
	_line_left = 0.0

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if what == "boss_sozu":
		s.main.town.say(TranslationServer.translate("%s_SAY_%d" % [data["id"], data["evre"]]), 4.0)
	if not s.seen(at, 18.0):
		return
	var out: Sprites = s.sprites
	match what:
		"kalk": # Toprağı atar; altında kalan mektubun kenarı görünür.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 3, 2.4, 1.6, 0.15, Color.WHITE, 0.0, 11.0)
			s.puff(at, 2, 0.6, 0.35, SPORE)
		"firla":
			out.mark(Sprites.PUFFRING, at, 0.7, 0.5, Color(SPORE, 0.7), 0.0, 0.0, 3.0)
			out.burst(Sprites.LEAF, Sprites.TUMBLE, at, 2, 2.2, 2.2, 0.2, Color.WHITE, 0.0, 4.0, Vector3.ZERO, 1.5)
		"sessiz_can": # Ses çıkmaz: havada yalnız halkaları görünür.
			for n in 3:
				s.later(n * 0.27, func() -> void:
					out.mark(Sprites.RIPPLE, at, 1.0, 0.8, Color(WORD, 0.75), 0.0, 1.0, data["yari"] * 2.0)
					out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.1, 0), Vector3.ZERO, 0.3, 1.0, 2.0, Color(WORD, 0.45), 1.0))
		"iyilestir":
			for spot: Vector3 in data["yerler"]:
				for n in 4:
					out.fly(Sprites.RUNE + n % 2, Sprites.FACE, at + Vector3(0, 1.0, 0), (spot + Vector3(0, 0.6, 0) - at - Vector3(0, 1.0, 0)) * (1.5 + n * 0.25), 0.62 - n * 0.07, 0.34, 0.16, Color(WORD, 1.0), 1.0)
				s.later(0.45, func() -> void:
					out.fly(Sprites.GLOW, Sprites.FACE, spot + Vector3(0, 0.5, 0), Vector3(0, 0.9, 0), 0.6, 1.3, 0.4, Color(WORD, 0.7), 1.0)
					out.burst(Sprites.PETAL, Sprites.FACE, spot + Vector3(0, 0.3, 0), 3, 0.8, 0.9, 0.16, Color(WORD, 1.0), 1.0, -1.5))
		"sustu":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 1.1, 0), 4, 3.0, 1.4, 0.16, Color(0.7, 0.62, 0.36), 0.0, 12.0)
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 1.2, 0), Vector3.ZERO, 0.16, 1.6, 0.4, Color(WORD, 0.9), 1.0)
		"spor_halka":
			_spores(at, 2.4, 9)
			out.mark(Sprites.PUFFRING, at, 1.0, 0.6, Color(SPORE, 0.9), 0.0, 0.0, 5.4)
			out.mark(Sprites.CRACK, at, 1.6, 5.0, Color(0, 0, 0, 0.6), s.rng.randf() * TAU)
			s.gust(at, 5.0, 0.8)
			s.shaken.emit(0.14)
		"spor":
			_spores(at, data["yari"], 5)
			out.mark(Sprites.MIST, at, data["yari"] * 2.0, 9.0, Color(SPORE * 0.55, 0.5), s.rng.randf() * TAU)
			s.gust(at, data["yari"] * 1.8, 0.35)
		"spor_fitil":
			out.mark(Sprites.RING, at, data["yari"] * 2.0, data["sure"] + 0.05, Color(DANGER, 1.0), 0.0, 1.0)
			out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.5, 0), 5, 2.4, 0.4, 0.2, Color(DANGER, 1.0), 1.0, -2.0)
		"spor_patla":
			_blast(at, data["yari"])
		"dal":
			_dirt(at, 6, 3.2)
		"kok_yolu": # Kabaran toprak ve içinden sızan mavi: tuttuğu mektup.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 1, 1.5, 1.2, 0.18, Color.WHITE, 0.0, 10.0)
			out.mark(Sprites.CRACK, at, 0.95, 3.5, Color(0, 0, 0, 0.75), s.rng.randf() * TAU)
			out.mark(Sprites.GLOW, at, 0.9, 0.5, Color(WORD, 0.4), 0.0, 1.0)
		"kok_titrer":
			for n in 3:
				s.later(n * 0.2, func() -> void: out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 2, 1.6, 0.8, 0.14, Color.WHITE, 0.0, 9.0))
		"kok_fiskir":
			_dirt(at, 9, 5.2)
			out.burst(Sprites.STRING, Sprites.STREAK, at + Vector3(0, 0.3, 0), 4, 5.0, 0.7, 0.7, Color(0.5, 0.36, 0.3), 0.0, 13.0)
			s.shaken.emit(0.16)
		"kok_darbe": # Toprak, çatlak ve ışık hits.gd'den; buradan etek mektupları.
			out.mark(Sprites.PUFFRING, at, data["yari"], 0.55, Color(s.dust_tone(), 0.8), 0.0, 0.0, 3.0)
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 5, 4.0, 3.2, 0.32, Color.WHITE, 0.0, 3.6, Vector3.ZERO, 1.8)
		"nisan_alir":
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 1.5, 0), Vector3.ZERO, 0.4, 0.3, 0.8, Color(DANGER, 0.9), 1.0)
		"zarf_atar":
			out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.2, 0), 1, 1.4, 2.2, 0.24, Color(0.8, 0.86, 0.95), 0.0, 1.6, Vector3.ZERO, 1.8)
		"fener_sondur":
			s.puff(at, 4, 0.8, 0.5, Color(0.4, 0.42, 0.5), Vector3(0, 0.8, 0))
			out.burst(Sprites.FEATHER, Sprites.TUMBLE, at, 4, 2.0, 2.6, 0.24, Color(0.7, 0.76, 0.85), 0.0, 1.6, Vector3.ZERO, 1.8)
		"seker": # Çarptığı yerde kabuk ve demir kalır.
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 5, 4.4, 2.4, 0.22, Color(0.62, 0.48, 0.36), 0.0, 13.0, data["yon"])
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.4, 0), 6, 5.0, 0.5, 0.36, Color(1.0, 0.7, 0.3), 1.0, 12.0, data["yon"])
			s.shaken.emit(0.18)
		"hazirlan", "hucum":
			if data["id"] == "ENM_014":
				_dirt(at, 5, 3.4)
		"yuzunu_doner": # Kukuleta boş: içinden soğuk ve mantar kokusu taşar.
			s.puff(at + Vector3(0, 1.3, 0), 4, 0.7, 0.5, Color(0.36, 0.4, 0.6), Vector3(0, 0.3, 0))
			out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 1.4, 0), Vector3(0, 0.8, 0), 0.9, 0.6, 1.3, Color(WARM, 0.8), 1.0)
		"cagri_sozu":
			_speak(at)
		"cekme":
			_calls.append({"at": at, "left": data["sure"], "yari": data["yari"]})
			s.gust(at, 3.0, 0.5)
		"yanki":
			for side: float in [-1.0, 1.0]:
				out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 1.0, 0), Vector3(side * 3.0, 0, 0.6), 0.7, 1.0, 1.4, Color(WARM, 0.8), 1.0)
		"hamle_oku": # Cilt açılır: solungaçların ışığı yüzüne vurur.
			s.flash(at + Vector3(0, 2.0, 0.8), WORD, 3.0, 1.6, 8.0)
			for n in 8:
				s.later(n * 0.14, func() -> void:
					out.fly(Sprites.RUNE + n % 2, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.7, 0.7), 1.3, 0.8), Vector3(s.rng.randf_range(-0.4, 0.4), 1.5, 0.3), 1.1, 0.4, 0.15, Color(WORD, 1.0), 1.0, 0.0, 0.5, 0.0, 0.0))
		"hamle_yelpaze":
			out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 2.7, 0.6), 8, 2.0, 0.8, 0.26, Color(DANGER, 1.0), 1.0, -0.5)
		"arena":
			_arena(at, data)

func _spores(at: Vector3, wide: float, count: int) -> void:
	s.puff(at + Vector3(0, 0.3, 0), count, wide * 0.8, 0.5, SPORE)
	s.sprites.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.4, 0), count, wide, 1.6, 0.13, Color(SPORE.lightened(0.3), 1.0), 1.0, 0.6, Vector3.ZERO, 1.4)

func _dirt(at: Vector3, count: int, power: float) -> void:
	s.sprites.burst(Sprites.CLOD, Sprites.TUMBLE, at, count, power, 2.0, 0.22, Color.WHITE, 0.0, 12.0)
	s.sprites.burst(Sprites.MOSS, Sprites.TUMBLE, at, 2, power * 0.7, 2.2, 0.22, Color.WHITE, 0.0, 9.0)
	s.puff(at, 3, 1.0, 0.45)

func _blast(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.7, 0), Vector3.ZERO, 0.22, wide, wide * 2.4, Color(1.0, 0.7, 0.3, 0.95), 1.0)
	out.burst(Sprites.TONGUE, Sprites.FACE, at + Vector3(0, 0.3, 0), 9, wide * 2.2, 0.6, 0.9, Color(DANGER, 1.0), 1.0, -2.0)
	out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.4, 0), 8, wide * 3.0, 0.7, 0.4, Color(1.0, 0.8, 0.4), 1.0, 8.0)
	out.mark(Sprites.RING, at, wide, 0.45, Color(DANGER, 1.0), 0.0, 1.0, 2.4)
	out.mark(Sprites.CRACK, at, wide * 1.8, 8.0, Color(0, 0, 0, 0.7), s.rng.randf() * TAU)
	if s.wreck.alive:
		s.wreck.marks.add(s.wreck.marks.SCORCH, at, Vector2.ONE * wide * 1.6, s.wreck.marks.COOL)
	s.flash(at + Vector3(0, 1.0, 0), Color(1.0, 0.6, 0.25), 5.0, 0.4, 8.0)
	s.gust(at, wide * 3.0, 1.2)
	s.shaken.emit(0.3)

## Evre değişince: tabureler ve otlar yatar; sönen fenerin yerinde mavi, çöken kenarın içinde zıplatan şapka biter (yeri `data.yerler`).
func _arena(at: Vector3, data: Dictionary) -> void:
	s.gust(at, 16.0, 1.4, 1.6)
	s.shaken.emit(0.5)
	var tone := WORD if data["tur"] == "fener_sonsun" else SPORE
	s.flash(at + Vector3(0, 2.4, 0), tone, 5.0, 1.4, 12.0)
	for n in 14:
		var a := n * 2.4
		s.later(n * 0.08, func() -> void:
			s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(cos(a) * 1.4, 2.2, sin(a) * 1.4), Vector3(cos(a) * 4.0, 2.4, sin(a) * 4.0), 3.6, 0.34, 0.34, Color.WHITE, 0.0, 2.6, 1.0, 5.0))

func _speak(at: Vector3) -> void:
	if _line == null:
		_line = Label3D.new()
		_line.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_line.no_depth_test = true
		_line.font_size = 60
		_line.outline_size = 12
		_line.pixel_size = 0.0072
		preload("res://game/scripts/ui/legible.gd").plate(_line)
		s.add_child(_line)
	_said = (_said + 1) % 4
	_line.text = TranslationServer.translate("ENM_015_CALL_%d" % (_said + 1))
	_speaker = at + Vector3(0, 2.7, 0)
	for i: int in swarm.count():
		if swarm.pos[i].distance_to(at) < 0.1: # Sözü adının üstünde durur.
			_speaker.y = at.y + preload("res://game/scripts/enemies/danger_view.gd").head(swarm, i) + (0.75 if swarm.title[i] != "" else 0.1)
			break
	_line_left = 2.2

func tick(delta: float) -> void:
	if not s.field():
		if _line:
			_line.visible = false
		return
	for c: Dictionary in swarm.clouds:
		if s.seen(c["pos"], 17.0):
			_cloud(c)
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") != "" and not shot["cizim"] in ["nota", "buz", "komur", "damgali", "kul_mektup", "iade"]: # Onları act3_view.gd ve act4_view.gd çizer (iade: fx/trait_fx.gd).
			_shot(shot)
	for n in range(_calls.size() - 1, -1, -1):
		_wind(_calls[n], delta)
		_calls[n]["left"] -= delta
		if _calls[n]["left"] <= 0.0:
			_calls.remove_at(n)
	_line_left -= delta
	if _line:
		_line.visible = _line_left > 0.0
		_line.position = _speaker + Vector3(0, (2.2 - _line_left) * 0.16, 0)
		_line.modulate = Color(1.0, 0.84, 0.56, clampf(_line_left * 2.0, 0.0, 1.0))
		_line.outline_modulate = Color(0.1, 0.04, 0.0, clampf(_line_left * 2.0, 0.0, 0.8))

## Bulut: ağır ağır dönen sarı sis, içinde yazı kırıntısı gibi sporlar; kenarı yerde bellidir.
func _cloud(c: Dictionary) -> void:
	var out: Sprites = s.sprites
	var life := clampf(minf(float(c["left"]) / 0.8, (float(c["tam"]) - float(c["left"])) / 0.3 + 0.2), 0.0, 1.0)
	var hot := c.has("fitil")
	var tone := DANGER if hot else (WORD if c["sifa"] > 0.0 else SPORE)
	var wide: float = c["yari"]
	var time: float = out.clock * 0.35 + float(c["tohum"]) * 9.0
	var count: int = MIST_PER_CLOUD[Settings.quality()]
	for n in count:
		var a := time * (1.0 if n % 2 else -0.7) + n * 2.4
		var r := wide * (0.25 + 0.5 * float(n) / count)
		out.now(Sprites.MIST + n % 2, Sprites.FACE, c["pos"] + Vector3(cos(a) * r, 0.45 + 0.2 * sin(time * 2.0 + n), sin(a) * r), wide * 1.15, wide * 1.15, Color(tone, 0.55 * life), 0.45, a * 0.4)
	out.now(Sprites.RING, Sprites.FLAT, c["pos"] + Vector3(0, 0.1, 0), wide * 2.0, wide * 2.0, Color(tone, 0.4 * life), 1.0)
	if s.rng.randf() < 0.12:
		var a: float = s.rng.randf() * TAU
		out.fly(Sprites.PETAL, Sprites.FACE, c["pos"] + Vector3(cos(a), 0.2, sin(a)) * wide * 0.7, Vector3(0, 0.6, 0), 1.2, 0.14, 0.06, Color(tone.lightened(0.3), life), 1.0, 0.0, 0.4)

## Uçan mektup: içi kâğıt, çevresi tehlikenin turuncusu. Kelime yazıdan, sayfa kâğıttan, ses halkadan yapılmıştır.
func _shot(shot: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = shot["pos"]
	var way: Vector3 = shot["dir"]
	var seed_: float = shot.get_or_add("tohum", s.rng.randf() * TAU)
	var spin: float = out.clock * 9.0 + seed_
	out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.1, 1.1, Color(DANGER, 0.45), 1.0)
	match shot["cizim"]:
		"kelime":
			out.now(Sprites.RUNE + int(shot.get("sira", 0)) % 2, Sprites.FACE, at, 0.95, 0.95, Color(DANGER.lightened(0.25), 1.0), 1.0, 0.25 * sin(spin * 0.4))
			return
		"ses":
			out.now(Sprites.RIPPLE, Sprites.FACE, at, 1.0 + 0.25 * sin(spin), 1.0 + 0.25 * sin(spin), Color(WARM, 0.95), 1.0, spin * 0.3)
			out.now(Sprites.GHOST, Sprites.FACE, at, 0.7, 0.7, Color(DANGER, 0.8), 1.0)
			return
	out.now(Sprites.TRAIL, Sprites.STREAK, at - way * 0.5, 1.5, 1.5, Color(DANGER, 0.85), 1.0, 0.0, way)
	out.now(Sprites.ENVELOPE if shot["cizim"] == "zarf" else Sprites.LETTER, Sprites.FACE, at, 0.55, 0.55, Color(1.0, 0.86, 0.66), 0.55, spin)

## Çağrının çekişi: yerdeki kâğıt ve yaprak kahramanın yanından çağırana akar.
func _wind(call: Dictionary, _delta: float) -> void:
	if s.rng.randf() > 0.55:
		return
	var from: Vector3 = s.hero() + Vector3(s.rng.randf_range(-2.2, 2.2), s.rng.randf_range(0.2, 1.4), s.rng.randf_range(-2.2, 2.2))
	var to: Vector3 = call["at"] + Vector3(0, 1.0, 0) - from
	s.sprites.fly([Sprites.LETTER, Sprites.LEAF, Sprites.STRAW][s.rng.randi_range(0, 2)], Sprites.TUMBLE, from, to * 1.3, 0.75, 0.24, 0.12, Color.WHITE, 0.0, 0.0, 0.0, 6.0)
	s.sprites.fly(Sprites.TRAIL, Sprites.STREAK, from, to * 1.3, 0.5, 1.4, 0.8, Color(WARM, 0.4), 1.0)
