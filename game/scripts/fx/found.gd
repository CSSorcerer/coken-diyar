extends RefCounted
## Yolda bulunanların görüntüsü (GDD 16): sütunun altından çıkan pul (45, wreck/stamps.gd) ve ulaşan mektubun son yeşil zerresi (46, quests/keepsakes.gd).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const GREEN := Color(0.3, 1.0, 0.62)
const GOLD := Color(1.0, 0.8, 0.4)
const WAY := 1.5 ## Zerrenin yolu (sn).
const RISE := 0.8 ## Toplanan pulun yükselişi (sn).

var s: Node3D
var _motes: Array[Dictionary] = [] ## {"at", "t"}
var _rising: Array[Dictionary] = [] ## Toplanan pullar: {"at", "t"}
var _told := 0

func start() -> void:
	var stamps: RefCounted = s.wreck.stamps
	stamps.bared.connect(func(at: Vector3) -> void:
		s.puff(at, 2, 0.35, 0.35)
		s.main.traps.land.say("pul_doner", at))
	stamps.turned.connect(func(at: Vector3) -> void: s.main.traps.land.say("pul_doner", at))
	stamps.taken.connect(_take)

func enter() -> void:
	_motes.clear()
	_rising.clear()

func _take(at: Vector3) -> void:
	_rising.append({"at": at, "t": 0.0})
	_told += 1
	s.main.get_node("Emanetler").tell(s.main.tr("TALE_PUL_%d" % ((_told - 1) % 3 + 1)))
	s.main.inventory.gold += 1
	s.main.inventory.changed.emit()
	s.main.traps.land.say("al_altin", at)

## Mektup okundu: içinde kalan son yeşil zerre altına döner ve koliye girer.
func arrive(at: Vector3) -> void:
	_motes.append({"at": at + Vector3(0, 0.4, 0), "t": 0.0})
	s.main.traps.land.say("mektup_varir", at)

func tick(delta: float) -> void:
	if not s.field():
		return
	_letters()
	_arrivals(delta)
	for stamp: Dictionary in s.wreck.stamps.list:
		if s.seen(stamp["at"], 14.0):
			_stamp(stamp)
	for n in range(_rising.size() - 1, -1, -1):
		var up := _rising[n]
		up["t"] += delta / RISE
		var k: float = up["t"]
		if k >= 1.0:
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, up["at"] + Vector3(0, 1.5, 0), 5, 0.8, 0.5, 0.14, GOLD, 1.0, 1.0)
			_rising.remove_at(n)
			continue
		_card(up["at"] + Vector3(0, 0.3 + 1.2 * sin(k * PI * 0.5), 0), true, cos(k * TAU), 0.42, 1.0)

func _stamp(stamp: Dictionary) -> void:
	var at: Vector3 = stamp["at"]
	var shine := 0.35 + 0.15 * sin(s.sprites.clock * 2.6)
	s.sprites.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.1, 0), 1.15, 0.0, Color(GOLD, shine), 1.0, 0.0)
	if stamp["don"] < 0.0:
		var pop := minf(stamp["yas"] * 5.0, 1.0)
		s.sprites.now(Sprites.PHOTO if stamp["yuz"] else Sprites.LETTER, Sprites.FLAT, at + Vector3(0, 0.13, 0), 0.6 * pop, 0.0, Color.WHITE, 0.4, 0.25)
		return
	var k: float = stamp["don"] # Üç buçuk takla: adresle kalkar, yüzle iner.
	var turn := cos(k * PI * 7.0)
	_card(at + Vector3(0, 0.15 + 1.3 * sin(k * PI), 0), turn < 0.0, turn, 0.5, 1.0)

## Havada dönen pul: eni daralıp açılır.
func _card(at: Vector3, face: bool, turn: float, size: float, alpha: float) -> void:
	s.sprites.now(Sprites.PHOTO if face else Sprites.LETTER, Sprites.STAND, at, maxf(absf(turn), 0.08) * size, size, Color(1, 1, 1, alpha), 0.45, 0.0)

## Yerde bekleyen mektubun çevresinde yolda kalmışın yeşil ışığı döner.
func _letters() -> void:
	for thing: Dictionary in s.main.get_node("Emanetler").things:
		if String(thing["id"]).begins_with("LETTER") and s.seen(thing["at"], 14.0):
			var a: float = s.sprites.clock * 1.9
			var at: Vector3 = thing["at"] + Vector3(cos(a) * 0.45, 0.55 + 0.15 * sin(a * 1.7), sin(a) * 0.45)
			s.sprites.now(Sprites.GLOW, Sprites.FACE, at, 0.42, 0.0, Color(GREEN, 0.9), 1.0, 0.0)
			s.sprites.now(Sprites.SPARK, Sprites.FACE, at, 0.24, 0.0, Color(0.8, 1.0, 0.9), 1.0, a)

func _arrivals(delta: float) -> void:
	for n in range(_motes.size() - 1, -1, -1):
		var mote := _motes[n]
		mote["t"] += delta / WAY
		var k: float = mote["t"]
		var goal: Vector3 = s.hero() + Vector3(0, 1.15, 0)
		if k >= 1.0:
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, goal, 9, 1.4, 0.7, 0.2, GOLD, 1.0, 1.0)
			s.flash(goal, GOLD, 2.4, 0.7, 4.5)
			s.lamp_boost = maxf(s.lamp_boost, 1.2)
			_motes.remove_at(n)
			continue
		var turn := smoothstep(0.35, 0.7, k) # Yarı yolda döner.
		var tone := GREEN.lerp(GOLD, turn)
		var a := k * TAU * 1.6
		var at: Vector3 = (mote["at"] as Vector3).lerp(goal, smoothstep(0.55, 1.0, k)) + Vector3(cos(a) * 0.55, 1.35 * sin(minf(k * 1.3, 1.0) * PI * 0.5), sin(a) * 0.4) * (1.0 - smoothstep(0.6, 1.0, k))
		s.sprites.now(Sprites.GLOW, Sprites.FACE, at, 0.85 + 0.7 * sin(turn * PI), 0.0, Color(tone, 0.95), 1.0, 0.0)
		s.sprites.now(Sprites.SPARK, Sprites.FACE, at, 0.5 + 0.35 * sin(turn * PI), 0.0, Color(tone.lightened(0.5), 1.0), 1.0, a)
		if s.rng.randf() < delta * 26.0:
			s.sprites.fly(Sprites.GLOW, Sprites.FACE, at, Vector3(0, -0.25, 0), 0.7, 0.24, 0.05, Color(tone, 0.7), 1.0)
