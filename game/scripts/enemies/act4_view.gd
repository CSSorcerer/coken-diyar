extends RefCounted
## 4. bölüm canavarlarının yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i dinler; köz lekelerini, uçan yaprağı ve mektubu,
## sahte fenerin ışığını ve kılıç duruşunu her karede act4_show.gd çizer. Bütün resimler olay atlasındadır (fx/sprites.gd).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Dead := preload("res://game/scripts/fx/deaths_act4.gd")
const Show := preload("res://game/scripts/enemies/act4_show.gd")
const SEA := Dead.SEA
const FOAM := Dead.FOAM
const EMBER := Dead.EMBER
const BRASS := Dead.BRASS
const PAPER := Dead.PAPER
const STEEL := Color(0.86, 0.92, 1.0)
const DANGER := Color(1.0, 0.42, 0.12)

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var show := Show.new() ## Her karede çizilenler.

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)
	swarm.struck.connect(_struck)

func enter() -> void:
	pass

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if not (data.get("id", "") as String).begins_with("ENM_03") or not s.seen(at, 20.0):
		return
	var out: Sprites = s.sprites
	match what:
		# Boğulmuş Memur
		"damga_kalkar": # Mürekkep damlar, balık suyun içinde döner.
			out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.5, 0), 3, 1.0, 0.7, 0.12, Color(0.75, 0.12, 0.1), 0.2, 9.0)
			out.fly(Sprites.SIGIL, Sprites.FACE, at + Vector3(0, 1.9, 0), Vector3(0, -0.4, 0), 0.5, 0.3, 0.6, Color(DANGER, 0.9), 1.0)
		"damga_atar":
			var way: Vector3 = data["yon"]
			out.mark(Sprites.SIGIL, at + way * 0.6, 0.8, 6.0, Color(0.7, 0.1, 0.08, 0.85), atan2(way.x, -way.z), 0.3)
			out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.0, 0) + way * 0.4, 5, 2.8, 0.7, 0.13, SEA, 0.3, 11.0, way)
			s.puff(at + way * 0.5, 1, 0.5, 0.3)
			s.shaken.emit(0.05)
		# Sahte Fener
		"kalk":
			if data["id"] == "ENM_031":
				_unmasks(at, data["sahte"])
			elif data["id"] == "ENM_037": # Yerdeki kumaş kendi askısına kalkar.
				out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), 3, 1.6, 1.4, 0.26, Dead.CLOTH, 0.0, -1.0, Vector3.ZERO, 1.2)
				out.fly(Sprites.LETTER, Sprites.FACE, at + Vector3(0, 1.0, 0.2), Vector3(0, 0.3, 0), 1.0, 0.24, 0.24, Color.WHITE, 0.2)
				s.puff(at, 2, 0.8, 0.35)
		"cene_kapar":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 5, 3.4, 1.4, 0.18, Color(0.94, 0.92, 0.82), 0.0, 12.0)
			out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.6, 0), 5, 3.2, 0.8, 0.16, SEA, 0.3, 11.0)
			out.mark(Sprites.CRACK, at, 2.0, 9.0, Color(0, 0, 0, 0.6), s.rng.randf() * TAU)
			s.gust(at, 3.0, 0.6)
			s.shaken.emit(0.16)
		# Midyeli Hamal
		"kabuk_tutar": # Yükü çınlar; kabuk inceldikçe çatlağından daha çok ışık sızar.
			var from: Vector3 = at + (data["yon"] as Vector3) * 0.6 + Vector3(0, 1.0, 0)
			out.burst(Sprites.SPARK, Sprites.STREAK, from, 5, 5.0, 0.35, 0.3, FOAM, 1.0, 13.0, data["yon"])
			out.fly(Sprites.PUFFRING, Sprites.FACE, from, Vector3.ZERO, 0.25, 0.4, 1.7, Color(FOAM, 0.8), 0.8)
			for n in int((1.0 - float(data["kalan"])) * 5.0):
				out.fly(Sprites.CRACK, Sprites.FACE, from + Vector3(s.rng.randf_range(-0.3, 0.3), s.rng.randf_range(-0.4, 0.4), 0.05), Vector3.ZERO, 0.4, 0.5, 0.6, Color(0.6, 1.0, 0.85, 0.9), 1.0)
		"kabuk_kirilir":
			var i := _who(at)
			if i >= 0 and swarm.look[i].has("size"):
				Dead._shell_falls(s.parts["deaths"], at, swarm.look[i].merged({"id": swarm.kind[i]}))
			s.flash(at + Vector3(0, 1.0, 0), SEA, 2.4, 0.5, 5.0)
		"hamle_koni":
			for n in 4:
				s.later(n * 0.18, func() -> void: out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 1.8, 0), 1, 1.0, 1.0, 0.14, Dead.SHELL, 0.0, 12.0))
		"sandik_carpar":
			_crate(at, data)
		# Kül Kâtibi
		"nisan_alir": # Yakasındaki beş mektup birer birer tutuşur.
			for n in 5:
				s.later(n * 0.08, func() -> void: out.fly(Sprites.TONGUE + n % 2, Sprites.FACE, at + Vector3((n - 2) * 0.16, 1.55 + 0.05 * (2 - absi(n - 2)), 0.1), Vector3(0, 0.3, 0), 0.5 - n * 0.05, 0.3, 0.16, Color(EMBER, 1.0), 1.0))
			s.flash(at + Vector3(0, 1.4, 0), EMBER, 1.8, 0.5, 3.5)
		"yelpaze_atar":
			var way: Vector3 = data["yon"]
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 1.1, 0) + way * 0.4, 8, 4.4, 0.5, 0.2, Color(EMBER, 1.0), 1.0, 4.0, way)
			out.mark(Sprites.MIST, at + way * 0.6, 1.1, 8.0, Color(0.04, 0.03, 0.03, 0.7), s.rng.randf() * TAU)
			s.gust(at, 3.0, 0.5)
		# Cüruf
		"ayrilir":
			_parts(at, data)
		"bolun":
			if data["id"] == "ENM_034":
				out.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 6, 3.4, 3.0, 0.24, Color(0.5, 0.85, 0.75), 0.4, 12.0)
				out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.6, 0), 10, 4.0, 0.8, 0.2, Color(EMBER, 1.0), 1.0, 12.0)
				out.mark(Sprites.CRACK, at, 2.0, 7.0, Color(EMBER, 0.9), s.rng.randf() * TAU, 1.0)
				s.puff(at, 3, 1.2, 0.45)
				s.shaken.emit(0.14)
		"koz_yakar":
			out.burst(Sprites.TONGUE, Sprites.FACE, at + Vector3(0, 0.3, 0), 3, 0.8, 0.5, 0.35, Color(EMBER, 0.9), 1.0, -2.0)
			s.puff(at, 1, 0.5, 0.35, Color(0.7, 0.68, 0.68))
		# Tıkırdak
		"tik", "tak":
			for i: int in swarm.count(): # Hepsi aynı anda: her birinin altında aynı halka.
				if swarm.kind[i] == "ENM_035" and swarm.awake[i] and s.seen(swarm.pos[i], 13.0):
					out.mark(Sprites.RING, swarm.pos[i], 1.5 if what == "tak" else 0.7, 0.35, Color(BRASS, 0.75 if what == "tak" else 0.4), 0.0, 1.0, 0.75 if what == "tak" else 1.8)
					if what == "tik":
						s.puff(swarm.pos[i], 1, 0.4, 0.25)
		"uc_adim":
			for n in 3:
				s.later(n * 0.2, func() -> void:
					out.mark(Sprites.HOOF, at + (data["yon"] as Vector3) * n * 2.6, 0.8, 5.0, Color(BRASS, 0.8), 0.0, 0.6)
					out.burst(Sprites.SPARK, Sprites.STREAK, at + (data["yon"] as Vector3) * n * 2.6, 6, 4.4, 0.4, 0.3, Color(BRASS, 1.0), 1.0, 11.0))
			s.shaken.emit(0.08)
		# Saniye Kolu
		"kilic_kalkar": # Beyaz parıltı kılıcın boyunca kayar: şimdi vurma.
			for n in 4:
				s.later(n * 0.05, func() -> void: out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0.1, 0.7 + n * 0.3, 0.35), Vector3.ZERO, 0.22, 0.25, 0.6, Color(STEEL, 1.0), 1.0))
		"savustur":
			var from: Vector3 = at + (data["yon"] as Vector3) * 0.6 + Vector3(0, 1.1, 0)
			out.fly(Sprites.FLASH, Sprites.FACE, from, Vector3.ZERO, 0.16, 0.8, 2.2, Color(STEEL, 1.0), 1.0)
			out.burst(Sprites.SPARK, Sprites.STREAK, from, 14, 7.0, 0.45, 0.36, Color(1.0, 0.95, 0.8), 1.0, 13.0, data["yon"])
			out.mark(Sprites.RING, at, 0.8, 0.4, Color(STEEL, 0.9), 0.0, 1.0, 4.0)
			s.flash(from, STEEL, 3.0, 0.25, 5.0)
			s.gust(at, 3.0, 0.6)
			s.shaken.emit(0.14)
		"goz_kirpar": # Yana dönüp incecik bir çizgi olur.
			s.later(0.3, func() -> void:
				out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 1.0, 0), Vector3(0, 6.0, 0), 0.22, 2.2, 0.6, Color(STEEL, 0.9), 1.0)
				out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.9, 0), 5, 1.2, 0.8, 0.1, Color(BRASS, 1.0), 1.0, 2.0)
				out.mark(Sprites.CLAW, at, 0.6, 6.0, Color(BRASS, 0.5), 0.0, 0.4))
		"belirir":
			out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 1.0, 0), Vector3(0, -6.0, 0), 0.2, 2.2, 1.0, Color(STEEL, 0.9), 1.0)
			out.mark(Sprites.MIST, at, 1.3, 0.7, Color(0, 0, 0, 0.7), 0.0, 0.0, 0.7)
			out.mark(Sprites.RING, at, 0.4, 0.3, Color(BRASS, 0.8), 0.0, 1.0, 3.6)
		"sapladi":
			var way: Vector3 = data["yon"]
			for n in 3: # Saniye çizgisi: bıçağın gittiği yol bir an havada kalır.
				out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 0.95, 0) + way * (0.8 + n * 0.7), way * 5.0, 0.2, 1.8, 1.2, Color(STEEL, 0.95 - n * 0.2), 1.0)
			out.mark(Sprites.CLAW, at + way * float(data["boy"]) * 0.8, 1.0, 9.0, Color(0, 0, 0, 0.65), atan2(way.x, -way.z))
			out.burst(Sprites.SPARK, Sprites.STREAK, at + way * float(data["boy"]) * 0.9, 5, 3.6, 0.35, 0.24, Color(1.0, 0.9, 0.7), 1.0, 11.0, way)
			s.puff(at + way * 0.8, 2, 0.6, 0.35)
		# İmzasız
		"kollar_acilir":
			out.fly(Sprites.LETTER, Sprites.FACE, at + Vector3(0, 1.0, 0.35), Vector3(0, 0.2, 0), 0.5, 0.3, 0.36, Color.WHITE, 0.5, 0.0, 0.0, 0.0, 0.0)
		"atilir":
			s.puff(at, 3, 0.8, 0.4, Color.TRANSPARENT, -(data["yon"] as Vector3))
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 2, 1.6, 1.4, 0.2, Dead.CLOTH, 0.0, 3.0, -(data["yon"] as Vector3), 1.4)
		"sarilir": # Kollar kahramanı bir an tutar.
			for n in 6:
				var a := n * TAU / 6.0
				out.fly(Sprites.CLOTH, Sprites.FACE, at + Vector3(cos(a) * 0.7, 0.8, sin(a) * 0.7), Vector3(-cos(a), 0, -sin(a)) * 1.2, 0.45, 0.34, 0.22, Dead.CLOTH.lightened(0.15), 0.1)
			out.mark(Sprites.RING, at, 2.2, 0.5, Color(0.8, 0.84, 1.0, 0.8), 0.0, 1.0, 0.4)

