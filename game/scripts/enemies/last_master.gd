extends RefCounted
## Son Posta Müdürü'nün (BOS_004, GDD 17) hamleden bağımsız kuralları: kadranda dolaşan iki kol, durdurduğu zaman, dört saniyelik hafızası,
## mektup gibi katlanıp yer değiştirmesi ve sonunda ölmeyip diz çökmesi. Kolların hafızası `s.packs[KEY]`te durur: bölge silinince gider.
## Çizen: last_master_view.gd. Teslim: core/last_post.gd. `s`: sürü, `i`: boss'un sırası.

const KEY := -11
const REST := {"akrep": -0.0087, "yelkovan": -0.1047} ## On ikiye bir var (map/dial.gd START).
const HUB := 1.7 ## Göbeğe kol çarpmaz: saatin tek dingin yeri ortasıdır.
const WIDE := 0.75 ## Kolun ve kahramanın yarı eni.
const TRACE := 0.1 ## Hafıza bu aralıkla yazılır (sn).

static func book(s: RefCounted) -> Dictionary:
	if not s.packs.has(KEY):
		s.packs[KEY] = {"sag": 0, "uyuyan": 0, "kol": [], "gecmis": [], "ara": 0.0, "dur": 0.0, "guvenli": {}}
	return s.packs[KEY]

## Kadranda o açının yönü: 0 on iki, saat yönünde artar.
static func way(angle: float) -> Vector3:
	return Vector3(sin(angle), 0, -cos(angle))

static func angle_of(at: Vector3) -> float:
	return atan2(at.x, -at.z)

# --- Her kare (boss_moves.gd tick_signs) ---

static func tick(s: RefCounted, delta: float) -> void:
	for i: int in s.count(): # Diz çökmüşün üstünde etki kalmaz; sayacı sersemlikten etkilenmez.
		if s.mind[i].has("diz"):
			s.fx[i].clear()
			s.hp[i] = 1.0
			s.mind[i]["diz"] += delta
			if s.mind[i]["klip"] == "kneel" and s.mind[i]["diz"] >= 2.4:
				s.Moves.play(s.mind[i], "wait", INF)
	if not s.packs.has(KEY):
		return
	var b := book(s)
	if b["dur"] > 0.0:
		b["dur"] -= delta
		_hold(s, delta, b["dur"] <= 0.0)
	if not (b["guvenli"] as Dictionary).is_empty():
		b["guvenli"]["left"] -= delta
		if b["guvenli"]["left"] <= 0.0 or not s.omens.any(func(o: Dictionary) -> bool: return o["ad"] == "asili_iner"): # Hepsi indi ya da hamle kesildi.
			b["guvenli"] = {}
	for n in range(b["kol"].size() - 1, -1, -1):
		var hand: Dictionary = b["kol"][n]
		if b["dur"] > 0.0: # Duran zamanda kendi kolu da durur.
			continue
		if hand["bek"] > 0.0:
			hand["bek"] -= delta
			if hand["bek"] <= 0.0:
				s.did.emit("ibre_kopar", way(hand["aci"]) * float(hand["boy"]) * 0.6, {"id": "BOS_004", "kol": hand["ad"]})
			continue
		hand["yol"] += float(hand["hiz"]) * delta
		hand["aci"] = float(REST[hand["ad"]]) + float(hand["yol"])
		hand["ara"] = maxf(float(hand["ara"]) - delta, 0.0)
		if hand["yol"] >= TAU: # Tam tur: yine on ikiye bir var.
			hand["bitti"] = true
			b["kol"].remove_at(n)
			s.did.emit("ibre_oturur", way(REST[hand["ad"]]) * float(hand["boy"]) * 0.8, {"id": "BOS_004", "kol": hand["ad"]})
			continue
		_reap(s, hand)

## Kol o noktaya değiyor mu?
static func touches(hand: Dictionary, at: Vector3, extra := 0.0) -> bool:
	var out := way(hand["aci"])
	var along := at.x * out.x + at.z * out.z
	return along > HUB and along < float(hand["boy"]) + 0.3 and absf(at.x * out.z - at.z * out.x) < WIDE + extra

