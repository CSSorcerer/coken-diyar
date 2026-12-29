extends RefCounted
## Kâbus ve Cehennem'in yedi özelliği (GDD 19): buzlu, zehirli, yansitan, kalkanli, golgeli, zamansiz, ikiz. `s`: sürü, `i`: sıra.
## Sayılar `denge.json: ozellik`. Görüntüsü fx/trait_fx.gd, adlar UI_TRAIT_*. Hepsi önceden belli olur: halka çizilir, ayna önce ışıldar, ip görünür.

const KEY := -19 ## Küf izinin hafızadaki yeri.
const HELD := ["yavas", "solgun", "donma", "sersem", "korku", "bagli"] ## Tarihsiz'e yarı süre işleyenler.

static func _n(s: RefCounted, key: String) -> float:
	return float(s.Traits.rules()[key])

## Her karede canavar başına (yalnız özelliği olanlar).
static func act(s: RefCounted, i: int, delta: float) -> void:
	var m: Dictionary = s.mind[i]
	for gift: String in s.traits[i]:
		match gift:
			"zehirli":
				_trail(s, i, m)
			"yansitan":
				_mirror(s, i, m, delta)
			"ikiz":
				if not m.has("cift") and not m.has("gizli"):
					_double(s, i, m)

## Yerdeki küf izleri; sürüyle birlikte silinsin diye öbek hafızasında (KEY) durur, -9 kahramanın yeridir.
static func mould(s: RefCounted) -> Dictionary:
	if not s.packs.has(KEY):
		s.packs[KEY] = {"iz": [], "soluk": 0.0, "sag": 0, "uyuyan": 0}
	return s.packs[KEY]

## Kare başında bir kez: yerdeki küf, ortak can.
static func tick(s: RefCounted, delta: float, hero: Vector3) -> void:
	var ground := mould(s)
	var spots: Array = ground["iz"]
	for n in range(spots.size() - 1, -1, -1):
		var spot: Dictionary = spots[n]
		spot["left"] -= delta
		if spot["left"] <= 0.0:
			spots.remove_at(n)
	ground["soluk"] -= delta
	if ground["soluk"] <= 0.0:
		for spot: Dictionary in spots: # Üst üste basılan izler tek soluktur.
			if Vector2(spot["pos"].x - hero.x, spot["pos"].z - hero.z).length() <= _n(s, "kuf_yaricap") and spot["tam"] - spot["left"] > 0.35:
				ground["soluk"] = 0.5
				s.breath.append({"zehir": [_n(s, "kuf_guc"), _n(s, "kuf_sure")]})
				s.did.emit("kuf_basildi", spot["pos"], {})
				break
	_share_life(s)

# --- Buz tutmuş ---

## Vuruşun ve merminin taşıdığı ek etki: buzlu yavaşlatır.
static func bite(s: RefCounted, i: int, how: Dictionary) -> Dictionary:
	if not s.traits[i].has("buzlu"):
		return how
	var more: Dictionary = (how.get("etki", {}) as Dictionary).duplicate()
	more["yavas"] = [_n(s, "buz_yavas"), _n(s, "buz_yavas_sn")]
	return how.merged({"etki": more}, true)

## Ölünce: yerinde kırağı halkası kapanır, süresi dolunca donduran darbe iner. Halkanın dışına yürümek yeter.
static func _frost(s: RefCounted, i: int) -> void:
	var at: Vector3 = s.pos[i]
	var time := _n(s, "buz_halka_sn")
	var wide := _n(s, "buz_halka_m")
	s.Moves.warn(s, s.Moves.AREA, at, Vector2.ONE * wide * 2.0, 0.0, time)
	s.omens.append({"ad": "buz_halka", "pos": Vector3(at.x, 0, at.z), "yari": wide, "left": time, "hasar": s.damage_of(i) * _n(s, "buz_halka_pay"), "nasil": {"tur": "buz", "etki": {"donma": [1.0, _n(s, "buz_donma_sn")]}}, "id": s.kind[i]})
	s.did.emit("buz_kurulur", at, {"yari": wide, "sure": time})

# --- Küflenmiş ---

static func _trail(s: RefCounted, i: int, m: Dictionary) -> void:
	if m.has("gizli") or m.has("heykel") or s.falling[i] > 0.0:
		return
	var last: Vector3 = m.get("kuf_yer", Vector3.INF)
	if last != Vector3.INF and last.distance_to(s.pos[i]) < _n(s, "kuf_adim"):
		return
	m["kuf_yer"] = s.pos[i]
	var spots: Array = mould(s)["iz"]
	if spots.size() >= int(_n(s, "kuf_en_cok")):
		spots.pop_front()
	spots.append({"pos": Vector3(s.pos[i].x, 0, s.pos[i].z), "left": _n(s, "kuf_iz_sn"), "tam": _n(s, "kuf_iz_sn"), "tohum": s.rng.randf()})
	s.did.emit("kuf_birakir", s.pos[i], {})

# --- Göndericiye iade ---

