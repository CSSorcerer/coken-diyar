extends RefCounted
## Kül Ocağı ve Saat Kulesi'nin dokunulan hikâyeleri (GDD 16): ters dönen emir (38), külde düşen çocuk resimleri (39), iki kürek (40: tales_shovels.gd), hep iki veren numaratör (41),
## sökülmüş zilin yeri (42), yukarı çıkan ıslak ayak izleri (43).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Parts := preload("res://game/scripts/map/mechanics/tales_parts.gd")
const PILES := 5
const WALLS := ["duvar_0", "duvar_3", "duvar_1"]
const DRAWINGS := 3
const PIN := Vector3(0, 1.12, 1.07) ## Resmin duvardaki yeri.
const SLOT := Vector3(0, 0.98, 0.26) ## Numaratörün ağzı.
const STEP := 0.62 ## Küçük adım (m).
const DRY := 1.5 ## Yaklaşınca kuruma süresi (sn).

var t: RefCounted ## tales.gd
var orders: Array[Dictionary] = []
var pictures: Array[Dictionary] = []
var machines: Array[Dictionary] = []
var bell := {}
var prints: Array[Dictionary] = []
var shovels := preload("res://game/scripts/map/mechanics/tales_shovels.gd").new()
var _ash := false

func begin(host: RefCounted) -> void:
	t = host
	if t.land.room.painted.theme["duzen"] == "ocak":
		_orders()
		_pictures()
		shovels.begin(t, WALLS, pictures.map(func(p: Dictionary) -> Vector3: return p["sus"]["at"]))
		return
	for prop: Dictionary in t.props("numara_makinesi"):
		machines.append({"sus": prop, "sayi": 0, "fis": []})
		t.add("NUMARA", prop["at"], _ticket.bind(machines[-1]), func() -> bool: return not prop.has("kirik"))
	_bell()
	_prints()

func struck() -> void:
	pass

func blow(at: Vector3, radius: float) -> void:
	shovels.blow(at, radius)

# --- 38: emir ---

func _orders() -> void:
	for prop: Dictionary in t.props("mektup_yigini_1").slice(0, PILES):
		var size: float = (prop["durus"] as Basis).get_scale().x
		var pose := Transform3D(Basis(Vector3.UP, t.rng.randf_range(-0.5, 0.5)) * Basis(Vector3.RIGHT, 0.42) * Basis.from_scale(Vector3.ONE * 1.05), prop["at"] + Vector3(0.0, 0.92 * size, 0.42 * size))
		orders.append({"sus": prop, "poz": pose, "parca": t.lay("MDL_105:emir", pose, prop["at"]), "t": 0.0})

## Yaklaşınca en üstteki kâğıt ters döner; arkası boştur. Yığın yanar ya da dağılırsa kâğıt gider, emir okunur kalır (LETTER_20).
func _turn(order: Dictionary, delta: float) -> void:
	if order["sus"].has("kirik"):
		if not order.has("yandi"):
			order["yandi"] = true
			t.land.room.painted.layers.remove(order["parca"])
			var s: Node3D = t.land.stage()
			if s:
				s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, order["poz"].origin, 1, 0.9, 1.6, 0.3, Color(0.45, 0.32, 0.26), 0.0, 1.2)
				s.sprites.burst(Sprites.SPARK, Sprites.FACE, order["poz"].origin, 7, 1.0, 0.9, 0.1, Color(1.0, 0.5, 0.15), 1.0, -0.6)
			t.land.main.road.read_letter("LETTER_20")
			t.tell("LETTER_20", true) # Okunan sözü silmez, bitmesini bekler.
		return
	if order["t"] == 0.0 and t.land.flat(order["sus"]["at"], t.land.player.position) > 2.7 or order["t"] >= 1.0:
		return
	if order["t"] == 0.0:
		Audio.event("kagit_doner", order["sus"]["at"])
	order["t"] = minf(order["t"] + delta / 0.85, 1.0)
	var k: float = smoothstep(0.0, 1.0, order["t"])
	var pose: Transform3D = order["poz"]
	t.move(order["parca"], pose * Transform3D(Basis(Vector3.BACK, PI * k), Vector3(0.0, sin(PI * k) * 0.34, 0.02)))
	if order["t"] >= 1.0:
		t.tell("TALE_EMIR", true)

