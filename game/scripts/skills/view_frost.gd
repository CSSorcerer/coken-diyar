extends RefCounted
## Buzdolabı Şövalyesi'nin yetenek görüntüsü (GDD 15, 18): yükleme, an, çevrenin tepkisi, iz, sönme. view_cast.gd olayları buraya verir;
## sürenler view_frost_live.gd'de, eşyalar view_larder.gd'de. Üç ağacın üç ışığı: Cold mavi, Door emaye akı, Larder kapağın sıcak sarısı.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Larder := preload("res://game/scripts/skills/view_larder.gd")
const Alive := preload("res://game/scripts/skills/view_frost_live.gd")
const Hits := preload("res://game/scripts/skills/view_frost_hits.gd")
const COLD := Color(0.52, 0.80, 1.0)
const SNOW := Color(0.86, 0.95, 1.0)
const ENAMEL := Color(1.0, 0.94, 0.78)
const WARM := Color(1.0, 0.74, 0.34)
const ROT := Color(0.62, 0.86, 0.32) ## Arkadaki kavanoz.
const TREE := {"soguk": COLD, "kapak": ENAMEL, "kiler": WARM}

var v: Node3D ## view_cast.gd
var main: Node
var book: RefCounted
var fx: Node3D
var stage: Node3D ## Olay sahnesi (fx/stage.gd); bizden sonra kurulur.
var larder := Larder.new()
var live := Alive.new()
var hits := Hits.new()

func setup(view: Node3D) -> void:
	v = view
	main = v.main
	book = v.book
	fx = v.fx
	v.add_child(larder)
	live.h = self
	hits.h = self
	main.room.rebuilt.connect(func(_seed: int) -> void: larder.bits.clear())
	main.arsenal_view.arsenal.swings.swung.connect(_swung)
	main.arsenal_view.arsenal.swings.cut.connect(_cut)
	_shoves.call_deferred()

func _shoves() -> void:
	main.skill_view.shove.bumped.connect(func(at: Vector3) -> void:
		slam(at, 0.8)
		say("SKL_150_carpma", at))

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
	out()
	larder.begin()
	live.draw(delta)
	larder.draw(delta, main.room, main.player.position)
	larder.flush()

# --- Ortak parçalar ---

## Soğuk duman: yerde yayılır, ağır ağır erir.
func fog(at: Vector3, count: int, wide: float, way := Vector3.ZERO, alpha := 0.3) -> void:
	for k in count:
		var off := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * wide * sqrt(randf())
		out().fly(Sprites.MIST + k % 2, Sprites.FACE, at + off + Vector3(0, 0.25, 0), way + off * 0.4 + Vector3(0, 0.15, 0), randf_range(0.8, 1.5), 0.7, 1.7, Color(0.75, 0.88, 1.0, alpha), 0.15, 0.0, 1.2, 0.4)

func rime(at: Vector3, wide: float, life := 6.0) -> void:
	if main.room.is_walkable(at):
		out().mark(Sprites.FROST, at, wide, life, Color(0.72, 0.88, 1.0, 0.85), randf() * TAU)

func glints(at: Vector3, count: int, power: float, color := SNOW) -> void:
	out().burst(Sprites.SPARK, Sprites.STREAK, at, count, power, 0.5, 0.26, Color(color, 1.0), 1.0, 6.0)

## Yayı izleyen kesik: savurmanın ortak izi.
func arc(at: Vector3, way: Vector3, reach: float, cone: float, color: Color, life := 0.26, wide := 1.3) -> void:
	var last := Vector3.ZERO
	for k in 7:
		var spot := at + way.rotated(Vector3.UP, lerpf(-cone, cone, k / 6.0)) * reach * 0.82 + Vector3(0, 0.85, 0)
		if k > 0:
			fx.line(Fx.SLASH, last, spot, wide * (0.55 + 0.45 * sin(PI * k / 6.0)), life + 0.025 * k, color)
		last = spot

