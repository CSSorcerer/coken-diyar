extends RefCounted
## Hamle motoru (GDD 17 "ortak dövüş sözleşmesi"): `beyin: hamle` olan boss `hamleler` listesinden seçer; aynı motoru hamlesi olan
## sıradan canavar da kullanır. Tür başına bir dosya: moves/*.gd -> begin (uyarı başlar), strike (vurur), run (sürer; bitince false).
## `now`: süren hamlenin hafızası. Uyarı `s.signs`tadır (danger_view.gd çizer), darbe `s.omens`ten iner.

const KINDS := {
	"yelpaze": preload("res://game/scripts/enemies/moves/yelpaze.gd"), "alan": preload("res://game/scripts/enemies/moves/alan.gd"),
	"halka": preload("res://game/scripts/enemies/moves/halka.gd"), "kok_vur": preload("res://game/scripts/enemies/moves/kok_vur.gd"),
	"spor_bulutu": preload("res://game/scripts/enemies/moves/spor_bulutu.gd"), "cagir": preload("res://game/scripts/enemies/moves/cagir.gd"),
	"oku": preload("res://game/scripts/enemies/moves/oku.gd"), "cekme": preload("res://game/scripts/enemies/moves/cekme.gd"),
	"koni": preload("res://game/scripts/enemies/moves/koni.gd"), "vagon": preload("res://game/scripts/enemies/moves/vagon.gd"),
	"sarkit_yagmuru": preload("res://game/scripts/enemies/moves/sarkit_yagmuru.gd"), "hamle": preload("res://game/scripts/enemies/moves/hamle.gd"),
	"cagir_uyandir": preload("res://game/scripts/enemies/moves/cagir_uyandir.gd"),
	"ibre_supur": preload("res://game/scripts/enemies/moves/ibre_supur.gd"), "zaman_dur": preload("res://game/scripts/enemies/moves/zaman_dur.gd"),
	"geri_sar": preload("res://game/scripts/enemies/moves/geri_sar.gd"), "isinlan_vur": preload("res://game/scripts/enemies/moves/isinlan_vur.gd"),
	"davet": preload("res://game/scripts/enemies/moves/davet.gd"),
	"tasnif": preload("res://game/scripts/enemies/moves/tasnif.gd"), "bant_akit": preload("res://game/scripts/enemies/moves/bant_akit.gd"),
}
const Last := preload("res://game/scripts/enemies/last_master.gd")
const OWN := {"BOS_005": preload("res://game/scripts/enemies/sorting_engine.gd"), "BOS_006": preload("res://game/scripts/enemies/stray_house.gd")} ## Ek bossların hamleden bağımsız kuralı: tick, holds, open.
const IMPACT := 0.7 ## Klibin darbe anı; `klip_sn` yazılmamışsa boyu buradan çıkar.
enum { WAVE = 2, AREA = 4, PATH = 5, WRITING = 6, PULL = 7, CONE = 8 } ## leke.gdshader türleri.

# --- Klip ---

static func play(m: Dictionary, clip: String, time: float) -> void:
	m["klip"] = clip
	m["klip_sn"] = time
	m["klip_bas"] = true
	m.erase("klip_an")

## Kendi klibi sürüyor mu? Bitince bırakır.
static func playing(m: Dictionary, delta: float) -> bool:
	if not m.has("klip_sn"):
		return false
	m["klip_sn"] -= delta
	if m["klip_sn"] > 0.0:
		return true
	m.erase("klip_sn")
	m.erase("klip")
	return false

# --- Uyarı ve darbe ---

## Yerdeki uyarı. `owner`: hamle kesilirse birlikte silinir.
static func warn(s: RefCounted, kind: int, at: Vector3, area: Vector2, yaw: float, time: float, owner := {}, tone := Color.WHITE) -> Dictionary:
	var sign := {"tur": float(kind), "pos": Vector3(at.x, 0, at.z), "alan": area, "yon": yaw, "left": time, "tam": maxf(time, 0.05), "tohum": s.rng.randf(), "ton": tone, "sahip": owner}
	s.signs.append(sign)
	return sign

static func path(s: RefCounted, from: Vector3, way: Vector3, length: float, wide: float, time: float, owner := {}, kind: int = PATH, tone := Color.WHITE) -> Dictionary:
	return warn(s, kind, from + way * length * 0.5, Vector2(wide, length), atan2(-way.x, -way.z), time, owner, tone)

