extends RefCounted
## Mezarcı Nine'nin yetenek görüntüsü (GDD 15, 18): hazırlık, an, çevrenin tepkisi, iz, sönme. view_cast.gd olayları buraya verir; sürenler view_nine_live.gd'de,
## darbeler view_nine_hits.gd'de, ruhlar ve eşyalar view_grave_folk.gd'de, sözleri view_nine_words.gd'de. Üç ağacın üç ışığı: Spade toprak, Burial mum ve soluk ruh, Old Ways ev altını.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Folk := preload("res://game/scripts/skills/view_grave_folk.gd")
const Alive := preload("res://game/scripts/skills/view_nine_live.gd")
const Hits := preload("res://game/scripts/skills/view_nine_hits.gd")
const Words := preload("res://game/scripts/skills/view_nine_words.gd")
const EARTH := Color(0.92, 0.66, 0.36)
const GHOST := Color(0.60, 0.88, 0.96)
const GOLD := Color(1.0, 0.80, 0.42)
const TEA := Color(1.0, 0.52, 0.2)
const TREE := {"kurek": EARTH, "gomu": GHOST, "eski": GOLD}

var v: Node3D ## view_cast.gd
var main: Node
var book: RefCounted
var fx: Node3D
var stage: Node3D ## Olay sahnesi (fx/stage.gd); bizden sonra kurulur.
var folk := Folk.new()
var live := Alive.new()
var hits := Hits.new()
var words := Words.new()
var _heap := 0.0 ## Sepetteki toprağın görünen doluluğu.
var _basket := -1
var _wired := false

func setup(view: Node3D) -> void:
	v = view
	main = v.main
	book = v.book
	fx = v.fx
	v.add_child(folk)
	live.h = self
	hits.h = self
	words.setup(main, book)
	main.room.rebuilt.connect(func(_seed: int) -> void: folk.bits.clear())
	main.arsenal_view.arsenal.swings.swung.connect(func(_way: Vector3, _time: float) -> void: say("nine_savurur"))
	main.arsenal_view.arsenal.swings.cut.connect(_cut)
	main.player.dashed.connect(_dive)
	_basket = rig()._bones.find_bone("toprak")
	rig().anim.mixer_applied.connect(func() -> void: rig()._bones.set_bone_pose_scale(_basket, Vector3(0.5 + 0.5 * _heap, 0.05 + 1.25 * _heap, 0.5 + 0.5 * _heap)))

func rig() -> Node3D:
	return main.player.get_node("Model")

func say(what: String, at := Vector3.INF) -> void:
	main.get_node("/root/Audio").event(what, at)

func tone(id: String) -> Color:
	return TREE.get(book.skills[id]["agac"], EARTH)

func out() -> Node3D:
	if stage == null:
		stage = main.get_node("Olaylar")
	return stage.sprites

func soil() -> int:
	return main.skill_view.resource.soil if main.skill_view.resource else 0

func draw(delta: float) -> void:
	out()
	if not _wired and main.skill_view.resource:
		_wired = true
		main.skill_view.resource.dug.connect(_gather)
	_heap = lerpf(_heap, soil() / 5.0, minf(delta * 6.0, 1.0))
	folk.begin()
	live.draw(delta)
	folk.draw(delta, main.room, main.player.position)
	folk.flush()
	words.tick(delta)

# --- Ortak parçalar ---

## Kazılan yer: kesek, toz, küçük çatlak.
func dig(at: Vector3, size := 1.0, way := Vector3.ZERO) -> void:
	folk.clods(at + Vector3(0, 0.1, 0), int(5 * size) + 2, 3.2 * sqrt(size), way, 0.8 + 0.4 * size)
	out().burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.1, 0), int(7 * size), 3.2, 3.0, 0.16, Color.WHITE, 0.0, 10.0, way)
	v._dust(at, int(4 * size) + 1, 0.8 * size, way)

func crack(at: Vector3, wide: float, life := 9.0) -> void:
	if main.room.is_walkable(at):
		out().mark(Sprites.CRACK, at, wide, life, Color(0.0, 0.0, 0.0, 0.85), randf() * TAU)

## Soluk ruh dumanı.
func mist(at: Vector3, count: int, wide: float, up := 0.4, alpha := 0.32) -> void:
	for k in count:
		var off := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * wide * sqrt(randf())
		out().fly(Sprites.MIST + k % 2, Sprites.FACE, at + off + Vector3(0, 0.25, 0), off * 0.3 + Vector3(0, up, 0), randf_range(0.8, 1.5), 0.6, 1.5, Color(0.62, 0.86, 0.95, alpha), 0.4, 0.0, 1.0, 0.4)

func motes(at: Vector3, count: int, color := GOLD, wide := 0.5) -> void:
	for k in count:
		out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-wide, wide), randf_range(0.2, 1.3), randf_range(-wide, wide)), Vector3(0, randf_range(0.5, 1.2), 0), 1.2, 0.2, 0.04, Color(color, 1.0), 1.0, -0.2, 0.4, 3.0)

## Küreğin çizdiği yay.
func arc(at: Vector3, way: Vector3, reach: float, cone: float, color: Color, life := 0.24, wide := 1.3) -> void:
	var last := Vector3.ZERO
	for k in 7:
		var spot := at + way.rotated(Vector3.UP, lerpf(-cone, cone, k / 6.0)) * reach * 0.82 + Vector3(0, 0.8, 0)
		if k > 0:
			fx.line(Fx.SLASH, last, spot, wide * (0.55 + 0.45 * sin(PI * k / 6.0)), life + 0.025 * k, color)
		last = spot