func _who(at: Vector3) -> int:
	for i: int in swarm.count():
		if swarm.pos[i] == at:
			return i
	return -1

## Lamba sanılan şey ağzını açar; sahte altın balık pulu olup dağılır.
func _unmasks(at: Vector3, bait: bool) -> void:
	var out: Sprites = s.sprites
	s.flash(at + Vector3(0, 1.8, 0), Color(0.5, 1.0, 0.8), 3.4, 0.5, 6.0)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 7, 3.4, 2.0, 0.2, Dead.SHELL, 0.0, 12.0)
	out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.4, 0), 6, 3.0, 0.9, 0.18, SEA, 0.35, 11.0)
	out.mark(Sprites.CRACK, at, 1.8, 10.0, Color(0, 0, 0, 0.6), s.rng.randf() * TAU)
	out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.2, 0), Vector3(-0.8, 1.2, 0.3), 3.0, 0.34, 0.34, PAPER, 0.0, 2.0, 1.4, 2.0) # Kayıp sokak ilanı.
	s.puff(at, 3, 1.0, 0.4)
	s.shaken.emit(0.12)
	if bait:
		out.burst(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 0.3, 0.9), 6, 2.4, 1.2, 0.14, Color(0.6, 0.85, 0.85), 0.3, 9.0)
		out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.3, 0.9), 6, 1.4, 1.2, 0.1, SEA, 0.8, 1.0)

