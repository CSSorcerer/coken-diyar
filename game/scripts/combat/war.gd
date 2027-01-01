extends Node3D
## Savaşı oyuna bağlar (GDD 01, 05): kuşanılanın gücünü kahramana yazar, darbeleri kurallarına, sonuçları göze ve kulağa ulaştırır.
## Silahların çocuğudur: kasabada durur. Yeni çizim açmaz; yıkımın toz, kor ve leke havuzlarını kullanır.

const Blows := preload("res://game/scripts/combat/blows.gd")
const Powers := preload("res://game/scripts/combat/powers.gd")
const TINTS := {"ates": Color(1.0, 0.5, 0.18), "buz": Color(0.55, 0.88, 1.0), "isik": Color(1.0, 0.95, 0.55), "zehir": Color(0.6, 0.9, 0.3), "tas": Color(0.8, 0.8, 0.85), "koli": Color(0.9, 0.7, 0.4)}
const CRIT := Color(1.0, 0.45, 0.25)

var main: Node3D
var cfg := {}
var blows := Blows.new()
var powers := Powers.new()
var ruin: Node3D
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
	main.skill_view.book.gear_rules = cfg
	arsenal.strike = blows.strike
	vitals.absorb = powers.absorb
	vitals.cheat = powers.cheat_death
	vitals.rng.randomize()
	vitals.blocked.connect(_blocked)
	vitals.dodged.connect(_dodged)
	vitals.hurt.connect(func(_amount: float) -> void: blows.thorns(main.player.position, swarm.TOUCH + 0.25))
	swarm.removed.connect(powers.on_kill)
	swarm.removed.connect(_died)
	main.player.dashed.connect(func() -> void: powers.on_dash(main.player.position, main.player.position + Vector3(main.player.facing.x, 0, main.player.facing.y) * main.player.dash_distance))
	main.room.rebuilt.connect(func(_seed: int) -> void: powers.clear())
	blows.landed.connect(_landed)
	powers.wave.connect(_wave)
	powers.arc.connect(_arc)
	powers.armed.connect(_armed)
	powers.frozen.connect(_frozen)
	powers.saved.connect(_saved)
	powers.late.wake_health = main.hero.refresh
	main.skill_view.book.cast.connect(func(_kind: String) -> void: powers.late.on_cast(main.skill_view.book.cooldowns, main.skill_view.book.casting))
	var final: RefCounted = powers.final
	final.again = func() -> void: main.player.cooldown_left = 0.0
	vitals.hurt.connect(func(_amount: float) -> void: final.on_hurt())
	swarm.struck.connect(func(at: Vector3, _amount: float) -> void: final.on_struck(at))
	main.skill_view.book.cast.connect(func(_kind: String) -> void: final.on_act(main.player.position))
	powers.late.whispered.connect(_whispered)
	powers.late.parted.connect(func(at: Vector3) -> void:
		Audio.event("kalkan_tutar", at)
		_ring(at, 1.6, TINTS["buz"]))
	powers.late.chimed.connect(func() -> void:
		Audio.event("silkinir")
		_ring(main.player.position, 2.4, Color(0.95, 0.72, 0.36)))
	powers.late.grown.connect(func(_steps: int) -> void:
		Audio.event("sayfa_savrulur")
		_ring(main.player.position, 2.0, Color(0.3, 0.26, 0.4)))
	main.inventory.changed.connect(refresh)
	main.skill_view.book.grew.connect(refresh)
	_last = main.player.position
	refresh()

## Sahne kapanırken: güçlerin iki parçası `powers`ı, o da onları tutar; bağ kesilmezse kahraman ve sürü bellekte kalır.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		powers.late.p = null
		powers.final.p = null

## Kuşanılan değişince: üst sınırlar burada uygulanır.
func refresh() -> void:
	var stats: RefCounted = main.player.stats
	var vitals: RefCounted = main.player.health
	vitals.block = clampf(stats.total("blok"), 0.0, float(cfg["blok_en_cok"]))
	vitals.recovery = maxf(stats.total("toparlanma"), 0.0)
	vitals.hp_regen = stats.total("can_dolum")
	main.player.dash_cooldown = float(main.hero.base["atilma"]["bekleme"]) * (1.0 - clampf(stats.total("atilma"), 0.0, float(cfg["atilma_en_cok"])))
	main.loot.gold_find = stats.total("altin_bulma")
	powers.active = main.inventory.effects()
	powers.late.refresh()
	powers.final.refresh()
	main.player.dash_cooldown *= 1.0 + float(powers.active.get("adressiz", {}).get("ceza", 0.0))
	main.player.get_node("Model").seal = main.inventory.equipped.get("silah", {}).get("item", "")
	main.inventory.belt_size = int(main.potion_rules["kemer"]) + int(powers.active.get("on_ikinci", {}).get("adet", 0))
	var stage: Node3D = main.get_node_or_null("Olaylar")
	if stage and stage.lamp: # Yirmi dördüncü lamba: kahramanın feneri daha uzağı aydınlatır (karanlıkta dark.gd).
		stage.lamp.omni_range = 8.5 * (1.0 + stats.total("gorus"))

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
		powers.on_volley(at)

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
		Audio.event("kritik", at)
		if ruin.alive:
			ruin.debris.scatter(at + Vector3(0, 0.6, 0), 3, 3.2, Vector3.ZERO, 0.6)
	elif element != "":
		main.numbers.next = {"renk": TINTS[element]}
	if element != "" and ruin.alive:
		_sparks(at + Vector3(0, 0.7, 0), 5 if crit else 2, 2.0, TINTS[element])

