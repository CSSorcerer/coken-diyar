extends RefCounted
## Dünyanın hâli (GDD 19 "Dünyada ne değişir", 16 "Sonlar"): kaçıncı deneme, kaç teslim, hangi son. Sayılar data/dunya.json.
## Yalnız görüntü ve söz değişir; ilk denemede hiçbir çağıranın gördüğü değişmez. Gök: map/theme.gd, göz: boya.gdshaderinc `goz_altin`,
## köy: town/life_koy.gd, konaktakiler: town/settlement.gd ve say_lines.gd, koli: player/parcel_marks.gd, açılış menüsü: ui/menu_scene.gd.

const TIERS := ["normal", "kabus", "cehennem"]
const GREEN := Color(0.24, 1.0, 0.6) ## Yolda kalmışın mührü.
const GOLD := Color(1.0, 0.74, 0.26) ## Varmak.

static var tier := 0 ## Kahramanın denemesi, 0-2.
static var done := 0 ## Kaç kez teslim etti.
static var son := "" ## "teslim", "iade" ya da "".
static var bosses := 0 ## Bu denemede yenilenler.
static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dunya.json"))
	return _data

## Sahne kurulmadan önce: kayıttaki kahramanın dünyası. Denemenin kimliğini döndürür (main.gd).
static func wake(save: GDScript) -> String:
	var hero: Dictionary = save.read().get("kahraman", {})
	var id: String = save.active_tier()
	save.bind()
	learn(id, hero.get("yolculuk", {}))
	return id

## `road`: kahramanın yolculuğu (journey.gd) ya da kayıttaki sözlüğü.
static func learn(id: String, road: Variant) -> void:
	tier = maxi(TIERS.find(id), 0)
	var told: Variant = road.get("deneme")
	done = int(told) if told != null else 0
	var end: Variant = road.get("son")
	son = end if end != null else ""
	var fell: Variant = road.get("boss" if road is Dictionary else "bosses")
	bosses = (load("res://game/scripts/core/acts.gd") as GDScript).all().filter(func(plan: Dictionary) -> bool: return fell.has(plan["boss"])).size() if fell is Array else 0 # Ek boss köyü büyütmez.
	RenderingServer.global_shader_parameter_set("goz_altin", gold())

## Dünyanın adı: "" ilk deneme, "1", "1b", "2", "teslim", "iade".
static func mood() -> String:
	if son != "":
		return son
	if tier == 0:
		return "1" if done >= 2 else "" # İkinci teslimden sonra ufuk her denemede açıktır.
	return "1b" if tier == 1 and done >= 2 else str(tier)

static func state() -> Dictionary:
	return data()["haller"].get(mood(), {})

## Güvenli yer bu değişince yeniden kurulur (settlement.gd).
static func mark() -> String:
	return "%s:%d:%d:%d" % [mood(), tier, done, bosses]

# --- Gök ve ışık ---

## Bölgenin görünümü, dünyanın bu hâliyle. Değişen bir şey yoksa verilen sözlüğün kendisi döner.
static func dress(look: String, theme: Dictionary) -> Dictionary:
	var now := state()
	var village := look == "kasaba" and people_saved() > 0
	if (now.is_empty() or float(theme["gok"]["ay"]) == 0.0) and not village:
		return theme
	var out := theme.duplicate(true)
	if village: # Köyde her varışta biraz daha ışık (GDD 16).
		out["fener"]["guc"] = float(out["fener"]["guc"]) * (1.0 + float(data()["koy_isik"]) * mini(people_saved(), 8))
	if now.is_empty():
		return out
	var dawn := Color(now["tan_renk"] as String)
	var sky: Dictionary = out["gok"]
	sky["tan"] = now["tan"]
	sky["tan_renk"] = now["tan_renk"]
	sky["gunes"] = now["gunes"]
	sky["acik"] = now["acik"]
	sky["ay"] = float(sky["ay"]) * float(now["ay_boy"])
	sky["ay_yer"] = [sky["ay_yer"][0], float(sky["ay_yer"][1]) - float(now["ay_alcak"])]
	if float(sky["ay"]) == 0.0: # Ayın halesi de gider.
		sky["isilti"] = "000000"
	var warm := float(now["isin"])
	for spot: Array in [[out["ortam"], "renk"], [out["ay"], "renk"], [out["sis"], "renk"], [out["sis"], "ton"], [out, "ucurum"], [out, "derin_renk"], [sky, "alt"], [sky, "bulut"], [sky, "uzak"]]:
		spot[0][spot[1]] = _blend(spot[0][spot[1]], dawn, warm * (1.0 if spot[1] != "alt" else 0.7))
	out["ortam"]["guc"] = float(out["ortam"]["guc"]) * float(now["isik"])
	out["ay"]["guc"] = float(out["ay"]["guc"]) * float(now["isik"])
	out["fener"]["guc"] = float(out["fener"]["guc"]) * float(now.get("fener", 1.0)) # Gün ışığında fener sönük kalır.
	return out

## Işık şiddeti eski renginde kalır, tonu tana döner.
static func _blend(hex: String, to: Color, share: float) -> String:
	var from := Color(hex)
	var tone := to * (maxf(from.get_luminance(), 0.08) / maxf(to.get_luminance(), 0.01))
	return from.lerp(Color(minf(tone.r, 1.0), minf(tone.g, 1.0), minf(tone.b, 1.0)), share).to_html(false)

# --- Canavar ---

## Yeşil gözdeki altının payı (0-1).
static func gold() -> float:
	return float(state().get("goz", 0.0))

static func eye() -> Color:
	return GREEN.lerp(GOLD, gold())

## Ölünce göz bu kadar kat uzun parlar.
static func linger() -> float:
	return float(state().get("kor", 1.0))

# --- Köy, konak, söz ---

## Şimdiye dek yenilen bosslar: her biri köye bir kişi döndürür.
static func people_saved() -> int:
	return maxi(done * 4, tier * 4 + bosses)

static func population() -> int:
	return int(data()["nufus"]) + people_saved()

## Köye her yeni varışta eklenen süs: Hüsnü'nün sergisine o perdenin malı, düşen uca bir fener.
static func extras(place: String) -> Array:
	var out: Array = []
	if place == "":
		for row: Array in (data()["koy_sus"] as Array).slice(0, people_saved()):
			out += row
	return out

## Yerin süsleri, dünyanın bu hâliyle: eklenenler ve sönen lambalar (Kuyubaşı'nın rafı, vardiya bitince).
static func furniture(place: String, props: Array) -> Array:
	var gone: Array = data()["sonen"].get(place, []) if bosses >= 3 or son != "" else []
	return props.filter(func(row: Array) -> bool: return not (row[0] == "isik" and gone.has([float(row[1]), float(row[2])]))) + extras(place)

## Kahraman bu denemede başka bir sayfa okuyorsa onun anahtarı: ACT_2_OPEN -> ACT_2_OPEN_3.
static func page(key: String) -> String:
	var own := "%s_%d" % [key, tier + 1]
	return own if tier > 0 and TranslationServer.translate(own) != own else key

## Kişinin bu hâle özel sözünün soneki: "T2", "T3", "TESLIM", "IADE"; ilk denemede "".
static func voice() -> String:
	return son.to_upper() if son != "" else ("T%d" % (tier + 1) if tier > 0 else "")

## Elif eve gitti mi? Verdiği iş sürüyorsa bitene dek bekler.
static func girl_gone(quest: String) -> bool:
	return son != "" and not quest in ["aktif", "hazir"]
