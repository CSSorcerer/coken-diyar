extends RefCounted
## Batık Şehir'in küçük hikâyeleri (GDD 17, takım MDL_090): dalga inerken lonca saati durdurdu; deniz tepede kaldı, sokaklar kurudu.
## Havada duran her şey o ana aittir, yerde duran her şey sonradan alışılmış hayattır. Sıcak ışık yalnız hâlâ bekleyenindir.

const Groups := preload("res://game/scripts/map/prop_groups.gd")
const Forest := preload("res://game/scripts/map/forest_groups.gd")
const FACE := 25.0
const WINDOW := Vector3(-1.1, 0.95, 1.0) ## Posta şubesinin yanan penceresi.
const ALONE := ["heykel_ulak", "kayik_asili", "gemi_direk", "zincir_capa", "merdiven_mermer", "kayik_asili"] ## Yalnız duran `#` karoların sahipleri, önem sırasıyla.
const WAVE_ROW := -2 ## Arka ve yan kenarda şehrin üstüne eğilen dalganın sırası.

## Dolu karolara önceden yerleşenler: cepheler, tezgâhlar, dalga duvarı, heykel, kayık, direk, çapa.
static func landmarks(f: RefCounted) -> void:
	f.bridge("kemer_kopru", 2 + int(f.open_tiles.size() / 700.0)) # Tekneler buranın altından geçerdi.
	var n := 0
	for at: Vector2i in f.wide_spots(): # Meydanın ikili karoları: öğle pazarı ve üstüne inen dalga.
		var part: String = ["pazar_tezgahi", "dalga_duvari_0", "ev_cephe_1", "pazar_tezgahi", "dalga_duvari_1", "ev_cephe_0"][n % 6]
		f.wide(part, at, 0.0 if part.begins_with("pazar") else -0.15, 3.0, 1.0)
		if part == "ev_cephe_1":
			f.glow(WINDOW, 0.9)
		n += 1
	_fronts(f)
	var seen := {}
	for at: Vector2i in f.lone_spots():
		if seen.size() >= ALONE.size():
			return
		if seen.keys().any(func(other: Vector2i) -> bool: return Vector2(other - at).length() < 6.0):
			continue
		var part: String = ALONE[seen.size()]
		if part == "heykel_ulak" and _by_gate(f, at):
			continue
		seen[at] = part
		f.solid[at] = part
		f.put(part, at, 0, 0, f.rng.randf_range(-FACE, FACE), 1.0)

## Blokların sokağa bakan yüzü: geniş ev ve posta şubesi. Arkası tek evlerle dolar.
static func _fronts(f: RefCounted) -> void:
	var turn := 0
	for i: int in f.grid.state.size():
		var at: Vector2i = f.cell(i)
		var right := at + Vector2i.RIGHT
		var full: bool = [at, right].all(func(c: Vector2i) -> bool: return f.state_at(c) == f.TileGrid.SUTUN and not f.solid.has(c) and f.open_tiles.has(c + Vector2i.DOWN))
		if not full or not f.chance(0.75):
			continue
		turn += 1
		var part := "ev_cephe_%d" % (turn % 2)
		f.wide(part, at, 0.0, 1.0, 1.0)
		if turn % 2:
			f.glow(WINDOW, 0.9)

static func place(f: RefCounted) -> void:
	var area: int = f.open_tiles.size()
	_waiting_cat(f)
	_offerings(f)
	_sorting(f, 2 + int(area / 260.0))
	_shoals(f, 2 + int(area / 170.0))
	_growth(f)
	_dropped(f, int(area / 90.0))
	Groups.wreckage(f)
	_verge(f)

## Geçidin ya da çıkışın dibi: dokunulan süs orada durursa düğmeler karışır.
static func _by_gate(f: RefCounted, at: Vector2i) -> bool:
	return not f.walk.is_empty() and [f.walk[0], f.walk[-1]].any(func(end: Vector2i) -> bool: return Vector2(end - at).length() < 3.0)

## Havada asılı balığın altında bekleyen kedi: her gün gelir, kabı hâlâ boş (16: 35). Bölgede bir tane, yola yakın.
static func _waiting_cat(f: RefCounted) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if Groups.roomy(f, at) and Forest.by_road(f, at, 2) and not _by_gate(f, at) and not f.solid.keys().any(func(c: Vector2i) -> bool: return f.solid[c] == "heykel_ulak" and Vector2(c - at).length() < 3.0): # Heykelin düğmesi de ayrı kalsın.
			f.put("asili_balik_1", at, 0, 0, f.rng.randf_range(-FACE, FACE), 1.0)
			Forest.close_block(f, at - Vector2i.ONE, 3, 3)
			return

