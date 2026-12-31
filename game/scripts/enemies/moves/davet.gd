extends RefCounted
## Davet (BOS_006, GDD 17): sokak kararır, evin pencerelerinden yere `adet` altın ışık düşer; zil çalınca ışığın dışında kalana ayaz iner.
## Işıklar kahramanın yürüyerek yetişeceği yerdedir: uzaklık kuş uçuşu değil, yürünen yoldur (çit, boşluk ve evin kendisi dolanılır).

const WALK := 4.0 ## Hesaptaki yürüyüş (m/sn); en ağır kahraman 5,2 ile yürür.
const REACT := 0.5 ## Işığı görüp dönene kadar geçen süre.
const GRID := 1.0 ## Yol arama aralığı (m).
const CLEAR := 0.7 ## Işığın kenarı ile kahraman arasında en az bu kadar: yerinde durmak yetmez.
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

static func begin(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var wide := float(move["yaricap"])
	now["isik"] = lights(s, i, hero, int(move["adet"]), wide, float(now["left"]))
	s.Moves.OWN["BOS_006"].invite(s, now, wide)
	s.Moves.warn(s, s.Moves.PULL, s.pos[i], Vector2.ONE * float(move["menzil"]) * 2.0, 0.0, now["left"], now)

static func strike(s: RefCounted, i: int, now: Dictionary, hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var how: Dictionary = move["vurus"]
	var safe := lit(now["isik"], float(move["yaricap"]), hero)
	s.did.emit("davet_calar", s.pos[i], {"id": s.kind[i], "isik": now["isik"], "yari": move["yaricap"], "korundu": safe})
	if not safe:
		s.Act3.strike(s, hero, s.damage_of(i) * float(move["hasar"]), how)
	for j: int in s.count(): # Sokakta kalan sandalye de üşür.
		if j != i and not lit(now["isik"], float(move["yaricap"]), s.pos[j]):
			s.Harm.afflict(s, j, "donma", 1.0, 1.4)

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false

static func lit(spots: Array, wide: float, at: Vector3) -> bool:
	return spots.any(func(spot: Vector3) -> bool: return Vector2(spot.x - at.x, spot.z - at.z).length() <= wide + 0.15)

## `time` sürede yürünecek en uzun yol (m).
static func reach(time: float) -> float:
	return maxf(time - REACT, 0.4) * WALK

## Güvenli ışıkların yerleri; en az bir tane.
static func lights(s: RefCounted, i: int, hero: Vector3, count: int, wide: float, time: float) -> Array[Vector3]:
	var far := walks(s, i, hero, reach(time))
	var near: Array[Vector3] = [] ## Kahramanın zaten durduğu yer: başka seçenek yoksa.
	var pool: Array[Vector3] = []
	for at: Vector3 in far:
		if firm(s, at, wide) and Vector2(at.x - s.pos[i].x, at.z - s.pos[i].z).length() > s.girth(i) + wide + 0.6:
			(pool if far[at] > wide + CLEAR else near).append(at)
	var out: Array[Vector3] = []
	while out.size() < count and not pool.is_empty():
		var pick: Vector3 = pool[s.rng.randi_range(0, pool.size() - 1)]
		out.append(pick)
		pool = pool.filter(func(at: Vector3) -> bool: return at.distance_to(pick) > wide * 2.0 + 0.8)
	if out.is_empty():
		out.append(near[s.rng.randi_range(0, near.size() - 1)] if not near.is_empty() else Vector3(hero.x, 0, hero.z))
	return out

## Kahramandan yürüyerek varılan noktalar -> yolun boyu.
static func walks(s: RefCounted, i: int, hero: Vector3, most: float) -> Dictionary:
	var from := Vector3(hero.x, 0, hero.z)
	var best := {Vector2i.ZERO: 0.0}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var n := 0
	while n < queue.size():
		var cell := queue[n]
		n += 1
		for side in SIDES:
			var next := cell + side
			var way: float = best[cell] + side.length() * GRID
			if way > most or way >= float(best.get(next, INF)) - 0.001:
				continue
			var at := from + Vector3(next.x, 0, next.y) * GRID
			if _open(s, i, at) and _open(s, i, at - Vector3(side.x, 0, side.y) * GRID * 0.5):
				best[next] = way
				queue.append(next)
	var out := {}
	for cell: Vector2i in best:
		out[from + Vector3(cell.x, 0, cell.y) * GRID] = best[cell]
	return out

## Basılır, dolu değil ve evin gövdesinin dışında.
static func _open(s: RefCounted, i: int, at: Vector3) -> bool:
	return _solid(s, at) and Vector2(at.x - s.pos[i].x, at.z - s.pos[i].z).length() > s.girth(i) + s.TOUCH + 0.1

static func _solid(s: RefCounted, at: Vector3) -> bool:
	if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
		return false
	if not s.ground.has_method("is_solid"): # Sınamanın düz avlusu.
		return true
	return s.ground.is_solid(at) and not s.ground.grid.gone.has(s.ground.tile_at(at)) # Titreyen ya da sırası gelmiş karoya ışık düşmez.

## Işığın kapladığı yerin tamamı sağlam mı?
static func firm(s: RefCounted, at: Vector3, wide: float) -> bool:
	return _solid(s, at) and range(8).all(func(n: int) -> bool: return _solid(s, at + Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 8.0) * wide * 0.9))
