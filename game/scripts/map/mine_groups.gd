extends RefCounted
## Buz Madeni'nin küçük hikâyeleri (GDD 17, takım MDL_080): ocak tek bir anda dondu, vardiya bitmedi.
## Buz mavisi ışık sökülen gök buzunun, turuncu ışık hâlâ bekleyenlerindir. Ateşin çevresi hep buzsuzdur.
## Isı ve ray mekaniği kendi parçasını koyar; buradaki ray kısa, kopuk ve yolun dışındadır.

const Groups := preload("res://game/scripts/map/prop_groups.gd")
const Forest := preload("res://game/scripts/map/forest_groups.gd")
const FACE := 25.0
const WINDOW := Vector3(-0.5, 1.1, 1.35)
const CAGE := Vector3(-0.25, 0.4, -0.25)
const SWUNG := Vector3(1.52, 1.62, 0.12) ## Savrulurken donmuş lamba.
const FIRE := Vector3(0, 0.95, 0)

## Dolu karolara önceden yerleşenler: vardiya kulübesi, asansör, makara, devrik vagonlar.
static func landmarks(f: RefCounted) -> void:
	f.bridge("buz_koprusu", 1 + int(f.open_tiles.size() / 500.0)) # Altında yüzeye uzanmış bir el.
	var spots: Array = f.wide_spots()
	if not spots.is_empty():
		var at: Vector2i = spots[0]
		var left := at + Vector2i.DOWN
		var right := left + Vector2i.RIGHT
		f.wide("kulube", at, -0.2, 6.0, 1.0)
		f.glow(WINDOW, 0.75)
		f.put("kazma_yigini", left, -0.3, 0.1, f.rng.randf_range(-FACE, FACE), 1.0)
		f.put("ates_varili", right, 0.4, 0.5, INF, 1.0)
		f.glow(FIRE, 1.0)
		f.open_tiles.erase(left)
		f.open_tiles.erase(right)
	var seen := {}
	for at: Vector2i in f.lone_spots():
		# Gök buzunun söküldüğü blok yalnız durgun damardadır: ocağı donduran odur, hâlâ kızağında yukarı çeker.
		var part: String = (["kutsal_buz", "makara", "vagon_devrik", "vagon_devrik"] if f.mood == "damar" else ["makara", "vagon_devrik", "asansor", "vagon_devrik"])[mini(seen.size(), 3)]
		if seen.size() >= 4:
			return
		if seen.keys().any(func(other: Vector2i) -> bool: return Vector2(other - at).length() < 7.0):
			continue
		seen[at] = part
		f.solid[at] = part
		f.put(part, at, 0, 0, f.rng.randf_range(-FACE, FACE), 1.0)
		if part == "asansor":
			f.glow(CAGE, 0.6)

static func place(f: RefCounted) -> void:
	var area: int = f.open_tiles.size()
	_fires(f, 1 + int(area / 400.0))
	_tracks(f, 1 + int(area / 260.0))
	_frozen(f, 1 + int(area / 350.0))
	_swung_lamps(f, 1 + int(area / 400.0))
	_sealed(f)
	_frost(f)
	_dropped(f, int(area / 120.0))
	Groups.wreckage(f)
	_verge(f)

## Vardiyanın ısındığı varil: çevresi buzsuz, yanında bekleyenin lambası.
static func _fires(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at) or not Forest.by_road(f, at, 2):
			continue
		count -= 1
		f.put("ates_varili", at, 0, 0, INF, 1.0)
		f.glow(FIRE, 1.1)
		var side: Vector2i = f.pick([Vector2i.LEFT, Vector2i.RIGHT])
		if Groups.roomy(f, at + side):
			f.put("mumlar", at + side, -side.x * 0.2, 0.4, f.rng.randf_range(-FACE, FACE))
		Forest.close_block(f, at - Vector2i.ONE, 3, 3)

