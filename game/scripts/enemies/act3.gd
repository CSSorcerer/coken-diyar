extends RefCounted
## 3. bölümün canavarları (GDD 17): verideki `akil` alanı seçer. Vardiyacı (yeniden kalkar), Fener Yutan (karanlıkta pusu, lambayı içer).
## Kanarya ve Sarkıt act3_far.gd'de, Vagon ve Ocak Atı act3_beast.gd'de, boss'un vagonları act3_carts.gd'de. `s`: sürü, `i`: sıra.

const Far := preload("res://game/scripts/enemies/act3_far.gd")
const Beast := preload("res://game/scripts/enemies/act3_beast.gd")
const Carts := preload("res://game/scripts/enemies/act3_carts.gd")
const Act4 := preload("res://game/scripts/enemies/act4.gd")
const HUSH := 0.25 ## Buz tutarken dokunulmaz: onu düşüren darbenin artığı heykeli de kırmasın.

static func act(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	match data["akil"]:
		"vardiya":
			_shift(s, i, delta, hero, data)
		"yutan":
			_eater(s, i, delta, hero, data)
		"kanarya":
			Far.canary(s, i, delta, hero, data)
		"sarkit":
			Far.sister(s, i, delta, hero, data)
		"vagon":
			Beast.tub(s, i, delta, hero, data)
		"at":
			Beast.pony(s, i, delta, hero, data)
		_: # 4. perde
			Act4.act(s, i, delta, hero, data)

## Bölgeye konurken: Fener Yutan karanlıkta büzülür (act2.gd `pusu`), Sarkıt tavandadır.
static func settle(s: RefCounted, i: int) -> void:
	Act4.settle(s, i)
	if s.defs[s.kind[i]]["akil"] == "sarkit":
		s.mind[i].merge({"gizli": true, "klip": "fall", "klip_an": 0.0, "boy": 0.001, "dokunulmaz": true}, true) # Tavanda görünmez; yalnız yerdeki gölgesi haber verir.

## Öbeğe sıradan yaklaşma.
static func close_in(s: RefCounted, i: int, delta: float, hero: Vector3) -> void:
	if s.pack[i] >= 0:
		s.Mind.melee(s, i, delta, hero)
	else:
		s.walk(i, delta, hero, 1.0)

## Kahraman bu darbenin içindeyse vurulur: bu karenin en ağır darbesiyle yarışır (mind.gd move_omens).
static func strike(s: RefCounted, hero: Vector3, damage: float, how: Dictionary, what := "") -> void:
	s.omens.append({"ad": what, "pos": Vector3(hero.x, 0, hero.z), "yari": 0.5, "left": 0.0, "hasar": damage, "nasil": how})

## Yerde kısa süre kaygan kalan buz (map/mechanics/ice.gd); bölge mekaniği yoksa yalnız görüntü eksiktir.
static func slick(s: RefCounted, at: Vector3, radius: float, time: float) -> void:
	if s.land and s.ground.is_walkable(at):
		s.land.slick(at, radius, time)

## Yanan lambanın dibinde zayıf düşenler (`isik_zaaf`: [uzaklık, çarpan]): Fener Yutan ve Ustabaşı. harm.gd sorar.
static func exposed(s: RefCounted, i: int) -> bool:
	var rule: Array = s.defs[s.kind[i]].get("isik_zaaf", [])
	return not rule.is_empty() and s.world != null and not (s.world.light_near(s.pos[i], float(rule[0]) + s.girth(i)) as Dictionary).is_empty()

## Işık türü darbe Ocak Atı'na değdi: hiç görmediği güneşe bakakalır.
static func dazzle(s: RefCounted, i: int, rule: Array) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("sicrar") or float(m.get("bakti", 0.0)) > 0.0:
		return
	m["bakar"] = float(rule[0])
	m["bakti"] = float(rule[1])
	s.did.emit("hayran", s.pos[i], {"id": s.kind[i]})

# --- Ölüm ---

## Vardiyası bitmeyen ölmez, buz tutar: true ise sürüden silinmez. Yanan donamaz; heykel ikinci darbede gerçekten kırılır.
static func keeps(s: RefCounted, i: int) -> bool:
	if Act4.Ash.parts(s, i): # Cüruf ikiye ayrılır.
		return true
	var rule: Dictionary = s.defs[s.kind[i]].get("yeniden_kalk", {})
	var m: Dictionary = s.mind[i]
	if rule.is_empty() or m.has("heykel") or m.has("sil") or m.has("kopya") or s.fx[i].has("yanik"):
		return false
	var most: int = int(rule["benzersiz_kez"]) if s.champion[i] == 2 else 1
	if int(m.get("kalkti", 0)) >= most or (s.champion[i] < 2 and s.rng.randf() >= float(rule["sans"])):
		return false
	s.Moves.cancel(s, i)
	s.fx[i].clear()
	m["kalkti"] = int(m.get("kalkti", 0)) + 1
	m["heykel"] = float(rule["bekle"])
	m["dokunulmaz"] = true
	s.hp[i] = float(m["tam"]) * float(rule["heykel_can"])
	s.Moves.play(m, "freeze", 99.0)
	s.did.emit("don", s.pos[i], {"id": s.kind[i], "sure": m["heykel"]})
	return true

## Gerçekten ölürken (traits.gd): kırılan heykel yanındaki heykeli de kırar, vagonun kömürü saçılır, inmemiş uyarısı silinir.
static func dying(s: RefCounted, i: int) -> void:
	var m: Dictionary = s.mind[i]
	var data: Dictionary = s.defs[s.kind[i]]
	for n in range(s.omens.size() - 1, -1, -1):
		if is_same(s.omens[n].get("sahip"), m):
			s.omens.remove_at(n)
	if m.has("heykel"):
		s.did.emit("heykel_kirilir", s.pos[i], {"id": s.kind[i]})
		for j: int in s.count():
			if j != i and s.mind[j].has("heykel") and s.pos[j].distance_to(s.pos[i]) <= float(data["yeniden_kalk"]["kir_yaricap"]):
				s.mind[j]["sil"] = true
	if data.has("kir"):
		Beast.spill(s, i, data["kir"])
	if data.has("evre_esikleri"):
		Carts.stop(s)

# --- Vardiyacı ---

static func _shift(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if not m.has("heykel"):
		if not s.Moves.playing(m, delta):
			close_in(s, i, delta, hero)
		return
	var rule: Dictionary = data["yeniden_kalk"]
	m["heykel"] -= delta
	if m["heykel"] < float(rule["bekle"]) - HUSH:
		m.erase("dokunulmaz")
	if m["heykel"] < float(rule["erime_sn"]) and m["klip"] == "freeze": # Buzun içinde kıpırdar: son uyarı.
		s.Moves.play(m, "thaw", 99.0)
		s.did.emit("erir", s.pos[i], {"id": s.kind[i], "sure": rule["erime_sn"]})
	if m["heykel"] <= 0.0:
		for key: String in ["heykel", "klip", "klip_sn", "dokunulmaz"]:
			m.erase(key)
		s.hp[i] = float(m["tam"]) * float(rule["can"])
		s.did.emit("yeniden_kalk", s.pos[i], {"id": s.kind[i]})

# --- Fener Yutan ---

## Karanlıktan çıkar, yakındaki yanan lambaya gidip yağını içer; karanlıkta hızlanır, ışıkta küçülür ve zayıflar.
static func _eater(s: RefCounted, i: int, delta: float, hero: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("gizli"):
		m["kalk"] = float(m.get_or_add("kalk", float(data["pusu"]["hazirlik"]) * s.rng.randf_range(0.2, 1.4))) - delta
		if m["kalk"] <= 0.0:
			m.erase("gizli")
			m.erase("kalk")
			s.Moves.play(m, "rise", 0.55)
			if s.pos[i].distance_to(hero) < 2.6: # Açılırken kollarını savurur.
				s.Moves.area(s, i, m, "kapar", s.pos[i], float(data["pusu"]["yaricap"]), float(data["pusu"]["hazirlik"]), float(data["pusu"]["hasar"]))
			s.did.emit("kalk", s.pos[i], {"id": s.kind[i]})
		return
	var rule: Dictionary = data["fener_ye"]
	m["ac"] = float(m.get("ac", 0.6)) - delta
	m["ara"] = float(m.get("ara", 0.0)) - delta
	if m["ara"] <= 0.0 and s.world:
		m["ara"] = 0.4
		m["karanlikta"] = (s.world.light_near(s.pos[i], float(data["karanlik_m"])) as Dictionary).is_empty()
		m["boy_h"] = float(data["isikta_boy"]) if exposed(s, i) else 1.0
		if not m.has("yudum"):
			m["lamba"] = s.world.light_near(s.pos[i], float(rule["yaricap"])) if m["ac"] <= 0.0 else {}
	m["boy"] = move_toward(float(m.get("boy", 1.0)), float(m.get("boy_h", 1.0)), delta * 0.8)
	if m.has("yudum"):
		_drink(s, i, delta, rule)
		return
	if s.Moves.playing(m, delta):
		return
	var lamp: Dictionary = m.get("lamba", {})
	if not lamp.is_empty() and lamp["acik"] and s.pos[i].distance_to(hero) > 1.8:
		var at := Vector3(lamp["yer"].x, 0, lamp["yer"].z)
		if s.pos[i].distance_to(at) < 1.5:
			m["yudum"] = float(rule["sure"])
			m["yudum_can"] = s.hp[i]
			m["yon"] = s.Moves.flat_way(s.pos[i], at)
			s.Moves.play(m, "swallow", float(rule["sure"]) + 0.5)
			s.did.emit("yudum", s.pos[i], {"id": s.kind[i], "yer": lamp["yer"], "sure": rule["sure"]})
		else:
			s.walk(i, delta, at, 1.15)
		return
	if m.get("karanlikta", false):
		s.walk(i, delta, hero, float(data["karanlik_hizi"]))
	else:
		close_in(s, i, delta, hero)

static func _drink(s: RefCounted, i: int, delta: float, rule: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var lamp: Dictionary = m["lamba"]
	m["yudum"] -= delta
	var choked: bool = s.hp[i] < float(m["yudum_can"]) - float(m["tam"]) * float(rule["susma_can"])
	if m["yudum"] > 0.0 and not choked:
		s.Moves.playing(m, delta)
		return
	if choked:
		s.did.emit("sustu", s.pos[i], {"id": s.kind[i]})
	elif not lamp.is_empty() and lamp["acik"]:
		s.world.smother(lamp)
		m["yuttu"] = int(m.get("yuttu", 0)) + 1
		s.look[i]["yuttu"] = m["yuttu"] # Ölünce karnından çıkan ışık bununla büyür (fx/deaths_act3.gd).
		s.hp[i] = minf(s.hp[i] + float(m["tam"]) * float(rule["sifa"]), m["tam"])
		s.did.emit("fener_yut", lamp["yer"], {"id": s.kind[i]})
	for key: String in ["yudum", "yudum_can", "yon"] + (["klip", "klip_sn"] if choked else []): # Yuttuysa karnı şişene kadar durur.
		m.erase(key)
	m["lamba"] = {}
	m["ac"] = float(rule["bekleme"])
