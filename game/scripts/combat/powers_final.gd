extends RefCounted
## "Final Notice" benzersizlerinin güçleri (GDD 19): son ihtar, imza bekleyen kaput, adressiz yüzük, üçüncü deneme, geri dönen, son sefer.
## powers.gd'nin yanında durur; aynı `active` sözlüğünü okur. Hepsinde bir bedel vardır. Ödünç artışlar `late.lend` ile yazılır, güç gidince geri alınır.
## Görüntüsü ve sesi fx/final_fx.gd: olayları `did`den, sürenleri buradaki alanlardan okur.

signal did(what: String, at: Vector3, data: Dictionary)

const REACH := 6.0 ## Ölenin ihtarı bu kadar yakındakine geçer.
const AFTER := 1.5 ## Adresini belli eden vuruştan sonra gücün sürdüğü süre.
const COMES := 1.4 ## Geri dönenin damgası yerde bu kadar durur.

var p: RefCounted ## powers.gd
var again := Callable() ## Atılmayı yeniler (üçüncü deneme bir kapı açınca).
var notices: Array[Dictionary] = [] ## Son ihtarlar: {"m": canavarın hafızası, "at", "hp", "borc", "tam", "left"}.
var owed := 0.0 ## İmza bekleyen yara.
var owed_left := 0.0
var pen := 0.0 ## Ne kadardır kıpırdamadan imzalıyor.
var hidden := 0.0 ## Adressiz geçen süre.
var hidden_wait := 0.0
var back := 0 ## Son geri dönenden beri kesilen.
var term := 0 ## Son sefer: 0 kapalı, 1 sürüyor, 2 gecikti, 3 yeni takıldı.
var term_left := 0.0
var _after := 0.0
var _cap := false
var _doors := false

func _num(kind: String, key: String) -> float:
	return float(p.active.get(kind, {}).get(key, 0.0))

## Kuşanılan değişince: çıkan gücün izi silinir.
func refresh() -> void:
	if not p.has("son_ihtar"):
		_forget()
	if not p.has("imza_bekler") and owed > 0.0: # Kaputu çıkarmak borcu silmez.
		_settle(owed, "imza")
	if not p.has("adressiz"):
		_appear()
		_after = 0.0
		p.late.lend("adres", "hasar", 0.0)
	if _doors and not p.has("uc_kapi"):
		_shut()
	_doors = p.has("uc_kapi")
	if not p.has("geri_doner"):
		back = 0
	if p.has("son_sefer") != _cap:
		_cap = not _cap
		_set_term(3 if _cap else 0)

## Yeni bölge: ihtar, adres ve sayımlar baştan; bekleyen yara imzalanmış sayılır.
func clear() -> void:
	notices.clear()
	if owed > 0.0:
		_settle(owed * _num("imza_bekler", "pay"), "imza")
	_appear()
	hidden_wait = 0.0
	_after = 0.0
	p.late.lend("adres", "hasar", 0.0)
	back = 0
	_set_term(0)

func tick(delta: float, at: Vector3) -> void:
	if p.has("son_ihtar"):
		_collect(delta)
	if owed > 0.0:
		_wait_for_name(delta, at)
	_be_nowhere(delta, at)
	if term > 0:
		term_left -= delta
		if term_left <= 0.0:
			_set_term(2 if term == 1 else 0)
			did.emit("sefer_gecikti" if term == 2 else "sefer_bitti", at, {})

# --- Son ihtar: ilk darbe tebliğdir, süresi dolunca o ana dek kaybedilenin payı bir daha alınır ---

## Silah darbesi değmeden hemen önce.
func on_blow(i: int) -> void:
	if p.has("son_ihtar") and not p.swarm.mind[i].has("ihtar") and not p.swarm.mind[i].has("dokunulmaz"):
		_serve(i, 0.0)

func _serve(i: int, carried: float) -> void:
	var m: Dictionary = p.swarm.mind[i]
	if m.has("ihtar"):
		m["ihtar"]["borc"] += carried
		return
	m["ihtar"] = {"m": m, "at": p.swarm.pos[i], "hp": p.swarm.hp[i], "tam": float(m.get("tam", p.swarm.hp[i])), "borc": carried, "left": _num("son_ihtar", "sure"), "boss": p.swarm.defs[p.swarm.kind[i]].has("evre_esikleri")}
	notices.append(m["ihtar"])
	did.emit("ihtar", p.swarm.pos[i], {})

