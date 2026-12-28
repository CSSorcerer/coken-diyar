extends RefCounted
## Tavuk Büyücüsü'nün yetenek görüntüsü (GDD 15, 18): yükleme, an, çevrenin tepkisi, iz, sönme. view_cast.gd olayları buraya verir;
## yaşayan parçaların her kare çizimi view_hen_live.gd'dedir. Kuralı bilmez, hasara dokunmaz.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Brood := preload("res://game/scripts/skills/view_brood.gd")
const Alive := preload("res://game/scripts/skills/view_hen_live.gd")
const DAWN := Color(1.0, 0.50, 0.16) ## Şafak: kordan altına.
const GOLD := Color(1.0, 0.78, 0.36)
const DOWNY := Color(0.96, 0.82, 0.52) ## Kuluçka: hav ve kabuk.
const SKY := Color(0.62, 0.72, 1.0) ## Tüy: göç yolunun soğuk göğü.
const TREE := {"safak": DAWN, "kulucka": DOWNY, "tuy": SKY}

var v: Node3D ## view_cast.gd
var main: Node
var book: RefCounted
var fx: Node3D
var brood := Brood.new()
var stage: Node3D ## Olay sahnesi (fx/stage.gd); bizden sonra kurulur.
var live := Alive.new()
var bits: Array[Dictionary] = [] ## Savrulan kabuklar, yere saplanan telekler, sıralı yumurtalar.

func setup(view: Node3D) -> void:
	v = view
	main = v.main
	book = v.book
	fx = v.fx
	v.add_child(brood)
	live.h = self
	main.room.rebuilt.connect(func(_seed: int) -> void: bits.clear())

func rig() -> Node3D:
	return main.player.get_node("Model")

func tone(id: String) -> Color:
	return TREE.get(book.skills[id]["agac"], GOLD)

func out() -> Node3D:
	if stage == null:
		stage = main.get_node("Olaylar")
	return stage.sprites

func draw(delta: float) -> void:
	brood.begin()
	live.draw(delta)
	brood.flush()

# --- Ortak parçalar ---

## Tüy savrulur: her Tavuk yeteneğinin ortak izi. `way`: ağırlıklı yön.
func feathers(at: Vector3, count: int, power: float, way := Vector3.ZERO, size := 0.3) -> void:
	out().burst(Sprites.FEATHER, Sprites.TUMBLE, at, count, power, 4.5, size, Color(0.95, 0.92, 0.85), 0.0, 1.5, way, 2.4)

func shells(at: Vector3, count: int, power: float, size := 0.8) -> void:
	for k in count:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + randf() * 0.7) / count)
		bits.append({"tur": "kabuk", "at": at + Vector3(0, 0.25, 0), "vel": way * power * randf_range(0.5, 1.0) + Vector3(0, power * randf_range(0.7, 1.2), 0), "left": randf_range(2.5, 4.5), "spin": randf_range(4.0, 11.0), "axis": Vector3(randf() - 0.5, 0.3, randf() - 0.5).normalized(), "size": size * randf_range(0.7, 1.1), "yas": 0.0})
	while bits.size() > 60:
		bits.pop_front()

func scorch(at: Vector3, wide: float) -> void:
	if v.ruin and v.ruin.alive and main.room.is_walkable(at):
		v.ruin.marks.add(v.ruin.marks.SCORCH, at, Vector2.ONE * wide, v.ruin.marks.COOL)

func tongues(at: Vector3, count: int, power: float, life := 0.55) -> void:
	for k in count:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + randf() * 0.5) / count)
		out().fly(Sprites.TONGUE + k % 2, Sprites.FACE, at + way * 0.5 + Vector3(0, 0.4, 0), way * power, life, 0.95, 0.35, Color(DAWN.lerp(GOLD, randf() * 0.7), 1.0), 1.0, 0.0, 3.0, 0.0, randf_range(-0.3, 0.3))

# --- Olaylar ---