# --- Silah, atılma, toprak ---

func _cut(at: Vector3, way: Vector3, reach: float, cone: float, count: int) -> void:
	out()
	var spade: bool = main.arsenal_view.arsenal.levels.has("WPN_014")
	if spade:
		arc(at, way, reach, cone, Color(0.9, 0.94, 1.0), 0.2, 1.1)
		folk.clods(at + way * reach * 0.7, 2 + count, 2.2, way, 0.6)
	else: # Kapı demiri: düz, uzun, tek çizgi.
		fx.line(Fx.SLASH, at + way * 0.4 + Vector3(0, 0.8, 0), at + way * (reach + 0.4) + Vector3(0, 0.75, 0), 0.8, 0.2, Color(1.0, 0.85, 0.66))
		out().burst(Sprites.SPARK, Sprites.STREAK, at + way * reach + Vector3(0, 0.8, 0), 3 + 2 * count, 3.0, 0.4, 0.2, Color(GOLD, 1.0), 1.0, 7.0, way)
	if count > 0:
		say("nine_keser" if spade else "nine_saplar", at + way)
		main.camera.shake(0.07 if spade else 0.05)

## Atılma yerin altındandır: girdiği yerde çukur kapanır, çıktığı yerde toprak kabarır.
func _dive() -> void:
	var at: Vector3 = main.player.position
	var way := Vector3(main.player.facing.x, 0, main.player.facing.y)
	out()
	dig(at, 1.0, -way)
	hits.pits.append({"at": at, "t": 0.0, "life": 0.7, "en": 1.5, "boy": 1.5})
	stage.later(main.player.dash_time, func() -> void:
		if main.player.health.hp > 0.0:
			dig(main.player.position, 1.1, way * 0.4)
			fx.ground(Fx.RING, main.player.position, 2.4, 0.35, EARTH))

## Yakında ölenden sepete bir avuç toprak: dönenmez, gömülür.
func _gather(at: Vector3) -> void:
	folk.clods(at + Vector3(0, 0.2, 0), 2, 1.6, (main.player.position - at).normalized(), 0.6)
	for k in 5:
		var from := at + Vector3(randf_range(-0.3, 0.3), 0.2 + 0.1 * k, randf_range(-0.3, 0.3))
		out().fly(Sprites.TRAIL, Sprites.STREAK, from, (main.player.position + Vector3(0, 1.2, 0) - from) * 2.1, 0.45, 0.5, 0.2, Color(EARTH, 0.8), 0.6)

# --- Olaylar ---

func acted(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	out()
	if data.has("tas"): # Mermi mezar taşında kaldı.
		fx.sprite(Fx.FLASH, at, 1.0, 0.16, GHOST)
		out().burst(Sprites.CHIP, Sprites.TUMBLE, at, 4, 2.6, 1.6, 0.14, Color.WHITE, 0.0, 9.0)
		return
	if id == "" or not book.skills.has(id):
		return
	match what:
		"kullan":
			hits.begin(id, at, data)
		"toprak": # Sepetten dökülen toprak yeteneğe karışır.
			folk.clods(at + Vector3(0, 1.0, 0), 2 * int(data["adet"]), 2.6, Vector3.ZERO, 0.7)
			for k in int(data["adet"]):
				fx.ground(Fx.RING, at, 2.0 + 0.6 * k, 0.35 + 0.07 * k, EARTH, 0.6)
		"nova":
			hits.nova(id, at, data)
		"zincir":
			hits.chain(data["yol"])
		"kazar":
			dig(at, 0.5, data["yon"])
			crack(at, 1.2, 4.0)
		"cikar":
			hits.surface(at, data["yari"])
		"alan_ac":
			hits.open(id, at, data)
		"alan_basla":
			hits.start(id, at, data["yari"])
		"kur":
			hits.place(id, at, data["sey"])
		"kapan":
			hits.fall_in(at, data["yari"])
		"taret":
			fx.sprite(Fx.GLOW, at + Vector3(0, 0.75, 0), 1.3, 0.2, GOLD)
		"carpma":
			hits.impact(id, at)
		"gomulur":
			hits.bury(at)
		"yatar":
			hits.rest(at)
		"kalkar":
			hits.rise(at)
		"lokma":
			motes(at, 2, TEA, 0.4)
			out().fly(Sprites.WISP, Sprites.FACE, at + Vector3(0, 1.5, 0), Vector3(0, 0.5, 0), 1.1, 0.2, 0.5, Color(1.0, 0.92, 0.82, 0.4), 0.2, 0.0, 0.4, 0.4)
		"dogar":
			hits.wake(at)
		"gagalar":
			fx.sprite(Fx.FLASH, at + Vector3(0, 0.8, 0), 1.0, 0.16, GHOST)
			motes(at, 2, GOLD if data["birim"] == "fenerci_ruh" else GHOST, 0.2)
		"yandas_olur", "yandas_gider":
			mist(at, 3, 0.4, 0.9)
			folk.flower(at, 0.4, 5.0)
			motes(at, 4, GHOST, 0.3)
		"son":
			hits.end(id, at, data)
