extends RefCounted
## Can, mana ve dokunulmazlık.

signal changed
signal hurt(amount: float)
signal died

var max_hp := 1.0
var hp := 1.0
var invulnerable := 0.0
var max_mana := 0.0
var mana := 0.0
var mana_regen := 0.0
var resist := {} ## Hasar türü -> direnç (0-0.75; eksi: zaaf). Eşyadan `direnc_<tür>` (hero.gd).
var armor := 0.0 ## Darbeden düşülür; en az %25'i geçer.

func setup(value: float) -> void:
	max_hp = value
	hp = value

## Dokunulmazlık sürerken hasar yok sayılır.
func damage(amount: float, invuln: float, pierce := false, kind := "fiziksel") -> void:
	if hp <= 0.0 or invulnerable > 0.0:
		return
	if not pierce:
		amount *= 1.0 - clampf(float(resist.get(kind, 0.0)), -1.0, 0.75)
		# Zırh, büyülü darbeyi yarım keser.
		amount = maxf(amount - armor * (1.0 if kind == "fiziksel" else 0.5), amount * 0.25)
	hp = maxf(hp - amount, 0.0)
	invulnerable = maxf(invulnerable, invuln)
	hurt.emit(amount)
	changed.emit()
	if hp <= 0.0:
		died.emit()

func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp)
	changed.emit()

func setup_mana(value: float, regen: float) -> void:
	max_mana = value
	mana = value
	mana_regen = regen

## Yeterli mana varsa harcar.
func spend(cost: float) -> bool:
	if mana < cost:
		return false
	mana -= cost
	return true

func tick(delta: float) -> void:
	invulnerable = maxf(invulnerable - delta, 0.0)
	mana = minf(mana + mana_regen * delta, max_mana)
