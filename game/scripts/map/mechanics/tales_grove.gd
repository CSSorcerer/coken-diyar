extends RefCounted
## Korunun hikâyeleri (GDD 16): kırk yön levhası (14), arasında ip gerili iki mantar (17), yosunun altında uyuyan ulak (18). Yerlerini tales_forest.gd seçer.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const ROSE := Color(1.0, 0.5, 0.75)
const NECK := 1.0 ## İpin bağlandığı boy (m).
const HALF := 0.72 ## İki âşığın arası (yarısı).
const SAG := 0.16
const LIVE := 8 ## Oynayan levha; öbür otuz ikisi ağaca çakılıdır.

var t: RefCounted ## tales.gd
var trees: Array[Dictionary] = []
var lovers: Array[Dictionary] = []
var sleepers: Array[Dictionary] = []

func raise(what: String, at: Vector3) -> void:
	match what:
		"LEVHA":
			_tree(at)
		"ASIK":
			_lovers(at)
		"UYUYAN":
			_sleeper(at)

func clear() -> void:
	pass

func dim(item: Dictionary, share: float) -> void:
	t.tale.dim(t, item, share)

# --- 14: kırk levha ---

func _tree(at: Vector3) -> void:
	t.land.prop("MDL_156:levha_agaci", at, t.rng.randf_range(-0.3, 0.3))
	t.land.room.solids.add(at, 0.42)
	var one := {"at": at, "levha": [], "sayi": 0, "sira": t.rng.randf_range(4.0, 7.0), "dustu": 0}
	for n in LIVE:
		var yaw: float = t.rng.randf_range(-0.55, 0.55)
		var left := n % 2 == 1
		var roll: float = (PI if left else 0.0) + t.rng.randf_range(-0.12, 0.12)
		var base := Transform3D(Basis(Vector3.UP, yaw), at) * Transform3D(Basis.IDENTITY, Vector3(-0.17 if left else 0.17, 0.62 + n * 0.27, 0.3))
		var board := {"yer": base, "aci": roll, "son": roll, "bas": roll, "t": 1.0, "ters": false}
		board["parca"] = t.lay("MDL_156:levha", base * Transform3D(Basis(Vector3.BACK, roll), Vector3.ZERO), at)
		one["levha"].append(board)
	trees.append(one)
	t.add("LEVHA", at + Vector3(0, 0, 0.9), func(_s: Dictionary) -> void: _confuse(one))

## Vurulan ya da çevrilen levha döner döner, rastgele bir yönde kalır.
func _confuse(one: Dictionary) -> void:
	var idle: Array = one["levha"].filter(func(b: Dictionary) -> bool: return b["t"] >= 1.0)
	if idle.is_empty():
		return
	one["sayi"] += 1
	var board: Dictionary = idle[t.rng.randi_range(0, idle.size() - 1)]
	_spin(board, board["aci"] + (TAU * 2.0 + t.rng.randf_range(0.5, 2.6)) * (1.0 if t.rng.randf() < 0.5 else -1.0), 0.8)
	t.land.say("isik_tahtaya", one["at"])
	t.tell("TALE_LEVHA_%d" % mini(one["sayi"], 3))

func _spin(board: Dictionary, to: float, pace: float) -> void:
	board["bas"] = board["aci"]
	board["son"] = to
	board["t"] = 0.0
	board["hiz"] = pace

func _signs(one: Dictionary, delta: float) -> void:
	one["sira"] -= delta
	if one["sira"] <= 0.0 and one["dustu"] < 3: # Bir yerde bir köy daha düştü: levhası kendiliğinden baş aşağı döner.
		one["sira"] = t.rng.randf_range(14.0, 24.0)
		var left: Array = one["levha"].filter(func(b: Dictionary) -> bool: return not b["ters"] and b["t"] >= 1.0)
		if not left.is_empty():
			var board: Dictionary = left[t.rng.randi_range(0, left.size() - 1)]
			board["ters"] = true
			one["dustu"] += 1
			_spin(board, board["aci"] + PI, 0.55)
			t.land.say("uzak_yikim", one["at"])
			t.land.say("kovuk_gicirdar", one["at"])
			t.tell("TALE_LEVHA_DUSTU", true)
	for board: Dictionary in one["levha"]:
		if board["t"] >= 1.0:
			continue
		board["t"] = minf(board["t"] + delta * float(board["hiz"]), 1.0)
		var k: float = board["t"]
		var ease_ := 1.0 - pow(1.0 - k, 3.0)
		board["aci"] = lerpf(board["bas"], board["son"], ease_) + sin(k * 26.0) * 0.16 * k * (1.0 - k) * 2.0
		t.move(board["parca"], (board["yer"] as Transform3D) * Transform3D(Basis(Vector3.BACK, board["aci"]), Vector3.ZERO))

