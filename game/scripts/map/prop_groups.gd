extends RefCounted
## Bölgenin küçük hikâyeleri: mezar yeri, yas köşesi, mezarcının yarım işi, talan edilmiş lahit, boşluk kenarı.
## Her öbek kendi karolarını kapatır; iki öbek üst üste binmez. Orman: forest_groups.gd, maden: mine_groups.gd.

const Arena := preload("res://game/scripts/map/arena_groups.gd")

## Süslerden önce dolu karolara yerleşen büyük parçalar.
static func landmarks(f: RefCounted) -> void:
	match f.style:
		"orman":
			f.Forest.landmarks(f)
		"maden":
			f.Mine.landmarks(f)
		"ocak", "kule":
			f.Brass.landmarks(f)

static func place(f: RefCounted) -> void:
	match f.style:
		"orman":
			f.Forest.place(f)
		"maden":
			f.Mine.place(f)
		"ocak", "kule", "kadran_ustu":
			f.Brass.place(f)
		"mezarlik":
			_mourning(f)
			_plots(f, int(f.open_tiles.size() / 38.0))
			_fences(f)
			_diggers(f, 1 + int(f.open_tiles.size() / 260.0))
			wreckage(f)
			_fallen(f, 0.05)
		"zindan":
			_crypts(f)
			_shrines(f, 2 + int(f.open_tiles.size() / 120.0))
			_corners(f)
			_diggers(f, 2)
			wreckage(f)
			_fallen(f, 0.07)
		"arena":
			_ritual(f)
		"okuma_halkasi", "lamba_golu":
			Arena.place(f)

