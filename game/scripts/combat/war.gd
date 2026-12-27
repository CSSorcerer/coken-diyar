extends Node3D
## Savaşı oyuna bağlar (GDD 01, 05): kuşanılanın gücünü kahramana yazar, darbeleri kurallarına, sonuçları göze ve kulağa ulaştırır.
## Silahların çocuğudur: kasabada durur. Yeni çizim açmaz; yıkımın toz, kor ve leke havuzlarını kullanır.

const Blows := preload("res://game/scripts/combat/blows.gd")
const Powers := preload("res://game/scripts/combat/powers.gd")
const Ailments := preload("res://game/scripts/combat/ailments.gd")
const TINTS := {"ates": Color(1.0, 0.5, 0.18), "buz": Color(0.55, 0.88, 1.0), "isik": Color(1.0, 0.95, 0.55), "zehir": Color(0.6, 0.9, 0.3), "tas": Color(0.8, 0.8, 0.85), "koli": Color(0.9, 0.7, 0.4)}
const CRIT := Color(1.0, 0.45, 0.25)
const SPARK_EVERY := 0.4

var main: Node3D
var cfg := {}
var blows := Blows.new()
var powers := Powers.new()
var ruin: Node3D
var _burn := 0.0
var _spark := 0.0
var _fired := 0
var _last := Vector3.ZERO

func setup(main_node: Node3D, denge: Dictionary) -> void:
	main = main_node
	cfg = denge["savas"]
	var arsenal: RefCounted = main.arsenal_view.arsenal
	var swarm: RefCounted = main.swarm_view.swarm
	var vitals: RefCounted = main.player.health
	ruin = arsenal.props.w
	for part: RefCounted in [blows, powers]:
		part.stats = main.player.stats
		part.vitals = vitals
		part.swarm = swarm
		part.rng.randomize()
	blows.cfg = cfg
	blows.powers = powers
	powers.purse = func() -> float: return main.inventory.gold
	swarm.rules = cfg
	swarm.resist = vitals.resist
	arsenal.strike = blows.strike
	vitals.absorb = powers.absorb
	vitals.cheat = powers.cheat_death
	vitals.rng.randomize()
	vitals.blocked.connect(_blocked)
	vitals.hurt.connect(func(_amount: float) -> void: blows.thorns(main.player.position, swarm.TOUCH + 0.25))
	swarm.removed.connect(powers.on_kill)
	swarm.removed.connect(_died)
	main.player.dashed.connect(func() -> void: powers.on_dash(main.player.position))
	main.room.rebuilt.connect(func(_seed: int) -> void: powers.clear())
	blows.landed.connect(_landed)
	powers.wave.connect(_wave)
	powers.arc.connect(_arc)
	powers.armed.connect(_armed)
	powers.frozen.connect(_frozen)
	powers.saved.connect(_saved)
	main.inventory.changed.connect(refresh)
	_last = main.player.position
	refresh()

## Kuşanılan değişince: üst sınırlar burada uygulanır.
func refresh() -> void:
	var stats: RefCounted = main.player.stats
	var vitals: RefCounted = main.player.health
	vitals.block = clampf(stats.total("blok"), 0.0, float(cfg["blok_en_cok"]))
	vitals.recovery = maxf(stats.total("toparlanma"), 0.0)
	vitals.hp_regen = stats.total("can_dolum")
	for element: String in Blows.ELEMENTS:
		vitals.resist[element] = clampf(stats.total("diren_" + element) + stats.total("diren_hepsi"), -1.0, float(cfg["diren_en_cok"]))
	main.player.dash_cooldown = float(main.hero.base["atilma"]["bekleme"]) * (1.0 - clampf(stats.total("atilma"), 0.0, float(cfg["atilma_en_cok"])))
	main.loot.gold_find = stats.total("altin_bulma")
	powers.active = main.inventory.effects()

func _process(delta: float) -> void:
	if main == null:
		return
	var at: Vector3 = main.player.position
	powers.tick(delta, at, at.distance_to(_last) > delta * 0.5)
	_last = at
	main.player.health.extra_armor = powers.gold_armor()
	var fired: int = main.arsenal_view.arsenal.fired
	if fired != _fired:
		_fired = fired
		powers.on_volley()
	_burn -= delta
	var burn := _burn <= 0.0
	if burn:
		_burn += Ailments.TICK
	blows.tick_ailments(delta, burn)
	_spark -= delta
	if _spark <= 0.0:
		_spark = SPARK_EVERY
		_smoulder()

# --- Göz ve kulak ---

func _sparks(at: Vector3, count: int, power: float, tint: Color) -> void:
	for n in count:
		var out := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * power * randf_range(0.2, 1.0)
		ruin.puffs._add(at, out + Vector3(0, power * randf_range(0.5, 1.2), 0), randf_range(0.4, 1.0), 0.15, 0.05, 1.0, tint.darkened(randf() * 0.25), 1.0, 7.0)

## Kritik: büyük turuncu sayı, kısa sarsıntı, tok ses, taştan kopan yonga. Öğe: sayı ve kıvılcım onun renginde.
func _landed(at: Vector3, _amount: float, crit: bool, element: String) -> void:
	if crit:
		main.numbers.next = {"renk": CRIT, "boy": 34}
		main.camera.shake(0.09)
		Audio.play("SFX_001", randf_range(0.62, 0.72))
		if ruin.alive:
			ruin.debris.scatter(at + Vector3(0, 0.6, 0), 3, 3.2, Vector3.ZERO, 0.6)
	elif element != "":
		main.numbers.next = {"renk": TINTS[element]}
	if element != "" and ruin.alive:
		_sparks(at + Vector3(0, 0.7, 0), 5 if crit else 2, 2.0, TINTS[element])