## Ölüm izi öğeye göre: ateş yanık, soğuk kırağı, zehir buğu bırakır (donmuşken ölenin kırılması: view_world.gd).
func _died(at: Vector3, data: Dictionary, fell: bool) -> void:
	if fell or not ruin.alive or not data.has("etkiler"):
		return
	var marks: Array = data["etkiler"]
	if "yanik" in marks:
		ruin.marks.add(ruin.marks.SCORCH, at, Vector2.ONE * 1.5, ruin.marks.COOL)
		ruin.puffs.smoke(at + Vector3(0, 0.4, 0), 0.5)
	elif "yavas" in marks:
		_sparks(at + Vector3(0, 0.5, 0), 12, 3.4, TINTS["buz"])
		Audio.event("donuk_kirilir", at, -5.0)
	elif "zehir" in marks:
		ruin.puffs._add(at + Vector3(0, 0.3, 0), Vector3(0, 0.25, 0), 2.2, 0.5, 1.6, 0.4, Color(0.35, 0.5, 0.2))

func _armed(at: Vector3, time: float) -> void:
	if ruin.alive and time > 0.1:
		ruin.marks.add(ruin.marks.SHADOW, at, Vector2.ONE * 2.6, time)
		ruin.puffs.smoke(at + Vector3(0, 0.3, 0), 0.35)

func _wave(at: Vector3, radius: float, look: String) -> void:
	main.camera.shake(0.16)
	Audio.event("dalga_" + look if look in ["ates", "tas", "koli"] else "dalga", at)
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
	Audio.event("simsek", to)
	if not ruin.alive:
		return
	var steps := maxi(int(from.distance_to(to) / 0.35), 2)
	for n in steps + 1:
		var spot := from.lerp(to, float(n) / steps) + Vector3(randf_range(-0.14, 0.14), 0.8 + randf_range(-0.14, 0.14), randf_range(-0.14, 0.14))
		ruin.puffs._add(spot, Vector3.ZERO, 0.22, 0.24, 0.1, 1.0, TINTS["isik"], 1.0, 0.0)

func _frozen(at: Vector3) -> void:
	if ruin.alive:
		_sparks(at + Vector3(0, 0.6, 0), 8, 1.6, TINTS["buz"])

func _blocked(_amount: float) -> void:
	powers.on_block(main.player.position)
	main.numbers.next = {"renk": TINTS["tas"], "boy": 20}
	main.numbers.add(main.player.position, 0.0)
	main.numbers.numbers[-1]["text"] = tr("UI_BLOCKED")
	main.camera.shake(0.08)
	Audio.event("kalkan_tutar")
	if ruin.alive:
		_sparks(main.player.position + Vector3(main.player.facing.x, 1.2, main.player.facing.y) * 0.8, 6, 2.6, TINTS["isik"])

## Darbe boşa gitti: yazısı, ıslığı ve vurulan yerde kalan toz. Kalkandan sessizdir, sarsıntısı yoktur.
func _dodged(_amount: float) -> void:
	main.numbers.next = {"renk": TINTS["buz"], "boy": 20}
	main.numbers.add(main.player.position, 0.0)
	main.numbers.numbers[-1]["text"] = tr("UI_DODGED")
	Audio.event("darbe_bosa")
	if ruin.alive:
		ruin.puffs.dust(main.player.position, 3, 0.7, Vector3(-main.player.facing.x, 0, -main.player.facing.y) * 1.6, 0.3)

func _saved() -> void:
	main.player.health.invulnerable = 2.0
	main.camera.shake(0.5)
	Audio.event("son_nefes")
	main.town.say(tr("UI_LAST_BREATH"), 3.0)
	if ruin.alive:
		ruin.marks.add(ruin.marks.RING, main.player.position, Vector2.ONE * 7.0, 0.7, 0.0, TINTS["isik"])
		_sparks(main.player.position + Vector3(0, 0.8, 0), 16, 4.0, TINTS["isik"])

func _ring(at: Vector3, wide: float, tint: Color) -> void:
	if ruin.alive:
		ruin.marks.add(ruin.marks.RING, Vector3(at.x, 0, at.z), Vector2.ONE * wide * 2.0, 0.5, 0.0, tint)
		_sparks(at + Vector3(0, 0.8, 0), 7, 2.4, tint)

## Gönderilmemiş mektup: ölenin yanında, ağır ağır yükselen tek satır.
func _whispered(at: Vector3, line: int) -> void:
	main.numbers.next = {"renk": Color(0.62, 0.82, 1.0), "boy": 21}
	main.numbers.add(at, 0.0)
	main.numbers.numbers[-1]["text"] = tr("UI_WHISPER_%d" % line)
	Audio.event("fisilti", at)
