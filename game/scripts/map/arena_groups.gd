extends RefCounted
## 2. ve 3. perde boss arenaları (GDD 17): dövüş alanı açık kalır, hikâye halkada ve kıyıdadır. Mezarlık arenası prop_groups.gd'dedir.

## Ayıklama salonunda arka sıra göz duvarınındır (map/sorting_hall.gd): oraya başka parça dikilmez.
static func landmarks(f: RefCounted) -> void:
	for x: int in f.grid.width:
		f.solid[Vector2i(x, 0)] = "goz_duvari"

static func place(f: RefCounted) -> void:
	if f.style == "okuma_halkasi":
		_reading(f)
	elif f.style == "tasnif":
		_hall(f)
		return
	else:
		_lake(f)
	_edge(f)

## Merkeze göre açı ve uzaklık (karo) -> boş karo ve içindeki kayma. Karo doluysa boş dizi.
static func _spot(f: RefCounted, angle: float, far: float) -> Array:
	var half: Vector2 = Vector2(f.grid.width, f.grid.height) * 0.5
	var spot := half + Vector2.from_angle(angle) * far
	var at := Vector2i(spot.floor())
	if not f.open_tiles.has(at):
		return []
	return [at, (spot - spot.floor() - Vector2(0.5, 0.5)) * float(f.size)]

static func _lamps(f: RefCounted, count: int) -> void:
	var half: Vector2 = Vector2(f.grid.width, f.grid.height) * 0.5
	for n in count:
		var way := Vector2.from_angle(TAU * (n + 0.5) / count)
		var at := Vector2i((half + way * (half.x - 1.4)).floor())
		if f.open_tiles.has(at):
			f.lamp(at, -way)

## Okuma Halkası: kırk dinleyici mantar sahneye dönük üç sırada oturur; ulaklardan kalan kütük sıralar en arkadadır.
## Sahnenin önü boştur: dinleyenlerden biri hiç gelmemiş, yerinde yalnız bir zarf mantarı var.
static func _reading(f: RefCounted) -> void:
	_lamps(f, 8)
	var seats := 0
	for ring: Array in [[3.2, 11], [4.5, 14], [5.6, 15]]:
		for n: int in ring[1]:
			# Halkanın arkası (-Z) sahnedir: orası açık bırakılır.
			var angle: float = -PI * 0.28 + PI * 1.56 * (n + 0.5) / float(ring[1])
			var spot := _spot(f, angle, float(ring[0]) + f.rng.randf_range(-0.08, 0.08))
			if spot.is_empty():
				continue
			seats += 1
			var part: String = "mantar_3" if seats == 23 else ("mantar_2" if seats % 7 == 3 else "mantar_0")
			f.put(part, spot[0], spot[1].x, spot[1].y, 90.0 - rad_to_deg(angle) + 180.0 + f.rng.randf_range(-9, 9), f.rng.randf_range(1.35, 1.75))
	for angle: float in [0.35, PI - 0.35, PI * 0.5]:
		var bench := _spot(f, angle, 6.3)
		if not bench.is_empty():
			f.put("kutuk", bench[0], bench[1].x, bench[1].y, 90.0 - rad_to_deg(angle), 0.9)
			f.open_tiles.erase(bench[0])
	for side: float in [-1.0, 1.0]: # Sahnenin iki yanında okunup bırakılmış mektuptan bitenler.
		var pile := _spot(f, -PI * 0.5 + side * 0.42, 5.6)
		if not pile.is_empty():
			f.put("mantar_1", pile[0], 0.0, 0.0, f.rng.randf_range(-20, 20), 1.2)
			f.put("mumlar", pile[0], side * 0.55, 0.45)
			f.open_tiles.erase(pile[0])