## Turuncu çember, süresi dolunca iner.
static func area(s: RefCounted, i: int, now: Dictionary, what: String, at: Vector3, radius: float, time: float, share: float, how := {}) -> void:
	warn(s, AREA, at, Vector2.ONE * radius * 2.0, 0.0, time, now)
	s.omens.append({"ad": what, "pos": Vector3(at.x, 0, at.z), "yari": radius, "left": time, "hasar": s.damage_of(i) * share, "nasil": how, "id": s.kind[i], "sahip": now})

static func tick_signs(s: RefCounted, delta: float) -> void:
	s.Act3.Carts.tick(s, delta)
	Last.tick(s, delta)
	for rule: GDScript in OWN.values():
		rule.tick(s, delta)
	for n in range(s.signs.size() - 1, -1, -1):
		s.signs[n]["left"] -= delta
		if s.signs[n]["left"] <= 0.0:
			s.signs.remove_at(n)

# --- Tek hamle ---

## Bir adımın yolu: 25 cm'de bir bakılır, ilk tıkalı noktayı ya da varılan yeri döner. Düşük karede uzun adım sütunun köşesinden geçmesin.
static func sweep(ground: Variant, from: Vector3, to: Vector3) -> Vector3:
	var parts := ceili(Vector2(to.x - from.x, to.z - from.z).length() / 0.25)
	for n in range(1, parts):
		var at := from.lerp(to, n / float(parts))
		if ground.is_blocked(at):
			return at
	return to

static func flat_way(from: Vector3, to: Vector3) -> Vector3:
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	return way.normalized() if way.length() > 0.01 else Vector3(0, 0, 1)

static func begin(s: RefCounted, i: int, move: Dictionary, hero: Vector3) -> void:
	var m: Dictionary = s.mind[i]
	var now := {"veri": move, "left": float(move["uyari"]), "gecen": 0.0, "yon": flat_way(s.pos[i], hero), "can": s.hp[i], "vurdu": false}
	m["hamle"] = now
	m["yon"] = now["yon"]
	play(m, move["klip"], 99.0)
	KINDS[move["tur"]].begin(s, i, now, hero)
	s.did.emit("hamle_" + String(move["tur"]), s.pos[i], {"id": s.kind[i], "sure": now["left"]})

## Süren hamleyi ilerletir. Hamle yoksa false.
static func step(s: RefCounted, i: int, delta: float, hero: Vector3) -> bool:
	var m: Dictionary = s.mind[i]
	if not m.has("hamle"):
		return false
	var now: Dictionary = m["hamle"]
	var move: Dictionary = now["veri"]
	now["gecen"] += delta
	if not now["vurdu"]:
		now["left"] -= delta
		if move.has("susma_can") and s.hp[i] < float(now["can"]) - float(m["tam"]) * float(move["susma_can"]):
			cancel(s, i)
			s.did.emit("sustu", s.pos[i], {"id": s.kind[i]})
		elif now["left"] <= 0.0:
			now["vurdu"] = true
			KINDS[move["tur"]].strike(s, i, now, hero)
		return true
	var more: bool = KINDS[move["tur"]].run(s, i, now, delta, hero)
	if not more and now["gecen"] >= float(move.get("klip_sn", float(move["uyari"]) / IMPACT)):
		_done(m)
	return true

static func _done(m: Dictionary) -> void:
	for key: String in ["hamle", "yon", "klip", "klip_sn", "okur"]:
		m.erase(key)

