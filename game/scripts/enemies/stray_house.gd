extends RefCounted
## Adressiz Ev'nin (BOS_006, GDD 17 "Ek bosslar") hamleden bağımsız kuralları: uyanışı, açık kapısı, daveti ve sersemlemesi. Hafızası
## `s.packs[KEY]`te durur: bölge silinince gider. Çizen: stray_house_view.gd. `s`: sürü, `i`: boss'un sırası.

const KEY := -15
const ID := "BOS_006"

static func book(s: RefCounted) -> Dictionary:
	if not s.packs.has(KEY):
		s.packs[KEY] = {"sag": 0, "uyuyan": 0, "isik": [], "yari": 0.0, "sahip": {}, "pencere": 0, "kapi": false, "sersem": false}
	return s.packs[KEY]

static func find(s: RefCounted) -> int:
	return s.kind.find(ID)

# --- Her kare, boss olsun olmasın (boss_moves.gd tick_signs) ---

static func tick(s: RefCounted, _delta: float) -> void:
	var i := find(s)
	if i < 0:
		if s.packs.has(KEY):
			s.packs.erase(KEY)
		return
	var b := book(s)
	var m: Dictionary = s.mind[i]
	var now: Dictionary = m.get("hamle", {})
	_door(s, i, b, now)
	_windows(s, i, b, now)
	if now.has("degdi") and not now.has("duyuldu"): # Omzu değdi: ortak hücum olayının sahibi yazmaz (moves/hamle.gd).
		now["duyuldu"] = true
		s.did.emit("omuz_vurur", s.pos[i], {"id": ID, "yon": now["yon"]})
	var dazed: bool = s.fx[i].has("sersem")
	if dazed and not b["sersem"]: # Çarptı: sersem kaldığı sürece sallanır.
		s.Moves.play(m, "daze", INF)
	elif not dazed and b["sersem"] and m.get("klip", "") == "daze":
		m.erase("klip")
		m.erase("klip_sn")
	b["sersem"] = dazed

## Kapı nefes hamlesiyle aralanır; darbeden `acik_sn` sonra kapanır. Hamle kesilirse de kapanır.
static func _door(s: RefCounted, i: int, b: Dictionary, now: Dictionary) -> void:
	var rule: Dictionary = s.defs[ID]["kapi"]
	var wide: bool = now.get("veri", {}).get("tur", "") == "koni" and float(now["gecen"]) < float(now["veri"]["uyari"]) + float(rule["acik_sn"])
	if b["kapi"] and not wide:
		s.did.emit("kapi_kapanir", s.pos[i], {"id": ID})
	b["kapi"] = wide

## Pencereler uyarı boyunca tek tek yanar.
static func _windows(s: RefCounted, i: int, b: Dictionary, now: Dictionary) -> void:
	if (b["isik"] as Array).is_empty():
		return
	if not is_same(b["sahip"], now) or now["vurdu"]: # Zil çaldı ya da davet yarıda kaldı.
		b["isik"] = []
		b["sahip"] = {}
		return
	var share := float(now["gecen"]) / float(now["veri"]["uyari"])
	if b["pencere"] < 3 and share >= 0.04 + 0.26 * b["pencere"]:
		b["pencere"] += 1
		s.did.emit("pencere_yanar", s.pos[i], {"id": ID, "sira": b["pencere"]})

## Davet başladı (moves/davet.gd).
static func invite(s: RefCounted, now: Dictionary, wide: float) -> void:
	book(s).merge({"isik": now["isik"], "yari": wide, "sahip": now, "pencere": 0}, true)

## Sokak ne kadar kararsın (0-1): map/mechanics/lost_street.gd.
static func dusk(s: RefCounted) -> float:
	return 1.0 if s.packs.has(KEY) and not (s.packs[KEY]["isik"] as Array).is_empty() else 0.0

# --- Boss'un karesi (boss_moves.gd act) ---

## Uyanış: sokağın öbür evleri gibi durur; yaklaşınca temelinden kalkar. Bu sürede vurmaz, vurulabilir.
static func holds(s: RefCounted, i: int, delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	if m.has("kalkti"):
		return false
	if not m.has("uyanis"):
		m["uyanis"] = float(s.defs[ID].get("uyanis_sn", 0.0))
		m["yon"] = s.Moves.flat_way(s.pos[i], s.packs[-9]["yer"] if s.packs.has(-9) else Vector3(0, 0, 9))
		s.Moves.play(m, "stage", INF)
		s.did.emit("uyanis", s.pos[i], {"id": ID, "sure": m["uyanis"]})
	m["uyanis"] -= delta
	if m["uyanis"] > 0.0:
		return true
	m["kalkti"] = true
	for key: String in ["uyanis", "yon", "klip", "klip_sn"]:
		m.erase(key)
	return false

## Aldığı hasarın çarpanı: kapısı açıkken önünden vurulan ev içinden yaralanır.
static func open(s: RefCounted, i: int) -> float:
	if not s.packs.has(KEY) or not s.packs[KEY]["kapi"] or not s.packs.has(-9) or not s.mind[i].has("yon"):
		return 1.0
	var rule: Dictionary = s.defs[ID]["kapi"]
	var to: Vector3 = s.Moves.flat_way(s.pos[i], s.packs[-9]["yer"])
	return float(rule["kat"]) if to.dot(s.mind[i]["yon"]) >= cos(deg_to_rad(float(rule["aci"]))) else 1.0
