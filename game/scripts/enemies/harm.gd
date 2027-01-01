extends RefCounted
## Canavarın aldığı ve verdiği hasar: tür, direnç, özellik, durum etkisi (GDD 03, 04). `s`: sürü, `i`: sıra.

const Status := preload("res://game/scripts/skills/status.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const MOST := 0.75 ## Direncin üst sınırı.

static func boss(s: RefCounted, i: int) -> String:
	return "boss" if s.defs[s.kind[i]].has("evre_esikleri") else "canavar"

## Bir hasar türüne direnç; eksi değer zaaftır.
static func resist(s: RefCounted, i: int, type: String) -> float:
	var out := float((s.defs[s.kind[i]].get("direnc", {}) as Dictionary).get(type, 0.0))
	if type != "fiziksel" and out >= 0.0: # Zorluk: zaaf zaaf olarak kalır (GDD 19).
		out += Difficulty.value("canavar_direnc")
	if s.traits[i].has("tas"):
		out += 0.6 if type == "fiziksel" else 0.25
	if type == "ates" and s.traits[i].has("atesli"): # Kendi ateşinden az yanar.
		out = maxf(out, MOST)
	return clampf(out, -1.0, MOST)

## Vuruşun gerçekte götüreceği can.
static func dealt(s: RefCounted, i: int, amount: float, type: String) -> float:
	if s.traits[i].has("zirhli"):
		amount *= 0.6
	amount *= s.Late.guard(s, i)
	if type == "isik" and s.defs[s.kind[i]].has("isiga_bakar"):
		s.Act3.dazzle(s, i, s.defs[s.kind[i]]["isiga_bakar"])
	if s.Act3.exposed(s, i): # Yanan lambanın dibinde.
		amount *= float(s.defs[s.kind[i]]["isik_zaaf"][1])
	if s.mind[i].has("kabuk"): # Hamalın yükü önden geleni tutar.
		amount = s.Act3.Act4.shell(s, i, amount)
	if s.mind[i].has("okur") and s.packs.has(-9) and (s.mind[i]["yon"] as Vector3).dot(s.packs[-9]["yer"] - s.pos[i]) < 0.0: # Okuyan boss arkasını görmez.
		amount *= float(s.defs[s.kind[i]].get("arkadan", 1.0))
	if s.Moves.OWN.has(s.kind[i]): # Sıkışan makine, kapısı açık ev.
		amount *= s.Moves.OWN[s.kind[i]].open(s, i)
	return amount * (1.0 - resist(s, i, type)) * Status.weakness(s.fx[i])

static func afflict(s: RefCounted, i: int, kind: String, power: float, time: float, owed := 0.0) -> bool:
	if s.mind[i].has("heykel") or s.mind[i].has("bolunur") or (s.mind[i].has("sicrar") and kind in Status.HOLDS): # Heykel zaten buz; ayrılan cüruf yanarsa ayrılması bitmez; havadaki asılı kalmaz.
		return false
	time = s.Late.hold(s, i, kind, time)
	var guard := float((s.defs[s.kind[i]].get("etki_direnc", {}) as Dictionary).get(kind, 0.0))
	if s.champion[i] == 2 and kind in ["sersem", "korku", "donma"]:
		guard = maxf(guard, 0.5) # Benzersiz sürüklenmez.
	var fresh: bool = not s.fx[i].has(kind)
	if not Status.apply(s.fx[i], kind, power, time, boss(s, i), guard, owed):
		return false
	if s.mind[i].has("hamle") and Status.stopped(s.fx[i]): # Sersemleyen hamlesini yarıda bırakır.
		s.Moves.cancel(s, i)
	if fresh and kind in ["sersem", "donma"]:
		s.Act3.Act4.stunned(s, i)
	if fresh:
		s.did.emit("etki_" + kind, s.pos[i], {"id": s.kind[i]})
	return true

## Gerçekten yol alıyor mu? Kanama yalnız yürüyeni hızlı tüketir (SKL_045). Ekran dışında uyuyan birkaç karede bir yürür, kısa duraksama sayılmaz.
static func _walks(s: RefCounted, i: int, delta: float) -> bool:
	var m: Dictionary = s.mind[i]
	var step: Vector3 = s.pos[i] - m.get("kan_yer", s.pos[i])
	m["kan_yer"] = s.pos[i]
	m["kan_dur"] = 0.0 if Vector2(step.x, step.z).length() > 0.3 * delta else float(m.get("kan_dur", 1.0)) + delta
	return m["kan_dur"] < 0.15

## Süreli hasarı işler; canavar ölürse false. Dokunulmaz olanın etkisi sürer, canı gitmez.
static func tick(s: RefCounted, i: int, delta: float) -> bool:
	var hurt := Status.tick(s.fx[i], delta, s.fx[i].has("kanama") and _walks(s, i, delta))
	for type: String in hurt if not s.mind[i].has("dokunulmaz") else {}:
		var amount: float = hurt[type] * (1.0 - resist(s, i, type))
		s.hp[i] -= amount
		s.struck.emit(s.pos[i], amount)
	if s.hp[i] <= 0.0:
		s._remove(i, false)
		return false
	return true

## Bu karedeki en ağır darbeyi hatırlar: türü ve bırakacağı etki buradan okunur.
static func heavier(s: RefCounted, best: float, amount: float, how: Dictionary, who := {}) -> float:
	if amount <= best:
		return best
	s.blow = {"tur": how.get("tur", "fiziksel"), "etki": how.get("etki", {}), "kim": who}
	return amount

## Değme hasarı. `degme`: ağır vuran boss'un gövdesine sürtünmenin payı.
static func touch(s: RefCounted, i: int, best: float) -> float:
	if s.mind[i].has("gizli") or s.mind[i].has("heykel") or s.mind[i].has("durur") or Status.stopped(s.fx[i]):
		return best
	s.mind[i]["degdi"] = true
	return heavier(s, best, s.damage_of(i) * float(s.defs[s.kind[i]].get("degme", 1.0)), s.Late.bite(s, i, s.defs[s.kind[i]].get("vurus", {})), s.mind[i])

## Darbe kahramana işler: hasar türüyle, etki torbasına, vampir geri beslenir.
static func strike_hero(player: Node3D, s: RefCounted, amount: float, invuln: float) -> void:
	var h: RefCounted = player.health
	if not player.is_dashing(): # Bulut ve çağrı: darbe değildir, dokunulmazlık tutmaz; atılan kurtulur.
		for how: Dictionary in s.breath:
			for kind: String in how:
				player.afflict(kind, float(how[kind][0]) * (s.damage_power if Status.rules()[kind].has("tur") else 1.0), float(how[kind][1]))
		if s.tug != Vector3.ZERO:
			player.push = s.tug
	s.breath.clear()
	if amount <= 0.0 or player.is_dashing() or h.invulnerable > 0.0:
		return
	amount *= 1.0 + float((player.fx.get("isaret", {}) as Dictionary).get("guc", 0.0)) # "Teslim edilemedi" damgası: o sürerken her darbe daha ağır.
	if player.guard.is_valid() and player.guard.call(amount, s.blow):
		h.invulnerable = maxf(h.invulnerable, invuln)
		return
	if not h.damage(amount, invuln, false, s.blow.get("tur", "fiziksel")):
		return # Boşa giden darbe ne etki bırakır ne vampiri besler.
	for kind: String in s.blow.get("etki", {}):
		var e: Array = s.blow["etki"][kind]
		player.afflict(kind, float(e[0]) * (s.damage_power if Status.rules()[kind].has("tur") else 1.0), float(e[1]))
	var who: Dictionary = s.blow.get("kim", {})
	if who.has("vampir"):
		who["sifa"] = float(who.get("sifa", 0.0)) + amount * float(who["vampir"])