## Meleğin ve sağlam ağacın dibinde mum yakılmıştır; bazılarında dua edenin kemikleri durur.
static func _mourning(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		if f.solid[at] != "melek":
			continue
		var n := 0
		for side: Vector2i in f.shuffled(f.open_sides(at)):
			var near := Vector2(side) * -0.62
			var along: Vector2 = Vector2(-side.y, side.x) * f.rng.randf_range(-0.5, 0.5)
			f.put("mumlar" if n < 2 else "kemikler", at + side, near.x + along.x, near.y + along.y)
			f.open_tiles.erase(at + side)
			n += 1

## Aynı ailenin mezarları gevşek bir sırada: birinde taze mum, biri yeni açılmış (taş, kemik, toprak).
static func _plots(f: RefCounted, count: int) -> void:
	for spot: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		var length: int = f.rng.randi_range(2, 4)
		if not range(length).all(func(n: int) -> bool: return roomy(f, spot + Vector2i(n, 0))):
			continue
		count -= 1
		var kinds: Array = f.shuffled(["mezar_1", "mezar_2", "mezar_3", "mezar_4"])
		var lean: float = f.rng.randf_range(-10, 10)
		var visited: int = f.rng.randi_range(0, length - 1)
		for n in length:
			var at: Vector2i = spot + Vector2i(n, 0)
			var x: float = f.rng.randf_range(-0.25, 0.25)
			var z: float = f.rng.randf_range(-0.55, -0.25)
			f.put(kinds[n], at, x, z, lean + f.rng.randf_range(-9, 9))
			if n == visited:
				f.put("mumlar", at, x + f.rng.randf_range(-0.3, 0.3), z + 0.62)
			elif kinds[n] == "mezar_4":
				f.put(f.rubble(), at, x + 0.35, z + 0.75)
				f.put("kemikler", at, x - 0.3, z + 0.95)
			f.open_tiles.erase(at)

## Yolda, tuzakta ve başka öbekte olmayan karo.
static func roomy(f: RefCounted, at: Vector2i) -> bool:
	return f.open_tiles.has(at) and not f.path.has(at)

## Parmaklık boşluk ve bölge kenarı boyunca koşar; aralıkları kopmuştur, kopan yerde taş yatar.
static func _fences(f: RefCounted) -> void:
	for side: Vector2i in f.SIDES:
		var along: Vector2i = Vector2i(absi(side.y), absi(side.x))
		var run: int = f.rng.randi_range(2, 5)
		for i: int in f.grid.state.size():
			# Yön boyunca ilerleyen sırada gez.
			var at: Vector2i = f.cell(i) if along.x == 1 else Vector2i(i / f.grid.height, i % f.grid.height)
			if not f.open_tiles.has(at) or not f.is_void(at + side):
				run = f.rng.randi_range(2, 5)
				continue
			run -= 1
			var x: float = side.x * 0.9
			var z: float = side.y * 0.9
			if run > 0:
				f.put("parmaklik", at, x, z, (90.0 if along.y == 1 else 0.0) + 180.0 * f.rng.randi_range(0, 1) + f.rng.randf_range(-3, 3), f.rng.randf_range(0.97, 1.03), 0.0, f.rng.randf_range(-7, 7))
			elif run == 0:
				f.put(f.rubble(), at, x * 0.8 + along.x * f.rng.randf_range(-0.5, 0.5), z * 0.8 + along.y * f.rng.randf_range(-0.5, 0.5))
			elif run < -f.rng.randi_range(1, 3):
				run = f.rng.randi_range(2, 5)

## Mezarcının bıraktığı iş: aletler, yığılmış taş, yarım kalan mezarın mumu.
static func _diggers(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not roomy(f, at):
			continue
		count -= 1
		f.put("MDL_030:aletler", at, -0.3, 0.1)
		f.put(f.rubble(), at, 0.55, -0.35)
		f.put("mumlar", at, 0.5, 0.5)
		f.open_tiles.erase(at)

## Kırık sütunun ve çukurun yanında taş dökülmüştür: neyin yıkıldığı bellidir.
static func wreckage(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		if not (f.solid[at] as String).ends_with("kirik"):
			continue
		for side: Vector2i in f.shuffled(f.open_sides(at)).slice(0, 2):
			f.put(f.rubble(), at + side, side.x * -0.35 + f.rng.randf_range(-0.4, 0.4), side.y * -0.35 + f.rng.randf_range(-0.4, 0.4))
			f.open_tiles.erase(at + side)
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.16):
				f.put(f.rubble(), at, side.x * 0.55 + f.rng.randf_range(-0.3, 0.3), side.y * 0.55 + f.rng.randf_range(-0.3, 0.3))
				f.open_tiles.erase(at)
				break

## Yolda kalanlar: ölenin kemikleri, yanında düşürdüğü ya da onu ezen şey; birkaçına sonradan mum bırakılmış.
static func _fallen(f: RefCounted, rate: float) -> void:
	for at: Vector2i in f.open_tiles.keys():
		if not f.open_tiles.has(at) or not f.chance(rate):
			continue
		var side: float = f.pick([-1, 1]) as float
		f.put("kemikler", at, side * 0.35, f.rng.randf_range(-0.5, 0.5))
		var beside: String = f.pick(["mumlar", f.rubble(), "vazo_kirik" if f.style == "zindan" else "mezar_4"])
		if f.path.has(at) and beside == "mezar_4":
			beside = f.rubble()
		f.put(beside, at, side * -0.45, f.rng.randf_range(-0.5, 0.5), f.rng.randf_range(-25, 25))
		for near: Vector2i in f.SIDES:
			f.open_tiles.erase(at + near)
		f.open_tiles.erase(at)

## Lahdin başında adak: mum, vazo; kapağı kırılmışsa vazolar kırık, kemikler saçılmış.
static func _crypts(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		var kind: String = f.solid[at]
		if not kind.begins_with("lahit"):
			continue
		var gifts: Array = ["mumlar", "vazo_0", "mumlar", "vazo_1"] if kind == "lahit" else ["vazo_kirik", "kemikler", "mumlar", f.rubble()]
		for side: Vector2i in f.open_sides(at):
			f.put(gifts.pop_front(), at + side, side.x * -0.5 + side.y * f.rng.randf_range(-0.5, 0.5), side.y * -0.5 + side.x * f.rng.randf_range(-0.5, 0.5))
			f.open_tiles.erase(at + side)

## Duvar dibinde yazıt ve kafatası yığını: rahiplerin yas köşesi.
static func _shrines(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not roomy(f, at) or not (f.solid.get(at + Vector2i.UP, "") as String).begins_with("duvar"):
			continue
		count -= 1
		f.put("kitabe", at, -0.1, -0.62, f.rng.randf_range(-8, 8))
		f.put("mumlar", at, 0.6, -0.3)
		f.put("kemikler", at, -0.5, 0.45)
		f.open_tiles.erase(at)

## Duvarların iç köşesi: ağ bağlamış taşlar, kopmuş zincir ve mahkûmun kemikleri, vazolar.
static func _corners(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		if f.path.has(at):
			continue
		var walls: Array = f.SIDES.filter(func(s: Vector2i) -> bool: return (f.solid.get(at + s, "") as String).begins_with("duvar"))
		if walls.is_empty() or not f.chance(0.55 if walls.size() > 1 else 0.13):
			continue
		var pull := Vector2.ZERO
		for side: Vector2i in walls:
			pull += Vector2(side) * 0.55
		var kind: String = f.pick(["orumcek", "vazo_0", "vazo_1", "vazo_kirik", "kemikler", "kafatasi_yigini", "zincir"])
		if kind in ["orumcek", "zincir", "kafatasi_yigini", "vazo_kirik"]:
			# Bunların yüzü vardır: oyuncuya bakar.
			f.put(kind, at, pull.x, pull.y, f.rng.randf_range(-25, 25))
			if kind == "zincir":
				f.put("kemikler", at, pull.x * 0.3 + 0.4, pull.y * 0.3 + 0.35)
		else:
			f.put(kind, at, pull.x, pull.y)
			if f.chance(0.4):
				f.put(f.rubble(), at, pull.x * 0.3 + 0.5, pull.y * 0.3)
		f.open_tiles.erase(at)

## Arena: Bekçi'nin çağrı halkaları. İçte mum halkası, ortada onu bekleyenlerin kemikleri, kenarda sekiz fener.
## Dövüş alanı açık kalır; büyük heykeller dışarıdan seyreder (rim.gd).
static func _ritual(f: RefCounted) -> void:
	var half: Vector2 = Vector2(f.grid.width, f.grid.height) * 0.5
	for n in 8:
		var way := Vector2.from_angle(TAU * (n + 0.5) / 8.0)
		var at := Vector2i((half + way * (half.x - 1.4)).floor())
		if f.open_tiles.has(at):
			f.lamp(at, -way)
	for ring: Array in [[3.1, 12, ["mumlar"]], [5.2, 18, ["kemikler", "mumlar", "moloz_1", "mezar_4", "mumlar", "moloz_3"]]]:
		for n: int in ring[1]:
			var spot: Vector2 = half + Vector2.from_angle(TAU * n / float(ring[1]) + f.rng.randf_range(-0.06, 0.06)) * float(ring[0])
			var at := Vector2i(spot.floor())
			if f.open_tiles.has(at):
				var off: Vector2 = (spot - spot.floor() - Vector2(0.5, 0.5)) * float(f.size)
				f.put(ring[2][n % (ring[2] as Array).size()], at, off.x, off.y)
				f.open_tiles.erase(at)
	_fences(f)
