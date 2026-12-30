extends RefCounted
## Kahramanın seviyesi, tecrübesi ve nitelikleri (GDD 02, 14).

signal leveled
signal changed

const Stats := preload("res://game/scripts/player/stats.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const World := preload("res://game/scripts/core/world.gd")
const ATTRIBUTES := ["guc", "ceviklik", "canlilik", "enerji"]

var title := "" ## Oyuncunun verdiği ad.
var level := 1
var max_level := 15
var xp := 0.0
var points := 0 ## Dağıtılmamış nitelik puanı.
var skill_points := 0 ## Yetenek ağacı için (T-R08).
var spent := {"guc": 0, "ceviklik": 0, "canlilik": 0, "enerji": 0}

var waypoints: Array = ["MAP_009"] ## Bulunan geçit taşları.
var journey := preload("res://game/scripts/core/journey.gd").new() ## Boss, mektup, söz, son konak.
var reset_used := false ## Puanlar bir kez sıfırlanabilir (her denemede).
var difficulty := "normal" ## Hangi denemede (difficulty.gd).
var attempts: Array = ["normal"] ## Açılmış denemeler.

var rules := {} ## denge.json.
var stats: RefCounted
var health: RefCounted
var _owed_hp := 0.0 ## Azami can azalırken 1 canda kaldığı için düşülemeyen.
var base := {} ## Sınıfın taban can, mana, dolum değerleri.

func setup(class_data: Dictionary, denge: Dictionary, stat_sheet: RefCounted, vitals: RefCounted) -> void:
	base = class_data
	rules = denge
	stats = stat_sheet
	health = vitals
	max_level = maxi(int(denge["en_cok_seviye"]), int(Difficulty.value("seviye_siniri")))

func required() -> float:
	return float(rules["seviye_taban"]) + float(rules["seviye_carpan"]) * level * level

func gain(amount: float) -> void:
	if level >= max_level:
		return
	xp += amount
	var up := false
	while level < max_level and xp >= required():
		xp -= required()
		level += 1
		points += int(rules["nitelik_puani"])
		skill_points += 1
		up = true
	if level >= max_level:
		xp = 0.0
	if up:
		# Seviye atlayınca can ve mana dolar.
		health.heal(health.max_hp)
		health.mana = health.max_mana
		leveled.emit()
	changed.emit()

func spend(attribute: String) -> bool:
	if points <= 0 or not spent.has(attribute):
		return false
	points -= 1
	spent[attribute] += 1
	var effects: Dictionary = rules["nitelik"][attribute]
	for stat: String in effects:
		stats.add(stat, effects[stat])
	refresh()
	changed.emit()
	return true

## Dağıtılmış nitelikleri geri verir.
func reset_attributes() -> void:
	for attribute: String in spent:
		var effects: Dictionary = rules["nitelik"][attribute]
		for stat: String in effects:
			stats.add(stat, -float(effects[stat]) * int(spent[attribute]))
		points += int(spent[attribute])
		spent[attribute] = 0
	refresh()
	changed.emit()

## Azami değerler artınca mevcut can/mana da aynı miktar artar.
func refresh() -> void:
	var hp_gain: float = stats.value("can", base["can"]) - health.max_hp
	var mana_gain: float = stats.value("mana", base["mana"]) - health.max_mana
	health.max_hp += hp_gain
	health.max_mana += mana_gain
	if health.hp + hp_gain >= health.max_hp:
		_owed_hp = 0.0
	if hp_gain > 0.0: # Can azken çıkarılıp yeniden takılan eşya iyileştirmez: önce 1 canda silinen geri ödenir.
		var paid := minf(_owed_hp, hp_gain)
		_owed_hp -= paid
		hp_gain -= paid
	elif health.hp > 0.0:
		_owed_hp += maxf(1.0 - health.hp - hp_gain, 0.0)
	health.hp = clampf(health.hp + hp_gain, minf(health.hp, 1.0), health.max_hp)
	health.mana = clampf(health.mana + mana_gain, minf(health.mana, 0.0), health.max_mana) # Borç (Saatçi) eşya değişince silinmez.
	health.mana_regen = stats.value("mana_dolum", base["mana_dolum"])
	health.armor = stats.total("savunma") + float(base.get("savunma", 0.0)) # Şövalye zırhıyla doğar.
	for kind: String in ["fiziksel", "isik", "ates", "buz", "zehir"]:
		health.resist[kind] = clampf(stats.total("direnc_" + kind) + (stats.total("direnc_hepsi") + Difficulty.value("direnc_cezasi") if kind != "fiziksel" else 0.0), -1.0, float(rules["savas"]["direnc_en_cok"]))
