extends RefCounted
## Vuruş (GDD 15): gövde darbe yönüne savrulur, kısa donar, türüne göre parça kopar, ışık yarada kalır. Hasar ve hız değişmez.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Act2 := preload("res://game/scripts/fx/deaths_act2.gd")
const Act3 := preload("res://game/scripts/fx/deaths_act3.gd")

var s: Node3D
var swarm: RefCounted
var number_style := Callable() ## Hasar yazısı için kanca: (yer, miktar, gövde türü, ağır mı).
var _fresh := 0 ## Bu karede kaç vuruş süslendi: alan yeteneği bütçeyi tek başına yemesin.

func start() -> void:
	swarm = s.main.swarm_view.swarm
	swarm.struck.connect(struck)
	swarm.slammed.connect(_slam)

func body_of(id: String) -> String:
	return s.cfg["beden"].get(id, "kabuk")

func tick(delta: float) -> void:
	_fresh = 0
	var cool: float = delta / float(s.cfg["vurus"]["yara_soguma_sn"])
	for d: Dictionary in swarm.look + s.main.swarm_view._corpses:
		if d.has("sicak"):
			d["sicak"] = maxf(d["sicak"] - cool, 0.0)
		if d.has("itme"):
			d["itme"] = (d["itme"] as Vector3) * exp(-delta * 9.0)
			if (d["itme"] as Vector3).length() < 0.01:
				d.erase("itme")

func full_hp(i: int) -> float:
	return swarm.mind[i]["tam"]

func struck(at: Vector3, amount: float) -> void:
	var i: int = swarm.pos.find(at)
	if i < 0:
		return
	var d: Dictionary = swarm.look[i]
	var from: Vector3 = s.parts["bolts"].came_from(at)
	var way := Vector3(at.x - from.x, 0, at.z - from.z).normalized()
	if way == Vector3.ZERO:
		way = Vector3.RIGHT.rotated(Vector3.UP, s.rng.randf() * TAU)
	var share := clampf(amount / full_hp(i), 0.05, 1.0)
	var body := body_of(swarm.kind[i])
	var weight: float = {"kabuk": 1.0, "kefen": 1.25, "plaka": 0.5, "mezar": 0.12, "toprak": 0.8, "yas": 0.7, "kagit": 1.6}.get(body, (Act3 if Act3.BODIES.has(body) else Act2).BODIES.get(body, [1.0])[0])
	d["itme"] = way * float(s.cfg["vurus"]["savrulma"]) * weight * (0.6 + 0.4 * share)
	d["dur"] = s.cfg["vurus"]["donma_sn"]
	d["yara"] = clampf(1.0 - swarm.hp[i] / full_hp(i), 0.15, 1.0)
	d["yara_yon"] = atan2(-way.x, -way.z) - float(d.get("face", 0.0))
	d["sicak"] = 1.0
	if number_style.is_valid():
		number_style.call(at, amount, body, share > 0.45)
	_fresh += 1
	if _fresh > 5 or not s.seen(at):
		return
	var tall: float = {"kabuk": 0.55, "kefen": 0.95, "plaka": 0.8, "mezar": 1.7, "toprak": 0.9, "yas": 1.3, "kagit": 1.1}.get(body, (Act3 if Act3.BODIES.has(body) else Act2).BODIES.get(body, [0.0, 0.8])[1])
	impact(body, at - way * 0.35 + Vector3(0, tall, 0), way, share)
	s.say("vurus_" + body)

