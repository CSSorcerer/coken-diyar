extends RefCounted
## Kahramanın silah darbesi: kritik, öğe hasarı, canavarın direnci, can ve mana çalma (GDD 01, 05).

signal landed(at: Vector3, amount: float, crit: bool, element: String) ## Darbe canı düşürmeden hemen önce.

const Harm := preload("res://game/scripts/enemies/harm.gd")
const ELEMENTS := ["ates", "buz", "isik", "zehir"]

var cfg := {} ## denge.json: savas.
var stats: RefCounted
var vitals: RefCounted
var swarm: RefCounted
var powers: RefCounted
var rng := RandomNumberGenerator.new()

func crit_chance() -> float:
	return clampf(float(cfg["kritik_taban"]) + stats.total("kritik"), 0.0, float(cfg["kritik_en_cok"]))

func crit_scale() -> float:
	return float(cfg["kritik_kat"]) + stats.total("kritik_hasar")

## Eşyanın öğesi durum etkisine dönüşür (skills/status.gd); boss'un payı ve direnci orada düşülür.
## Ateş yakar, zehir yalnız zamanla işler, buz yavaşlatır ve birikince dondurur, ışık zayıflatır.
func brand(i: int, element: String, raw: float) -> void:
	var time := float(cfg[element + "_sure"])
	match element:
		"ates":
			Harm.afflict(swarm, i, "yanik", raw * float(cfg["ates_pay"]) / time, time)
		"zehir":
			Harm.afflict(swarm, i, "zehir", raw * float(cfg["zehir_pay"]) / time, time)
		"buz":
			Harm.afflict(swarm, i, "yavas", float(cfg["buz_yavas"]), time)
		"isik":
			Harm.afflict(swarm, i, "zayif", float(cfg["isik_zayiflik"]), time)

## Öğe hasarı düz sayıdır, nitelikle çarpılmaz. Her tür kendi direncinden geçer (harm.gd), sonra tek darbe olur.
func strike(i: int, shot: Dictionary) -> void:
	var at: Vector3 = swarm.pos[i]
	var amount: float = float(shot["damage"]) * (powers.scale(shot, i) if powers else 1.0)
	var crit := rng.randf() < crit_chance()
	if crit:
		amount *= crit_scale()
	amount = Harm.dealt(swarm, i, amount, "fiziksel")
	var main_element := ""
	var strongest := 0.0
	var found := {}
	for element: String in ELEMENTS:
		var raw: float = stats.total(element + "_hasar")
		if raw <= 0.0:
			continue
		found[element] = raw
		var through := Harm.dealt(swarm, i, raw, element)
		if element != "zehir":
			amount += through
		if through > strongest:
			strongest = through
			main_element = element
	for kind: String in shot.get("etki", {}): # Sınıf silahının kendi etkisi: [süreli hasarda darbenin payı / sn, ötekilerde düz güç; süre].
		Harm.afflict(swarm, i, kind, (float(shot["damage"]) if Harm.Status.rules()[kind].has("tur") else 1.0) * float(shot["etki"][kind][0]), float(shot["etki"][kind][1]))
	for element: String in found: # Etkiler bu darbeyi değil, sonrakileri güçlendirir.
		brand(i, element, found[element])
	if not swarm.mind[i].has("dokunulmaz"): # Canı gitmeyenden can emilmez.
		_drink(minf(amount, maxf(swarm.hp[i], 0.0)))
	if powers:
		powers.final.on_blow(i)
	landed.emit(at, amount, crit, main_element)
	swarm.wound(i, amount)
	if powers:
		powers.after_hit(at, amount)

func _drink(taken: float) -> void:
	var life: float = taken * minf(stats.total("can_calma"), float(cfg["calma_en_cok"]))
	if life > 0.0 and vitals.hp > 0.0:
		vitals.heal(life)
	var soul: float = taken * minf(stats.total("mana_calma"), float(cfg["calma_en_cok"]))
	if soul > 0.0:
		vitals.mana = minf(vitals.mana + soul, vitals.max_mana)

## Diken: değen canavar, vurduğunun bir payını kendisi yer (zırhtan önceki darbe üzerinden).
func thorns(at: Vector3, reach: float) -> void:
	var share: float = stats.total("yansitma")
	if share <= 0.0 or vitals.raw <= 0.0:
		return
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.falling[i] <= 0.0 and Vector2(swarm.pos[i].x - at.x, swarm.pos[i].z - at.z).length() <= reach + swarm.girth(i):
			swarm.hit(i, vitals.raw * share)
