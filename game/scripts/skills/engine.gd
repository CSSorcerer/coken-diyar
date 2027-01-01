extends RefCounted
## Yetenek motoru (GDD 04): davranış türleri kodda, sayılar `data/skills` içinde. Bütün kahramanlar bunu kullanır.
## Türler: mermi (yelpaze), zincir, nova, yagmur, mayin, kapan, taret, cagir, guclen, atil, isinlan, sicra, kanal, isaret.
## Yaşayan şeyler `live` listesindedir ve engine_live.gd'de ilerler.

const Harm := preload("res://game/scripts/enemies/harm.gd")
const Live := preload("res://game/scripts/skills/engine_live.gd")
const Kinds := preload("res://game/scripts/skills/kinds/kinds.gd") ## alan, yoldas, aura ve ek alanlar.
const PLACED := ["mayin", "kapan", "taret"]
const OVER := 1.3 ## Mermi verideki menzilin bu katını uçar; kâğıt uçtuğunu yazar (span).
const SMOULDER := 3.0 ## SKL_034: ışığın yanığı bu kadar saniyeye yayılır.

var book: RefCounted
var live: Array[Dictionary] = []
var _serial := 0

## Seviyeyle büyüyen sayı: `x` + `x_seviye` * (seviye - 1); `x_tavan` varsa orada durur.
static func num(s: Dictionary, key: String, rank: int, otherwise := 0.0) -> float:
	if not s.has(key):
		return otherwise
	var step := float(s.get(key + "_seviye", 0.0))
	var out := float(s[key]) + step * maxi(rank - 1, 0)
	if s.has(key + "_tavan"):
		out = minf(out, s[key + "_tavan"]) if step > 0.0 else maxf(out, s[key + "_tavan"])
	return out

## Merminin uçtuğu yol.
static func flight(s: Dictionary, rank: int) -> float:
	return num(s, "menzil_ates", rank, num(s, "menzil", rank, 8.0)) * OVER

## `menzil`i nişan değil merminin yolu olan yetenek: mermi atanlar ve geleni geri yollayanlar.
static func flies(s: Dictionary) -> bool:
	return s.get("davranis", "") == "mermi" or s.has("geri") and s.has("hiz")

## Merminin değdiği en uzak yer: yolu ve kendi kalınlığı. Dönen ibre yolun sonuna az kala döner (saatci.gd).
static func span(s: Dictionary, rank: int) -> float:
	return flight(s, rank) + Live.BOLT - (Kinds.Clock.TURN * num(s, "hiz", rank, 14.0) if s.has("geri_doner") else 0.0)

func n(id: String, key: String, otherwise := 0.0) -> float:
	return num(book.skills[id], key, maxi(book.rank(id), 1), otherwise)