# --- 17: iki âşık ---

func _lovers(at: Vector3) -> void:
	var one := {"at": at, "es": [], "ip": t.lay("MDL_156:asik_ip", Transform3D(Basis.IDENTITY, at), at), "t": 0.0, "kosu": -1.0, "sayi": 0, "kesik": -1.0, "hangi": 0, "guc": [1.0, 1.0]}
	for side in 2:
		var pose := Transform3D(Basis(Vector3.UP, PI * side), at + Vector3(-HALF + 2.0 * HALF * side, 0, 0))
		one["es"].append({"poz": pose, "parca": t.lay("MDL_156:asik", pose, at), "yazilan": 1.0})
		t.land.room.solids.add(pose.origin, 0.3)
	lovers.append(one)
	t.add("ASIK", at + Vector3(0, 0, 0.7), func(_s: Dictionary) -> void: _send(one), func() -> bool: return one["kesik"] < 0.0 and one["kosu"] < 0.0)

func _rope(one: Dictionary, k: float) -> Vector3:
	return one["at"] + Vector3(-0.6 + 1.2 * k, NECK - SAG * (1.0 - pow(k * 2.0 - 1.0, 2.0)) + 0.05, 0.04)

## İpe bir zarf bırakılır: karşıya kayar, alan mantar ışır.
func _send(one: Dictionary) -> void:
	one["kosu"] = 0.0
	one["sayi"] += 1
	t.land.say("orman_kagit", one["at"])
	t.tell("TALE_ASIK_%d" % mini(one["sayi"], 3))

## Biri kesilir, öbürü az sonra kendiliğinden söner; ip yerde kalır.
func _sever(one: Dictionary, at: Vector3) -> void:
	one["kesik"] = 0.0
	one["hangi"] = 0 if at.x < (one["at"] as Vector3).x else 1
	t.land.say("mantar_soner", one["at"])
	t.move(one["ip"], Transform3D(Basis(Vector3.UP, 0.2).scaled(Vector3(1.0, 0.25, 1.0)), one["at"] + Vector3(0, -0.17, 0.35)))
	var s: Node3D = t.land.stage()
	if s:
		for k: float in [0.3, 0.6]:
			s.sprites.fly(Sprites.ENVELOPE, Sprites.TUMBLE, _rope(one, k), Vector3(k - 0.5, 0.9, 0.5), 3.0, 0.24, 0.24, Color(1.0, 0.92, 0.86), 0.1, 3.0, 1.0, 2.0)
	t.tell("TALE_ASIK_KES")

func _pair(one: Dictionary, delta: float) -> void:
	one["t"] += delta
	if one["kosu"] >= 0.0:
		one["kosu"] += delta / 1.5
		if one["kosu"] >= 1.0:
			one["kosu"] = -1.0
			one["guc"][one["sayi"] % 2] = 1.9
			t.land.say("mantar_kisilir", one["at"])
	if one["kesik"] >= 0.0 and one["kesik"] < 4.0:
		var before: float = one["kesik"]
		one["kesik"] += delta
		var fall := smoothstep(0.0, 0.55, one["kesik"])
		var cut: Dictionary = one["es"][one["hangi"]]
		t.move(cut["parca"], (cut["poz"] as Transform3D) * Transform3D(Basis(Vector3.BACK, 1.25 * fall), Vector3(0, 0.08 * fall, 0)))
		if before < 1.6 and one["kesik"] >= 1.6:
			t.land.say("mantar_soner", one["at"])
			t.tell("TALE_ASIK_SON")
	for side in 2:
		var goal := 1.0
		if one["kesik"] >= 0.0 and (side == one["hangi"] or one["kesik"] > 1.6):
			goal = 0.0
		one["guc"][side] = move_toward(one["guc"][side], goal, delta * 0.9)
		var twin: Dictionary = one["es"][side]
		var shown: float = maxf(minf(one["guc"][side], 1.0), 0.06)
		if absf(twin["yazilan"] - shown) > 0.03:
			twin["yazilan"] = shown
			dim(twin["parca"], shown)

