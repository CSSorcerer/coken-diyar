extends RefCounted
## Mantar Ormanı'nın küçük hikâyeleri (GDD 17, takım MDL_070): dağıtılmayan mektup toprağa karıştı, orman onunla büyüdü.
## Mavi ışık gömülü mektup, kehribar ışık yaşayan biridir. Mantar hep bir sebebin (gövde, kutu, araba, ölü) dibinde biter.
## Oyunda işi olan `ziplatan` ve `spor_kesesi` burada süs diye konmaz: onları bölge mekaniği ve tuzak yerleştirir.

const Groups := preload("res://game/scripts/map/prop_groups.gd")
const POT := Vector3(-0.35, 0.45, 0.1) ## Kampta kaynayan tencere.
const ATTIC := Vector3(-0.16, 1.09, 1.15) ## Yıkık evin tavan arası penceresi.
const FACE := 25.0 ## Yüzü olan parça kameradan en çok bu kadar döner.

## Dolu karolara önceden yerleşenler: kervan ve çatısına kadar batmış ev. Son Posta bir kasabaydı.
static func landmarks(f: RefCounted) -> void:
	f.bridge("kopru", 1 + int(f.open_tiles.size() / 500.0)) # Geçenler korkuluğa dilek yerine zarf bağlamış.
	if f.mood == "kovuk": # Dev gövdenin içi: kasabadan kimse buraya sığınmadı.
		return
	var spots: Array = f.wide_spots()
	for n in mini(spots.size(), 4):
		var at: Vector2i = spots[n]
		if range(n).any(func(k: int) -> bool: return Vector2(spots[k] - at).length() < 9.0):
			continue
		var left := at + Vector2i.DOWN
		var right := left + Vector2i.RIGHT
		if n % 2 == 0:
			# Atları kök çekti; dökülen postadan mantar bitti.
			f.wide("kervan", at, -0.1, 7.0, f.rng.randf_range(0.94, 1.0))
			f.put("mantar_1", left, f.rng.randf_range(-0.3, 0.3), f.rng.randf_range(-0.1, 0.3))
			f.put("mantar_3", right, f.rng.randf_range(-0.2, 0.4), f.rng.randf_range(-0.3, 0.1))
			f.put(f.rubble(), right, -0.6, 0.5)
		else:
			# Tavan arasında biri yaşıyor: kapısının önü temiz, kutusu duruyor.
			f.wide("ev_yikik", at, -0.55, 6.0, 0.95)
			f.glow(ATTIC, 0.6)
			f.put("posta_kutusu", right, 0.45, 0.35, f.rng.randf_range(-FACE, 0), 1.0)
			f.put("egrelti", left, -0.5, 0.0)
		f.open_tiles.erase(left)
		f.open_tiles.erase(right)

static func place(f: RefCounted) -> void:
	var area: int = f.open_tiles.size()
	if f.mood == "kovuk":
		_hollow(f, area)
		return
	_camps(f, 1 + int(area / 450.0))
	_circle(f)
	_resting(f, 1 + int(area / 300.0))
	_boxes(f)
	_logs(f, int(area / 90.0))
	_growth(f)
	_graves(f, int(area / 82.0))
	Groups.wreckage(f)
	_verge(f)

## Kovuk: ulaklar buraya okumaya inmiş, çıkmamış. Rafın önünde oturulan kütük, dibinde okunmuş mektuptan bitenler; kıyıda lif.
static func _hollow(f: RefCounted, area: int) -> void:
	for at: Vector2i in f.shuffled(f.solid.keys()):
		var seat := at + Vector2i.DOWN
		if f.solid[at] != "duvar_1" or not Groups.roomy(f, seat) or not f.chance(0.6):
			continue
		f.put("kutuk", seat, 0.0, 0.25, f.rng.randf_range(-12, 12), 0.8)
		f.put("mantar_3", seat, f.pick([-0.75, 0.75]), -0.45, INF, f.rng.randf_range(0.8, 1.1))
		f.open_tiles.erase(seat)
	_resting(f, 2 + int(area / 220.0))
	_growth(f)
	_graves(f, int(area / 60.0))
	Groups.wreckage(f)
	_verge(f)

## Yola yakın mı? Kamp, kutu ve ölü oyuncunun göreceği yerdedir.
static func by_road(f: RefCounted, at: Vector2i, far: int) -> bool:
	for y in range(-far, far + 1):
		for x in range(-far, far + 1):
			if f.path.has(at + Vector2i(x, y)):
				return true
	return false

static func free_block(f: RefCounted, at: Vector2i, wide: int, deep: int) -> bool:
	for y in deep:
		for x in wide:
			if not Groups.roomy(f, at + Vector2i(x, y)):
				return false
	return true

static func close_block(f: RefCounted, at: Vector2i, wide: int, deep: int) -> void:
	for y in deep:
		for x in wide:
			f.open_tiles.erase(at + Vector2i(x, y))

