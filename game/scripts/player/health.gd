extends RefCounted
## Can, mana ve dokunulmazlık.

signal changed
signal hurt(amount: float)
signal died
signal blocked(amount: float) ## Kalkan darbeyi bütünüyle tuttu.
signal dodged(amount: float) ## Darbe boşa gitti.

const RESIST_MOST := 0.75 ## Hiçbir tür bundan çok azalmaz (denge.json: savas.direnc_en_cok ile aynı).

var max_hp := 1.0
var hp := 1.0
var invulnerable := 0.0
var max_mana := 0.0
var mana := 0.0
var mana_regen := 0.0
var resist := {} ## Hasar türü -> direnç (eksi: zaaf). Eşyadan `direnc_<tür>` ve `direnc_hepsi` (hero.gd).
var armor := 0.0 ## Darbeden düşülür; en az %25'i geçer.
var extra_armor := 0.0 ## Özel güçten gelen savunma.
var hp_regen := 0.0 ## Yalnız eşyadan gelir.
var block := 0.0 ## Kalkanın tutma şansı.
var recovery := 0.0 ## Darbeden sonraki dokunulmazlığı uzatır.
var raw := 0.0 ## Son darbenin zırhtan önceki hâli (diken hasarı bunu yansıtır).
var absorb := Callable() ## Hasarın başka yerden ödenen payı (mana kalkanı).
var ward := Callable() ## Yeteneğin perdesi ve siper olan yandaş (skills/kinds/kinds.gd): karşılanan miktar.
var dodge := 0.0 ## Darbeden kaçınma şansı.
var debt := 0.0 ## Kaynak bu kadar eksiye düşebilir (player/resource.gd).
var cheat := Callable() ## Ölümcül darbede: true ise ayakta kalır.
var rng := RandomNumberGenerator.new()

func setup(value: float) -> void:
	max_hp = value
	hp = value

## Dokunulmazlık sürerken hasar yok sayılır. Darbe değdiyse true: kaçınılan ve bloklanan darbe etki bırakmaz.
func damage(amount: float, invuln: float, pierce := false, kind := "fiziksel") -> bool:
	if hp <= 0.0 or invulnerable > 0.0:
		return false
	raw = 0.0 # Düşmek darbe değildir: eski darbenin dikeni yeniden vurmaz.
	if not pierce:
		if invuln > 0.0 and dodge > 0.0 and rng.randf() < dodge:
			invulnerable = invuln * 0.6
			dodged.emit(amount)
			return false
		if invuln > 0.0 and block > 0.0 and rng.randf() < block: # Süreli hasar kalkana takılmaz.
			invulnerable = invuln * 0.6
			blocked.emit(amount)
			return false
		raw = amount if invuln > 0.0 else 0.0
		amount *= 1.0 - clampf(float(resist.get(kind, 0.0)), -1.0, RESIST_MOST)
		# Zırh, büyülü darbeyi yarım keser.
		amount = maxf(amount - (armor + extra_armor) * (1.0 if kind == "fiziksel" else 0.5), amount * 0.25)
		if absorb.is_valid():
			amount -= absorb.call(amount)
		if ward.is_valid():
			amount -= ward.call(amount)
			if amount <= 0.01: # Hepsi karşılandı: yara yok.
				invulnerable = maxf(invulnerable, invuln * 0.6)
				return true
	hp = maxf(hp - amount, 0.0)
	invulnerable = maxf(invulnerable, invuln * (1.0 + recovery))
	if hp <= 0.0 and cheat.is_valid():
		cheat.call()
	hurt.emit(amount)
	changed.emit()
	if hp <= 0.0:
		died.emit()
	return true

func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp)
	changed.emit()

func setup_mana(value: float, regen: float) -> void:
	max_mana = value
	mana = value
	mana_regen = regen

## Yeterli mana varsa harcar.
func spend(cost: float) -> bool:
	if mana + debt < cost:
		return false
	mana -= cost
	return true

func tick(delta: float) -> void:
	invulnerable = maxf(invulnerable - delta, 0.0)
	mana = minf(mana + mana_regen * delta, max_mana)
	if hp_regen > 0.0 and hp > 0.0:
		hp = minf(hp + hp_regen * delta, max_hp)
