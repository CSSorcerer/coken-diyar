extends RefCounted
## Kahramanın silah darbesi: kritik, öğe hasarı, canavarın direnci, can ve mana çalma (GDD 01, 05).

signal landed(at: Vector3, amount: float, crit: bool, element: String) ## Darbe canı düşürmeden hemen önce.

const Ailments := preload("res://game/scripts/combat/ailments.gd")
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

## Canavarın direncinden geçen öğe hasarı. Ateşli benzersiz kendi ateşinden az yanar.
func passed(i: int, element: String, raw: float) -> float:
	var weak: Dictionary = swarm.defs[swarm.kind[i]].get("diren", {})
	var part := clampf(float(weak.get(element, 0.0)), -1.0, 0.9)
	if element == "ates" and swarm.traits[i].has("atesli"):
		part = maxf(part, 0.75)
	return raw * (1.0 - part)

## Öğe hasarı düz sayıdır, nitelikle çarpılmaz. Zehir anında vurmaz, zamanla işler.
func strike(i: int, shot: Dictionary) -> void:
	var at: Vector3 = swarm.pos[i]
	var amount: float = float(shot["damage"]) * (powers.scale(shot) if powers else 1.0)
	var crit := rng.randf() < crit_chance()
	if crit:
		amount *= crit_scale()
	var main_element := ""
	var strongest := 0.0
	for element: String in ELEMENTS:
		var raw: float = stats.total(element + "_hasar")
		if raw <= 0.0:
			continue
		var through := passed(i, element, raw)
		Ailments.apply(swarm.ail[i], element, through, cfg)
		if element != "zehir":
			amount += through
		if through > strongest:
			strongest = through
			main_element = element
	var taken: float = minf(amount, maxf(swarm.hp[i], 0.0))
	_drink(taken)
	landed.emit(at, amount, crit, main_element)
	swarm.hit(i, amount)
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

## Yanık ve zehir: bir canavarın hepsi tek sayıda toplanır.
func tick_ailments(delta: float, burn: bool) -> void:
	for i in range(swarm.count() - 1, -1, -1):
		if swarm.ail[i].is_empty():
			continue
		var lost := Ailments.step(swarm.ail[i], delta, burn)
		if lost > 0.0:
			swarm.hp[i] -= lost
			if swarm.hp[i] <= 0.0:
				swarm._remove(i, false)