## Toplayıcının kampı: çorba kaynıyor, karşısında oturduğu kütük. Çevresinde mantar yok, mektubunu ormana yedirmiyor.
static func _camps(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not free_block(f, at, 2, 2) or not by_road(f, at, 3):
			continue
		count -= 1
		f.put("kamp", at, 0.8, 0.0, f.rng.randf_range(-15, 15), 1.0)
		f.glow(POT, 0.8)
		f.put("kutuk", at + Vector2i.DOWN, 0.3, 0.1, f.rng.randf_range(-20, 20), 0.85)
		close_block(f, at - Vector2i.ONE, 4, 4)

## Taş çember: kasabadan eski; her taşta bir kapı numarası, sonuncusu boş. Bölgede bir tane.
static func _circle(f: RefCounted) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if free_block(f, at, 2, 2) and by_road(f, at, 5):
			f.put("tas_cember", at, 1.0, 0.9, f.rng.randf_range(-30, 30), 1.0)
			close_block(f, at, 2, 2)
			return

## Dinlenmek için gövdeye yaslanan ulak: çantasını hiç açmadı, orman en çok onu sevdi. Başına ışıklı şapka dizilmiş.
static func _resting(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.solid.keys()):
		var seat := at + Vector2i.DOWN
		if count <= 0:
			return
		if not f.solid[at] in ["agac", "sutun"] or not Groups.roomy(f, seat):
			continue
		count -= 1
		f.put("iskelet", seat, 0.0, -0.25, f.rng.randf_range(-FACE, FACE), 1.0)
		f.open_tiles.erase(seat)
		var side: Vector2i = f.pick([Vector2i.LEFT, Vector2i.RIGHT])
		if f.open_tiles.has(seat + side):
			f.put("mumlar", seat + side, -side.x * 0.45, 0.2)
			f.put("mantar_4", seat + side, side.x * 0.35, -0.4)
			f.open_tiles.erase(seat + side)

## Posta kutuları eski ulak yolunu gösterir: yol boyunca aralıkla, birer yanda. Dibinde mektuptan bitenler.
static func _boxes(f: RefCounted) -> void:
	var hand := 0
	for n in range(6, f.walk.size() - 2, 11):
		for side: Vector2i in f.shuffled(f.open_sides(f.walk[n])):
			var at: Vector2i = f.walk[n] + side
			if f.path.has(at) or not f.open_tiles.has(at):
				continue
			hand += 1
			f.put("posta_kutusu", at, side.x * 0.3, side.y * 0.3, f.rng.randf_range(-FACE, FACE), f.rng.randf_range(0.94, 1.04))
			f.open_tiles.erase(at)
			if f.open_tiles.has(at + side):
				f.put("mantar_3" if hand % 2 == 0 else "mantar_1", at + side, f.rng.randf_range(-0.4, 0.4), f.rng.randf_range(-0.4, 0.4))
				f.open_tiles.erase(at + side)
			break

## Devrilmiş gövdeler: içi boş, birinin saklandığı yer. Üstünde ve dibinde şapkalar.
static func _logs(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not free_block(f, at, 2, 1):
			continue
		count -= 1
		f.put("kutuk", at, 0.5, 0.0, f.rng.randf_range(-35, 35))
		f.put(f.pick(["mantar_4", "moloz_3"]), at + Vector2i.RIGHT, 0.75, f.rng.randf_range(-0.5, 0.5))
		close_block(f, at, 2, 1)

## Her gövdenin ve setin dibinde büyüyenler: köke yakın büyük, uzaklaştıkça küçük; arada eğrelti.
static func _growth(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		for side: Vector2i in f.shuffled(f.open_sides(at)).slice(0, 2):
			if not f.chance(0.75) or (f.path.has(at + side) and f.chance(0.6)):
				continue
			var near: Vector2 = Vector2(side) * -0.5 + Vector2(-side.y, side.x) * f.rng.randf_range(-0.5, 0.5)
			f.put(f.pick(["mantar_0", "mantar_2", "mantar_0"]), at + side, near.x, near.y, INF, f.rng.randf_range(1.0, 1.7))
			if f.chance(0.7):
				f.put(f.pick(["mantar_4", "mantar_3", "moloz_3", "moloz_3"]), at + side, -near.x + f.rng.randf_range(-0.2, 0.4), -near.y * 0.8, INF, f.rng.randf_range(0.65, 0.9))
			f.open_tiles.erase(at + side)

## Gömülü posta torbası: ortada en büyük şapka, çevresinde ondan beslenen küçükler. Genç devler buradan çıkar.
static func _graves(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at):
			continue
		count -= 1
		var tall: float = f.rng.randf_range(1.5, 2.4)
		f.put("mantar_0", at, f.rng.randf_range(-0.3, 0.3), f.rng.randf_range(-0.3, 0.3), INF, tall)
		f.open_tiles.erase(at)
		var ring: Array = ["egrelti", "mantar_4", "mantar_2"]
		for side: Vector2i in f.shuffled(f.open_sides(at)).slice(0, 3 if tall > 1.9 else 2):
			if f.path.has(at + side):
				continue
			var turn: float = f.rng.randf_range(-0.6, 0.6)
			f.put(ring.pop_back(), at + side, -side.x * 0.35 + side.y * turn, -side.y * 0.35 + side.x * turn, INF, f.rng.randf_range(0.8, 1.25))
			f.open_tiles.erase(at + side)

## Boşluk kıyısında kökün tuttuğu eğrelti; tutamadığı yerde moloz.
static func _verge(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.15):
				f.put("egrelti" if f.chance(0.4) else f.rubble(), at, side.x * 0.5 + f.rng.randf_range(-0.3, 0.3), side.y * 0.5 + f.rng.randf_range(-0.3, 0.3))
				f.open_tiles.erase(at)
				break