func _collect(delta: float) -> void:
	if notices.is_empty():
		return
	for n in notices:
		n["sag"] = false
	for i: int in p.swarm.count():
		if p.swarm.mind[i].has("ihtar"):
			var n: Dictionary = p.swarm.mind[i]["ihtar"]
			n["sag"] = true
			n["at"] = p.swarm.pos[i]
			n["borc"] += maxf(n["hp"] - p.swarm.hp[i], 0.0)
			n["hp"] = p.swarm.hp[i]
			n["left"] -= delta
	for n: Dictionary in notices.duplicate():
		if not n["sag"]: # Muhatap öldü: ihtar en yakındakine geçer. Kendi canından fazlasını devretmez.
			_drop(n)
			_pass(n["at"], minf(n["borc"] + maxf(n["hp"], 0.0), n["tam"]))
		elif n["left"] <= 0.0:
			_drop(n)
			for i: int in p.swarm.count():
				if is_same(p.swarm.mind[i], n["m"]):
					var due: float = n["borc"] * _num("son_ihtar", "oran")
					did.emit("tahsil", n["at"], {"miktar": due})
					if due >= p.swarm.hp[i] and not n["boss"]:
						_pass(n["at"], minf(n["borc"] + p.swarm.hp[i], n["tam"]), i)
					p.swarm.wound(i, due)
					break

func _drop(n: Dictionary) -> void:
	notices.erase(n)
	(n["m"] as Dictionary).erase("ihtar")

func _pass(from: Vector3, sum: float, skip := -1) -> void:
	var best := -1
	var gap := REACH
	for i: int in p.swarm.count():
		if i != skip and p.swarm.falling[i] <= 0.0 and not p.swarm.mind[i].has("gizli") and p.swarm.pos[i].distance_to(from) < gap:
			best = i
			gap = p.swarm.pos[i].distance_to(from)
	if best >= 0:
		_serve(best, sum)
		did.emit("devir", from, {"yer": p.swarm.pos[best]})

func _forget() -> void:
	for n: Dictionary in notices.duplicate():
		_drop(n)

## Kahraman yaralandı: yaralayanın ihtarı hükümsüzdür. Mermi ve boss darbesi sahibini söylemez; boss varsa onundur.
func on_hurt() -> void:
	if notices.is_empty() or p.vitals.raw <= 0.0:
		return
	var who: Dictionary = p.swarm.blow.get("kim", {})
	if who.is_empty() and p.swarm.boss_index() >= 0:
		who = p.swarm.mind[p.swarm.boss_index()]
	if who.has("ihtar"):
		var at: Vector3 = who["ihtar"]["at"]
		_drop(who["ihtar"])
		did.emit("hukumsuz", at, {})

# --- İmza bekler: yaranın çoğu yazılır; durup imzalarsan bir payı, süre dolarsa fazlası ödenir ---

func absorb(amount: float) -> float:
	if not p.has("imza_bekler"):
		return 0.0
	var part := amount * _num("imza_bekler", "oran")
	if owed <= 0.0:
		owed_left = _num("imza_bekler", "sure")
	owed += part
	pen = 0.0
	did.emit("yazilir", Vector3.INF, {"miktar": part})
	return part

func _wait_for_name(delta: float, at: Vector3) -> void:
	if p.vitals.hp <= 0.0:
		owed = 0.0
		return
	pen = pen + delta if p.still > 0.0 else 0.0
	owed_left -= delta
	if pen >= _num("imza_bekler", "dur"):
		_settle(owed * _num("imza_bekler", "pay"), "imza", at)
	elif owed_left <= 0.0:
		_settle(owed * (1.0 + _num("imza_bekler", "ceza")), "vade", at)

## İmzalanan borç öldürmez; süresi geçen öldürebilir.
func _settle(sum: float, how: String, at := Vector3.INF) -> void:
	owed = 0.0
	pen = 0.0
	if p.vitals.hp <= 0.0:
		return
	if how == "imza":
		p.vitals.hp = maxf(p.vitals.hp - sum, minf(p.vitals.hp, 1.0))
	else:
		var safe: float = p.vitals.invulnerable
		p.vitals.invulnerable = 0.0
		p.vitals.damage(sum, 0.0, true)
		p.vitals.invulnerable = maxf(p.vitals.invulnerable, safe)
	did.emit(how, at, {"miktar": sum})

# --- Adressiz: atılınca eski yerin adres olarak kalır, canavar oraya gider; ilk vuruş yerini belli eder ---

func _be_nowhere(delta: float, at: Vector3) -> void:
	hidden_wait = maxf(hidden_wait - delta, 0.0)
	if hidden > 0.0:
		hidden -= delta
		if hidden <= 0.0:
			_appear()
			p.late.lend("adres", "hasar", 0.0)
			did.emit("adres_belli", at, {})
	elif _after > 0.0:
		_after -= delta
		if _after <= 0.0:
			p.late.lend("adres", "hasar", 0.0)

func _appear() -> void:
	hidden = 0.0
	if p.swarm:
		p.swarm.decoy = Vector3.INF

## Atış ya da yetenek: ikisi de yerini belli eder.
func on_act(at: Vector3) -> void:
	if hidden > 0.0:
		_appear()
		_after = AFTER
		did.emit("adres_belli", at, {"vurdu": true})

