extends RefCounted
## Stat artışları toplanır, sonra bir kez çarpılır (GDD 01).

const MIN_COOLDOWN := 0.4

var bonus := {} ## Niteliklerden gelen artışlar.
var gear := {} ## Kuşanılan eşyalardan gelenler; her değişimde yeniden yazılır.

var brief := {} ## Yeteneklerin geçici artışları (skills/engine.gd).

func add(stat: String, amount: float) -> void:
	bonus[stat] = float(bonus.get(stat, 0.0)) + amount

func total(stat: String) -> float:
	return float(bonus.get(stat, 0.0)) + float(gear.get(stat, 0.0)) + float(brief.get(stat, 0.0))

func value(stat: String, base: float) -> float:
	var factor := 1.0 + total(stat)
	if stat == "bekleme":
		factor = maxf(factor, MIN_COOLDOWN)
	return base * factor