func acted(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	if id == "" or not book.skills.has(id):
		return
	match what:
		"kullan":
			_begin(id, at, data)
		"nova":
			_nova(id, at, data)
		"alan_ac":
			_open(id, at, data)
		"alan_basla":
			_start(id, at, data["yari"])
		"alan_vur":
			if id == "SKL_123":
				feathers(at + Vector3(0, 0.5, 0), 2, 1.2)
			else:
				tongues(at, 3, 1.4)
		"dogar":
			_hatch(at, data["birim"])
		"kur": # Gömülü yumurta: toprağı eşer, bırakır, örter.
			v._dust(at, 5, 0.7)
			out().burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.1, 0), 6, 2.4, 5.0, 0.17, Color.WHITE, 0.0, 9.0)
		"patla", "kapan":
			_burst(id, at, data["yari"])
		"carpma":
			_impact(id, at)
		"gagalar":
			fx.sprite(Fx.GLOW, at + Vector3(0, 0.35, 0), 0.8 if data["birim"] == "civciv" else 2.0, 0.14, GOLD)
			out().burst(Sprites.FEATHER if data["birim"] == "civciv" else Sprites.SPARK, Sprites.TUMBLE if data["birim"] == "civciv" else Sprites.STREAK, at + Vector3(0, 0.3, 0), 1 if data["birim"] == "civciv" else 6, 2.0, 1.6, 0.13 if data["birim"] == "civciv" else 0.3, DOWNY, 0.0 if data["birim"] == "civciv" else 1.0, 2.0)
			if data["birim"] == "horoz":
				fx.ground(Fx.PECK, at, 1.9, 1.2, DAWN)
				main.camera.shake(0.08)
		"yandas_olur":
			feathers(at + Vector3(0, 0.3, 0), 5 if data["birim"] == "civciv" else 16, 2.2, Vector3.ZERO, 0.2)
		"yandas_gider":
			_leave(at, data["birim"])
		"yumurta":
			fx.ground(Fx.RING, at, 1.3, 0.5, DOWNY)
			v._dust(at, 2, 0.4)
		"perde", "siper":
			fx.sprite(Fx.FLASH, at + Vector3(0, 1.0, 0), 1.9, 0.2, DOWNY)
			feathers(at + Vector3(0, 1.0, 0), 3, 2.0, Vector3.ZERO, 0.24)
		"iz":
			var way: Vector3 = data["yon"]
			fx.line(Fx.SLASH, at - way * 1.8 + Vector3(0, 0.9, 0), at + Vector3(0, 1.0, 0), 1.1, 0.24, SKY)
			if randf() < 0.6:
				bits.append({"tur": "telek", "at": at + Vector3(randf_range(-0.7, 0.7), 1.1, randf_range(-0.7, 0.7)), "vel": Vector3(0, -0.6, 0), "left": 3.0, "yaw": randf() * TAU, "yas": 0.0})
		"isin":
			if randf() < 0.5:
				out().fly(Sprites.TONGUE, Sprites.FACE, at + Vector3(0, 0.3, 0), Vector3(0, 1.0, 0), 0.5, 0.6, 0.15, Color(DAWN, 1.0), 1.0)
		"son":
			_end(id, at, data)