## Yanan, zehirli ve üşüyen canavar boş durmaz: kor saçar, buğulanır, kırağı döker. En çok 12 canavar.
func _smoulder() -> void:
	if not ruin.alive:
		return
	var swarm: RefCounted = main.swarm_view.swarm
	var left := 12
	for i: int in swarm.count():
		var ail: Dictionary = swarm.ail[i]
		if ail.is_empty() or left <= 0:
			continue
		left -= 1
		for element: String in ["ates", "zehir", "buz", "isik"]:
			if ail.has(element):
				_sparks(swarm.pos[i] + Vector3(0, 0.7, 0), 1, 0.9, TINTS[element])
				break

## Ölüm izi öğeye göre: ateş yanık bırakır, donmuş canavar buz gibi dağılır, zehir buğu bırakır.
func _died(at: Vector3, data: Dictionary, fell: bool) -> void:
	if fell or not ruin.alive or not data.has("ail"):
		return
	var ail: Dictionary = data["ail"]
	if ail.has("ates"):
		ruin.marks.add(ruin.marks.SCORCH, at, Vector2.ONE * 1.5, ruin.marks.COOL)
		ruin.puffs.smoke(at + Vector3(0, 0.4, 0), 0.5)
	elif ail.has("don") or ail.has("buz"):
		_sparks(at + Vector3(0, 0.5, 0), 12, 3.4, TINTS["buz"])
		Audio.play("SFX_009", 1.7)
	elif ail.has("zehir"):
		ruin.puffs._add(at + Vector3(0, 0.3, 0), Vector3(0, 0.25, 0), 2.2, 0.5, 1.6, 0.4, Color(0.35, 0.5, 0.2))

func _armed(at: Vector3, time: float) -> void:
	if ruin.alive and time > 0.1:
		ruin.marks.add(ruin.marks.SHADOW, at, Vector2.ONE * 2.6, time)
		ruin.puffs.smoke(at + Vector3(0, 0.3, 0), 0.35)

func _wave(at: Vector3, radius: float, look: String) -> void:
	main.camera.shake(0.16)
	Audio.play("SFX_005", {"ates": 1.25, "tas": 1.6, "koli": 0.95}.get(look, 1.2) * randf_range(0.93, 1.07))
	if not ruin.alive:
		return
	ruin.marks.add(ruin.marks.RING, at, Vector2.ONE * radius * 2.6, 0.45, 0.0, TINTS[look])
	_sparks(at + Vector3(0, 0.4, 0), 10, 3.2, TINTS[look])
	ruin.puffs.dust(at, 4, radius * 0.5, Vector3.ZERO, 0.4)
	ruin.breakables.strike(at, radius * 0.8, ruin.cfg["guc"]["koli" if look == "koli" else "mermi"], Vector3.INF, true)
	if look == "ates":
		ruin.marks.add(ruin.marks.SCORCH, at, Vector2.ONE * radius, ruin.marks.COOL)
	elif look == "koli":
		ruin.debris.scatter(at + Vector3(0, 0.4, 0), 8, 4.0, Vector3.ZERO, 0.9)
		ruin.crack(at)

## Şimşek: iki canavar arasında dizilen kısa kıvılcımlar.
func _arc(from: Vector3, to: Vector3) -> void:
	Audio.play("SFX_009", randf_range(1.8, 2.2))
	if not ruin.alive:
		return
	var steps := maxi(int(from.distance_to(to) / 0.35), 2)
	for n in steps + 1:
		var spot := from.lerp(to, float(n) / steps) + Vector3(randf_range(-0.14, 0.14), 0.8 + randf_range(-0.14, 0.14), randf_range(-0.14, 0.14))
		ruin.puffs._add(spot, Vector3.ZERO, 0.22, 0.24, 0.1, 1.0, TINTS["isik"], 1.0, 0.0)

func _frozen(at: Vector3) -> void:
	Audio.play("SFX_009", 1.5)
	if ruin.alive:
		_sparks(at + Vector3(0, 0.6, 0), 8, 1.6, TINTS["buz"])

func _blocked(_amount: float) -> void:
	powers.on_block(main.player.position)
	main.numbers.next = {"renk": TINTS["tas"], "boy": 20}
	main.numbers.add(main.player.position, 0.0)
	main.numbers.numbers[-1]["text"] = tr("UI_BLOCKED")
	main.camera.shake(0.08)
	Audio.play("SFX_001", randf_range(0.42, 0.5))
	if ruin.alive:
		_sparks(main.player.position + Vector3(main.player.facing.x, 1.2, main.player.facing.y) * 0.8, 6, 2.6, TINTS["isik"])

func _saved() -> void:
	main.player.health.invulnerable = 2.0
	main.camera.shake(0.5)
	Audio.play("SFX_006", 0.6)
	main.town.say(tr("UI_LAST_BREATH"), 3.0)
	if ruin.alive:
		ruin.marks.add(ruin.marks.RING, main.player.position, Vector2.ONE * 7.0, 0.7, 0.0, TINTS["isik"])
		_sparks(main.player.position + Vector3(0, 0.8, 0), 16, 4.0, TINTS["isik"])