## Kâğıt kayıklı mumlar: heykelin, kayığın ve yanan pencerenin önünde. Uğurlanır ama su olmadığı için hiçbiri gitmez.
static func _offerings(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		var front := at + Vector2i.DOWN
		if not f.open_tiles.has(front) or f.path.has(front) or not f.solid[at] in ["heykel_ulak", "kayik_asili", "ev_cephe_1", "zincir_capa"]:
			continue
		if f.solid[at] == "ev_cephe_1" and f.chance(0.5):
			continue
		f.put("mumlar", front, f.rng.randf_range(-0.45, 0.45), -0.3, f.rng.randf_range(-FACE, FACE))
		f.open_tiles.erase(front)

## Kurutma köşesi: kalan memurlar denizin ıslattığı mektupları ayırıyor. Dolabın çekmeceleri açık, yanında sepet, yerde serililer.
static func _sorting(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Forest.free_block(f, at, 2, 1) or not Forest.by_road(f, at, 3):
			continue
		count -= 1
		f.put("cekmece_dolap", at, 0.1, -0.35, f.rng.randf_range(-14, 14), 1.0)
		f.put("mektup_sepeti", at + Vector2i.RIGHT, -0.15, 0.1, INF, 1.0)
		f.put("moloz_4", at + Vector2i.RIGHT, 0.7, -0.5, f.rng.randf_range(-FACE, FACE), 0.8)
		Forest.close_block(f, at - Vector2i.ONE, 4, 3)

## Yüzerken durmuş sürüler: yolun kıyısında, evlerin köşesinde.
static func _shoals(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at):
			continue
		count -= 1
		f.put("asili_balik_0", at, 0, 0, INF, f.rng.randf_range(0.9, 1.15))
		f.put(f.pick(["moloz_3", "moloz_3", "midye_kume"]), at, f.rng.randf_range(-0.4, 0.4), f.rng.randf_range(-0.3, 0.4))
		f.open_tiles.erase(at)

## Midye deniz izinin altında büyür: her sütunun ve duvarın dibinde kum, kabuk, çatıdan kayan pullar.
static func _growth(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		var house: bool = (f.solid[at] as String).begins_with("duvar") or (f.solid[at] as String).begins_with("ev_")
		for side: Vector2i in f.shuffled(f.open_sides(at)).slice(0, 2):
			if not f.chance(0.6) or (f.path.has(at + side) and f.chance(0.5)):
				continue
			var near: Vector2 = Vector2(side) * -0.55 + Vector2(-side.y, side.x) * f.rng.randf_range(-0.6, 0.6)
			f.put(f.pick(["moloz_1", "moloz_3", "midye_kume"] if house else ["midye_kume", "moloz_3", "moloz_0"]), at + side, near.x, near.y, INF, f.rng.randf_range(0.75, 1.05))
			f.open_tiles.erase(at + side)

## Dalga gelirken elden düşenler: sepet, kırık sandık, kuma saplanmış şişe; yanında deniz yıldızı.
static func _dropped(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at):
			continue
		count -= 1
		f.put(["mektup_sepeti", "moloz_2", "midye_kume", "moloz_3"][count % 4], at, -0.3, -0.1, INF, 1.0)
		f.put(f.rubble(), at, 0.5, 0.45, INF, 0.7)
		for side: Vector2i in f.SIDES:
			f.open_tiles.erase(at + side)
		f.open_tiles.erase(at)

## Kuru kanalın kıyısı: midye çizgisi ve aşağı kaymış taş.
static func _verge(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.2):
				f.put("midye_kume" if f.chance(0.45) else f.rubble(), at, side.x * 0.55 + f.rng.randf_range(-0.3, 0.3), side.y * 0.55 + f.rng.randf_range(-0.3, 0.3), INF, 0.85)
				f.open_tiles.erase(at)
				break

## Şehrin çevresi: arkada ve iki yanda inerken durmuş deniz (rim.gd çağırır). `gates`: saray kapısının durduğu x karoları.
static func sea_wall(f: RefCounted, gates: Array) -> void:
	var w: int = f.grid.width
	var h: int = f.grid.height
	for x in range(-2, w + 2, 2):
		if not gates.any(func(g: int) -> bool: return absi(x - g) < 3):
			f.put("dalga_duvari_%d" % f.rng.randi_range(0, 1), Vector2i(x, WAVE_ROW), 1.0 + f.rng.randf_range(-0.4, 0.4), -0.9 + f.rng.randf_range(-0.9, 0.5), f.rng.randf_range(-13, 13), f.rng.randf_range(1.15, 1.75), -0.9)
	for y in range(-2, h - 3, 2): # Yanlarda öne doğru alçalır: oyuncunun önü açık kalır.
		for side: int in [-1, 1]:
			if f.chance(0.8):
				f.put("dalga_duvari_%d" % f.rng.randi_range(0, 1), Vector2i(WAVE_ROW if side < 0 else w - 1 - WAVE_ROW, y), side * f.rng.randf_range(0.6, 1.8), f.rng.randf_range(-0.6, 0.6), side * -90.0 + f.rng.randf_range(-15, 15), f.rng.randf_range(0.95, 1.4) * (1.0 - 0.25 * y / h), -0.9)