func _draw_pair(s: Node3D, one: Dictionary) -> void:
	for side in 2:
		var power: float = one["guc"][side] * (0.42 + 0.1 * sin(float(one["t"]) * 1.6 + PI * side)) # Biri solurken öbürü verir.
		if power > 0.03:
			s.sprites.now(Sprites.GLOW, Sprites.FACE, one["at"] + Vector3(-0.6 + 1.2 * side, 1.25, 0.1), 1.35, 0.0, Color(ROSE, power), 1.0, 0.0)
	if one["kesik"] >= 0.0:
		return
	for n in 2: # İpte gidip gelen küçük zarflar.
		var k := pingpong(float(one["t"]) * 0.09 + n * 0.5, 1.0) * 0.8 + 0.1
		s.sprites.now(Sprites.ENVELOPE, Sprites.FACE, _rope(one, k) + Vector3(0, -0.12, 0), 0.19, 0.0, Color(1.0, 0.94, 0.84), 0.2, 0.15 * sin(float(one["t"]) * 2.0 + n))
	if one["kosu"] >= 0.0:
		var k: float = one["kosu"]
		s.sprites.now(Sprites.ENVELOPE, Sprites.FACE, _rope(one, k if one["sayi"] % 2 == 1 else 1.0 - k) + Vector3(0, -0.1, 0.05), 0.3, 0.0, Color(1.0, 0.82, 0.86), 0.7, 0.3 * sin(k * 20.0))

# --- 18: uyuyan ---

func _sleeper(at: Vector3) -> void:
	var pose := Transform3D(Basis(Vector3.UP, t.rng.randf_range(-0.35, 0.35)), at)
	var one := {"at": at, "poz": pose, "parca": t.lay("MDL_156:uyuyan", pose, at), "t": t.rng.randf() * 5.0, "uyanik": -1.0, "nefes": 1.0, "kalkan": {}}
	sleepers.append(one)
	t.add("UYUYAN", at + Vector3(0, 0, 0.5), func(_s: Dictionary) -> void: _wake(one), func() -> bool: return one["uyanik"] < 0.0)

func _wake(one: Dictionary) -> void:
	one["uyanik"] = 0.0
	one["kalkan"] = t.lay("MDL_156:kalkan", _stand(one, 0.0), one["at"])
	t.land.say("orman_soluk", one["at"])
	t.tell("TALE_UYUYAN_1")

## Ayağa kalkanın duruşu: yerden yükselir, bir adım atar.
func _stand(one: Dictionary, now: float) -> Transform3D:
	var up := smoothstep(0.0, 1.0, now)
	var step := smoothstep(1.5, 2.3, now)
	return Transform3D(Basis(Vector3.UP, 0.25 * sin(now * 1.3)) * Basis(Vector3.RIGHT, 0.5 * (1.0 - up) + 0.14 * sin(step * PI)) * Basis.from_scale(Vector3(0.7 + 0.3 * up, 0.12 + 0.88 * up, 0.7 + 0.3 * up)), one["at"] + Vector3(-0.35, 0.05 + 0.07 * sin(step * PI), 0.05 + 0.7 * step))

