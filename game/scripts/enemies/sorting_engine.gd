extends RefCounted
## Ayıklama Makinesi'nin (BOS_005, GDD 17 "Ek bosslar") hamleden bağımsız kuralları: salonun yedi şeridi, altın şeridin deseni, yürüyen bantlar,
## bant durunca sıkışması. Hafızası `s.packs[KEY]`te durur: bölge silinince gider. `s`: sürü, `i`: boss'un sırası.
## Zemin: map/mechanics/sorting_floor.gd. Görüntü: sorting_engine_view.gd. Hamleler: moves/tasnif.gd, moves/bant_akit.gd.

const KEY := -13
const ID := "BOS_005"
const LANES := 7
const WIDE := 4.0 ## Şeridin eni (m); iki karo.
const BACK := -10.0 ## Şeritlerin başı: göz duvarının dibi.
const FRONT := 12.0

## `dar`: her yandan çöken şerit · `bant`: {"bek", "sol", "yon", "hiz"} · `altin`: şu an güvenli şeritler · `ez`: bu karede baskı inen şeritler.
static func book(s: RefCounted) -> Dictionary:
	if not s.packs.has(KEY):
		s.packs[KEY] = {"sag": 0, "uyuyan": 0, "dar": 0, "bant": {}, "altin": [], "ez": [], "ters": 1.0}
	return s.packs[KEY]

# --- Şeritler ---

static func lane_of(x: float) -> int:
	return clampi(floori(x / WIDE + LANES * 0.5), 0, LANES - 1)

static func middle(lane: int) -> float:
	return (lane - LANES / 2) * WIDE

## Ayakta duran şeritler.
static func lanes(s: RefCounted) -> Array:
	var gone: int = book(s)["dar"]
	return range(gone, LANES - gone)

## Bütün geçerli desenler (1: altın). Her şeridin yanında öbür renkten bir komşu vardır: nerede durulursa durulsun güvenli yer en çok
## bir şerit eni (4 m) uzaktadır, tersi okununca da. Uçtaki şeridin tek komşusu olduğu için uçlar tek başına renktir.
static func patterns(count: int) -> Array:
	var out: Array = []
	for bits in 1 << count:
		var row := range(count).map(func(n: int) -> int: return bits >> n & 1)
		if range(count).all(func(n: int) -> bool: return (n > 0 and row[n - 1] != row[n]) or (n < count - 1 and row[n + 1] != row[n])):
			out.append(row)
	return out

## Yeni desen: altın şeritlerin listesi. `last` verilirse aynısı gelmez.
static func deal(s: RefCounted, last := []) -> Array:
	var open := lanes(s)
	var all := patterns(open.size()).map(func(row: Array) -> Array: return open.filter(func(n: int) -> bool: return row[n - open[0]] == 1))
	var fresh := all.filter(func(gold: Array) -> bool: return gold != last)
	return fresh[s.rng.randi_range(0, fresh.size() - 1)]

# --- Bant ---

## O yerdeki bandın hızı; bant durağansa sıfır. Komşu şerit ters yöne akar. Makine yutarken bütün bantlar durur: iki çekiş üst üste binmez.
static func flow(s: RefCounted, at: Vector3) -> Vector3:
	if not s.packs.has(KEY):
		return Vector3.ZERO
	var belt: Dictionary = book(s)["bant"]
	if belt.is_empty() or belt["bek"] > 0.0 or belt.has("tutuk") or at.z < BACK or at.z > FRONT:
		return Vector3.ZERO
	var lane := lane_of(at.x)
	return Vector3(0, 0, float(belt["yon"]) * float(belt["hiz"]) * (1.0 if lane % 2 else -1.0)) if lanes(s).has(lane) else Vector3.ZERO

