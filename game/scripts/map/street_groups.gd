extends RefCounted
## Düşen sokağın döşemesi (MAP_031, GDD 17 "Ek bosslar"). Burası bir köyün son sokağıydı: mektup kesilince ev ev koptu. Sekiz fener iki sıradır,
## çünkü sokak hâlâ sokaktır; evlerin yeri boş, önlerindeki kapı numarası levhaları boştur. Kalan herkes gitmeye hazırlanmış, kimse gidememiş.

const LAMPS: Array[Vector2i] = [Vector2i(3, 2), Vector2i(11, 2), Vector2i(2, 5), Vector2i(12, 5), Vector2i(2, 7), Vector2i(12, 7), Vector2i(4, 10), Vector2i(10, 10)] ## Hepsi düşmeyen orta sokaktadır.
const HOUSE := Vector2i(7, 4) ## Evin kendi temeli: uyanana dek üstünde durur.
const PLATE := 0.46 ## Numara levhası köyün ilan tahtasının küçüğüdür.
## Kopan komşular: [ev, x, z, dönüş, ölçek, y, yatış, penceresi yanar mı]. Üçü de sokağa bakar; ortadakinin lambasını söndüren olmadı.
const GONE := [["ev_0", -20.0, -17.0, 24.0, 1.0, -4.2, 7.0, false], ["ev_1", 4.5, -22.0, -6.0, 1.0, -6.0, -5.0, true], ["ev_2", 21.0, -13.0, -30.0, 1.0, -5.0, 9.0, false], ["ev_0", 23.0, 5.0, -70.0, 0.9, -9.0, -12.0, false]]

## `#` karolar: başlanıp bırakılmış çit. Kerestesi dibinde durur; evin hücumu buna çarpar.
static func landmarks(f: RefCounted) -> void:
	for i: int in f.grid.state.size():
		if f.grid.state[i] != f.TileGrid.SUTUN:
			continue
		var at: Vector2i = f.cell(i)
		var side: float = -1.0 if at.x < f.grid.width / 2 else 1.0
		f.solid[at] = "cit"
		f.put("cit", at, 0.0, -0.55, f.rng.randf_range(-4, 4), 1.0)
		f.put("cit", at, 0.8 * side, 0.3, 90.0 + f.rng.randf_range(-5, 5), 0.95, 0.0, f.rng.randf_range(-5, 5))
		f.put("odun", at, -0.1 * side, 0.35, f.rng.randf_range(-20, 20), 0.85) # Kalan kereste.

static func place(f: RefCounted) -> void:
	for at in LAMPS:
		if f.open_tiles.has(at):
			f.lamp(at, Vector2(f.grid.width / 2 - at.x, 0.0))
	_own_plot(f)
	_plot(f, Vector2i(4, 1), 12.0)
	_plot(f, Vector2i(10, 1), -9.0)
	_plot(f, Vector2i(1, 5), 74.0)
	_plot(f, Vector2i(13, 8), -80.0)
	_things(f)
	_edge(f)
	_neighbours(f)

static func _take(f: RefCounted, at: Vector2i, part: String, x: float, z: float, turn: float, scale := 1.0) -> void:
	if f.open_tiles.has(at):
		f.put(part, at, x, z, turn, scale)

## Evin kalktığı yer: dört kazık çukuru, ortasında sürüklenen taş. Kendisi yürüyünce altından çıkar.
static func _own_plot(f: RefCounted) -> void:
	for corner: Vector2 in [Vector2(-1.3, -1.1), Vector2(1.3, -1.1), Vector2(-1.3, 1.1), Vector2(1.3, 1.1)]:
		f.put("moloz_%d" % f.rng.randi_range(0, 2), HOUSE, corner.x, corner.y, INF, 0.5)
	for x in range(-1, 2):
		for y in range(-1, 2):
			f.open_tiles.erase(HOUSE + Vector2i(x, y))

## Boş arsa: önünde numarası silinmiş levha, yanında çitin kalan bölmesi ve eşiğin taşı.
static func _plot(f: RefCounted, at: Vector2i, turn: float) -> void:
	_take(f, at, "ilan", -0.4, 0.2, turn, PLATE)
	_take(f, at, "moloz_1", 0.6, -0.3, f.rng.randf_range(0, 360), 0.75)
	f.open_tiles.erase(at)

static func _things(f: RefCounted) -> void:
	_take(f, Vector2i(13, 6), "kuyu", 0.0, 0.0, 20.0) # Sokağın kuyusu: suyu boşluğa akıyor. Yanındaki bank ona bakar.
	_take(f, Vector2i(13, 5), "bank", 0.2, 0.1, -20.0)
	_take(f, Vector2i(1, 8), "araba", 0.0, 0.0, 64.0) # Yüklenmiş ama atı koşulmamış araba: gideceklerdi, nereye olduğunu bilen çıkmadı.
	_take(f, Vector2i(1, 7), "kasalar", 0.2, 0.4, 30.0, 0.85)
	_take(f, Vector2i(2, 9), "cuval", -0.3, 0.3, 110.0) if f.open_tiles.has(Vector2i(2, 9)) else null
	_take(f, Vector2i(6, 11), "posta_direk", 0.2, 0.1, -20.0) # Son posta direği: kutusunun ağzı açık, içi boş.
	_take(f, Vector2i(6, 11), "mumlar", 0.75, 0.55, 10.0, 0.9) # Dibine mum bırakan, mektup bekleyendi.
	for at: Vector2i in [Vector2i(13, 6), Vector2i(13, 5), Vector2i(1, 8), Vector2i(1, 7), Vector2i(2, 9), Vector2i(6, 11)]:
		f.open_tiles.erase(at)
	f.put("kopru", Vector2i(8, 13), 0.0, 0.6, 4.0, 1.0, -0.15) # Köye giden köprünün bu yakada kalan yarısı.

## Kıyı: çit bölmeleri kopuk kopuk sürer; olmadığı yerde sokağın kendi taşı dökülür.
static func _edge(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if not f.is_void(at + side):
				continue
			if f.chance(0.42):
				f.put("cit", at, side.x * 0.86, side.y * 0.86, (0.0 if side.y != 0 else 90.0) + f.rng.randf_range(-6, 6), f.rng.randf_range(0.96, 1.03), 0.0, f.rng.randf_range(-9, 9))
			elif f.chance(0.4):
				f.put(f.rubble(), at, side.x * 0.6, side.y * 0.6, INF, 0.8)
			break

static func _neighbours(f: RefCounted) -> void:
	for house: Array in GONE:
		for n in 5: # Altında kendi bahçesinden kopan toprak.
			f.out.append(["zemin_%d" % (n * 3), house[1] + (n % 3 - 1) * 1.9, house[2] + (n / 3) * 1.9, 90.0 * n, 1.0, house[5] - 0.1, float(house[6]) * 0.6])
		f.out.append([house[0], house[1], house[2], house[3], house[4], house[5], house[6]])
		if house[7]:
			f.out.append(["isik", house[1] + 0.4, house[2] + 1.8, 0.0, 0.9, float(house[5]) + 1.7])