## Kopan şey gövdenin neden yapıldığını söyler; kıvılcım silahın ışığıdır.
func impact(body: String, at: Vector3, way: Vector3, share := 0.4) -> void:
	var out: Sprites = s.sprites
	var tone: Color = s.parts["bolts"].tone()
	out.fly(Sprites.FLASH, Sprites.FACE, at, Vector3.ZERO, 0.13, 0.7 + share, 1.5 + share, Color(tone, 0.95), 1.0)
	out.fly(Sprites.GLOW, Sprites.FACE, at, Vector3.ZERO, 0.22, 1.7, 1.0, Color(tone, 0.4), 1.0)
	out.burst(Sprites.SPARK, Sprites.STREAK, at, 4 + int(share * 5.0), 5.0, 0.4, 0.42, Color(tone.lightened(0.2), 1.0), 1.0, 13.0, -way)
	s.flash(at, tone, 2.2, 0.16, 4.0)
	match body:
		"kabuk": # Kabuk kıymığı ve içerideki yeşil ışıktan bir sızıntı.
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 3, 3.6, 2.2, 0.17, Color(0.42, 0.3, 0.32), 0.0, 14.0, way)
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 2, 2.4, 0.5, 0.3, Color(0.24, 1.0, 0.6), 1.0, 2.0, way)
		"kefen": # Bez yırtılır, içinden soğuk çıkar: gövde boştur.
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at, 3, 2.6, 2.8, 0.26, Color(0.9, 1.0, 1.0), 0.0, 4.0, way, 1.8)
			s.puff(at, 2, 0.6, 0.35, Color(0.45, 0.8, 0.72), way * 0.8)
		"plaka": # Taş plaka yongası ve damarındaki kor.
			if s.wreck.alive:
				s.wreck.chips(at, 3, -way)
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 4, 5.4, 0.6, 0.34, Color(1.0, 0.45, 0.12), 1.0, 15.0, -way)
		"mezar": # Bekçi mezar toprağı ve kemik döker.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 3, 2.8, 2.4, 0.24, Color.WHITE, 0.0, 13.0, -way)
			out.burst(Sprites.BONE, Sprites.TUMBLE, at, 1, 3.0, 3.0, 0.32, Color.WHITE, 0.0, 12.0, -way)
			out.burst(Sprites.MOSS, Sprites.TUMBLE, at, 1, 2.0, 2.4, 0.24, Color.WHITE, 0.0, 10.0, -way)
		"toprak": # Geri Dönen: üstünden mezar toprağı dökülür, çantasından bir mektup düşer.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 3, 2.6, 2.0, 0.17, Color.WHITE, 0.0, 13.0, way)
			out.burst(Sprites.BONE, Sprites.TUMBLE, at, 1, 2.8, 2.6, 0.2, Color.WHITE, 0.0, 12.0, way)
			if share > 0.3:
				out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 1, 1.8, 2.4, 0.24, Color.WHITE, 0.0, 3.5, way, 2.0)
		"yas": # Yasçı: örtüsü yırtılır, mumlarından erimiş damla sıçrar.
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at, 2, 2.2, 2.4, 0.28, Color(0.5, 0.46, 0.62), 0.0, 4.0, way, 1.8)
			out.burst(Sprites.DROP, Sprites.STREAK, at, 3, 3.0, 1.8, 0.16, Color(1.0, 0.9, 0.7), 0.0, 13.0, way)
			s.puff(at, 1, 0.5, 0.3, Color(0.55, 0.5, 0.8), way * 0.6)
		"kagit": # Güveler: kanat tozu ve kemirilmiş kâğıt kırpıntısı.
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 2, 2.4, 2.0, 0.14, Color(1.0, 0.94, 0.8), 0.0, 3.0, way, 1.6)
			out.burst(Sprites.PETAL, Sprites.TUMBLE, at, 3, 2.0, 1.6, 0.12, Color(0.72, 0.62, 0.5), 0.0, 2.0, way, 1.6)
		_:
			(Act3 if Act3.BODIES.has(body) else Act2).impact(s, body, at, way, share)

## Boş giden ya da taşa çarpan ışık: düşer, yuvarlanır, söner.
func fizzle(at: Vector3, way: Vector3) -> void:
	var out: Sprites = s.sprites
	var tone: Color = s.parts["bolts"].tone()
	out.fly(Sprites.GLOW, Sprites.FACE, at, Vector3.ZERO, 0.3, 0.9, 0.3, Color(tone, 0.5), 1.0)
	out.burst(Sprites.SPARK, Sprites.FACE, at, 4, 1.8, 0.8, 0.26, Color(tone, 1.0), 1.0, 8.0, way)
	s.say("bosa")

## Bekçi'nin küreği: yıkımın üstüne toprak ve kemik kalkar, hava dalgası otu ve alevi yatırır.
func _slam(at: Vector3, radius: float) -> void:
	var out: Sprites = s.sprites
	out.mark(Sprites.CRACK, at, radius * 1.7, 9.0, Color(0.0, 0.0, 0.0, 0.8), s.rng.randf() * TAU)
	out.mark(Sprites.CRACK, at, radius * 1.5, 1.2, Color(1.0, 0.42, 0.12, 0.9), s.rng.randf() * TAU, 1.0)
	out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 7, 5.5, 2.4, 0.3, Color.WHITE, 0.0, 14.0)
	out.burst(Sprites.BONE, Sprites.TUMBLE, at, 2, 5.0, 4.0, 0.36, Color.WHITE, 0.0, 13.0)
	s.gust(at, radius * 3.0, 1.0)
	s.flash(at + Vector3(0, 0.8, 0), Color("ff7a2e"), 3.5, 0.35, 6.0)