func _sleep(one: Dictionary, delta: float) -> void:
	var pose: Transform3D = one["poz"]
	if one["uyanik"] < 0.0:
		var near: bool = t.land.flat(one["at"], t.land.player.position) < 2.7
		if near and one["nefes"] == 1.0:
			t.land.say("mantar_kisilir", one["at"])
		one["nefes"] = move_toward(one["nefes"], 0.0 if near else 1.0, delta * 2.5) # Yaklaşınca nefesini tutar.
		if near:
			t.tell("TALE_UYUYAN_NEFES", true)
		one["t"] += delta * float(one["nefes"])
		t.move(one["parca"], Transform3D(pose.basis * Basis.from_scale(Vector3(1.0, 1.0 + 0.09 * sin(float(one["t"]) * 1.7), 1.0 + 0.02 * sin(float(one["t"]) * 1.7))), pose.origin))
		return
	if one["uyanik"] >= 9.0:
		return
	var before: float = one["uyanik"]
	one["uyanik"] += delta
	var now: float = one["uyanik"]
	if now < 1.1:
		t.move(one["parca"], Transform3D(pose.basis * Basis.from_scale(Vector3(1.0, lerpf(1.0, 0.22, smoothstep(0.0, 1.0, now)), 1.0)), pose.origin))
	if now < 2.7:
		t.move(one["kalkan"], _stand(one, now))
	if before < 2.3 and now >= 2.3:
		t.land.say("adim_ot", one["at"])
	if now >= 2.7: # Dağılır: kan değil, yosun ve yaprak. Şapkasıyla birlikte gider, izi kalır.
		one["uyanik"] = 9.0
		t.land.room.painted.layers.remove(one["kalkan"])
		var here := _stand(one, 2.7).origin
		one["iz"] = t.lay("MDL_156:yosun_yama", Transform3D(Basis(Vector3.UP, 0.7), here), one["at"])
		t.land.say("kirilir_mantar", here)
		t.tell("TALE_UYUYAN_2")
		var s: Node3D = t.land.stage()
		if s:
			for k in 3:
				s.sprites.burst(Sprites.MOSS if k < 2 else Sprites.LEAF, Sprites.TUMBLE, here + Vector3(0, 0.35 + 0.35 * k, 0), 8, 1.5, 1.7, 0.26, Color(0.75, 1.0, 0.7), 0.1, 4.0)
			s.puff(here, 5, 0.6, 0.3, Color(0.4, 0.6, 0.4))
			s.sprites.mark(Sprites.SOLE, here + Vector3(-0.13, 0, -0.45), 0.36, 600.0, Color(0.35, 0.75, 0.4, 0.8), PI)

# --- Her kare ---

func blow(at: Vector3, radius: float) -> void:
	for one in trees:
		if t.land.flat(one["at"], at) < radius + 0.4 and t.clock - float(one.get("vuruldu", -9.0)) > 0.5:
			one["vuruldu"] = t.clock
			_confuse(one)
	for one in lovers:
		if one["kesik"] < 0.0 and (one["es"] as Array).any(func(e: Dictionary) -> bool: return t.land.flat((e["poz"] as Transform3D).origin, at) < radius + 0.25):
			_sever(one, at)
	for one in sleepers:
		if one["uyanik"] < 0.0 and t.land.flat(one["at"], at) < radius + 0.5:
			_wake(one)

func tick(delta: float) -> void:
	for one in trees:
		if t.near_hero(one["at"], 12.0):
			_signs(one, delta)
	for one in lovers:
		if t.near_hero(one["at"], 13.0):
			_pair(one, delta)
	for one in sleepers:
		if t.near_hero(one["at"], 13.0):
			_sleep(one, delta)

func draw(s: Node3D, _delta: float) -> void:
	for one in lovers:
		if s.seen(one["at"], 13.0):
			_draw_pair(s, one)
	for one in sleepers:
		if one["uyanik"] < 0.0 and one["nefes"] > 0.4 and s.seen(one["at"], 13.0):
			var up := fposmod(float(one["t"]) * 1.7 / TAU, 1.0)
			s.sprites.now(Sprites.MIST, Sprites.FACE, one["at"] + (one["poz"] as Transform3D).basis * Vector3(-0.75, 0.45 + up * 0.5, 0.2), 0.2 + 0.4 * up, 0.0, Color(0.75, 0.9, 1.0, 0.4 * sin(up * PI) * float(one["nefes"])), 0.3)
