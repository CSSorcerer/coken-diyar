extends RefCounted
## Kül Ocağı, Saat Kulesi ve son arenanın küçük hikâyeleri (GDD 16: 38-44, takım MDL_091): okunmayan mektuplar burada yakılır, ısıları saati bir dakika kala tutar.
## Ocakta her öbek yakma işinin bir adımıdır: ayır, taşı, dök, küreğe al. Kulede hiçbir şey kurulmaz: bekleyenler bekler.
## Bant, dönen çark ve tuzak kendi parçasını mekanikle koyar; buradakiler düşmüş ya da durmuştur.

const Groups := preload("res://game/scripts/map/prop_groups.gd")
const Forest := preload("res://game/scripts/map/forest_groups.gd")
const FACE := 20.0
const MOUTH := Vector3(0, 0.7, 1.25) ## Ocağın ağzındaki ateşin önü.
const REGULATORS := 3 ## QST_023 "Hiçbir Şeyi Kurma": kulede tam üç tane durur.

## Dolu karolara önceden yerleşenler. Ocakta büyük fırın; kulede çan, düşmüş kadran, zemberek, merdiven, ibre: her biri tek.
static func landmarks(f: RefCounted) -> void:
	if f.style == "ocak":
		var mouths := 0
		for at: Vector2i in f.wide_spots():
			if mouths < 2:
				mouths += 1
				f.wide("ocak_agzi", at, -0.1, 3.0, 1.32)
				f.glow(MOUTH, 1.25)
				_stoker(f, at + Vector2i.DOWN)
		return
	var seen: Array[Vector2i] = []
	var parts := ["can_buyuk", "kadran_cam", "zemberek_kutu", "merdiven_doner", "ibre_buyuk", "disli_orta"]
	for at: Vector2i in f.lone_spots():
		if parts.is_empty():
			return
		if seen.any(func(other: Vector2i) -> bool: return Vector2(other - at).length() < 6.0):
			continue
		seen.append(at)
		var part: String = parts.pop_front()
		f.solid[at] = part
		f.put(part, at, 0, 0, f.rng.randf_range(-FACE, FACE) * 0.5, 1.0)
		if part == "can_buyuk": # Dili sökülmüş; kuleye ilk çıkanlar önüne mum bırakmış.
			_offer(f, at + Vector2i.DOWN)

## Ocağın ağzında yarım kalmış iş: araba, kürek, dökülmeyi bekleyen çuval (iki karo yan yana).
static func _stoker(f: RefCounted, left: Vector2i) -> void:
	var right := left + Vector2i.RIGHT
	if not f.path.has(left + Vector2i.DOWN):
		f.put("kurek_arabasi", left + Vector2i.DOWN, -0.2, -0.1, f.rng.randf_range(20, 50), 1.0)
		f.open_tiles.erase(left + Vector2i.DOWN)
	f.put("mektup_yigini_2", right, 0.45, -0.2, f.rng.randf_range(-FACE, FACE), 1.0)
	f.put("moloz_1", left, -0.35, -0.3)
	f.open_tiles.erase(left)
	f.open_tiles.erase(right)

static func _offer(f: RefCounted, at: Vector2i) -> void:
	if f.open_tiles.has(at):
		f.put("mumlar", at, f.pick([-0.45, 0.45]), -0.35, f.rng.randf_range(-FACE, FACE))
		f.open_tiles.erase(at)

static func place(f: RefCounted) -> void:
	var area: int = f.open_tiles.size()
	match f.style:
		"ocak":
			_sorting(f, 2 + int(area / 200.0))
			_barrows(f, 1 + int(area / 300.0))
			_pipes(f, 0.55)
			_saved(f)
			_dropped(f, int(area / 90.0), ["mektup_yigini_0", "mektup_yigini_1", "disli_kucuk"])
		"kule":
			_regulators(f)
			_waiting(f, 1 + int(area / 420.0))
			_pipes(f, 0.18)
			_dropped(f, int(area / 80.0), ["disli_kucuk", "sarkac_agirlik", "disli_kucuk", "mektup_yigini_0"])
		"kadran_ustu":
			_dial(f)
			return
	Groups.wreckage(f)
	_verge(f)

