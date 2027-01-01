extends RefCounted
## Adlı eşyaların, setlerin ve rün sözlerinin özel güçleri (GDD 05). `active`: tür -> veri (inventory.effects()).
## Sürüyü değiştiren her sonuç kuyruğa girer: darbe döngüsünün ortasında canavar silinmez.

signal wave(at: Vector3, radius: float, look: String) ## Halka biçimli patlama: ates | isik | buz | tas | koli
signal arc(from: Vector3, to: Vector3)
signal armed(at: Vector3, time: float) ## Bir şey birazdan patlayacak (hazırlık katmanı).
signal saved ## Son Nefes ölümü geri çevirdi.
signal frozen(at: Vector3)

const Harm := preload("res://game/scripts/enemies/harm.gd")
const Late := preload("res://game/scripts/combat/powers_late.gd")
const Final := preload("res://game/scripts/combat/powers_final.gd")
const AURA_EVERY := 0.25

var active := {}
var late := Late.new() ## Sonraki perdelerin güçleri.
var final := Final.new() ## Yalnız Hell'den düşen altı eşyanın güçleri.
var stats: RefCounted
var vitals: RefCounted
var swarm: RefCounted
var purse := Callable() ## Taşınan altın.
var rng := RandomNumberGenerator.new()
var harvest := 0 ## Hasat yığını.
var still := 0.0 ## Ne kadardır duruyor (sn).
var breath_wait := 0.0 ## Son Nefes'in kalan beklemesi.
var _harvest_left := 0.0
var _kills := 0
var _queue: Array[Dictionary] = []
var _aura := 0.0

func _init() -> void:
	late.p = self
	final.p = self

func has(kind: String) -> bool:
	return active.has(kind)

func _num(kind: String, key: String) -> float:
	return float(active.get(kind, {}).get(key, 0.0))

## Silah darbesinin özel çarpanı: artışlar toplanır, üçüncü vuruş en son çarpar.
func scale(shot: Dictionary, i := -1) -> float:
	var more := harvest * _num("hasat", "basamak")
	if has("durgun") and still >= _num("durgun", "sure"):
		more += _num("durgun", "hasar")
	if has("son_gayret") and vitals.hp <= vitals.max_hp * _num("son_gayret", "esik"):
		more += _num("son_gayret", "hasar")
	more += _num("kan_bedeli", "hasar")
	var out := (1.0 + more + late.more(i)) * late.times(shot)
	if has("her_ucuncu") and int(shot.get("sira", 0)) % 3 == 2:
		out *= _num("her_ucuncu", "kat")
	return out

func after_hit(at: Vector3, amount: float) -> void:
	if has("zincir") and rng.randf() < _num("zincir", "sans"):
		_later(0.06, _chain.bind(at, amount * _num("zincir", "oran")))
	if has("donduran") and rng.randf() < _num("donduran", "sans"):
		var i: int = swarm.first_within(at, 0.3)
		if i >= 0 and Harm.afflict(swarm, i, "donma", 1.0, _num("donduran", "sure")):
			frozen.emit(at)

## Vurulandan en yakındakine, ondan sonrakine sıçrar; aynı canavara iki kez vurmaz.
func _chain(from: Vector3, amount: float) -> void:
	var near: Array[Vector3] = swarm.nearest(from, _num("zincir", "menzil"), int(_num("zincir", "adet")) + 1)
	var at := from
	var left := int(_num("zincir", "adet")) # Vurulan öldüyse listede yoktur: fazladan birine sıçramasın.
	for spot in near:
		if left <= 0:
			return
		if spot.distance_to(from) < 0.3:
			continue
		var i: int = swarm.first_within(spot, 0.2)
		if i < 0:
			continue
		left -= 1
		arc.emit(at, spot)
		at = spot
		swarm.hit(i, amount)

## Her atışta: kan bedeli. Öldürmez, 1 canda durur.
func on_volley(at := Vector3.ZERO) -> void:
	final.on_act(at)
	if has("kan_bedeli") and vitals.hp > 1.0:
		vitals.hp = maxf(vitals.hp - _num("kan_bedeli", "can"), 1.0)