static func _reap(s: RefCounted, hand: Dictionary) -> void:
	var push := way(float(hand["aci"]) + PI * 0.5)
	if s.packs.has(-9) and hand["ara"] <= 0.0 and touches(hand, s.packs[-9]["yer"]):
		hand["ara"] = 1.0
		s.tug = push * float(hand["savurma"]) # Atılan üstünden geçer (harm.gd).
		s.Act3.strike(s, s.packs[-9]["yer"], hand["hasar"], {"tur": "fiziksel"}, "ibre_vurur")
	for j in range(s.count() - 1, -1, -1): # Kendi memurlarını da süpürür.
		if s.defs[s.kind[j]].has("evre_esikleri") or s.falling[j] > 0.0 or s.mind[j].get("kol", "") == hand["ad"] or not touches(hand, s.pos[j]):
			continue
		s.mind[j]["kol"] = hand["ad"]
		s.hit(j, float(hand["hasar"]) * 0.6)

## Zaman durmuşken havadaki mermi asılı kalır, ömrü işlemez.
static func _hold(s: RefCounted, delta: float, over: bool) -> void:
	for shot: Dictionary in s.shots:
		if not shot.has("hizi"):
			shot["hizi"] = shot["speed"]
			shot["speed"] = 0.0
		shot["left"] += delta
		if over:
			shot["speed"] = shot["hizi"]
			shot.erase("hizi")
	if over:
		s.did.emit("zaman_akar", Vector3.ZERO, {"id": "BOS_004"})

# --- Boss'un karesi (boss_moves.gd act) ---

## Diz çöktüyse bütün aklını bırakır: true.
static func holds(s: RefCounted, i: int, delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	if s.kind[i] != "BOS_004":
		return false
	if m.has("diz"):
		return true
	var b := book(s)
	b["ara"] -= delta
	if b["ara"] <= 0.0:
		b["ara"] += TRACE
		b["gecmis"].append([s.hp[i], s.pos[i]])
		if b["gecmis"].size() > 80:
			b["gecmis"].pop_front()
	_fold(s, i)
	return false

## Işınlanırken mektup gibi katlanır, varacağı gölgede açılır (moves/isinlan_vur.gd).
static func _fold(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	var now: Dictionary = m.get("hamle", {})
	if not now.has("varis"):
		if m.has("boy"):
			m.erase("boy")
		return
	var t := float(now["gecen"]) / float(now["veri"]["uyari"])
	m["boy"] = clampf(absf(t - 0.4) / 0.22, 0.04, 1.0)
	if t >= 0.4 and not now.has("vardi"):
		now["vardi"] = true
		s.did.emit("katlanir", s.pos[i], {"id": s.kind[i], "yer": now["varis"]})
		s.pos[i] = now["varis"]
		m["yon"] = s.Moves.flat_way(s.pos[i], s.packs[-9]["yer"] if s.packs.has(-9) else Vector3.ZERO)

# --- Bitiş ---

## Canı bitince ölmez, diz çöker (GDD 17 `son: teslim`): true ise sürüden silinmez. Teslimden sonra core/last_post.gd bırakır.
static func keeps(s: RefCounted, i: int) -> bool:
	if s.kind[i] != "BOS_004" or not s.defs["BOS_004"].has("son") or s.mind[i].has("teslim"):
		return false
	if s.mind[i].has("diz"):
		return true
	s.Moves.cancel(s, i)
	var m: Dictionary = s.mind[i]
	for key: String in ["boy", "gecis", "yon"]:
		m.erase(key)
	m.merge({"diz": 0.0, "gizli": true, "dokunulmaz": true}, true)
	s.fx[i].clear()
	s.hp[i] = 1.0
	if not s.ground.is_walkable(s.pos[i]):
		s.pos[i] = s.ground.nearest_safe(s.pos[i])
	s.Moves.play(m, "kneel", INF)
	var letters: Array = s.shots.map(func(shot: Dictionary) -> Vector3: return shot["pos"])
	for list: Array in [s.shots, s.signs, s.omens]: # Bütün mermiler zarf olup yere iner.
		list.clear()
	s.packs.erase(KEY)
	for j: int in s.count():
		if j != i:
			s.mind[j]["sil"] = true
	s.did.emit("diz_coker", s.pos[i], {"id": s.kind[i], "zarflar": letters})
	return true
