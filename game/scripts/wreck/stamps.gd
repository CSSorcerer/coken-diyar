extends RefCounted
## Yıkılan sütunun altından çıkan pul (GDD 16, satır 45): adresler duvarlara işlenmişti. Adres yüzü üstte yatar; vurunca döner, sahibinin yüzü üstte kalır.
## Toplanınca tek altın eder. Bölge başına birkaç tanedir (denge.json `yikim.pul`). Görüntüsü ve kesesi fx/found.gd'dedir.

signal bared(at: Vector3)
signal turned(at: Vector3)
signal taken(at: Vector3)

const SPIN := 0.7 ## Bir dönüşün süresi (sn).
const REACH := 0.95
const REST := 0.9 ## Çıktıktan bu kadar sonra toplanır.

var w: Node3D ## ruin.gd
var odds := 0.0
var left := 0
var list: Array[Dictionary] = [] ## {"at", "yas", "yuz", "don" (0..1, -1 duruyor)}
var rng := RandomNumberGenerator.new() ## Yıkımın zarını oynatmaz.

func clear(seed_value: int) -> void:
	list.clear()
	rng.seed = seed_value + 451
	odds = float(w.cfg["pul"]["sans"])
	left = int(w.cfg["pul"]["en_cok"])

## Sütunun dibinde, gövdenin düştüğü yanın dışında, süse sıkışmadan durulabilen yer; yoksa INF ve pul çıkmaz.
func spot(at: Vector3, way: Vector3) -> Vector3:
	for far: float in [1.45, 1.8]:
		for turn: float in [1.6, -1.6, 2.3, -2.3, PI, 0.9, -0.9]:
			var here := at + way.rotated(Vector3.UP, turn) * far
			if w.inside(here) and w.room.is_walkable(here) and w.room.solids.hit(here).is_empty():
				return here
	return Vector3.INF

func bare(at: Vector3) -> void:
	if at == Vector3.INF or left <= 0 or rng.randf() >= odds:
		return
	left -= 1
	list.append({"at": Vector3(at.x, 0.0, at.z), "yas": 0.0, "yuz": false, "don": -1.0})
	bared.emit(at)

## Darbe geldi: dönmeyen pul havalanıp döner.
func poke(at: Vector3, radius: float) -> void:
	for stamp in list:
		if stamp["don"] < 0.0 and stamp["yas"] > 0.3 and Vector2(stamp["at"].x - at.x, stamp["at"].z - at.z).length() < radius + 0.3:
			stamp["don"] = 0.0
			turned.emit(stamp["at"])

func tick(delta: float) -> void:
	for n in range(list.size() - 1, -1, -1):
		var stamp := list[n]
		stamp["yas"] += delta
		if stamp["don"] >= 0.0:
			stamp["don"] += delta / SPIN
			if stamp["don"] >= 1.0:
				stamp["don"] = -1.0
				stamp["yuz"] = true
		if not w.standing(stamp["at"]): # Karosuyla birlikte düştü.
			list.remove_at(n)
		elif stamp["yas"] > REST and stamp["don"] < 0.0 and Vector2(stamp["at"].x - w.player.position.x, stamp["at"].z - w.player.position.z).length() < REACH:
			list.remove_at(n)
			taken.emit(stamp["at"])