## Kapının tok darbesi: toz, çatlak, sarsıntı.
func slam(at: Vector3, size := 1.0) -> void:
	fx.sprite(Fx.FLASH, at + Vector3(0, 0.9, 0), 2.6 * size, 0.2, ENAMEL)
	fx.ground(Fx.RING, at, 3.4 * size, 0.35, ENAMEL)
	v._dust(at, 6, size)
	glints(at + Vector3(0, 0.8, 0), 5, 3.6)
	out().mark(Sprites.CRACK, at, 1.6 * size, 8.0, Color(0, 0, 0, 0.7), randf() * TAU)
	main.camera.shake(0.16 * size)

func warmth(at: Vector3, count: int, color := WARM) -> void:
	for k in count:
		out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.5, 0.5), randf_range(0.3, 1.4), randf_range(-0.5, 0.5)), Vector3(0, randf_range(0.6, 1.3), 0), 1.1, 0.22, 0.05, Color(color, 1.0), 1.0, -0.2, 0.4, 3.0)

# --- Silah ---

func _swung(_way: Vector3, _time: float) -> void:
	out()
	say("sovalye_savurur")

func _cut(at: Vector3, way: Vector3, reach: float, cone: float, hits: int) -> void:
	out()
	var tongs: bool = main.arsenal_view.arsenal.levels.has("WPN_012")
	arc(at, way, reach, cone, COLD if tongs else Color(0.95, 0.9, 0.86), 0.2, 0.9 if tongs else 1.4)
	if hits > 0:
		say("sovalye_keser", at + way)
		main.camera.shake(0.05 if tongs else 0.1)
	if tongs:
		rime(at + way * reach * 0.7, 1.5, 3.0)
	else:
		out().burst(Sprites.CHIP, Sprites.TUMBLE, at + way * reach * 0.7 + Vector3(0, 0.2, 0), 2 + 2 * hits, 2.6, 2.0, 0.14, Color.WHITE, 0.0, 9.0)

# --- Olaylar ---