func on_kill(at: Vector3, data: Dictionary, fell: bool) -> void:
	if vitals.hp > 0.0 and stats.total("oldurme_can") > 0.0:
		vitals.heal(stats.total("oldurme_can"))
	late.on_kill(at)
	final.on_kill(at, data, fell)
	if has("hasat"):
		harvest = mini(harvest + 1, int(_num("hasat", "en_cok")))
		_harvest_left = _num("hasat", "sure")
	if has("patlayan_olu") and not fell and rng.randf() < _num("patlayan_olu", "sans"):
		var rank := 2 if data.get("benzersiz", false) else int(data.get("sampiyon", false))
		var full: float = swarm.full_hp(data["id"], rank) if data.has("id") else float(data["can"]) * float(swarm.RANKS[rank]["can"])
		if data.has("evre_esikleri"):
			full = float(data["can"]) * 0.1
		_blast(at, _num("patlayan_olu", "yaricap"), full * _num("patlayan_olu", "oran"), "ates", 0.35)
	if has("koli_yagmuru"):
		_kills += 1
		if _kills >= int(_num("koli_yagmuru", "her")):
			_kills = 0
			var near: Array[Vector3] = swarm.nearest(at, 9.0, 1)
			if not near.is_empty():
				_blast(near[0], _num("koli_yagmuru", "yaricap"), stats.value("hasar", _num("koli_yagmuru", "hasar")), "koli", 0.55)

func on_block(at: Vector3) -> void:
	if has("blok_dalgasi"):
		_blast(at, _num("blok_dalgasi", "yaricap"), stats.value("hasar", _num("blok_dalgasi", "hasar")), "tas", 0.05)

func on_dash(from: Vector3, to := from) -> void:
	final.on_dash(from, to)
	if has("atilma_kolisi"):
		_blast(from, _num("atilma_kolisi", "yaricap"), stats.value("hasar", _num("atilma_kolisi", "hasar")), "koli", 0.6)

func _blast(at: Vector3, radius: float, amount: float, look: String, wait: float) -> void:
	armed.emit(at, wait)
	_later(wait, func() -> void:
		wave.emit(at, radius, look)
		swarm.damage_area(at, radius, amount))

## Öldürecek darbede çağrılır; true ise kahraman ayakta kalır.
func cheat_death() -> bool:
	if not has("son_nefes") or breath_wait > 0.0:
		return false
	breath_wait = _num("son_nefes", "bekleme")
	vitals.hp = vitals.max_hp * _num("son_nefes", "can")
	saved.emit()
	return true

## Hasarın manadan ödenen payı.
func absorb(amount: float) -> float:
	if not has("mana_kalkani"):
		return final.absorb(amount)
	var part := minf(amount * _num("mana_kalkani", "oran"), maxf(vitals.mana, 0.0) * _num("mana_kalkani", "verim")) # Borçtaki mana (Saatçi) kalkan olmaz.
	vitals.mana -= part / _num("mana_kalkani", "verim")
	return part + final.absorb(amount - part)

func gold_armor() -> float:
	if not has("altin_zirh") or not purse.is_valid():
		return 0.0
	return minf(floorf(float(purse.call()) / _num("altin_zirh", "her")) * _num("altin_zirh", "savunma"), _num("altin_zirh", "en_cok"))

func _later(wait: float, action: Callable) -> void:
	_queue.append({"wait": wait, "do": action})

func clear() -> void:
	_queue.clear()
	late.clear()
	final.clear()
	harvest = 0
	still = 0.0

func tick(delta: float, at: Vector3, moving: bool) -> void:
	late.tick(delta, at)
	still = 0.0 if moving else still + delta
	final.tick(delta, at)
	breath_wait = maxf(breath_wait - delta, 0.0)
	_harvest_left -= delta
	if _harvest_left <= 0.0:
		harvest = 0
	# Yeni eklenen iş bir sonraki karede yapılır: zincirleme patlama tek karede bütün bölgeyi silmez.
	var ready: Array[Dictionary] = []
	for job in _queue:
		job["wait"] -= delta
		if job["wait"] <= 0.0:
			ready.append(job)
	for job in ready:
		_queue.erase(job)
		(job["do"] as Callable).call()
	_aura -= delta
	if _aura <= 0.0:
		_aura = AURA_EVERY
		_spread_aura(at)

func _spread_aura(at: Vector3) -> void:
	var reach := _num("solgun_cevre", "yaricap")
	if reach <= 0.0:
		return
	for i: int in swarm.count():
		if Vector2(swarm.pos[i].x - at.x, swarm.pos[i].z - at.z).length() <= reach:
			Harm.afflict(swarm, i, "solgun", _num("solgun_cevre", "yavas"), AURA_EVERY * 2.0)