## Kopuk ray: vagon son yüküyle yarı yolda kaldı, dökülen cevher yanında. Hattın sonunda durdurma takozu.
static func _tracks(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		var along: Vector2i = f.pick([Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN])
		var length: int = f.rng.randi_range(3, 5)
		var cells: Array = range(length).map(func(n: int) -> Vector2i: return at + along * n)
		if not cells.all(func(c: Vector2i) -> bool: return Groups.roomy(f, c)) or not Forest.by_road(f, at, 4):
			continue
		count -= 1
		if along == Vector2i.RIGHT and _bend(f, cells):
			continue
		var turn := 0.0 if along == Vector2i.RIGHT else -90.0
		var stop: int = f.rng.randi_range(1, length - 2)
		for n in length:
			f.put("ray_bitis" if n == length - 1 else "ray_duz", cells[n], 0, 0, turn if n == length - 1 else turn + 180.0 * (n % 2), 1.0)
			f.open_tiles.erase(cells[n])
		f.put("vagon", cells[stop], f.rng.randf_range(-0.3, 0.3) * along.x, 0.3 * along.y, turn + f.rng.randf_range(-3, 3), 1.0)
		var beside: Vector2i = cells[stop] + Vector2i(along.y, along.x)
		if f.open_tiles.has(beside):
			f.put("moloz_1", beside, -0.45 * along.y, -0.45 * along.x)
			f.put("kristal_2", beside, 0.35, 0.3, INF, 0.8)
			f.open_tiles.erase(beside)

## Dönemeç: hat eskiden yan galeriye sapardı; galeri çöktü, ray boşa çıkıyor. Yer yoksa false.
static func _bend(f: RefCounted, cells: Array) -> bool:
	var turn_at: Vector2i = cells[-1]
	var leg: Array = [turn_at + Vector2i.DOWN, turn_at + Vector2i.DOWN * 2]
	if not leg.all(func(c: Vector2i) -> bool: return Groups.roomy(f, c)):
		return false
	for n in cells.size() - 1:
		f.put("ray_bitis" if n == 0 else "ray_duz", cells[n], 0, 0, 180.0, 1.0)
	f.put("ray_viraj", turn_at, 0, 0, 0.0, 1.0)
	f.put("ray_duz", leg[0], 0, 0, -90.0, 1.0)
	f.put("moloz_1", leg[1], 0.1, -0.35)
	f.put("moloz_4", leg[1], -0.35, 0.1)
	for c: Vector2i in cells + leg:
		f.open_tiles.erase(c)
	return true

## Mektubunu okurken donan işçi; kurtulanlar önüne kask içinde mum bırakmış.
static func _frozen(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		var front := at + Vector2i.DOWN
		if not Groups.roomy(f, at) or not Groups.roomy(f, front) or not Forest.by_road(f, at, 2):
			continue
		count -= 1
		f.put("donmus_isci", at, 0, 0.1, f.rng.randf_range(-FACE, FACE), 1.0)
		f.put("mumlar", front, f.pick([-0.5, 0.5]), -0.35, f.rng.randf_range(-FACE, FACE))
		f.open_tiles.erase(at)
		f.open_tiles.erase(front)

## Savrulurken donan lamba: o anın kanıtı. Kolu yana uzandığı için yanındaki karo da boş kalır.
static func _swung_lamps(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Forest.free_block(f, at, 2, 1) or not Forest.by_road(f, at, 2):
			continue
		count -= 1
		f.put("sarkac_lamba", at, -0.3, 0, f.rng.randf_range(-12, 12), 1.0)
		f.glow(SWUNG, 1.0)
		Forest.close_block(f, at, 2, 1)

## Kapatılmış galeri ve duvardaki işçi: önüne barut ve alet yığılmış ama kimse ateşlemeye cesaret edememiş; mumlar duruyor.
static func _sealed(f: RefCounted) -> void:
	var blast := 2
	for at: Vector2i in f.shuffled(f.solid.keys()):
		var front := at + Vector2i.DOWN
		if not f.open_tiles.has(front) or f.path.has(front):
			continue
		if f.solid[at] == "duvar_3" and blast > 0:
			blast -= 1
			f.put("dinamit", front, -0.4, -0.35, f.rng.randf_range(-FACE, FACE), 1.0)
			f.put("kazma_yigini", front, 0.55, -0.1, f.rng.randf_range(-FACE, FACE), 0.9)
			f.open_tiles.erase(front)
		elif f.solid[at] == "duvar_1" and f.chance(0.7):
			f.put("mumlar", front, f.rng.randf_range(-0.5, 0.5), -0.5, f.rng.randf_range(-FACE, FACE))
			f.open_tiles.erase(front)

## Gök buzu kökünden büyür: buz sütununun ve canlı damarın dibinde kristal, direğin dibinde kopmuş sarkıt.
static func _frost(f: RefCounted) -> void:
	for at: Vector2i in f.solid:
		var root: bool = f.solid[at] in ["buz_sutun", "duvar_2"]
		if not root and not f.solid[at] in ["sutun", "duvar_0", "makara"]:
			continue
		for side: Vector2i in f.shuffled(f.open_sides(at)).slice(0, 2):
			if not f.chance(0.7 if root else 0.45):
				continue
			var near: Vector2 = Vector2(side) * -0.5 + Vector2(-side.y, side.x) * f.rng.randf_range(-0.5, 0.5)
			f.put(f.pick(["kristal_0", "kristal_2"]) if root else f.pick(["sarkit", "moloz_0", "moloz_3"]), at + side, near.x, near.y)
			if f.chance(0.5):
				f.put(f.rubble(), at + side, -near.x, -near.y, INF, 0.75)
			f.open_tiles.erase(at + side)

## Vardiya düdüğünü beklemeden bırakılanlar: alet yığını, yanında buzdan kazınmış ve bir daha kaldırılmamış taş.
static func _dropped(f: RefCounted, count: int) -> void:
	for at: Vector2i in f.shuffled(f.open_tiles.keys()):
		if count <= 0:
			return
		if not Groups.roomy(f, at):
			continue
		count -= 1
		var tools: bool = count % 3 == 0
		f.put("kazma_yigini" if tools else f.pick(["sarkit", "sarkit", "kristal_0"]), at, -0.35, -0.1, f.rng.randf_range(-FACE, FACE), 1.0 if tools else f.rng.randf_range(1.0, 1.5))
		f.put(f.rubble(), at, 0.5, 0.45)
		for side: Vector2i in f.SIDES:
			f.open_tiles.erase(at + side)
		f.open_tiles.erase(at)

## Boşluk kıyısı: kayan taş ve tavandan inip saplanmış sarkıt.
static func _verge(f: RefCounted) -> void:
	for at: Vector2i in f.open_tiles.keys():
		for side: Vector2i in f.SIDES:
			if f.is_void(at + side) and f.chance(0.17):
				f.put("sarkit" if f.chance(0.35) else f.rubble(), at, side.x * 0.55 + f.rng.randf_range(-0.3, 0.3), side.y * 0.55 + f.rng.randf_range(-0.3, 0.3))
				f.open_tiles.erase(at)
				break