func acted(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	if id == "" or not book.skills.has(id):
		return
	out()
	match what:
		"kullan":
			_begin(id, at, data)
		"nova":
			hits.nova(id, at, data)
		"nefes":
			var far: Vector3 = at + data["yon"] * data["uzun"] * randf_range(0.35, 0.85)
			rime(far, 2.0, 5.0)
			fog(far, 1, 0.8, (data["yon"] as Vector3) * 1.6)
			stage.gust(far, 2.6, 0.7, 0.4)
		"alan_ac":
			if id == "SKL_164":
				larder.add({"tur": "atilan", "parca": "kavanoz", "from": rig().muzzle_at(), "at": at, "sure": 0.28, "left": 0.28})
			elif id == "SKL_166":
				warmth(at, 8)
				v._dust(at, 5, 1.6)
				fx.ground(Fx.RING, at, data["yari"] * 2.2, 0.6, WARM)
		"alan_basla":
			hits.start(id, at, data["yari"])
		"alan_vur":
			if id == "SKL_144":
				larder.spike(at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * data["yari"] * sqrt(randf()), randf_range(0.6, 1.0))
		"carpma":
			hits.impact(id, at)
		"seker":
			fx.sprite(Fx.FLASH, at, 1.0, 0.14, tone(id))
		"kirilir":
			larder.shards(at + Vector3(0, 0.7, 0), 7, 4.4)
			fx.sprite(Fx.FLASH, at + Vector3(0, 0.8, 0), 3.0, 0.28, SNOW)
			fx.ground(Fx.ICE, at, 3.2, 1.4, COLD)
			glints(at + Vector3(0, 0.8, 0), 8, 5.0)
			main.camera.shake(0.14)
		"bitince":
			hits.burst(at, data["yari"])
		"yansir":
			fx.sprite(Fx.FLASH, at, 1.7, 0.22, ENAMEL)
			fx.line(Fx.SLASH, at, at + data["yon"] * 2.4, 0.9, 0.25, ENAMEL)
		"lokma":
			warmth(at, 3, Color(1.0, 0.86, 0.5))
			fx.ground(Fx.GLOW, at, 2.6, 0.5, WARM, 0.35)
		"iz":
			var way: Vector3 = data["yon"]
			fx.line(Fx.SLASH, at - way * 1.8 + Vector3(0, 0.9, 0), at + Vector3(0, 1.0, 0), 1.5, 0.22, ENAMEL)
			v._dust(at, 1, 0.9, -way * 0.4, 0.4)
			rime(at, 1.3, 3.0)
		"tosla":
			slam(at + data["yon"] * 0.6, 1.2)
		"son":
			hits.end(id, at, data)

func _begin(id: String, at: Vector3, data: Dictionary) -> void:
	rig().next_clip = book.skills[id].get("klip", "")
	var door: Vector3 = rig().muzzle_at()
	var way: Vector3 = data["yon"]
	fx.sprite(Fx.GLOW, door, 1.8, 0.3, WARM) # Kapak ne için açılırsa açılsın, önce içerideki ışık görünür.
	match id:
		"SKL_143":
			larder.shards(at + way * 0.6 + Vector3(0, 0.9, 0), 3, 2.0, 0.6)
			fog(at + way * 0.8, 2, 0.4, way * 1.5)
		"SKL_144", "SKL_147":
			fog(at, 7, 1.2)
			fx.ground(Fx.RING, at, 3.0, 0.4, COLD)
		"SKL_150":
			fx.ground(Fx.RING, at, 2.6, 0.3, ENAMEL)
			v._dust(at, 5, 1.0, -way)
			stage.gust(at, 3.0, 1.0)
		"SKL_151":
			fx.ground(Fx.HEARTH, at, 3.2, 2.4, COLD, 0.9)
			fx.sprite(Fx.PLATE, at + Vector3(0, 1.0, 0), 3.0, 0.35, ENAMEL)
			larder.shards(at + Vector3(0, 0.6, 0), 4, 2.0, 0.5)
		"SKL_156":
			fx.sprite(Fx.PLATE, at + Vector3(0, 1.0, 0), 3.4, 0.5, ENAMEL)
			glints(at + Vector3(0, 1.2, 0), 9, 3.2, ENAMEL)
		"SKL_157": # Nöbet: arma yere iner, kapağın ışığı ayakta durur.
			fx.ground(Fx.RING, at, 9.0, 0.7, WARM)
			out().fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.1, 2.4, 6.5, Color(WARM, 0.8), 1.0)
			stage.flash(at + Vector3(0, 2.0, 0), WARM, 3.0, 0.9, 9.0)
			stage.gust(at, 7.0, 1.0)
			main.camera.shake(0.25)
		"SKL_160":
			larder.add({"tur": "sunulan", "parca": "tabak", "kapak": true, "yer": way * 0.75, "size": 1.35, "left": 1.5})
			warmth(at + way * 0.6, 6)
		"SKL_163":
			larder.add({"tur": "sunulan", "parca": "kupa", "yer": way * 0.7 + Vector3(0, 0.15, 0), "size": 1.6, "left": 1.2})
			out().burst(Sprites.DROP, Sprites.TUMBLE, at + way * 0.6 + Vector3(0, 1.8, 0), 6, 2.0, 1.2, 0.14, Color(1.2, 1.2, 1.25), 0.0, 9.0)
			fx.ground(Fx.RING, at, 3.4, 0.5, ENAMEL)
		"SKL_167": # Saklanan Yemek: bütün oyunun bir tabağı. Gök bir an sofra ışığı olur.
			larder.add({"tur": "sunulan", "parca": "tabak", "kapak": true, "yer": way * 0.9 + Vector3(0, 0.25, 0), "size": 2.1, "left": 2.6})
			fx.sprite(Fx.DAWN, at + Vector3(0, 2.8, -1.2), 9.0, 2.2, WARM)
			fx.ground(Fx.HEARTH, at, 5.0, 2.6, WARM)
			fx.ground(Fx.RING, at, 7.0, 0.9, WARM)
			warmth(at, 16)
			stage.lamp_boost = 2.0
			stage.flash(at + Vector3(0, 2.0, 0), WARM, 4.2, 1.8, 11.0)