# --- 39: çocuk resimleri ---

func _pictures() -> void:
	var pool: Array = []
	for kind: String in WALLS:
		pool.append_array(t.props(kind).filter(func(p: Dictionary) -> bool:
			var front: int = t.land.room.tile_at(p["at"] + Vector3(0, 0, 2))
			return t.land.inside(p["at"] + Vector3(0, 0, 2)) and t.land.free_tile(front) and t.land.room.solids.hit(p["at"] + Vector3(0, 0, 1.9), 0.0).is_empty() and Parts.clear_of(t, p["at"] + Vector3(0, 0, 1.75))))
	for n in DRAWINGS: # Birbirinden uzak üç duvar.
		var fresh := pool.filter(func(p: Dictionary) -> bool: return pictures.all(func(q: Dictionary) -> bool: return t.land.flat(q["sus"]["at"], p["at"]) > 9.0))
		if fresh.is_empty():
			return
		var wall: Dictionary = fresh[t.rng.randi_range(0, fresh.size() - 1)]
		var pose := Transform3D(Basis(Vector3.BACK, t.rng.randf_range(-0.09, 0.09)) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.5), wall["at"] + PIN)
		var place := Transform3D(pose.basis * Basis.from_scale(Vector3(1.04, 0.5, 1.04)), pose.origin - Vector3(0, 0, 0.012))
		var picture := {"no": n, "sus": wall, "duvar": pose, "parca": t.lay("MDL_105:cizim_%d" % n, pose, wall["at"] + Vector3(0, 0, 1.9)), "yer": t.lay("MDL_105:cizim_yer", place, wall["at"]),
			"at": wall["at"] + Vector3(t.rng.randf_range(-0.3, 0.3), 0.03, 1.75), "t": 0.0, "hal": "asili"}
		picture["yerde"] = Transform3D(Basis(Vector3.UP, t.rng.randf_range(-0.8, 0.8)) * Basis.from_scale(Vector3.ONE * 1.5), picture["at"])
		pictures.append(picture)
		t.add("RESIM", picture["at"], _pin.bind(picture), func() -> bool: return picture["hal"] == "yerde")
	if not pictures.is_empty(): # Biri çoktan düşmüş: ulak ne yapılacağını ondan anlar.
		pictures[0]["hal"] = "yerde"
		t.move(pictures[0]["parca"], pictures[0]["yerde"])

func _pin(_spot: Dictionary, picture: Dictionary) -> void:
	picture["hal"] = "kalkar"
	picture["t"] = 0.0
	Audio.event("kagit_doner", picture["at"])
	t.tell("TALE_RESIM_%d" % (int(picture["no"]) + 1))

func _flutter(picture: Dictionary, delta: float) -> void:
	if picture["hal"] in ["asili", "yerde"]:
		return
	var falls: bool = picture["hal"] == "duser"
	picture["t"] = minf(float(picture["t"]) + delta / (1.7 if falls else 0.55), 1.0)
	var k: float = picture["t"]
	var pose: Transform3D = (picture["duvar"] if falls else picture["yerde"]).interpolate_with(picture["yerde"] if falls else picture["duvar"], smoothstep(0.0, 1.0, k))
	if falls: # Kâğıt gibi: iki yana süzülür.
		pose.origin += Vector3(sin(k * TAU * 1.5) * 0.28 * (1.0 - k), 0.0, 0.18 * sin(k * PI))
		pose.basis = pose.basis * Basis(Vector3.BACK, sin(k * TAU * 1.5 + 1.2) * 0.6 * (1.0 - k))
	t.move(picture["parca"], pose)
	if k >= 1.0:
		picture["hal"] = "yerde" if falls else "asili"
		var s: Node3D = t.land.stage()
		if s:
			s.puff(picture["at"] if falls else picture["duvar"].origin, 2, 0.35, 0.3)

