extends RefCounted
## Sınıfın kaynağı (GDD 18). Mana küresi herkeste aynı sayıdır (health.mana); burada yalnız o sınıfa özgü huy işler.
## Davranış CHR verisindeki `kaynak` alanlarından gelir: fener_yaninda (fener yakınında dolum katı), vurunca, hasar_alinca (düz kazanç),
## ocak_yaninda (ateş yakınında ya da yanarken saniyede eriyen; ocak_taban oranının altına inmez),
## borc {en_cok, can_orani, odeme_sn} (eksiye düşer, candan öder), toprak {en_cok, yaricap, sinif_carpan} (yakında ölen her canavar bir yük).

signal gained(amount: float) ## Vuruştan ya da yaradan gelen kaynak.
signal dug(at: Vector3) ## Yakında ölen canavardan sepete toprak geldi.

const LOOK := 0.3 ## Fener arama aralığı.
const HIT_GAP := 0.25 ## Aynı anda vurulan sürü kaynağı bir anda doldurmasın.
const NEAR := 4.0

var player: Node3D
var vitals: RefCounted
var swarm: RefCounted
var cfg := {}
var near_lamp := false
var soil := 0
var _look := 0.0
var _gap := 0.0
var _owed := 0.0

func setup(hero: Node3D, class_data: Dictionary, monsters: RefCounted) -> void:
	player = hero
	vitals = hero.health
	swarm = monsters
	cfg = class_data.get("kaynak", {})
	vitals.debt = float(cfg.get("borc", {}).get("en_cok", 0.0))
	if cfg.has("vurunca"):
		swarm.struck.connect(func(_at: Vector3, _amount: float) -> void:
			if _gap <= 0.0:
				_gap = HIT_GAP
				gain(float(cfg["vurunca"])))
	if cfg.has("hasar_alinca"):
		vitals.hurt.connect(func(amount: float) -> void:
			if amount > 0.5:
				gain(float(cfg["hasar_alinca"])))
	if cfg.has("toprak"):
		swarm.removed.connect(func(at: Vector3, _data: Dictionary, _fell: bool) -> void:
			if at.distance_to(player.position) <= float(cfg["toprak"]["yaricap"]):
				if soil < int(cfg["toprak"]["en_cok"]):
					dug.emit(at)
				add_soil(1))

func gain(amount: float) -> void:
	vitals.mana = minf(vitals.mana + amount, vitals.max_mana)
	gained.emit(amount)

func add_soil(count: int) -> void:
	soil = mini(soil + count, int(cfg.get("toprak", {}).get("en_cok", 0)))

## Biriken toprağı harcar; dönen: hasar çarpanı.
func take_soil() -> float:
	var out := 1.0 + float(cfg.get("toprak", {}).get("sinif_carpan", 0.0)) * soil
	soil = 0
	return out

func tick(delta: float) -> void:
	if cfg.is_empty() or vitals.hp <= 0.0:
		return
	_gap = maxf(_gap - delta, 0.0)
	if cfg.has("fener_yaninda") or cfg.has("ocak_yaninda"):
		_look -= delta
		if _look <= 0.0:
			_look = LOOK
			near_lamp = swarm.world != null and not swarm.world.light_near(player.position, NEAR).is_empty()
		if near_lamp and cfg.has("fener_yaninda"):
			vitals.mana = minf(vitals.mana + vitals.mana_regen * (float(cfg["fener_yaninda"]) - 1.0) * delta, vitals.max_mana)
		if cfg.has("ocak_yaninda") and (near_lamp or player.fx.has("yanik")):
			var least: float = minf(vitals.mana, vitals.max_mana * float(cfg.get("ocak_taban", 0.0)))
			vitals.mana = maxf(vitals.mana + float(cfg["ocak_yaninda"]) * delta, least)
	if vitals.debt > 0.0:
		_repay(delta)

## Borç `odeme_sn` içinde kapanır; her dakikanın bedeli candır, ama öldürmez.
func _repay(delta: float) -> void:
	if vitals.mana >= 0.0:
		_owed = 0.0
		return
	_owed = maxf(_owed, -vitals.mana)
	var part: float = minf(_owed / float(cfg["borc"]["odeme_sn"]) * delta, -vitals.mana)
	vitals.mana += part
	vitals.hp = maxf(vitals.hp - part * float(cfg["borc"]["can_orani"]), 1.0)
	vitals.changed.emit()