## Yükleme: her ağacın kendi hareketi, her yeteneğin kendi klibi.
func _begin(id: String, at: Vector3, data: Dictionary) -> void:
	rig().next_clip = book.skills[id].get("klip", "")
	var staff: Vector3 = rig().muzzle_at()
	var color := tone(id)
	fx.sprite(Fx.GLOW, staff, 1.7, 0.28, color)
	match id:
		"SKL_100": # İlk Işık: taş bir nefes ısınır, kor çiçeği açar.
			out().fly(Sprites.SWIRL, Sprites.FACE, staff, Vector3.ZERO, 0.26, 1.2, 0.3, Color(GOLD, 1.0), 1.0, 0.0, 0.0, 12.0)
			fx.sprite(Fx.SUN, staff, 1.1, 0.24, DAWN)
		"SKL_103", "SKL_117", "SKL_116":
			stage.lamp_boost = 3.4
			fx.ground(Fx.GLOW, at, 5.0, 0.8, GOLD, 0.6)
		"SKL_107":
			stage.lamp_boost = 2.4
		"SKL_111", "SKL_113":
			feathers(at + Vector3(0, 0.9, 0), 2, 1.6)
		"SKL_114":
			for side: float in [-1.0, 1.0]:
				out().fly(Sprites.SWIRL, Sprites.FACE, at + Vector3(side * 0.7, 0.9, 0), Vector3(-side * 0.8, 0.3, 0), 0.5, 1.6, 0.6, Color(DOWNY, 0.8), 1.0, 0.0, 0.0, side * 7.0)
			feathers(at + Vector3(0, 1.4, 0), 10, 2.4)
			fx.ground(Fx.RING, at, 3.4, 0.6, DOWNY)
		"SKL_120":
			feathers(at + Vector3(0, 1.0, 0), 4, 2.6, data["yon"])
			fx.ground(Fx.RING, at, 2.2, 0.25, SKY)
		"SKL_121":
			fx.ground(Fx.RING, at, 3.0, 0.4, SKY)
			feathers(at + Vector3(0, 0.7, 0), 8, 3.0, -(data["yon"] as Vector3))
			stage.gust(at, 3.6, 1.1)
		"SKL_124":
			var spot: Vector3 = data["yer"]
			fx.ground(Fx.PECK, spot, book.reach(id) * 2.3, 1.6, Color(0.95, 0.28, 0.14))
			fx.line(Fx.SLASH, staff, spot + Vector3(0, 0.3, 0), 0.8, 0.22, GOLD)
			fx.ground(Fx.RING, spot, 3.0, 0.4, GOLD)
			v._dust(spot, 5, 1.0)
			main.camera.shake(0.1)
		"SKL_127":
			fx.sprite(Fx.DAWN, at + Vector3(0, 2.6, -1.0), 9.0, 1.2, SKY)
			stage.gust(at, 9.0, 1.4, 1.4)

func _nova(id: String, at: Vector3, data: Dictionary) -> void:
	var wide: float = data["yari"] * 2.0
	match id:
		"SKL_103": # Ötüş: gök bir an açılır, ses halka halka gider.
			fx.sprite(Fx.DAWN, at + Vector3(0, 3.0, -1.2), 11.0, 1.5, GOLD)
			for k in 3:
				stage.later(0.12 * k, func() -> void: fx.ground(Fx.TOLL, at, wide * (0.8 + 0.2 * k), 0.8, GOLD))
			feathers(at + Vector3(0, 1.6, 0), 6, 2.4)
			stage.gust(at, wide, 1.1, 0.9)
			main.camera.shake(0.18)
		"SKL_104": # Tan Halkası: ufuk çizgisi çevreye yayılır.
			fx.ground(Fx.RING, at, wide * 1.15, 0.7, DAWN)
			fx.ground(Fx.RING, at, wide * 0.8, 0.5, GOLD)
			fx.sprite(Fx.FLASH, at + Vector3(0, 0.9, 0), wide * 0.8, 0.35, GOLD)
			tongues(at, 18, data["yari"] * 3.4, 0.6)
			stage.flash(at + Vector3(0, 1.4, 0), DAWN, 5.0, 0.6, wide)
			out().mark(Sprites.MIST, at, wide * 0.9, 7.0, Color(0.05, 0.03, 0.02, 0.5), randf() * TAU)
			main.camera.shake(0.22)
		"SKL_117": # Her Şey Çıkar: çevrede yumurtalar belirir, içten dışa çatlar.
			fx.sprite(Fx.DAWN, at + Vector3(0, 3.0, -1.2), 12.0, 1.8, DOWNY)
			for k in 18:
				var far: float = 1.4 + (k % 3) * data["yari"] * 0.3
				bits.append({"tur": "yumurta", "at": at + Vector3.RIGHT.rotated(Vector3.UP, k * 2.4) * far, "left": 0.25 + far * 0.09, "yas": 0.0, "yaw": k * 1.3})
			fx.ground(Fx.RING, at, wide * 1.1, 0.8, DOWNY)
			stage.flash(at + Vector3(0, 2.0, 0), GOLD, 7.0, 0.9, wide)
			main.camera.shake(0.35)
		"SKL_126": # Kabarma: iki kanat açılır, hava dibinden kalkar.
			fx.ground(Fx.RING, at, wide * 1.25, 0.45, SKY)
			fx.ground(Fx.RING, at, wide * 0.8, 0.6, Color(0.9, 0.94, 1.0))
			for k in 12:
				var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 12.0)
				out().fly(Sprites.TRAIL, Sprites.STREAK, at + way * 0.8 + Vector3(0, 0.3, 0), way * 7.5 + Vector3(0, 3.0, 0), 0.42, 1.4, 0.7, Color(SKY, 0.8), 1.0, 0.0, 2.4)
			feathers(at + Vector3(0, 0.6, 0), 16, 5.0)
			v._dust(at, 9, data["yari"] * 0.6, Vector3.ZERO, 0.55)
			stage.gust(at, wide * 1.3, 1.6, 0.8)
			main.camera.shake(0.26)

