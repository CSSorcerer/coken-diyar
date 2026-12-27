extends RefCounted
## Stat artışları toplanır, sonra bir kez çarpılır (GDD 01).

const MIN_COOLDOWN := 0.4

var bonus := {}

func add(stat: String, amount: float) -> void:
	bonus[stat] = float(bonus.get(stat, 0.0)) + amount

func value(stat: String, base: float) -> float:
	var factor := 1.0 + float(bonus.get(stat, 0.0))
	if stat == "bekleme":
		factor = maxf(factor, MIN_COOLDOWN)
	return base * factor
