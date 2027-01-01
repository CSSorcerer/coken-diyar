extends Node3D
## Yeni yeteneklerin görüntüsü (GDD 04, 15): yükleme, salınım, çarpma, iz, sönme. Kuralı bilmez, yalnız `book.acted` olaylarını dinler.
## Tek satırla bağlanır: fx/feedback.gd -> attach(main). skill_view'ın çocuğudur; kasabada onunla birlikte gizlenir.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Things := preload("res://game/scripts/skills/view_things.gd")
const Alive := preload("res://game/scripts/skills/view_live.gd")
const World := preload("res://game/scripts/skills/view_world.gd")
const Surroundings := preload("res://game/scripts/enemies/surroundings.gd")
const LIGHT := Color(1.0, 0.6, 0.2) ## Fener ağacı: sıcak ışık.
const WAX := Color(0.86, 0.2, 0.13) ## Teslimat ağacı: mühür kırmızısı.
const CHALK := Color(0.72, 0.86, 1.0) ## Yol ağacı: ay tozu, buz.
const OWN := {"CHR_002": "res://game/scripts/skills/view_hen.gd", "CHR_003": "res://game/scripts/skills/view_frost.gd", "CHR_004": "res://game/scripts/skills/view_nine.gd", "CHR_005": "res://game/scripts/skills/view_clock.gd"}
const TREE := {"fener": LIGHT, "teslimat": WAX, "yol": CHALK}

var main: Node
var book: RefCounted
var ruin: Node3D
var fx := Fx.new()
var things := Things.new()
var world := World.new()
var own: RefCounted ## Kurye'den başka sınıfın kendi görüntüsü (view_<sınıf>.gd): olayı ve canlı parçayı o çizer.
var _signs: Array[Dictionary] = [] ## Sapma levhaları.
var _time := 0.0

static func attach(main_node: Node) -> void:
	var view: Node3D = load("res://game/scripts/skills/view_cast.gd").new()
	main_node.skill_view.add_child(view)
	view.setup(main_node)

func setup(main_node: Node) -> void:
	main = main_node
	book = main.skill_view.book
	book.player = main.player
	for child in main.traps.get_children():
		if child.has_method("chips"):
			ruin = child
	add_child(fx)
	add_child(things)
	var around := Surroundings.new()
	around.room = main.room
	around.ruin = ruin
	main.swarm_view.swarm.world = around
	world.setup(main, fx, ruin)
	if OWN.has(main.class_id):
		own = load(OWN[main.class_id]).new()
		own.setup(self)
		book.acted.connect(own.acted)
	else:
		book.acted.connect(_acted)
	main.room.rebuilt.connect(func(_seed: int) -> void: _signs.clear())

## Sahne kapanırken: sınıfın görüntüsü ile parçaları (`h`) birbirini tutar; bağ kesilmezse bellekte kalırlar.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and own:
		for name_: String in ["live", "hits", "loose"]:
			if own.get(name_):
				own.get(name_).h = null

func _color(id: String) -> Color:
	return TREE.get(book.skills[id]["agac"], LIGHT)

func _dust(at: Vector3, count: int, wide: float, way := Vector3.ZERO, alpha := 0.4) -> void:
	if ruin and ruin.alive:
		ruin.puffs.dust(at, count, wide, way, alpha)

func _embers(at: Vector3, count: int, power: float) -> void:
	if ruin and ruin.alive:
		ruin.puffs.embers(at, count, power)