## Kül yağmaya başlayınca biri düşer.
func _ash_falls() -> void:
	var rain: RefCounted = t.land.by.get("kul_yagmuru")
	var now: bool = rain != null and rain.falling()
	if now and not _ash:
		var hung := pictures.filter(func(p: Dictionary) -> bool: return p["hal"] == "asili")
		if not hung.is_empty():
			var picture: Dictionary = hung[t.rng.randi_range(0, hung.size() - 1)]
			picture["hal"] = "duser"
			picture["t"] = 0.0
	_ash = now

# --- 41: numaratör ---

## Kâğıt al: rulosu boşalana dek hep iki. Fişler ayağının dibinde birikir.
func _ticket(_spot: Dictionary, machine: Dictionary) -> void:
	var prop: Dictionary = machine["sus"]
	var most := int(t.cfg["fis"])
	if machine["sayi"] >= most:
		t.tell("TALE_NUMARA_BOS")
		Audio.event("uzak_tik", prop["at"], 8.0)
		return
	machine["sayi"] += 1
	var from: Vector3 = prop["at"] + (prop["durus"] as Basis) * SLOT
	var way := Vector3(t.rng.randf_range(-0.6, 0.6), 0, t.rng.randf_range(0.55, 1.05))
	var pose := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), from)
	machine["fis"].append({"t": 0.0, "bas": from, "son": prop["at"] + way + Vector3(0, 0.03 + 0.006 * machine["sayi"], 0), "don": t.rng.randf_range(-1.2, 1.2), "parca": t.lay("MDL_105:fis", pose, prop["at"])})
	Audio.event("numara_verir", prop["at"])
	t.tell("TALE_NUMARA_%d" % (1 if machine["sayi"] == 1 else 2 if machine["sayi"] < most else 3))

func _drift(slip: Dictionary, delta: float) -> void:
	if slip["t"] >= 1.0:
		return
	slip["t"] = minf(slip["t"] + delta / 1.3, 1.0)
	var k: float = slip["t"]
	var out := smoothstep(0.0, 0.3, k) # Önce ağızdan uzar, sonra süzülür.
	var at: Vector3 = (slip["bas"] as Vector3) + Vector3(0, 0, 0.16 * out)
	at = at.lerp(slip["son"], smoothstep(0.3, 1.0, k)) + Vector3(sin(k * 11.0) * 0.12 * (1.0 - k) * out, 0, 0)
	t.move(slip["parca"], Transform3D(Basis(Vector3.UP, float(slip["don"]) * smoothstep(0.3, 1.0, k)) * Basis(Vector3.RIGHT, PI * 0.5 * (1.0 - smoothstep(0.25, 0.9, k))) * Basis.from_scale(Vector3.ONE * 1.3), at))

# --- 42: zilin yeri ---

func _bell() -> void:
	var way: Array = t.road()
	if way.size() < 8:
		return
	var at: Vector3 = t.corner(way, 0.42, 0.75, [[Vector3(0, 0, -0.3), 0.42]])
	if at == Vector3.INF:
		return
	bell = {"at": at, "sayi": 0, "parla": 0.0, "t": -1.0}
	t.land.prop("MDL_105:zil_yeri", at + Vector3(0, 0, -0.3), t.rng.randf_range(-0.1, 0.1))
	t.land.keep(t.land.room.tile_at(at), true)
	t.add("ZIL", at + Vector3(0, 0, 0.6), _press, func() -> bool: return bell["t"] < 0.0)

## Basınca ses çıkmaz; uzakta bir zil çalar, bir kapı açılır, ışığı yere düşer, kimse çıkmaz.
func _press(_spot: Dictionary) -> void:
	bell["sayi"] += 1
	bell["parla"] = 1.0
	bell["t"] = 0.0
	Audio.event("zil_basilir", bell["at"])
	t.tell("TALE_ZIL_%d" % mini(bell["sayi"], 3))

func _door(delta: float) -> void:
	if bell.is_empty() or bell["t"] < 0.0:
		return
	var before: float = bell["t"]
	bell["t"] += delta
	if before < 0.7 and bell["t"] >= 0.7:
		Audio.event("uzak_kapi", bell["at"] + Vector3(6, 0, -6))
	if bell["t"] > 5.2:
		bell["t"] = -1.0