## Sandık yere iner: yelpaze biçiminde tahta, tuz ve su; taş çatlar.
func _crate(at: Vector3, data: Dictionary) -> void:
	var out: Sprites = s.sprites
	var way: Vector3 = data["yon"]
	var reach := float(data["menzil"])
	var half := deg_to_rad(float(data["aci"]) * 0.5)
	for n in 9:
		var go := way.rotated(Vector3.UP, lerpf(-half, half, n / 8.0))
		out.fly(Sprites.MIST + n % 2, Sprites.FACE, at + go * 0.8 + Vector3(0, 0.3, 0), go * reach * 1.5, 0.6, 0.5, 1.4, Color(0.7, 0.86, 0.84, 0.5), 0.1, 0.0, 1.4)
		out.burst(Sprites.CHIP if n % 2 else Sprites.DROP, Sprites.TUMBLE if n % 2 else Sprites.STREAK, at + go * 0.9 + Vector3(0, 0.2, 0), 2, 1.4, 1.6, 0.18, Dead.SHELL if n % 2 else SEA, 0.2, 12.0, go * reach)
	out.mark(Sprites.CRACK, at + way * 1.3, reach * 1.3, 12.0, Color(0, 0, 0, 0.75), s.rng.randf() * TAU)
	out.mark(Sprites.PUFFRING, at + way * 1.0, 1.0, 0.5, Color(FOAM, 0.8), 0.0, 0.2, 3.6)
	s.gust(at + way, reach + 1.0, 0.9)
	s.shaken.emit(0.3)