func _acted(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	var tone := _color(id) if id != "" else LIGHT
	match what:
		"kullan":
			_begin(id, at, data, tone)
		"nova":
			_nova(at, data, tone)
		"zincir":
			var path: Array = data["yol"]
			for k in path.size() - 1:
				fx.line(Fx.CHAIN, path[k], path[k + 1], 1.3, 0.38 + 0.05 * k, tone)
				fx.sprite(Fx.GLOW, path[k + 1], 1.7, 0.3 + 0.05 * k, tone)
				_embers(path[k + 1], 3, 1.8)
		"kur":
			_dust(at, 4, 0.8)
			fx.ground(Fx.RING, at, 2.4, 0.4, tone)
			if book.skills[id]["davranis"] == "taret":
				_light_up(data["sey"], at)
		"taret":
			fx.sprite(Fx.GLOW, at + Vector3(0, 1.1, 0), 1.6, 0.18, LIGHT)
		"carpma":
			var cold: bool = book.skills[id]["agac"] == "yol"
			fx.sprite(Fx.GLOW, at, 1.3, 0.2, tone)
			if book.skills[id].get("etiket", "") == "koli":
				_paper(at, 3)
			elif not cold:
				_embers(at, 4, 2.0)
			if ruin and ruin.alive:
				ruin.debris.scatter(Vector3(at.x, 0.4, at.z), 2, 2.4, Vector3.ZERO, 0.6)
		"patla", "kapan":
			_burst(id, at, data, tone, what == "kapan")
		"birak":
			if ruin and ruin.alive: # İneceği yerde büyüyen gölge.
				ruin.marks.add(ruin.marks.SHADOW, at, Vector2.ONE * 1.5, 0.55, randf() * TAU)
		"gaga":
			_paper(at, 1)
			fx.sprite(Fx.GLOW, at, 0.9, 0.16, CHALK)
		"iade":
			fx.sprite(Fx.STAMP, at + Vector3(0, 1.0, 0), 1.5, 0.45, WAX)
			fx.ground(Fx.RING, at, 2.6, 0.35, WAX)
		"isinlan":
			_detour(at, data)
		"iz":
			var way: Vector3 = data["yon"]
			fx.line(Fx.SLASH, at - way * 1.9 + Vector3(0, 0.6, 0), at + Vector3(0, 0.75, 0), 1.0, 0.26, CHALK)
			_dust(at, 1, 0.8, -way * 0.3, 0.35)
			if book.stats.total("kis_yolu") > 0.0:
				fx.ground(Fx.ICE, at, 2.0, 2.4, CHALK)
		"tosla":
			_dust(at + data["yon"] * 0.6, 4, 1.0)
			main.camera.shake(0.2)
		"sicra":
			var to: Vector3 = data["yer"]
			fx.line(Fx.SLASH, at + Vector3(0, 0.8, 0), to + Vector3(0, 0.9, 0), 1.5, 0.34, CHALK)
			fx.ground(Fx.RING, to, 2.6, 0.32, CHALK)
			_dust(to, 2, 0.8)
			main.camera.shake(0.14)
		"isin":
			if ruin and ruin.alive and randf() < 0.5:
				ruin.puffs.embers(at + Vector3(0, 0.7, 0), 1, 1.8)
				if randf() < 0.25:
					ruin.puffs.smoke(at, 0.3)
		"tahsil":
			fx.ground(Fx.STAMP, at, 1.9, 0.8, WAX)
			_paper(at + Vector3(0, 0.5, 0), 2)
			if int(data["altin"]) > 0 and main.room.is_walkable(at):
				main.ground_loot.drop({"tur": "altin", "miktar": int(data["altin"])}, at)
		"son":
			_end(at, data)

## Yükleme anı: her ağacın kendi hareketi.
func _begin(id: String, at: Vector3, data: Dictionary, tone: Color) -> void:
	match book.skills[id]["davranis"]:
		"kanal":
			fx.sprite(Fx.GLOW, at + Vector3(0, 1.3, 0), 2.6, 0.3, tone)
		"cagir":
			for k in 5:
				_paper(at + Vector3(0, 1.4, 0), 1)
		"guclen":
			fx.ground(Fx.RING, at, 3.2, 0.5, tone)
			_dust(at, 5, 1.0)
		"isaret":
			fx.ground(Fx.STAMP, data["yer"], book.reach(id) * 2.0, 1.1, WAX)
			_dust(data["yer"], 6, book.reach(id) * 0.7)
			main.camera.shake(0.12)
		"yagmur":
			fx.ground(Fx.STAMP, data["yer"], book.engine.n(id, "alan_m") * 2.2, book.engine.n(id, "sure"), WAX, 0.55)
		"sicra", "atil":
			fx.ground(Fx.RING, at, 2.6, 0.3, tone)
			_dust(at, 4, 1.1, -(data["yon"] as Vector3) * 0.5)

func _nova(at: Vector3, data: Dictionary, tone: Color) -> void:
	var wide: float = data["yari"] * 2.0
	fx.sprite(Fx.FLASH, at + Vector3(0, 1.0, 0), wide * 0.9, 0.42, tone)
	fx.ground(Fx.RING, at, wide * 1.1, 0.5, tone)
	fx.ground(Fx.GLOW, at, wide * 1.1, 0.7, tone, 0.35)
	_embers(at + Vector3(0, 0.8, 0), 10, 3.6)
	main.camera.shake(0.24)
	for lamp: Dictionary in data["fenerler"]: # Fenerlerin ışığı kahramana akar, sonra kısılır.
		fx.line(Fx.BEAM, lamp["yer"], at + Vector3(0, 1.3, 0), 0.7, 0.45, LIGHT)
		fx.sprite(Fx.GLOW, lamp["yer"], 2.4, 0.5, LIGHT)
		if ruin and lamp.has("hucre"):
			for prop: Dictionary in main.room.painted.props.get(lamp["hucre"], []):
				if prop.has("lamba") and is_same(prop["lamba"], lamp):
					ruin.breakables.startle(prop, Vector3.RIGHT)

func _burst(id: String, at: Vector3, data: Dictionary, tone: Color, sign: bool) -> void:
	var wide: float = data["yari"] * 2.0
	fx.ground(Fx.RING, at, wide * 1.15, 0.4, tone)
	_paper(at + Vector3(0, 0.4, 0), 2 if sign else 6)
	if book.skills[id].get("hasar_turu", "") == "ates":
		fx.sprite(Fx.GLOW, at + Vector3(0, 0.6, 0), wide * 1.2, 0.35, Color(1.0, 0.45, 0.12))
		_embers(at + Vector3(0, 0.4, 0), 12, 4.0)
		if ruin and ruin.alive:
			ruin.marks.add(ruin.marks.SCORCH, at, Vector2.ONE * wide * 0.6, ruin.marks.COOL)
	main.camera.shake(0.16)

## Uçuşan kâğıt ve mektup: Teslimat ağacının izi.
func _paper(at: Vector3, count: int) -> void:
	for k in count:
		world.scraps.append({"at": at, "vel": Vector3(randf_range(-2.4, 2.4), randf_range(1.6, 4.2), randf_range(-2.4, 2.4)), "left": randf_range(1.0, 2.0), "seed": randf()})

func _detour(at: Vector3, data: Dictionary) -> void:
	var to: Vector3 = data["yer"]
	_signs.append({"at": at, "yaw": atan2(to.x - at.x, to.z - at.z), "t": 0.0})
	fx.line(Fx.SLASH, at + Vector3(0, 0.7, 0), to + Vector3(0, 0.8, 0), 1.3, 0.3, CHALK)
	fx.ground(Fx.RING, at, 3.4, 0.45, CHALK)
	fx.ground(Fx.RING, to, 2.4, 0.4, CHALK)
	_dust(at, 6, 1.2)
	_dust(to, 4, 1.0)
	if book.stats.total("kis_yolu") > 0.0:
		fx.ground(Fx.ICE, at, 4.4, 3.0, CHALK)

## Nöbetçi fener gerçek ışık verir: bölgenin ışık listesine katılır.
func _light_up(thing: Dictionary, at: Vector3) -> void:
	if main.room.painted:
		thing["isik"].merge({"guc": 0.9, "kayma": Vector3.ZERO, "hucre": Vector2i(-1, -1)})
		main.room.painted.lanterns.append(thing["isik"])
	_embers(at + Vector3(0, 1.1, 0), 5, 1.4)

func _end(at: Vector3, data: Dictionary) -> void:
	match data["tur"]:
		"taret":
			var lamps: Array = main.room.painted.lanterns if main.room.painted else []
			for k in range(lamps.size() - 1, -1, -1):
				if lamps[k]["hucre"] == Vector2i(-1, -1) and not book.engine.live.any(func(e: Dictionary) -> bool: return e["tur"] == "taret" and is_same(e["isik"], lamps[k])):
					lamps.remove_at(k)
			if ruin and ruin.alive:
				ruin.puffs.smoke(at + Vector3(0, 1.1, 0), 0.6)
				ruin.debris.scatter(at + Vector3(0, 0.6, 0), 4, 2.0, Vector3.ZERO, 0.5)
		"kapan":
			if ruin and ruin.alive:
				ruin.debris.scatter(at + Vector3(0, 0.5, 0), 5, 2.6, Vector3.ZERO, 0.6)
			_dust(at, 2, 0.8)
		"atil", "sicra":
			_dust(at, 4, 1.1)

func _process(delta: float) -> void:
	if main == null:
		return
	_time += delta
	for slot in [2, 3]: # 1 ve 2 skill_view.gd'de.
		if Input.is_action_just_pressed("skill_%d" % (slot + 1)):
			main.skill_view.use(slot)
	fx.begin(delta, main.camera)
	things.begin()
	if own:
		own.draw(delta)
	else:
		for e: Dictionary in book.engine.live:
			Alive.draw(self, e)
	for id: String in book.auras:
		fx.now(Fx.HALO, fx.flat(main.player.position, book.reach(id) * 2.0), LIGHT, 0.0, 0.85)
	for n in range(_signs.size() - 1, -1, -1):
		var s := _signs[n]
		s["t"] += delta
		if s["t"] > 3.0:
			_signs.remove_at(n)
			continue
		var up: float = 1.0 - clampf((s["t"] - 2.4) / 0.6, 0.0, 1.0)
		var wobble: float = 0.35 * exp(-s["t"] * 4.0) * sin(s["t"] * 22.0)
		things.put("yon", Transform3D(Basis(Vector3.UP, s["yaw"]) * Basis(Vector3.BACK, wobble), s["at"] - Vector3(0, (1.0 - up) * 1.3, 0)))
	world.draw(delta, _time)
	things.flush()
	fx.flush()