# --- 43: ayak izleri ---

func _prints() -> void:
	var way: Array = t.road()
	var left := 1.0
	for n in range(4, way.size() - 3):
		var dir: Vector3 = (way[n + 1] - way[n]).normalized()
		for k in int(t.land.room.tile_size / STEP):
			left = -left
			var at: Vector3 = way[n] + dir * STEP * k + dir.cross(Vector3.UP) * 0.13 * left + Vector3(0.55, 0, 0.3)
			if t.land.ground(at):
				prints.append({"at": at, "yon": atan2(dir.x, -dir.z), "nem": 1.0, "yan": left})

func tick(delta: float) -> void:
	shovels.tick(delta)
	for order in orders:
		_turn(order, delta)
	if not pictures.is_empty():
		_ash_falls()
	for picture in pictures:
		_flutter(picture, delta)
	for machine in machines:
		for slip: Dictionary in machine["fis"]:
			_drift(slip, delta)
	_door(delta)
	for step in prints:
		if step["nem"] > 0.0 and (step["nem"] < 1.0 or t.land.flat(step["at"], t.land.player.position) < 3.0):
			if step["nem"] == 1.0:
				t.tell("TALE_IZ", true)
			step["nem"] = maxf(step["nem"] - delta / DRY, 0.0)

func draw(s: Node3D, delta: float) -> void:
	shovels.draw(s)
	var here: Vector3 = t.land.player.position
	var budget := int(t.cfg["iz_en_cok"])
	for step in prints:
		if budget <= 0:
			break
		if not s.seen(step["at"], 9.0) or not s.standing(step["at"]):
			continue
		budget -= 1
		var wet: float = step["nem"]
		var spot: Vector3 = step["at"] + Vector3(0, 0.115, 0)
		if wet > 0.0:
			s.sprites.now(Sprites.SOLE, Sprites.FLAT, spot, 0.35, 0.0, Color(0.5, 0.92, 1.0, 0.95 * wet), 0.6, step["yon"])
			if wet < 1.0 and s.rng.randf() < delta * 2.0:
				s.sprites.fly(Sprites.MIST, Sprites.FACE, spot, Vector3(0, 0.4, 0), 0.8, 0.08, 0.3, Color(0.8, 0.95, 1.0, 0.2))
		else: # İki çift: küçüğün soluk tuzu ve yanına düşen büyük adım.
			s.sprites.now(Sprites.SOLE, Sprites.FLAT, spot, 0.33, 0.0, Color(0.85, 0.92, 0.9, 0.26), 0.15, step["yon"])
			if step["yan"] > 0.0 and budget > 0:
				budget -= 1
				s.sprites.now(Sprites.SOLE, Sprites.FLAT, spot + Vector3(-0.46, 0, 0), 0.5, 0.0, Color(0.03, 0.02, 0.03, 0.55), 0.0, step["yon"])
	if bell.is_empty():
		return
	bell["parla"] = move_toward(bell["parla"], 0.0, delta * 0.5)
	if s.seen(bell["at"], 12.0): # Parmak izi: bastıkça parlar.
		s.sprites.now(Sprites.SPARK, Sprites.FACE, bell["at"] + Vector3(0, 1.27, -0.12), 0.14, 0.0, Color(1.0, 0.86, 0.5, 0.25 + 0.15 * minf(bell["sayi"], 3.0) + 0.5 * float(bell["parla"])), 1.0, 0.3)
	if bell["t"] > 0.8: # Uzaktaki kapının ışığı: yere düşen sarı kama, içinde kimsenin gölgesi yok.
		var open := smoothstep(0.8, 1.6, bell["t"]) * (1.0 - smoothstep(4.2, 5.0, bell["t"]))
		s.sprites.now(Sprites.RAYS, Sprites.FLAT, here + Vector3(4.5, 0.05, -5.0), 5.5 * open, 0.0, Color(1.0, 0.76, 0.4, 0.30 * open), 1.0, 0.5)