func cast(id: String, from: Vector3, facing: Vector3) -> void:
	var s: Dictionary = Kinds.Nine.begin(self, id)
	var spot := _spot(from, facing, n(id, "menzil", 6.0))
	var way := Vector3(spot.x - from.x, 0, spot.z - from.z)
	way = way.normalized() if way.length() > 0.05 else facing
	if s.has("kendine"):
		_empower(id, s["kendine"])
	match s["davranis"]:
		"mermi":
			shoot(id, from + Vector3(0, 0.8, 0), way, int(n(id, "adet", 1.0)))
		"zincir":
			_chain(id, from, spot)
		"nova":
			_nova(id, from, way)
		"yagmur":
			live.append({"tur": "yagmur", "id": id, "pos": spot, "left": n(id, "sure"), "sonraki": 0.25})
		"mayin", "kapan", "taret":
			_place(id, s, spot)
		"cagir":
			for k in int(n(id, "adet", 1.0)):
				live.append({"tur": "cagir", "id": id, "pos": from + Vector3(0, 1.6, 0), "left": n(id, "sure"), "sira": k, "bekle": 0.35 + 0.25 * k, "vel": Vector3.ZERO})
		"guclen":
			_empower(id, s)
		"atil":
			var time := n(id, "mesafe") / n(id, "hiz")
			live.append({"tur": "atil", "id": id, "pos": from, "yon": way, "left": time, "vurulan": [], "iz": 0.0})
			_carry(true)
		"isinlan":
			_detour(id, from, spot, way)
		"sicra":
			_serial += 1
			live.append({"tur": "sicra", "id": id, "pos": from, "bas": from, "left": 9.0, "kalan": int(n(id, "adet")), "sonraki": 0.0, "seri": _serial, "hedef": spot})
			_carry(true)
		"kanal":
			live.append({"tur": "kanal", "id": id, "pos": from, "yon": way, "left": n(id, "sure"), "sonraki": 0.0, "uzun": 0.0})
			_slow_hero(n(id, "agir", 0.5))
		"isaret":
			strike(id, spot, book.reach(id), damage(id))
		_:
			Kinds.cast(self, id, s, from, spot, way)
	if s.has("toprak_harcar"): # Harcanan toprak o parçanındır: sonraki, topraksız kullanım eskisini zayıflatmaz.
		for e in live:
			if e["id"] == id and not e.has("toprak"):
				e["toprak"] = Kinds.Nine.enrich(self, id)
	book.acted.emit("kullan", from, {"id": id, "yer": spot, "yon": way})

## `thing`: vuran kurulu parça ya da yandaş; kurulurken harcanan toprağın katını taşır.
func damage(id: String, thing := {}) -> float:
	return book.damage_of(id) * float(thing.get("toprak", Kinds.Nine.enrich(self, id)))

## Nişan yeri: farenin gösterdiği, yoksa en yakın canavar, o da yoksa öne doğru.
func _spot(from: Vector3, facing: Vector3, reach: float) -> Vector3:
	if book.aim != Vector3.INF:
		var way := Vector3(book.aim.x - from.x, 0, book.aim.z - from.z)
		return from + way.limit_length(reach)
	var near: Array[Vector3] = book.swarm.nearest(from, reach, 1)
	return near[0] if not near.is_empty() else from + facing * reach * 0.6

## Alan darbesi: hasar, durum etkileri ve pasiflerin ekledikleri tek yerden geçer. Vurulan sayısını döndürür.
## `cone`: yönün iki yanındaki açı (radyan); 0 ise tam daire.
func strike(id: String, at: Vector3, radius: float, amount: float, way := Vector3.ZERO, cone := 0.0) -> int:
	var swarm: RefCounted = book.swarm
	var hits := 0
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] > 0.0:
			continue
		var gap := Vector3(swarm.pos[i].x - at.x, 0, swarm.pos[i].z - at.z)
		if gap.length() > radius + swarm.girth(i) or (cone > 0.0 and gap.length() > 0.6 and gap.angle_to(way) > cone):
			continue
		hits += 1
		touch(id, i, amount, at)
	return hits

## Tek canavara vurur.
func touch(id: String, i: int, amount: float, from: Vector3) -> void:
	var s: Dictionary = book.skills[id]
	var swarm: RefCounted = book.swarm
	var type: String = s.get("hasar_turu", "fiziksel")
	var stats: RefCounted = book.stats
	for kind: String in s.get("etki", {}):
		var e: Dictionary = s["etki"][kind]
		var power: float = num(e, "guc", book.rank(id), 1.0) * (book.vigor(id) if e.has("hasarla") else 1.0)
		Harm.afflict(swarm, i, kind, power, num(e, "sure", book.rank(id), 1.0) * (1.0 + stats.total("etki_sure")))
	if amount <= 0.0:
		return
	if type == "isik" and stats.total("isik_yak") > 0.0:
		Harm.afflict(swarm, i, "yanik", 0.0, SMOULDER, amount * stats.total("isik_yak"))
	if s.get("etiket", "") == "koli" and stats.total("sicim") > 0.0:
		Harm.afflict(swarm, i, "kanama", amount * stats.total("sicim") / 4.0, 4.0)
	if s.get("agac", "") == "yol" and stats.total("kis_yolu") > 0.0:
		Harm.afflict(swarm, i, "yavas", minf(stats.total("kis_yolu"), 0.6), 2.5)
	if s.has("savur"):
		var out := Vector3(swarm.pos[i].x - from.x, 0, swarm.pos[i].z - from.z).normalized() * float(s["savur"])
		if swarm.boss_index() != i and not swarm.ground.is_blocked(swarm.pos[i] + out) and (s.has("bosluga_iter") or swarm.ground.is_walkable(swarm.pos[i] + out)):
			swarm.pos[i] += out
	swarm.hit(i, amount * Kinds.Larder.against(self, id, i), type)

