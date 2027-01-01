extends RefCounted
## Şampiyon ve benzersizlerin özellikleri (GDD 03). Sayılar `denge.json: ozellik`.
## hizli, zirhli, atesli, cagiran, isinlanan, aura, vampir, tas, bolunen.

const Late := preload("res://game/scripts/enemies/late_traits.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Brain := preload("res://game/scripts/enemies/brain.gd")
const ALL := ["hizli", "zirhli", "atesli", "cagiran", "isinlanan", "aura", "vampir", "tas", "bolunen"]
const LESSER := ["hizli", "zirhli", "atesli", "aura", "vampir", "bolunen"] ## Şampiyon bunlardan birini alır.
const LATE := ["buzlu", "zehirli", "yansitan", "kalkanli", "golgeli", "zamansiz", "ikiz"] ## Zorlukla gelenler (late_traits.gd, GDD 19).
const PLAIN := ["hizli", "zirhli", "atesli", "vampir", "buzlu", "zehirli", "zamansiz"] ## Cehennem'de sıradan canavarın alabildikleri.
## Birlikte olmaz: haksız ölüm olmasın. Ayna + ateş (mermisini kesen de yanar), ikiz + ışınlanan (iki yandan arkaya geçer),
## taahhüt + taş ve zırh + taş (vurulmaz olur), ayna + ikiz (iki ayna hiç boşluk bırakmaz), buz + ışınlanan (yavaşlatıp arkaya geçer).
const CLASH := {"zirhli": ["tas"], "tas": ["zirhli", "kalkanli"], "kalkanli": ["tas"], "hizli": ["isinlanan"], "isinlanan": ["hizli", "ikiz", "buzlu"],
	"yansitan": ["atesli", "ikiz"], "atesli": ["yansitan"], "ikiz": ["isinlanan", "yansitan"], "buzlu": ["isinlanan"]}

static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ozellik"]
	return _rules

static func pick(s: RefCounted, id: String, rank: int) -> Array:
	var out: Array = []
	if (rank == 0 and (Difficulty.value("siradan_ozel") <= 0.0 or s.defs[id].has("ganimetsiz") or s.rng.randf() >= Difficulty.value("siradan_ozel"))) or s.defs[id].has("evre_esikleri"):
		return out
	var pool: Array = PLAIN.duplicate() if rank == 0 else (ALL if rank == 2 else LESSER) + LATE.filter(Difficulty.allows)
	for ban: String in s.defs[id].get("yasak_ozellik", []):
		pool.erase(ban)
	for n in rank + int(Difficulty.value("ek_nitelik")) if rank > 0 else 1:
		var gift: String = pool[s.rng.randi_range(0, pool.size() - 1)]
		out.append(gift)
		pool.erase(gift)
		for ban: String in CLASH.get(gift, []):
			pool.erase(ban)
	return out

## Türün kendi adları varsa onlardan biri.
static func name_for(s: RefCounted, id: String) -> String:
	var own := int(s.defs[id].get("adlar", 0))
	if own > 0 and s.rng.randf() < 0.7:
		return s.tr("%s_TITLE_%d" % [id, s.rng.randi_range(1, own)])
	return s.tr("UI_UNIQUE_%d" % s.rng.randi_range(1, 6))

## Benzersizin yanındakiler onun adını taşır ve biraz daha dayanıklıdır.
static func follow(s: RefCounted, i: int, lord: String) -> void:
	s.mind[i]["efendi"] = lord
	s.hp[i] *= float(rules()["maiyet_can"])
	s.mind[i]["tam"] = s.hp[i]

## Arayüzde görünen ad.
static func full_name(s: RefCounted, i: int) -> String:
	if s.title[i] != "":
		return s.title[i]
	var plain: String = TranslationServer.translate(s.kind[i] + "_NAME")
	if s.mind[i].has("efendi"):
		return String(TranslationServer.translate("UI_THRALL")) % [s.mind[i]["efendi"], plain]
	if not s.traits[i].is_empty():
		return "%s · %s" % [plain, gifts(s, i)] if s.traits[i].size() > 1 else "%s %s" % [gifts(s, i), plain]
	return plain

## Özelliklerin adları.
static func gifts(s: RefCounted, i: int) -> String:
	return ", ".join((s.traits[i] as Array).map(func(gift: String) -> String: return TranslationServer.translate("UI_TRAIT_" + gift.to_upper())))

static func act(s: RefCounted, i: int, delta: float, hero: Vector3) -> void:
	Late.act(s, i, delta)
	var m: Dictionary = s.mind[i]
	for gift: String in s.traits[i]:
		match gift:
			"aura":
				m["aura"] = float(m.get("aura", 0.0)) - delta
				if m["aura"] <= 0.0:
					m["aura"] = 0.5
					for j: int in s.count():
						if j != i and s.pos[j].distance_to(s.pos[i]) <= float(rules()["aura_m"]):
							s.mind[j]["cosku"] = maxf(s.mind[j].get("cosku", 0.0), 0.8)
			"vampir":
				m["vampir"] = float(rules()["vampir"])
			"cagiran":
				m["cagri"] = float(m.get("cagri", 2.5)) - delta
				if m["cagri"] <= 0.0:
					m["cagri"] = float(rules()["cagri_sn"])
					_summon(s, i)
			"isinlanan":
				_blink(s, i, delta, hero)

## Efendi kendi türünden yavru çağırır; en çok birkaçı aynı anda durur.
static func _summon(s: RefCounted, i: int) -> void:
	var have := 0
	for j: int in s.count():
		have += int(s.mind[j].get("yavru", -1) == s.pack[i])
	for n in int(rules()["cagri_adet"]):
		var at: Vector3 = s.pos[i] + Vector3(1.6, 0, 0).rotated(Vector3.UP, s.rng.randf() * TAU)
		if have + n >= int(rules()["cagri_sinir"]) or not s.ground.is_walkable(at) or s.ground.is_blocked(at):
			continue
		if s.spawn(s.defs[s.kind[i]].get("yavru", "ENM_001"), at, 0.0, s.pack[i]):
			var j: int = s.count() - 1
			s.awake[j] = 1
			follow(s, j, s.title[i])
			s.mind[j]["yavru"] = s.pack[i]
			summoned(s, j)
	s.did.emit("cagri", s.pos[i], {"id": s.kind[i]})

## Çağrılanın ilk birkaçı ganimet ve tecrübe verir (bir öbekte `cagri_verim`), sonrakiler boştur: efendiyi sağ bırakıp yavrusunu biçmek sonsuz altın olmasın.
static func summoned(s: RefCounted, j: int) -> void:
	var p: Dictionary = Late.mould(s)
	var key := "cagrilan%d" % s.pack[j]
	p[key] = int(p.get(key, 0)) + 1
	if p[key] > int(rules()["cagri_verim"]):
		s.mind[j]["bos"] = true

## Uzaktaki kahramanın arkasında belirir; belireceği yer önceden kararır.
static func _blink(s: RefCounted, i: int, delta: float, hero: Vector3) -> void:
	var m: Dictionary = s.mind[i]
	if m.has("varis"):
		m["varis_sn"] -= delta
		if m["varis_sn"] <= 0.0:
			var to: Vector3 = m["varis"]
			m.erase("varis")
			if s.ground.is_walkable(to) and not s.ground.is_blocked(to):
				s.did.emit("isinlan", s.pos[i], {"yer": to})
				s.pos[i] = to
		return
	m["isin"] = float(m.get("isin", 1.5)) - delta
	if m["isin"] <= 0.0 and s.phase[i] == 0 and s.pos[i].distance_to(hero) > 3.5:
		m["isin"] = float(rules()["isin_sn"])
		var back: Vector3 = -s.hero_way.normalized() if s.hero_way.length() > 0.5 else (hero - s.pos[i]).normalized()
		m["varis"] = hero + back * 1.8
		m["varis_sn"] = float(rules()["isin_uyari_sn"])
		s.did.emit("uyari", m["varis"], {"ad": "varis", "yari": 0.8, "sure": m["varis_sn"]})

## Ölürken: ateş saçar; bölünecekse mirasçıların bilgisini döndürür.
static func dying(s: RefCounted, i: int, fell: bool) -> Dictionary:
	if Late.dying(s, i, fell) or fell:
		return {}
	s.Act2.dying(s, i)
	if s.traits[i].has("atesli"):
		Brain.burst(s, i)
	if s.traits[i].has("bolunen"):
		return {"id": s.kind[i], "yer": s.pos[i], "obek": s.pack[i], "can": s.mind[i]["tam"] * float(rules()["bolunme_can"]), "pay": estate(s, i)}
	return {}

## Bölünenin ödülü: tecrübesi parçalara eşit bölünür, ganimeti en son ölen parçadan bir kez düşer (K-31). Parça doğdukça `adet` artar.
static func estate(s: RefCounted, i: int) -> Dictionary:
	var m: Dictionary = s.mind[i]
	var empty: bool = m.has("kopya") or m.has("gitti") or m.has("bos")
	return {"adet": 0, "kalan": 0, "bos": empty, "tecrube": 0.0 if empty else float(s.defs[s.kind[i]]["tecrube"]) * float(s.RANKS[s.champion[i]]["tecrube"]) * s.power, "rutbe": s.champion[i]}

static func inherit(s: RefCounted, j: int, pay: Dictionary) -> void:
	pay["adet"] += 1
	pay["kalan"] += 1
	s.mind[j]["pay"] = pay

## Ölenin ödülüne payı işler. `bolundu`: ödülü parçalarında. `ganimet`: son parçanın bıraktığı, bölünmemiş canavarınki gibi.
static func portion(s: RefCounted, i: int, data: Dictionary) -> void:
	if s.mind[i].has("dagitti"):
		data.merge({"bolundu": true, "tecrube": 0.0}, true)
	var pay: Dictionary = s.mind[i].get("pay", {})
	if pay.is_empty():
		return
	pay["kalan"] -= 1
	data["tecrube"] = pay["tecrube"] / pay["adet"]
	if pay["bos"]:
		data["ganimetsiz"] = true
	elif pay["kalan"] > 0:
		data["bolundu"] = true
	else:
		data["ganimet"] = {"tecrube": pay["tecrube"]}
		if pay["rutbe"] > 0:
			data["ganimet"].merge({"sampiyon": true, "benzersiz": pay["rutbe"] == 2})

static func split(s: RefCounted, heir: Dictionary, data: Dictionary) -> void:
	if heir.is_empty():
		return
	for side: float in [-0.7, 0.7]:
		var at: Vector3 = heir["yer"] + Vector3(side, 0, 0)
		if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
			at = heir["yer"]
		if s.spawn(heir["id"], at, 0.0, heir["obek"]):
			var j: int = s.count() - 1
			s.awake[j] = 1
			s.hp[j] = heir["can"]
			s.mind[j].merge({"tam": heir["can"], "boy": 0.72, "cesur": true}, true)
			inherit(s, j, heir["pay"])
	if heir["pay"]["adet"] > 0:
		data.merge({"bolundu": true, "tecrube": 0.0}, true)
	s.did.emit("bolun", heir["yer"], {"id": heir["id"]})
