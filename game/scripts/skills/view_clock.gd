extends RefCounted
## Saatçi'nin yetenek görüntüsü (GDD 15, 18): hazırlık, an, çevrenin tepkisi, iz, sönme. view_cast.gd olayları buraya verir; sürenler view_clock_live.gd'de,
## darbeler view_clock_hits.gd'de, kurdukları view_clock_kit.gd'de, geçmişi view_clock_ghost.gd'de, sözleri view_clock_words.gd'dedir.
## Üç ağacın üç ışığı: Seconds soluk mavi (duran an), Springs pirinç, Regret mor (geçmiş). Her hareket saniye saniye sıçrar; hiçbir şey kayarak gitmez.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Kit := preload("res://game/scripts/skills/view_clock_kit.gd")
const Ghost := preload("res://game/scripts/skills/view_clock_ghost.gd")
const Alive := preload("res://game/scripts/skills/view_clock_live.gd")
const Hits := preload("res://game/scripts/skills/view_clock_hits.gd")
const Words := preload("res://game/scripts/skills/view_clock_words.gd")
const Past := preload("res://game/scripts/skills/kinds/saatci_iz.gd")
const COLD := Color(0.62, 0.86, 1.0)
const BRASS := Color(1.0, 0.74, 0.34)
const SORRY := Color(0.76, 0.56, 1.0)
const STEEL := Color(0.45, 0.68, 1.0)
const TREE := {"saniye": COLD, "zemberek": BRASS, "keske": SORRY}

var v: Node3D ## view_cast.gd
var main: Node
var book: RefCounted
var fx: Node3D
var stage: Node3D ## Olay sahnesi (fx/stage.gd); bizden sonra kurulur.
var kit := Kit.new()
var ghost := Ghost.new()
var live := Alive.new()
var hits := Hits.new()
var words := Words.new()
var time := 0.0
var _stamps: Array[Dictionary] = []
var _side := 1.0 ## Akrep bir yandan, yelkovan öbür yandan biçer.

func setup(view: Node3D) -> void:
	v = view
	main = v.main
	book = v.book
	fx = v.fx
	v.add_child(kit)
	v.add_child(ghost)
	ghost.setup(rig())
	live.h = self
	hits.h = self
	words.setup(main, book)
	main.room.rebuilt.connect(func(_seed: int) -> void:
		kit.bits.clear()
		ghost.clear())
	main.arsenal_view.arsenal.swings.swung.connect(func(_way: Vector3, _time: float) -> void: say("saatci_savurur"))
	main.arsenal_view.arsenal.swings.cut.connect(_cut)
	main.player.dashed.connect(_skip)

func rig() -> Node3D:
	return main.player.get_node("Model")

func say(what: String, at := Vector3.INF) -> void:
	main.get_node("/root/Audio").event(what, at)

func tone(id: String) -> Color:
	return TREE.get(book.skills[id]["agac"], COLD)

func out() -> Node3D:
	if stage == null:
		stage = main.get_node("Olaylar")
	return stage.sprites

func draw(delta: float) -> void:
	time += delta
	out()
	Past.unbound(main)
	_dials(delta)
	kit.begin()
	live.draw(delta)
	kit.draw(delta, main.room, main.player.position, fx._face)
	kit.flush()
	ghost.draw(delta)
	words.tick(delta)

# --- Ortak parçalar ---

## Kıvılcım: pirinç ya da çelik.
func sparks(at: Vector3, count: int, color: Color, way := Vector3.ZERO, power := 3.4) -> void:
	out().burst(Sprites.SPARK, Sprites.STREAK, at, count, power, 0.4, 0.22, Color(color, 1.0), 1.0, 8.0, way)

## Havada asılı kalan zerreler: düşmez, kaymaz, yalnız söner. Duran anın izi.
func motes(at: Vector3, count: int, color: Color, wide := 0.6, high := 1.6) -> void:
	for k in count:
		out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-wide, wide), randf_range(0.2, high), randf_range(-wide, wide)), Vector3.ZERO, randf_range(0.7, 1.4), 0.15, 0.05, Color(color, 1.0), 1.0, 0.0, 0.0, 0.0)

## Yere basılan kadran: `turn` ibrenin yeri (0-1).
func stamp(at: Vector3, wide: float, life: float, color: Color, turn := 0.983) -> void:
	_stamps.append({"yer": fx.flat(at, wide), "t": 0.0, "life": life, "ton": color, "ibre": turn})
	if _stamps.size() > 14:
		_stamps.pop_front()