## Dört saniyede bir, bir saniye ayna. Önce ışıldar: o an atışı kesen kurtulur.
static func _mirror(s: RefCounted, i: int, m: Dictionary, delta: float) -> void:
	m["ayna_sn"] = float(m.get("ayna_sn", _n(s, "ayna_ara_sn"))) - delta
	if m["ayna_sn"] <= _n(s, "ayna_uyari_sn") and not m.has("ayna_uyari") and not m.has("ayna"):
		m["ayna_uyari"] = true
		s.did.emit("ayna_hazir", s.pos[i], {"id": s.kind[i], "sure": m["ayna_sn"]})
	if m["ayna_sn"] > 0.0:
		return
	if m.has("ayna"):
		m.erase("ayna")
		m["ayna_sn"] = _n(s, "ayna_ara_sn") - _n(s, "ayna_sn")
	else:
		m.erase("ayna_uyari")
		m["ayna"] = true
		m["ayna_sn"] = _n(s, "ayna_sn")
		s.did.emit("ayna_acik", s.pos[i], {"id": s.kind[i], "sure": m["ayna_sn"]})

## Kahramanın mermisi değdi: ayna açıksa geri döner. Hasarı canavarın kendi darbesinden, kahramanınkinden değil: kimse kendi gücüyle ölmez.
static func returns(s: RefCounted, i: int, way: Vector3) -> bool:
	if not s.mind[i].has("ayna"):
		return false
	var back := Vector3(-way.x, 0, -way.z).normalized()
	s.shots.append({"pos": s.pos[i] + Vector3(0, 0.8, 0) + back * 0.6, "dir": back, "speed": _n(s, "ayna_hiz"), "damage": s.damage_of(i) * _n(s, "ayna_pay"), "left": 1.6, "nasil": {"tur": "isik"}, "cizim": "iade"})
	s.did.emit("ayna_dondurur", s.pos[i], {"yon": back})
	return true

# --- Taahhütlü ---

## İpin ucundakiler: öbeğin sağ kalan sıradanları.
static func kin(s: RefCounted, i: int) -> Array[int]:
	var out: Array[int] = []
	if s.pack[i] >= 0:
		for j: int in s.count():
			if j != i and s.pack[j] == s.pack[i] and s.champion[j] == 0 and s.falling[j] <= 0.0 and not s.mind[j].has("sil"):
				out.append(j)
	return out

## Alınan hasarın çarpanı.
static func guard(s: RefCounted, i: int) -> float:
	return 1.0 - _n(s, "taahhut_pay") if s.traits[i].has("kalkanli") and not kin(s, i).is_empty() else 1.0

# --- Tarihsiz ---

static func hold(s: RefCounted, i: int, kind: String, time: float) -> float:
	if not s.traits[i].has("zamansiz") or not kind in HELD:
		return time
	s.did.emit("silkinir", s.pos[i], {"id": s.kind[i]})
	return time * _n(s, "tarihsiz_pay")

# --- İki nüsha ---

## Uyanınca ikiye ayrılır: aynı ad, aynı özellik, tek can.
static func _double(s: RefCounted, i: int, m: Dictionary) -> void:
	var both := {"can": s.hp[i], "tam": m["tam"]}
	m["cift"] = both
	for turn in 6:
		var at: Vector3 = s.pos[i] + Vector3(1.3, 0, 0).rotated(Vector3.UP, TAU * turn / 6.0 + 0.4)
		if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
			continue
		if not s.spawn(s.kind[i], at, 0.0, s.pack[i], s.champion[i]):
			return
		var j: int = s.count() - 1
		s.awake[j] = 1
		s.traits[j] = s.traits[i].duplicate()
		s.title[j] = s.title[i]
		s.hp[j] = s.hp[i]
		s.mind[j].merge({"tam": m["tam"], "cift": both, "nusha": true, "boy": m.get("boy", 1.0)}, true)
		s.did.emit("ikiz_ayrilir", s.pos[i], {"yer": at, "id": s.kind[i]})
		return

static func twin_of(s: RefCounted, i: int) -> int:
	if s.mind[i].has("cift"):
		for j: int in s.count():
			if j != i and is_same(s.mind[j].get("cift"), s.mind[i]["cift"]):
				return j
	return -1

## Birine gelen darbe ikisinin canıdır: her karede farklar ortak cana işlenir.
static func _share_life(s: RefCounted) -> void:
	for i: int in s.count():
		var m: Dictionary = s.mind[i]
		if m.has("nusha") or not m.has("cift") or s.falling[i] > 0.0:
			continue
		var j := twin_of(s, i)
		if j < 0 or s.falling[j] > 0.0:
			continue
		var both: Dictionary = m["cift"]
		var left: float = minf(both["can"] + (s.hp[i] - both["can"]) + (s.hp[j] - both["can"]), both["tam"])
		both["can"] = left
		s.hp[i] = left
		s.hp[j] = left
		if left <= 0.0:
			s._remove(i, false)
			return

# --- Ölüm ---

## Ölmeden hemen önce (traits.gd: dying). Doğru dönerse ölenin mirası yoktur: ikizinin ölümüyle giden nüsha.
static func dying(s: RefCounted, i: int, fell: bool) -> bool:
	if s.mind[i].has("gitti"):
		return true
	var j := twin_of(s, i)
	if j >= 0:
		s.mind[j].merge({"gitti": true, "sil": true, "ganimetsiz": true}, true)
		s.did.emit("ikiz_olur", s.pos[i], {"yer": s.pos[j]})
	if s.traits[i].has("buzlu") and not fell:
		_frost(s, i)
	return false

# --- Karartılmış ---

## Adı ve can çubuğu siyah şeritle örtülür (danger_view.gd, desktop_layout.gd).
static func hidden(s: RefCounted, i: int) -> bool:
	return s.traits[i].has("golgeli")