func _open(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_101": # Yumurta asadan kavisle gider.
			bits.append({"tur": "atilan", "from": rig().muzzle_at(), "at": at, "left": 0.2, "yas": 0.0})
		"SKL_107":
			out().mark(Sprites.SIGIL, at, data["yari"] * 1.3, 2.0, Color(GOLD, 0.9), 0.0, 1.0, 1.4)
			fx.sprite(Fx.DAWN, at + Vector3(0, 1.6, -0.6), data["yari"] * 2.4, 1.6, DAWN)
		"SKL_123":
			feathers(at + Vector3(0, 0.8, 0), 14, 3.4)
			stage.gust(at, data["yari"] * 2.2, 0.8)

func _start(id: String, at: Vector3, radius: float) -> void:
	if id == "SKL_101":
		stage.later(0.16, func() -> void:
			shells(at, 3, 2.6)
			fx.ground(Fx.RING, at, radius * 2.0, 0.35, DAWN)
			tongues(at, 8, radius * 2.2)
			stage.flash(at + Vector3(0, 0.8, 0), DAWN, 3.6, 0.5, 5.0))
	elif id == "SKL_107":
		fx.ground(Fx.RING, at, radius * 2.3, 0.7, GOLD)
		fx.sprite(Fx.FLASH, at + Vector3(0, 2.4, 0), radius * 1.6, 0.5, GOLD)
		tongues(at, 22, radius * 2.6, 0.8)
		main.camera.shake(0.4)

func _hatch(at: Vector3, unit: String) -> void:
	if unit == "civciv":
		shells(at, 2, 1.6, 0.55)
		fx.sprite(Fx.GLOW, at + Vector3(0, 0.3, 0), 1.5, 0.35, DOWNY)
		out().burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 0.25, 0), 2, 1.4, 2.0, 0.13, DOWNY, 0.0, 1.5)
		return
	# Old Redcomb: ışık sütunundan iner; ilk ötüşünde yer titrer.
	out().fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.2, 2.6, 7.0, Color(DAWN, 0.9), 1.0)
	fx.sprite(Fx.DAWN, at + Vector3(0, 2.2, -0.8), 8.0, 1.6, DAWN)
	fx.ground(Fx.PECK, at, 3.4, 2.4, DAWN)
	fx.ground(Fx.RING, at, 5.0, 0.6, GOLD)
	tongues(at, 14, 5.0, 0.7)
	feathers(at + Vector3(0, 1.6, 0), 12, 3.6, Vector3.ZERO, 0.42)
	v._dust(at, 8, 1.6)
	stage.flash(at + Vector3(0, 2.0, 0), DAWN, 6.0, 0.9, 8.0)
	main.camera.shake(0.35)