func shoot(id: String, from: Vector3, way: Vector3, count: int, amount := -1.0) -> void:
	var fan := n(id, "yay", 0.18)
	for k in count:
		live.append({"tur": "ibre" if book.skills[id].has("geri_doner") else "mermi", "id": id, "pos": from, "vel": way.rotated(Vector3.UP, fan * (k - (count - 1) * 0.5)) * n(id, "hiz", 14.0),
			"left": flight(book.skills[id], maxi(book.rank(id), 1)) / n(id, "hiz", 14.0), "hasar": damage(id) if amount < 0.0 else amount, "delme": int(n(id, "delme")), "vurulan": []})

## Işık bir canavardan ötekine atlar; her sıçrayışta biraz söner.
func _chain(id: String, from: Vector3, spot: Vector3) -> void:
	var swarm: RefCounted = book.swarm
	var points: Array[Vector3] = [from + Vector3(0, 1.4, 0)]
	var done: Array = []
	var at := spot
	var amount := damage(id)
	for jump in int(n(id, "adet")):
		var reach := n(id, "menzil", 8.0) if jump == 0 else n(id, "sicrama_m", 4.0)
		var center := from if jump == 0 else at
		var best := -1
		var gap := INF
		for i: int in swarm.count():
			if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli") or done.any(func(d: Dictionary) -> bool: return is_same(d, swarm.mind[i])):
				continue
			if swarm.pos[i].distance_to(center) <= reach and swarm.pos[i].distance_to(at) < gap:
				best = i
				gap = swarm.pos[i].distance_to(at)
		if best < 0:
			break
		at = swarm.pos[best]
		done.append(swarm.mind[best])
		points.append(at + Vector3(0, 0.8, 0))
		touch(id, best, amount, from)
		amount *= n(id, "azalma", 0.85)
	if points.size() == 1:
		points.append(spot + Vector3(0, 0.8, 0))
	book.acted.emit("zincir", from, {"id": id, "yol": points})

## Çevreye ya da yelpaze biçiminde darbe. `fenerler`: yakındaki yanan her fener gücü artırır ve kısılır.
func _nova(id: String, from: Vector3, way: Vector3) -> void:
	var s: Dictionary = book.skills[id]
	var amount := damage(id)
	var lamps: Array[Dictionary] = []
	if s.has("fenerler") and book.swarm.world:
		lamps = book.swarm.world.lights_within(from, n(id, "yaricap") + 2.0)
		lamps.resize(mini(lamps.size(), int(s["fenerler"]["en_cok"])))
		amount *= 1.0 + float(s["fenerler"]["artis"]) * lamps.size()
	if s.has("sifa"):
		book.vitals.heal(book.vitals.max_hp * n(id, "sifa"))
	strike(id, from, book.reach(id), amount, way, n(id, "koni"))
	Kinds.after_nova(self, id, from)
	book.acted.emit("nova", from, {"id": id, "yari": book.reach(id), "yon": way, "koni": n(id, "koni"), "fenerler": lamps})
	book.landed.emit(from, book.reach(id), "patlama")

