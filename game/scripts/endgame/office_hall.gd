extends RefCounted
## Dairenin her beşinci katı rastgele oda değil Ayıklama Makinesi'nin salonudur (GDD 17 "Ek bosslar", MAP_020 `kademe.salon`): MAP_030 aynı kat
## gücüyle kurulur, kat yalnız makine durunca biter. Salonda işleyemeyen şerh kenara konur: şeritlerin altından karo düşmez, kül görüşü kapamaz.

const Floor := preload("res://game/scripts/endgame/office_floor.gd")

var here := false ## Bulunulan kat salon mu.
var boss := ""
var door := -1.0 ## Merdivenin açılmasına kalan süre; makinenin son sahnesi bölünmez.

static func due(n: int, cfg: Dictionary) -> bool:
	return cfg.has("salon") and n > 0 and n % int(cfg["salon"]["her"]) == 0

## Salonun o kattaki hâli: haritanın kopyası, dairenin gücü ve kat çarpanı.
static func plan(office: Dictionary, hall: Dictionary, n: int) -> Dictionary:
	var cfg: Dictionary = office["kademe"]
	return hall.duplicate(true).merged({"kat": n, "guc": office["guc"], "kat_guc": Floor.strength(n, cfg),
		"esya_seviyesi": mini(int(office["esya_seviyesi"]) + (n - 1) * int(cfg["seviye_art"]), int(cfg["seviye_en_cok"]))}, true)

func enter(n: int, cfg: Dictionary, map: Dictionary) -> void:
	here = due(n, cfg)
	boss = map.get("boss", "") if here else ""
	door = -1.0

## Kesilen canavar kattan düşülür mü? Salonda çağrılan memurlar sayılmaz.
func counts(data: Dictionary) -> bool:
	return not here or data["id"] == boss

## Son sahne bitti mi? Bir kez doğru döner.
func opens(delta: float) -> bool:
	if door < 0.0:
		return false
	door -= delta
	return door < 0.0

## Bu katta gerçekten işleyen şerhler; ödülü öbürleri de verir.
func working(active: Array, cfg: Dictionary) -> Array:
	return active.filter(func(id: String) -> bool: return cfg["salon"]["serh"].has(id)) if here else active

## Şeritler okunurken yeni patlama kurulmaz: altın şeride kaçan, orada fitile basmasın.
static func quiet(swarm: RefCounted) -> bool:
	var b: Dictionary = swarm.packs.get(preload("res://game/scripts/enemies/sorting_engine.gd").KEY, {})
	return b.is_empty() or (b["altin"] as Array).is_empty()

## Boss'un adı ekranın üstündeyken şerit onun altına iner.
func shift(swarm: RefCounted) -> float:
	return 112.0 if here and swarm.boss_index() >= 0 else 0.0