## Basılan kadranlar: ibre son üç saniyeyi sayarak yerine gelir, sonra mürekkep gibi solar.
func _dials(delta: float) -> void:
	for n in range(_stamps.size() - 1, -1, -1):
		var s := _stamps[n]
		s["t"] += delta
		var k: float = s["t"] / s["life"]
		if k >= 1.0:
			_stamps.remove_at(n)
			continue
		var late: float = maxf(3.0 - floorf(k * 8.0), 0.0) / 60.0
		fx.now(Fx.DIAL, s["yer"], s["ton"], fposmod(float(s["ibre"]) - late, 1.0), minf(k * 9.0, 1.0) * (1.0 - k * k))

func arc(at: Vector3, way: Vector3, reach: float, cone: float, color: Color, life := 0.2, wide := 1.0, side := 1.0) -> void:
	var last := Vector3.ZERO
	for k in 7:
		var spot := at + way.rotated(Vector3.UP, lerpf(-cone, cone, k / 6.0) * side) * reach * 0.84 + Vector3(0, 0.65 + 0.5 * k / 6.0, 0)
		if k > 0:
			fx.line(Fx.SLASH, last, spot, wide * (0.5 + 0.5 * sin(PI * k / 6.0)), life + 0.02 * k, color)
		last = spot

# --- Silah ve atılma ---

func _cut(at: Vector3, way: Vector3, reach: float, cone: float, count: int) -> void:
	out()
	_side = -_side
	arc(at, way, reach + (0.25 if _side > 0.0 else 0.0), cone, STEEL if _side < 0.0 else COLD, 0.17, 1.0 if _side < 0.0 else 0.7, _side)
	if count > 0:
		say("saatci_keser", at + way)
		sparks(at + way * reach * 0.75 + Vector3(0, 0.8, 0), 2 + count, COLD, way)
		main.camera.shake(0.045)

## Atlama: gövdesi bir an çizgi olur; bıraktığı yerde kadran, vardığı yerde bir tık.
func _skip() -> void:
	var at: Vector3 = main.player.position
	out()
	ghost.leave(0.5, COLD)
	stamp(at, 1.9, 0.6, COLD)
	stage.later(main.player.dash_time + 0.01, func() -> void:
		if main.player.health.hp > 0.0:
			var to: Vector3 = main.player.position
			fx.line(Fx.SLASH, at + Vector3(0, 0.9, 0), to + Vector3(0, 0.95, 0), 1.1, 0.22, COLD)
			stamp(to, 1.5, 0.35, COLD, 0.0)
			motes((at + to) * 0.5, 7, COLD, 1.2))

# --- Olaylar ---

func acted(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	out()
	if id == "" or not book.skills.has(id):
		return
	match what:
		"kullan":
			hits.begin(id, at, data)
		"nova":
			hits.nova(id, at, data)
		"zincir":
			hits.chain(data["yol"])
		"alan_basla":
			hits.start(id, at, data["yari"])
		"kur":
			hits.place(id, at, data["sey"])
		"kapan":
			hits.snap(at, data["yari"])
		"taret":
			hits.muzzle(at)
		"carpma":
			hits.impact(id, at)
		"doner":
			fx.sprite(Fx.FLASH, at, 0.9, 0.16, tone(id))
			if id == "SKL_220":
				motes(at - Vector3(0, 0.8, 0), 3, COLD, 0.3)
		"yakalar":
			fx.sprite(Fx.GLOW, at, 0.9, 0.14, tone(id))
		"isinlan":
			hits.skip(at, data["yer"])
		"geri":
			hits.back(at, data)
		"kurar":
			sparks(at + Vector3(0, 1.1, 0), 2, BRASS, Vector3.UP, 1.8 + 2.0 * float(data["guc"]))
		"bosalir":
			hits.release(at, data)
		"salinir":
			hits.swing(at, data)
		"yanki":
			ghost.beat = 1.0
			hits.again(at, SORRY, false)
		"yeniden":
			hits.again(at, SORRY, true)
		"oder":
			stamp(at, 2.6, 0.9, Color(1.0, 0.45, 0.35), 0.5)
			fx.ground(Fx.REWIND, at, 3.0, 0.8, Color(1.0, 0.5, 0.4))
		"duser": # Asılı kalan mermi ağırlığını hatırlar.
			sparks(at, 4, COLD, Vector3.DOWN, 2.0)
			fx.ground(Fx.RING, at, 1.1, 0.3, COLD)
		"dogar":
			hits.wake(at)
		"gagalar":
			fx.sprite(Fx.FLASH, at + Vector3(0, 0.9, 0), 0.8, 0.14, BRASS)
			sparks(at + Vector3(0, 0.9, 0), 2, BRASS)
		"yandas_olur", "yandas_gider":
			kit.cogs(at + Vector3(0, 0.6, 0), 4, 2.0, Vector3.ZERO, 0.45)
		"son":
			hits.end(id, at, data)