func _place(id: String, s: Dictionary, spot: Vector3) -> void:
	if book.room and not book.room.is_solid(spot):
		spot = book.room.nearest_safe(spot)
	var most := int(n(id, "en_cok_kurulu", 1.0)) + int(s.get("kurma", 0)) * int(book.stats.total("cagri_adet"))
	var mine := live.filter(func(e: Dictionary) -> bool: return e["id"] == id and e["tur"] in PLACED)
	if mine.size() >= most: # En eskisi sökülür.
		live.erase(mine[0])
		Live.close(self, mine[0], "sokul")
	var thing := {"tur": s["davranis"], "id": id, "pos": spot, "left": n(id, "sure"), "sonraki": 0.4, "hak": int(n(id, "hak", 1.0)), "yas": 0.0}
	if s["davranis"] == "taret":
		thing["isik"] = {"yer": spot + Vector3(0, 1.1, 0), "acik": true}
		if book.swarm.world:
			book.swarm.world.beacons.append(thing["isik"])
	live.append(thing)
	book.acted.emit("kur", spot, {"id": id, "sey": thing})

## Kahramanı bir süreliğine güçlendirir; yeniden kullanılınca süre tazelenir.
func _empower(id: String, gift: Dictionary) -> void:
	for e in live:
		if e["tur"] == "guclen" and e["id"] == id:
			Live.close(self, e, "")
			live.erase(e)
			break
	var given := {}
	for key: String in gift.get("statlar", {}):
		given[key] = num(gift["statlar"], key, book.rank(id))
		book.stats.brief[key] = float(book.stats.brief.get(key, 0.0)) + given[key]
	var haste := num(gift, "hizlanma", book.rank(id))
	if book.player:
		book.player.haste += haste
	live.append({"tur": "guclen", "id": id, "pos": Vector3.ZERO, "left": num(gift, "sure", book.rank(id)), "statlar": given, "hizlanma": haste, "kalkan": int(num(gift, "kalkan", book.rank(id)))})
	Kinds.veil(self, id, live[-1])
	if gift.has("kalkan") and book.player:
		book.player.guard = _shield

## Göndericiye iade: gelen darbe pakete sarılıp geri yollanır.
func _shield(amount: float, _blow: Dictionary) -> bool:
	for e in live:
		if e["tur"] == "guclen" and e["kalkan"] > 0:
			e["kalkan"] -= 1
			var at: Vector3 = book.player.position
			var near: Array[Vector3] = book.swarm.nearest(at, 9.0, 1)
			var way := near[0] - at if not near.is_empty() else Vector3.FORWARD
			shoot(e["id"], at + Vector3(0, 0.9, 0), Vector3(way.x, 0, way.z).normalized(), int(n(e["id"], "adet", 1.0)), damage(e["id"]) + amount * n(e["id"], "geri", 1.0))
			book.acted.emit("iade", at, {"id": e["id"], "kalan": e["kalkan"]})
			return true
	return false

## Sapma: kahraman nişan yerine geçer, eski yerinde bir levha kalır; levhaya bakanlar bir an şaşırır.
func _detour(id: String, from: Vector3, spot: Vector3, way: Vector3) -> void:
	var to := spot
	if book.room and (not book.room.is_solid(spot) or book.room.is_blocked(spot)):
		to = book.room.nearest_safe(spot)
	strike(id, from, book.reach(id), damage(id))
	if book.player:
		book.player.position = to
		book.player.last_solid = to
		book.player.fx.erase("bagli")
		book.vitals.invulnerable = maxf(book.vitals.invulnerable, 0.35)
	book.acted.emit("isinlan", from, {"id": id, "yer": to, "yon": way})

func _carry(on: bool) -> void:
	if book.player:
		book.player.carried = on

func _slow_hero(amount: float) -> void:
	if book.player:
		book.player.haste -= amount

func tick(delta: float, hero: Vector3) -> void:
	Live.tick(self, delta, hero)

## Bölge değişince kurulan, uçan ve güçlendiren her şey biter; süresiz yandaşlar kalır.
func clear() -> void:
	var kept := live.filter(Kinds.stays)
	for e in live:
		if not Kinds.stays(e):
			Live.close(self, e, "")
	live.assign(kept)
	Kinds.Clock.Past.forget(self)