## Lamba Gölü: sekiz lamba; aralarında vardiyanın göle bıraktığı yirmi üç kasktan on ikisi. Kıyıda gölden çıkamayan iki işçi.
## Ortada, buzun üstünde küçük bir mum halkası: bir çocuk buradan feneriyle geçti.
static func _lake(f: RefCounted) -> void:
	_lamps(f, 8)
	for n in 12:
		var spot := _spot(f, TAU * n / 12.0 + 0.13, 5.6)
		if not spot.is_empty() and f.open_tiles.has(spot[0]):
			f.put("mumlar" if n % 3 != 1 else f.pick(["kristal_2", "sarkit"]), spot[0], spot[1].x, spot[1].y, f.rng.randf_range(-25, 25), f.rng.randf_range(0.8, 1.0))
			f.open_tiles.erase(spot[0])
	for angle: float in [PI * 0.86, PI * 0.12]:
		var spot := _spot(f, angle, 6.4)
		if not spot.is_empty() and f.open_tiles.has(spot[0]):
			f.put("donmus_isci", spot[0], spot[1].x, spot[1].y, f.rng.randf_range(-20, 20), 1.0)
			f.open_tiles.erase(spot[0])
	var middle := _spot(f, PI * 0.5, 1.6)
	if not middle.is_empty():
		f.put("mumlar", middle[0], middle[1].x, middle[1].y, 0.0, 0.7)
	var pile := _spot(f, -PI * 0.25, 6.6)
	if not pile.is_empty() and f.open_tiles.has(pile[0]):
		f.put("kazma_yigini", pile[0], 0.0, 0.0, 15.0, 1.0)
		f.open_tiles.erase(pile[0])

## Kıyı: kopan yerde moloz, tutunan yerde ormanda eğrelti, gölde kristal.
static func _edge(f: RefCounted) -> void:
	var holds: String = "egrelti" if f.style == "okuma_halkasi" else "kristal_0"
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.4):
				f.put(holds if f.chance(0.45) else f.rubble(), at, side.x * 0.6 + f.rng.randf_range(-0.3, 0.3), side.y * 0.6 + f.rng.randf_range(-0.3, 0.3))
				f.open_tiles.erase(at)
				break

## Ayıklama salonu: şeritlerin üstü boştur, çünkü baskı oraya iner. Bandın başında sırasını bekleyen desteler, ortadaki "bulunamadı" şeridinde
## dökülmüş dağ. İki yandaki galeri bekleme yeridir: banko, numara makinesi, fener; kimse çağrılmamış, bekleyenlerin mektupları bankoda kalmış.
static func _hall(f: RefCounted) -> void:
	for lane in 7:
		var at := Vector2i(lane * 2 + int(lane > 3), 1)
		f.put("mektup_yigini_1" if lane == 3 else ("mektup_yigini_0" if lane % 2 else "mektup_yigini_2"), at, 0.35 if lane != 3 else 1.0, -0.35, f.rng.randf_range(-20, 20), 1.15 if lane == 3 else 0.9)
		f.open_tiles.erase(at)
		if lane % 2: # Levhanın altındaki lamba.
			f.out.append(["isik", (lane - 3) * 4.0, -9.75, 0.0, 0.62, 3.25])
	var high: int = f.grid.height
	for side: int in [-1, 1]:
		for y in range(0, high + 1): # Kopuk parça galerinin üstüne düşmez.
			for far in range(1, 4):
				f.solid[_gallery(f, side, far, y)] = "galeri"
		for y in range(1, high):
			for far in [2, 3]:
				f.put("zemin_%d" % f.rng.randi_range(0, 15), _gallery(f, side, far, y), 0, 0, 90.0 * f.rng.randi_range(0, 3), 1.0, -0.3)
			var at := _gallery(f, side, 2, y)
			match y % 5:
				1:
					f.put("fener", at, side * 0.5, 0.0, 90.0 + side * 90.0, 1.0, -0.3)
				2, 4:
					f.put("bekleme_bankosu", at, side * 0.4, 0.0, -90.0 * side, 1.0, -0.3)
					if y % 5 == 4:
						f.put("mektup_yigini_0", at, side * 0.5, 0.95, f.rng.randf_range(-30, 30), 0.7, -0.3)
				3:
					f.put("numara_makinesi" if y < 5 else "regulator", at, side * 0.5, 0.0, -90.0 * side, 1.0, -0.3)
	for x: int in [2, 5, 8, 11]: # Salonun ağzı: kopmuş döşeme.
		if f.chance(0.7):
			f.put("zemin_%d" % f.rng.randi_range(0, 15), Vector2i(x, high), 0.0, -0.1, 90.0 * f.rng.randi_range(0, 3), 1.0, -0.35) # Moloz boşlukta değil, kopan karonun üstünde durur.
			f.put(f.rubble(), Vector2i(x, high), 0.0, -0.4, INF, 0.9, -0.3)

static func _gallery(f: RefCounted, side: int, far: int, y: int) -> Vector2i:
	return Vector2i(-far if side < 0 else int(f.grid.width) - 1 + far, y)
