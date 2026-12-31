extends RefCounted
## Perdelerin yolu (data/perdeler.json): konak, geçit taşları, arena, boss. `db`: Db düğümü (sınamada elle verilir).

const PATH := "res://data/perdeler.json"
const Models := preload("res://game/scripts/map/models.gd")
const Rim := preload("res://game/scripts/map/rim.gd")

static var _acts: Array = []
static var _extras: Array = []
static var _exponent := 0.0

static func all() -> Array:
	if _acts.is_empty():
		_acts = JSON.parse_string(FileAccess.get_file_as_string(PATH))["perdeler"]
	return _acts

## Ana yolun dışındaki bosslar (GDD 17 "Ek bosslar"); verisi gelmemiş olan listede yoktur.
static func extras(db: Node) -> Array:
	if _extras.is_empty():
		_extras = JSON.parse_string(FileAccess.get_file_as_string(PATH))["ek_bosslar"]
	return _extras.filter(func(e: Dictionary) -> bool: return db.has_id(e["boss"]) and db.has_id(e["harita"]))

## Bu bölge bir ek boss'un kendi yeriyse kaydı; değilse {}. Dairenin katı burada değildir (endgame/dead_office.gd yürütür).
static func extra_of(db: Node, map: String) -> Dictionary:
	for e: Dictionary in extras(db):
		if e["harita"] == map:
			return e
	return {}

static func act(n: int) -> Dictionary:
	return all()[clampi(n, 1, all().size()) - 1]

static func of_map(db: Node, map: String) -> int:
	return int(db.get_data(map).get("perde", 1)) if db.has_id(map) else 1

## Bölgenin hasar gücü (GDD 17, 19): 1. perdede güç, sonra güç^0,66; yoksa ileri bölgede iki darbede ölünür.
static func damage_power(map: Dictionary) -> float:
	var power := float(map["guc"])
	if int(map.get("perde", 1)) < 2 and power <= 1.0: # İlk iki bölge olduğu gibi; mahzen de öbür perdelerin eğrisindedir.
		return power
	if _exponent == 0.0:
		_exponent = float(JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["hasar_us"])
	return pow(power, _exponent)

## Perdenin kapısı: konağı; konak henüz veride yoksa ilk bölgesi (yol yarıda kalmaz, konak gelince kendiliğinden araya girer).
static func door(db: Node, n: int) -> String:
	var hub: String = act(n)["konak"]
	return hub if hub == "" or db.has_id(hub) else String(act(n)["ilk"])

## Bölgenin götürdüğü yer; henüz veride olmayan yere (son arena) merdiven konmaz.
static func leads(db: Node, map: Dictionary) -> String:
	var next: String = map.get("cikis", "")
	return next if db.has_id(next) else ""

## Oyunda açık mı: kapısı ve ilk bölgesi veride, ikisi de deneme değil.
static func is_open(db: Node, n: int) -> bool:
	if n < 1 or n > all().size():
		return false
	var plan := act(n)
	return [door(db, n), plan["ilk"]].all(func(id: String) -> bool: return id == "" or (db.has_id(id) and not db.get_data(id).has("deneme")))

## Geçit taşı olan duraklar: önce konak ("" köy), sonra açık bölgeler.
static func stops(db: Node, n: int) -> Array:
	var plan := act(n)
	return [plan["konak"]].filter(func(id: String) -> bool: return id == "" or db.has_id(id)) + (plan["gecitler"] as Array).filter(func(id: String) -> bool: return db.has_id(id) and not db.get_data(id).has("deneme"))

## Bu bölge bir perdenin arenasıysa o perde; değilse 0.
static func arena_of(map: String) -> int:
	for plan: Dictionary in all():
		if plan["arena"] == map:
			return int(plan["perde"])
	return 0

static func is_hub(map: String) -> bool:
	return map == "" or all().any(func(plan: Dictionary) -> bool: return plan["konak"] == map)

## Bölgenin listesi: `alan` dusmanlar, tuzaklar. Verisi henüz gelmemiş kimlik atlanır; hiçbiri yoksa `yedek` listesi.
static func living(db: Node, map: Dictionary, alan: String) -> Array:
	var here: Array = (map.get(alan, []) as Array).filter(func(id: String) -> bool: return db.has_id(id))
	return here if not here.is_empty() or not map.has(alan) else map.get("yedek", {}).get(alan, [])

static func boss_of(db: Node, map: Dictionary) -> String:
	var id: String = map.get("boss", "")
	return id if id == "" or db.has_id(id) else String(map.get("yedek", {}).get("boss", ""))

## Döşeme biçimi: bölgenin biçimi henüz yazılmadıysa takımının bilinen biçimi.
static func style(theme: Dictionary) -> String:
	var wanted: String = theme["duzen"]
	var known: bool = Rim.TALL.has(wanted) and (wanted != "arena" or Models.SETS.get(theme["takim"]) == "mezarlik")
	if known:
		return wanted
	var kit: String = Models.SETS.get(theme["takim"], "")
	return kit if Rim.TALL.has(kit) else "mezarlik"

## Bu yerde oturanlar, `konum`u o yere göre: köyde haritası olmayan kişiler, konakta planın yazdıkları.
static func residents(db: Node, id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var plan: Dictionary = {} if id == "" else db.get_data(id)
	for npc: String in db.registry:
		if not npc.begins_with("NPC_") or not db.has_id(npc):
			continue
		var data: Dictionary = db.get_data(npc)
		if data.get("harita", "") == id and not data.has("duraklar"):
			out.append(data)
		elif (plan.get("kisiler", []) as Array).has(npc):
			var spot: Array = plan["sandik"] if data["gorev"] == "sandik" else data.get("duraklar", {}).get(id, data["konum"])
			out.append(data.merged({"konum": spot}, true))
	return out