## Ayırma sırası: solda bağlı desteler, ortada dökülmüş dağ, sağda yakılacaklar. Her sıranın başında bir mum: biri adları okuyormuş.
static func _sorting(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Forest.free_block(f, at, 3, 1) or not Forest.by_road(f, at, 3):
			continue
		count -= 1
		f.put("mektup_yigini_0", at, 0.1, -0.15, f.rng.randf_range(-FACE, FACE), 1.0)
		f.put("mumlar", at, -0.5, 0.45, f.rng.randf_range(-FACE, FACE), 0.9)
		f.put("mektup_yigini_1", at + Vector2i.RIGHT, 0.0, -0.1, INF, f.rng.randf_range(1.0, 1.25))
		f.put(f.pick(["mektup_yigini_2", "moloz_1"]), at + Vector2i.RIGHT * 2, -0.1, 0.0, f.rng.randf_range(-FACE, FACE), 1.0)
		Forest.close_block(f, at, 3, 1)

## Yolda bırakılmış araba: yükünün yarısı yanmış, yarısı yere dökülmüş.
static func _barrows(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Forest.free_block(f, at, 2, 1) or not Forest.by_road(f, at, 2):
			continue
		count -= 1
		f.put("kurek_arabasi", at, 0.2, 0.0, f.rng.randf_range(-30, 30), 1.0)
		f.put("moloz_1", at + Vector2i.RIGHT, f.rng.randf_range(-0.3, 0.3), f.rng.randf_range(-0.3, 0.3))
		Forest.close_block(f, at, 2, 1)

## Boru duvara yaslanır: dik hat duvarın dibinden çıkar, dirsek yerden döşemeye girer.
static func _pipes(f: RefCounted, rate: float) -> void:
	for at: Vector2i in f.solid:
		if not (f.solid[at] as String).begins_with("duvar") or not f.chance(rate):
			continue
		for side: Vector2i in f.shuffled(f.open_sides(at)):
			var spot := at + side
			if f.path.has(spot) or side == Vector2i.DOWN: # Duvarın yüzündeki hikâyeyi örtmez.
				continue
			if side.x != 0 and f.chance(0.6):
				f.put("boru_dikey", spot, -side.x * 0.62, f.rng.randf_range(-0.4, 0.4), f.rng.randf_range(-12, 12), 1.0)
			else:
				f.put("boru_kose", spot, -side.x * 0.3, -side.y * 0.5, 0.0 if side.x >= 0 else 180.0, 1.0)
			f.open_tiles.erase(spot)
			break

## Okunmayanlar dolabının önü (39): Yusuf'un ayırdıkları. Küçük mum, bağlı bir deste; bunlar yakılmamış.
static func _saved(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		var front := at + Vector2i.DOWN
		if f.solid[at] == "duvar_1" and f.open_tiles.has(front) and not f.path.has(front) and f.chance(0.6):
			f.put("mektup_yigini_0", front, 0.35, -0.5, f.rng.randf_range(-FACE, FACE), 0.8)
			f.put("mumlar", front, -0.45, -0.5, f.rng.randf_range(-FACE, FACE), 0.75)
			f.open_tiles.erase(front)

## Üç hizmet saati: birbirinden uzak, yola yakın, yüzü kameraya. Camlarını biri her gün silmiş.
static func _regulators(f: RefCounted) -> void:
	var seen: Array[Vector2i] = []
	for gap: float in [12.0, 6.0, 2.0]:
		for at: Vector2i in f.shuffled(f.open_tiles.keys()):
			if seen.size() >= REGULATORS:
				return
			if not Groups.roomy(f, at) or not Forest.by_road(f, at, 3) or seen.any(func(o: Vector2i) -> bool: return Vector2(o - at).length() < gap):
				continue
			seen.append(at)
			f.put("regulator", at, 0, -0.35, f.rng.randf_range(-8, 8), 1.0)
			f.open_tiles.erase(at)

## Bekleme salonu (41): bank, numara makinesi. Sıradaki numara 0024; önündeki fişler çoktan sararmış.
static func _waiting(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Forest.free_block(f, at, 3, 1) or not Forest.by_road(f, at, 3):
			continue
		count -= 1
		f.put("bekleme_bankosu", at, 0.0, -0.3, f.rng.randf_range(-6, 6), 1.0)
		f.put("bekleme_bankosu", at + Vector2i.RIGHT, 0.15, -0.3, f.rng.randf_range(-6, 6), 1.0)
		f.put("numara_makinesi", at + Vector2i.RIGHT * 2, 0.1, -0.2, f.rng.randf_range(-FACE, FACE), 1.0)
		f.put("mumlar", at + Vector2i.RIGHT * 2, -0.5, 0.45, f.rng.randf_range(-FACE, FACE), 0.8)
		Forest.close_block(f, at, 3, 1)

static func _dropped(f: RefCounted, count: int, kinds: Array) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at):
			continue
		count -= 1
		f.put(kinds[count % kinds.size()], at, -0.25, -0.1, f.rng.randf_range(-40, 40), f.rng.randf_range(0.95, 1.15))
		if f.chance(0.6):
			f.put(f.rubble(), at, 0.5, 0.45)
		for side: Vector2i in f.SIDES:
			f.open_tiles.erase(at + side)
		f.open_tiles.erase(at)

## Kıyı: kopan döşemenin kenarında moloz, yer yer düşmüş bir çark.
static func _verge(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.2):
				f.put("disli_kucuk" if f.style == "kule" and f.chance(0.3) else f.rubble(), at, side.x * 0.55 + f.rng.randf_range(-0.3, 0.3), side.y * 0.55 + f.rng.randf_range(-0.3, 0.3))
				f.open_tiles.erase(at)
				break

## Bir Dakika Kala: kadranın üstü boştur. Sekiz fener rakamların arasında, kasnağın üstünde; kıyıda makineden düşenler; kadranın altında, dışarı taşan dev çarklar.
static func _dial(f: RefCounted) -> void:
	var half: Vector2 = Vector2(f.grid.width, f.grid.height) * 0.5
	for n in 12:
		if n % 3 == 1: # Dört yanda fener yok: kollar oradan geçer.
			continue
		var way := Vector2.from_angle(TAU * (n + 0.5) / 12.0)
		var at := Vector2i((half + way * (half.x - 0.95)).floor())
		if f.open_tiles.has(at):
			f.lamp(at, -way)
	# On ikinin üstü Müdür'ün odasıdır (map/mechanics/dial_fall.gd): saatli kemerin gözünde kapı, solda hiç vurmayan çan, sağda kendi saati ve numara makinesi.
	f.put("kemer", Vector2i(half) + Vector2i(0, -6), 0.0, -0.2, 0.0, 0.98)
	f.put("can_buyuk", Vector2i(half) + Vector2i(-2, -5), -0.35, 0.1, 14.0, 0.85)
	f.put("regulator", Vector2i(half) + Vector2i(2, -5), 0.2, -0.35, -14.0, 0.95)
	f.put("numara_makinesi", Vector2i(half) + Vector2i(2, -5), -0.75, 0.5, -20.0, 0.9)
	for x in range(-2, 3):
		for y in range(-6, -3):
			f.open_tiles.erase(Vector2i(half) + Vector2i(x, y))
	var left := ["disli_kucuk", "moloz_4", "mektup_yigini_0", "moloz_2", "sarkac_agirlik", "moloz_4", "disli_kucuk", "mumlar"]
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		var far := (Vector2(at) + Vector2(0.5, 0.5) - half).length()
		if left.is_empty():
			break
		if far < half.x - 1.6 or not f.SIDES.any(func(s: Vector2i) -> bool: return f.is_void(at + s)):
			continue
		f.put(left.pop_back(), at, 0, 0, f.rng.randf_range(-40, 40), 0.95)
		for s: Vector2i in f.SIDES:
			f.open_tiles.erase(at + s)
		f.open_tiles.erase(at)
	for n in 9:
		var a := TAU * n / 9.0 + 0.2
		var far: float = half.x * f.size + 2.0 + 1.6 * (n % 2)
		f.out.append(["disli_buyuk", cos(a) * far, sin(a) * far, f.rng.randf_range(0, 360), 1.25 + 0.5 * (n % 3), -1.6 - 0.9 * (n % 3), f.rng.randf_range(-5, 5)])
