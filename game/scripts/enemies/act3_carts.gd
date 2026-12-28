extends RefCounted
## Ustabaşı'nın vagonları (GDD 17): hamleden bağımsız yürür, çünkü boss hücum ederken de geçer. Kahramana, küçüklere ve boss'a da çarpar;
## omuz hücumundaki boss vagona çarparsa sersemler. Liste `s.packs[KEY]`te durur: bölge silinince gider.

const KEY := -8
const BODY := 1.35 ## Vagonun yarı boyu.
const WIDE := 1.05

static func list(s: RefCounted) -> Array:
	return s.packs[KEY]["vagon"] if s.packs.has(KEY) else []

static func add(s: RefCounted, i: int, move: Dictionary, line: Dictionary, wait: float) -> void:
	if not s.packs.has(KEY):
		s.packs[KEY] = {"vagon": [], "sag": 0, "uyuyan": 0}
	s.packs[KEY]["vagon"].append({"a": line["a"], "yon": line["yon"], "uzun": line["uzun"], "yol": 0.0, "bek": wait, "vurulan": [], "veri": move,
		"hasar": s.damage_of(i) * float(move["hasar"]), "kim": s.kind[i]})

static func at(cart: Dictionary) -> Vector3:
	return (cart["a"] as Vector3) + (cart["yon"] as Vector3) * float(cart["yol"])

static func stop(s: RefCounted) -> void:
	for cart: Dictionary in list(s):
		cart["bitti"] = true
	list(s).clear()

## Her karede bir kez (boss_moves.gd tick_signs).
static func tick(s: RefCounted, delta: float) -> void:
	if not s.packs.has(KEY):
		return
	var carts: Array = list(s)
	for n in range(carts.size() - 1, -1, -1):
		if n >= carts.size(): # Çarptığı boss öldü: hepsi gitti.
			continue
		var cart: Dictionary = carts[n]
		if cart["bek"] > 0.0:
			cart["bek"] -= delta
			if cart["bek"] <= 0.0:
				s.did.emit("vagon_cikar", cart["a"], {"id": cart["kim"], "vagon": cart})
			continue
		cart["yol"] += float(cart["veri"]["hiz"]) * delta * (s.land.drag(at(cart)) if s.land else 1.0)
		if cart["yol"] >= cart["uzun"]:
			cart["bitti"] = true
			carts.remove_at(n)
			s.did.emit("vagon_durur", at(cart), {"id": cart["kim"]})
			continue
		_ram(s, cart)

static func _touches(cart: Dictionary, pos: Vector3, extra := 0.0) -> bool:
	var off := pos - at(cart)
	var way: Vector3 = cart["yon"]
	return absf(off.dot(way)) < BODY + 0.3 + extra and absf(off.dot(Vector3(-way.z, 0, way.x))) < WIDE + extra

static func _ram(s: RefCounted, cart: Dictionary) -> void:
	var way: Vector3 = cart["yon"]
	var cross := Vector3(-way.z, 0, way.x)
	if s.packs.has(-9):
		var hero: Vector3 = s.packs[-9]["yer"]
		if _touches(cart, hero):
			var side := signf((hero - at(cart)).dot(cross))
			s.tug = (way * 0.6 + cross * (side if side != 0.0 else 1.0)) * float(cart["veri"]["savurma"])
			if not cart.has("vurdu"): # Kahramana bir kez vurur; atılan savrulmaz (harm.gd).
				cart["vurdu"] = true
				s.Act3.strike(s, hero, cart["hasar"], {"tur": "fiziksel"}, "vagon_carpar")
	for i in range(s.count() - 1, -1, -1):
		var m: Dictionary = s.mind[i]
		if s.falling[i] > 0.0 or m.has("gizli") or not _touches(cart, s.pos[i], s.girth(i)) or cart["vurulan"].any(func(x: Dictionary) -> bool: return is_same(x, m)):
			continue
		cart["vurulan"].append(m)
		s.did.emit("vagon_carpar", s.pos[i], {"id": cart["kim"]})
		if s.Harm.boss(s, i) == "boss":
			if m.has("hamle") and m["hamle"]["veri"]["tur"] == "hamle" and m["hamle"]["vurdu"]:
				daze(s, i, float(m["hamle"]["veri"]["duvarda_sersem"]))
			s.wound(i, float(m["tam"]) * float(cart["veri"]["boss_can"]))
			continue
		var out: Vector3 = s.pos[i] + way * 0.7 + cross * (1.3 if (s.pos[i] - at(cart)).dot(cross) >= 0.0 else -1.3)
		if s.ground.is_walkable(out) and not s.ground.is_blocked(out):
			s.pos[i] = out
		s.hit(i, cart["hasar"])

## Boss'un kendi kabahatiyle sersemlemesi: bağışıklığına ve direncine bakmaz.
static func daze(s: RefCounted, i: int, time: float) -> void:
	s.Moves.cancel(s, i)
	s.fx[i]["sersem"] = {"left": time, "guc": 1.0, "yigin": 1}
	s.did.emit("sersemledi", s.pos[i], {"id": s.kind[i], "sure": time})