# --- Üçüncü deneme: içinden atıldığın canavarın kapısını çalmış olursun ---

func on_dash(from: Vector3, to: Vector3) -> void:
	if p.has("adressiz") and hidden_wait <= 0.0:
		hidden = _num("adressiz", "sure")
		hidden_wait = _num("adressiz", "her")
		_after = 0.0
		p.swarm.decoy = from
		p.late.lend("adres", "hasar", _num("adressiz", "oran"))
		did.emit("adressiz", from, {"sure": hidden})
	if p.has("uc_kapi"):
		_knock(from, to)

func _knock(from: Vector3, to: Vector3) -> void:
	var opened: Array[Dictionary] = []
	for i: int in p.swarm.count():
		var at: Vector3 = p.swarm.pos[i]
		var near := Geometry2D.get_closest_point_to_segment(Vector2(at.x, at.z), Vector2(from.x, from.z), Vector2(to.x, to.z))
		if p.swarm.falling[i] > 0.0 or p.swarm.mind[i].has("gizli") or near.distance_to(Vector2(at.x, at.z)) > _num("uc_kapi", "yaricap") + p.swarm.girth(i):
			continue
		var m: Dictionary = p.swarm.mind[i]
		var calls := int(m.get("kapi", 0)) + 1
		if calls < 3:
			m["kapi"] = calls
			m["kapi_kat"] = 1.0 + calls * _num("uc_kapi", "basamak") # Kapısı çalınan huysuzlanır (swarm.gd: damage_of).
			did.emit("calinir", at, {"kez": calls})
		else:
			opened.append(m)
			did.emit("acilir", at, {"ilk": opened.size() == 1})
	if opened.is_empty():
		return
	for i: int in p.swarm.count(): # Açılan kapı, yakında çalınmış öbür kapıları da açar.
		var m: Dictionary = p.swarm.mind[i]
		if m.has("kapi") and not opened.any(func(o: Dictionary) -> bool: return is_same(o, m)) and p.swarm.pos[i].distance_to(to) <= _num("uc_kapi", "menzil"):
			opened.append(m)
			did.emit("acilir", p.swarm.pos[i], {"ilk": false})
	for m in opened:
		m.erase("kapi")
		m.erase("kapi_kat")
	p._later(0.16, _enter.bind(opened))
	if again.is_valid():
		again.call()

func _enter(opened: Array[Dictionary]) -> void:
	for i in range(p.swarm.count() - 1, -1, -1):
		if opened.any(func(m: Dictionary) -> bool: return is_same(m, p.swarm.mind[i])):
			p.swarm.Harm.afflict(p.swarm, i, "sersem", 1.0, _num("uc_kapi", "sersem"))
			p.swarm.hit(i, p.stats.value("hasar", _num("uc_kapi", "hasar")))

func _shut() -> void:
	for m: Dictionary in p.swarm.mind:
		m.erase("kapi")
		m.erase("kapi_kat")

# --- Geri dönen: her on ikinci ölü şampiyon olarak iade edilir ---

func on_kill(at: Vector3, data: Dictionary, fell: bool) -> void:
	if owed > 0.0 and p.has("imza_bekler"):
		owed *= 1.0 - _num("imza_bekler", "silinen")
		did.emit("silinir", at, {})
	if not p.has("geri_doner") or fell or data.has("ganimetsiz") or data.has("sampiyon") or data.has("evre_esikleri") or not data.has("id") or (data.get("yasak_ozellik", []) as Array).has("bolunen"):
		return
	back += 1
	if back < int(_num("geri_doner", "her")):
		return
	back = 0
	did.emit("iade", at, {"sure": COMES})
	p._later(COMES, _return.bind(at, data["id"]))

func _return(at: Vector3, id: String) -> void:
	if not p.has("geri_doner") or not p.swarm.ground.is_walkable(at) or not p.swarm.spawn(id, at, 0.0, -1, 1):
		return
	p.swarm.mind[-1].merge({"cesur": true, "iade": true}, true)
	did.emit("iade_kalkar", at, {})

# --- Son sefer: ilk yara süreyi başlatır; süre bitince gecikme cezası vardır ---

func on_struck(at: Vector3) -> void:
	if term == 0 and p.has("son_sefer"):
		_set_term(1)
		did.emit("sefer", at, {})

func _set_term(stage: int) -> void:
	term = stage
	term_left = _num("son_sefer", "sure") if stage == 1 else (_num("son_sefer", "gecikme") if stage > 1 else 0.0)
	p.late.lend("sefer", "hasar", _num("son_sefer", "oran") if stage == 1 else (-_num("son_sefer", "ceza") if stage == 2 else 0.0))
	p.late.lend("sefer", "hiz", _num("son_sefer", "hiz") if stage == 1 else 0.0)
