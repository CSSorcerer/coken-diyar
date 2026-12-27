extends RefCounted
## Can ve dokunulmazlık.

signal changed
signal hurt(amount: float)
signal died

var max_hp := 1.0
var hp := 1.0
var invulnerable := 0.0

func setup(value: float) -> void:
	max_hp = value
	hp = value

## Dokunulmazlık sürerken hasar yok sayılır (force hariç).
func damage(amount: float, invuln: float, force := false) -> void:
	if hp <= 0.0 or (invulnerable > 0.0 and not force):
		return
	hp = maxf(hp - amount, 0.0)
	invulnerable = maxf(invulnerable, invuln)
	hurt.emit(amount)
	changed.emit()
	if hp <= 0.0:
		died.emit()

func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp)
	changed.emit()

func tick(delta: float) -> void:
	invulnerable = maxf(invulnerable - delta, 0.0)