## İki yarı kopana dek aralarında cam iplikler gerilir; her biri kendi rengiyle söner.
func _parts(at: Vector3, data: Dictionary) -> void:
	var out: Sprites = s.sprites
	var side := Vector3.RIGHT.rotated(Vector3.UP, float(data["yuz"]))
	var size := float(data["boy"])
	s.flash(at + Vector3(0, 0.7, 0), EMBER, 3.6, 0.9, 6.0)
	for n in 6:
		s.later(n * 0.1, func() -> void:
			var wide := 0.1 + n * 0.07
			for way: float in [-1.0, 1.0]:
				out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 0.35 + 0.12 * (n % 4), 0.1) * size, side * way * 2.0, 0.2, wide * 3.0, wide * 2.0, Color(1.0, 0.7, 0.35, 1.0), 1.0)
			out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.6 * size, 0), 2, 2.0, 0.6, 0.15, Color(EMBER, 1.0), 1.0, 12.0)
			out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 0.6, 0), Vector3(0, 1.1, 0), 0.9, 0.3, 0.9, Color(0.8, 0.78, 0.78, 0.35), 0.1))

## Alıcı Balık: benzersiz Memur'dan her vuruşta bir balık düşer; balık yere değmez.
func _struck(at: Vector3, _amount: float) -> void:
	var i := _who(at)
	if i < 0 or swarm.kind[i] != "ENM_030" or swarm.champion[i] < 2 or not s.seen(at, 14.0):
		return
	var way := Vector3(s.rng.randf_range(-1.4, 1.4), 2.6, s.rng.randf_range(-0.6, 0.8))
	s.sprites.fly(Sprites.PETAL, Sprites.STREAK, at + Vector3(0, 1.2, 0), way, 0.62, 0.5, 0.42, Color(0.75, 0.95, 0.95, 1.0), 0.6, 7.0)
	s.later(0.6, func() -> void: s.sprites.fly(Sprites.RIPPLE, Sprites.FLAT, at + way * 0.45 + Vector3(0, 0.25, 0), Vector3.ZERO, 0.5, 0.2, 0.9, Color(FOAM, 0.8), 0.8))

func tick(_delta: float) -> void:
	if s.field():
		show.tick(s)