## Her kare, boss olsun olmasın (boss_moves.gd tick_signs).
static func tick(s: RefCounted, delta: float) -> void:
	var i: int = s.kind.find(ID)
	if i < 0 and not s.packs.has(KEY):
		return
	var b := book(s)
	if i < 0: # Makine sustu: bant da durur.
		b.merge({"bant": {}, "altin": [], "ez": []}, true)
		return
	_crush(s, b)
	var m: Dictionary = s.mind[i]
	_wake(s, i, delta)
	if m.has("gecis"): # Evre değişirken bant boşta kalır; sıkışma sayılmaz.
		b.merge({"bant": {}, "altin": []}, true)
	if not m.has("hamle") or m["hamle"]["veri"]["tur"] != "tasnif":
		b["altin"] = []
	_run_belt(s, b, i, delta)
	if m.has("sikis"):
		m["sikis"] -= delta
		if m["sikis"] <= 0.0:
			for key: String in ["sikis", "klip", "klip_sn"]:
				m.erase(key)
			m["dinlen"] = 0.6
			s.did.emit("sikisma_biter", s.pos[i], {"id": ID})

## Uyanış: iki buçuk saniye kurulur; bu sırada ne vurur ne hasar alır.
static func _wake(s: RefCounted, i: int, delta: float) -> void:
	var m: Dictionary = s.mind[i]
	if s.awake[i] == 0 or m.get("uyanis", 1.0) <= 0.0:
		return
	if not m.has("uyanis"):
		m["uyanis"] = float(s.defs[ID]["uyanis_sn"])
		m["dokunulmaz"] = true
		s.Moves.play(m, "stage", INF)
	m["uyanis"] -= delta
	if m["uyanis"] <= 0.0:
		for key: String in ["dokunulmaz", "klip", "klip_sn"]:
			m.erase(key)

static func _run_belt(s: RefCounted, b: Dictionary, i: int, delta: float) -> void:
	var belt: Dictionary = b["bant"]
	if belt.is_empty():
		return
	if belt["bek"] > 0.0:
		belt["bek"] -= delta
		if belt["bek"] <= 0.0:
			s.did.emit("bant_uyanir", s.pos[i], {"id": ID, "sure": belt["sol"]})
		return
	if s.mind[i].has("hamle") and s.mind[i]["hamle"]["veri"]["tur"] in ["cekme", "halka"]:
		belt["tutuk"] = true
		return
	belt.erase("tutuk")
	belt["sol"] -= delta
	if belt["sol"] <= 0.0:
		b["bant"] = {}
		s.did.emit("bant_durur", s.pos[i], {"id": ID})
		_jam(s, i)

## Dişliler boşa döner, sonra tutar: kapağı açık kalır. Süren hamlesi yarıda kesilir.
static func _jam(s: RefCounted, i: int) -> void:
	s.Moves.cancel(s, i)
	s.mind[i].erase("ardindan")
	s.mind[i]["sikis"] = float(s.defs[ID]["sikisma"]["sn"])
	s.Moves.play(s.mind[i], "jam", INF)
	s.did.emit("sikisti", s.pos[i], {"id": ID, "sure": s.mind[i]["sikis"]})

## Baskı kendi memurlarını da ezer.
static func _crush(s: RefCounted, b: Dictionary) -> void:
	if (b["ez"] as Array).is_empty():
		return
	for j in range(s.count() - 1, -1, -1):
		if j < s.count() and s.kind[j] != ID and s.falling[j] <= 0.0 and b["ez"].has(lane_of(s.pos[j].x)):
			s.hit(j, float(s.mind[j]["tam"]) * 3.0)
	b["ez"] = []

# --- Boss'un karesi (boss_moves.gd act) ---

## Sıkışmışken aklını kullanmaz. Yutmanın ardından halka gelir (hamlenin `ardindan` alanı).
static func holds(s: RefCounted, i: int, _delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	if m.has("sikis") or m.get("uyanis", 0.0) > 0.0:
		return true
	if m.has("hamle"):
		if m["hamle"]["veri"].has("ardindan"):
			m["ardindan"] = m["hamle"]["veri"]["ardindan"]
	elif m.has("ardindan"):
		var next: Dictionary = m["ardindan"]
		m.erase("ardindan")
		if not m.has("gecis"):
			s.Moves.begin(s, i, next, s.packs[-9]["yer"] if s.packs.has(-9) else Vector3.ZERO)
	return false

## Aldığı hasarın çarpanı: sıkışınca kapağı açıktır.
static func open(s: RefCounted, i: int) -> float:
	return float(s.defs[ID]["sikisma"]["hasar"]) if s.mind[i].has("sikis") else 1.0