## Hamle kesilir: uyarısı ve inmemiş darbesi de gider.
static func cancel(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	if not m.has("hamle"):
		return
	var now: Dictionary = m["hamle"]
	for list: Array in [s.signs, s.omens]:
		for n in range(list.size() - 1, -1, -1):
			if is_same(list[n].get("sahip"), now):
				list.remove_at(n)
	_done(m)

## Ölen canavarın uyarısı da gider. Boss ölünce mermileri düşer, harflerinden doğan yavrular dağılır.
static func forget(s: RefCounted, i: int) -> void:
	cancel(s, i)
	for n in range(s.signs.size() - 1, -1, -1):
		if is_same(s.signs[n]["sahip"], s.mind[i]):
			s.signs.remove_at(n)
	if s.defs[s.kind[i]].get("beyin", "") == "hamle":
		s.shots.clear()
		for j: int in s.count():
			if j != i and s.defs[s.kind[j]].has("ganimetsiz"):
				s.mind[j]["sil"] = true

# --- Boss aklı ---

static func act(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if Last.holds(s, i, delta) or (OWN.has(s.kind[i]) and OWN[s.kind[i]].holds(s, i, delta)):
		return
	var stage := 1
	for limit: float in data["evre_esikleri"]:
		stage += int(s.hp[i] / float(m["tam"]) <= limit)
	if s.phase[i] == 0:
		s.phase[i] = 1
		m["dinlen"] = 1.0
		m["bek"] = []
		for k in (data["hamleler"] as Array).size():
			(m["bek"] as Array).append(0.0)
		s.did.emit("boss_sozu", s.pos[i], {"id": s.kind[i], "evre": 1})
	if stage > s.phase[i]:
		_turn(s, i, stage, data)
	if m.has("gecis"):
		m["gecis"] -= delta
		if m["gecis"] <= 0.0:
			m.erase("gecis")
			m.erase("dokunulmaz")
			m.erase("klip")
		return
	for k in (m["bek"] as Array).size():
		m["bek"][k] -= delta
	if not s.ground.is_walkable(s.pos[i]): # Altındaki kenar çöktü: sağlam yere kayar.
		s.pos[i] = s.pos[i].move_toward(s.ground.nearest_safe(s.pos[i]), delta * 3.0)
	if step(s, i, delta, hero):
		return
	if s.pos[i].distance_to(hero) > float(data.get("durus_m", 0.0)): # Makine üstüne yürümez: yakın dövüşenin yeri kalır.
		s.walk(i, delta, hero, 1.0)
	m["dinlen"] -= delta
	if m["dinlen"] > 0.0:
		return
	var pick := choose(m, data["hamleler"], s.phase[i], s.pos[i].distance_to(hero))
	if pick < 0:
		return
	m["son"] = pick
	m["bek"][pick] = float(data["hamleler"][pick]["bekleme"])
	m["kez_%d" % pick] = int(m.get("kez_%d" % pick, 0)) + 1
	m["dinlen"] = float(data["hamle_ara"][s.phase[i] - 1])
	s.boss_moves += 1
	begin(s, i, data["hamleler"][pick], hero)

## Evresine açık (`evre`..`son_evre`), hakkı (`kez`) ve beklemesi dolmuş, en uzun bekleyen; aynısı art arda gelmez.
static func choose(m: Dictionary, moves: Array, stage: int, gap: float) -> int:
	var best := -1
	for k in moves.size():
		var move: Dictionary = moves[k]
		if int(move.get("evre", 1)) > stage or k == int(m.get("son", -1)) or m["bek"][k] > 0.0 or gap > float(move.get("en_cok_m", 99.0)):
			continue
		if stage > int(move.get("son_evre", 99)) or int(m.get("kez_%d" % k, 0)) >= int(move.get("kez", 99)):
			continue
		if best < 0 or m["bek"][k] < m["bek"][best]:
			best = k
	return best

## Evre değişir: süren hamle kesilir, boss dokunulmazdır, arena bozulur.
static func _turn(s: RefCounted, i: int, stage: int, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	cancel(s, i)
	m["gecis"] = float(data.get("gecis_sn", 1.6))
	m["dokunulmaz"] = true
	m["dinlen"] = 0.5
	m.erase("son")
	m["klip"] = "stage"
	m["klip_bas"] = true
	for n in range(s.phase[i] + 1, stage + 1):
		s.phase[i] = n
		# Yeni evrenin hamlesi hemen görülsün: hiç beklememiş gibi öne geçer.
		for k in (m["bek"] as Array).size():
			if int(data["hamleler"][k].get("evre", 1)) == n:
				m["bek"][k] = -99.0 + k
		s.boss_stage.emit(n)
		s.did.emit("boss_sozu", s.pos[i], {"id": s.kind[i], "evre": n})
		for change: Dictionary in data.get("arena", []):
			if int(change["evre"]) == n:
				var spots: Array[Vector3] = [] # Yeni biten mantarların yeri; bölge mekaniği buraya kurar.
				for k in int(change.get("adet", 0)):
					var at := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + 0.5) / float(change["adet"])) * float(change["yer_m"])
					if s.ground.is_walkable(at):
						spots.append(at)
				s.did.emit("arena", s.pos[i], change.merged({"id": s.kind[i], "yerler": spots}))