func _leave(at: Vector3, unit: String) -> void:
	var high := 0.3 if unit == "civciv" else 1.4
	for k in 3 if unit == "civciv" else 12:
		out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.4, 0.4), high * randf_range(0.4, 1.6), randf_range(-0.4, 0.4)), Vector3(0, randf_range(0.8, 2.0), 0), 1.4, 0.24, 0.06, Color(GOLD, 1.0), 1.0, -0.2, 0.4, 3.0)
	feathers(at + Vector3(0, high, 0), 1 if unit == "civciv" else 9, 1.4, Vector3.ZERO, 0.16 if unit == "civciv" else 0.4)

func _burst(id: String, at: Vector3, radius: float) -> void:
	shells(at, 4 if id == "SKL_111" else 6, 3.4)
	fx.ground(Fx.RING, at, radius * 2.3, 0.4, GOLD)
	fx.sprite(Fx.FLASH, at + Vector3(0, 0.6, 0), radius * 1.5, 0.3, DOWNY)
	fx.ground(Fx.YOLK, at, radius * 1.3, 3.2, DAWN) # Sarısı bir süre yerde kalır.
	feathers(at + Vector3(0, 0.4, 0), 5, 2.8)
	if id == "SKL_113":
		out().burst(Sprites.CLOD, Sprites.TUMBLE, at, 12, 5.0, 6.0, 0.24, Color.WHITE, 0.0, 11.0)
		out().mark(Sprites.CRACK, at, radius * 1.4, 9.0, Color(0, 0, 0, 0.75), randf() * TAU)
		stage.flash(at + Vector3(0, 0.6, 0), GOLD, 4.0, 0.35, 6.0)
	v._dust(at, 4, radius * 0.5)
	main.camera.shake(0.2 if id == "SKL_113" else 0.13)

func _impact(id: String, at: Vector3) -> void:
	fx.sprite(Fx.GLOW, at, 1.4, 0.2, tone(id))
	if id == "SKL_100":
		fx.sprite(Fx.FLASH, at, 1.7, 0.26, DAWN)
		out().burst(Sprites.PETAL, Sprites.FACE, at, 5, 2.4, 0.8, 0.22, Color(GOLD, 1.0), 1.0, 1.0)
		scorch(Vector3(at.x, 0, at.z), 0.8)
	elif id == "SKL_120": # Tüy saplanır kalır.
		feathers(at, 2, 1.8, Vector3.ZERO, 0.22)
		bits.append({"tur": "telek", "at": Vector3(at.x + randf_range(-0.4, 0.4), 0.05, at.z + randf_range(-0.4, 0.4)), "vel": Vector3.ZERO, "left": 3.5, "yaw": randf() * TAU, "yas": 0.0, "dik": true})

func _end(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_100":
			if data["neden"] == "bit":
				fx.sprite(Fx.GLOW, at, 1.0, 0.3, DAWN)
				out().burst(Sprites.SPARK, Sprites.FACE, at, 3, 1.2, 0.8, 0.16, Color(GOLD, 1.0), 1.0, 2.0)
		"SKL_101", "SKL_107":
			scorch(at, book.reach(id) * 1.3)
			if v.ruin and v.ruin.alive:
				v.ruin.puffs.smoke(at + Vector3(0, 0.3, 0), 0.6)
			if id == "SKL_107":
				tongues(at + Vector3(0, 2.0, 0), 10, 1.4, 0.9)
		"SKL_121":
			feathers(at + Vector3(0, 0.5, 0), 5, 2.0)
			v._dust(at, 5, 1.0)
		"SKL_114":
			feathers(at if at != Vector3.ZERO else main.player.position + Vector3(0, 1.0, 0), 6, 1.6)
