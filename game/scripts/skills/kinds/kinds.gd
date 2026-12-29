extends RefCounted
## Yeni yetenek türlerinin ve ek alanların tek kapısı (GDD 18). engine.gd ve engine_live.gd tanımadıkları türü buraya sorar.
## Yeni tür = bu klasöre bir dosya (cast, step, close) + LIST'e bir satır. Ek alanlar: patla_yaricap, cikar, iyilestir, kalkan_oran, cagrilara, iz_etki, kor.
## `w`: engine.gd, `s`: yetenek verisi, `e`: yaşayan parça.

const Field := preload("res://game/scripts/skills/kinds/alan.gd")
const Mates := preload("res://game/scripts/skills/kinds/yoldas.gd")
const Ring := preload("res://game/scripts/skills/kinds/aura.gd")
const Breath := preload("res://game/scripts/skills/kinds/nefes.gd")
const Rattle := preload("res://game/scripts/skills/kinds/kiskirt.gd")
const Larder := preload("res://game/scripts/skills/kinds/kiler.gd") ## Ek alanlar: azalt, olmez, bitince, seker, donmusa_carpan...
const Nine := preload("res://game/scripts/skills/kinds/nine.gd") ## `tunel` ve toprak, gömme, engel, diriltme alanları.
const Clock := preload("res://game/scripts/skills/kinds/saatci.gd") ## Geri dönen ibre, kurulan yay, dev çark, duran an, yankı, geri sarma.
const LIST := {"tunel": Nine, "ibre": Clock, "kur": Clock, "cark": Clock, "durus": Clock, "geri": Clock, "alan": Field, "yoldas": Mates, "aura": Ring, "nefes": Breath, "kiskirt": Rattle}
const SUMMONS := ["yoldas", "cagir"] ## `cagri_hasar` bunları büyütür.
const TRAPS := ["kapan", "mayin", "taret"] ## `tuzak_hasar` bunları büyütür.

static func cast(w: RefCounted, id: String, s: Dictionary, from: Vector3, spot: Vector3, way: Vector3) -> void:
	if LIST.has(s["davranis"]):
		LIST[s["davranis"]].cast(w, id, s, from, spot, way)

## false dönerse parça biter.
static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	return LIST[e["tur"]].step(w, e, delta, hero) if LIST.has(e["tur"]) else true

static func close(w: RefCounted, e: Dictionary, why: String) -> void:
	if LIST.has(e["tur"]):
		LIST[e["tur"]].close(w, e, why)
	elif e["tur"] == "mermi" and (why == "bit" or e.has("patla")) and w.book.skills[e["id"]].has("patla_yaricap"):
		_burst(w, e)

## Bölge değişince kalanlar: süresiz yandaşlar kahramanla gelir.
static func stays(e: Dictionary) -> bool:
	return e["tur"] == "yoldas" and not e["gecici"] and e["left"] == INF

## Yeteneğin türünden gelen hasar artışı: öğe yüzdesi, çağrı ve tuzak hasarı.
static func boost(stats: RefCounted, s: Dictionary) -> float:
	var out: float = 1.0 + stats.total(s.get("hasar_turu", "fiziksel") + "_yuzde")
	if s.get("davranis", "") in SUMMONS or s.has("kurma"):
		out *= 1.0 + stats.total("cagri_hasar")
	elif s.get("davranis", "") in TRAPS:
		out *= 1.0 + stats.total("tuzak_hasar")
	return out

## Patlayan mermi: çevresine vurur, şansı varsa içinden yandaş çıkar.
static func _burst(w: RefCounted, e: Dictionary) -> void:
	var radius: float = w.book.reach(e["id"], "patla_yaricap")
	w.strike(e["id"], e["pos"], radius, e["hasar"])
	w.book.acted.emit("patla", Vector3(e["pos"].x, 0, e["pos"].z), {"id": e["id"], "yari": radius})
	w.book.landed.emit(e["pos"], radius, "koli")
	hatch(w, e["id"], e["pos"])

## `cikar`: {birim, sans, adet, sure}: geçici yandaşlar.
static func hatch(w: RefCounted, id: String, at: Vector3) -> void:
	var gift: Dictionary = w.book.skills[id].get("cikar", {})
	if not gift.is_empty() and randf() < float(gift.get("sans", 1.0)):
		Mates.guests(w, id, gift, at)

## Halka vuruşunun ardından: iyileştirme (kahraman ve yandaşlar) ve çıkan yandaşlar.
static func after_nova(w: RefCounted, id: String, from: Vector3) -> void:
	var s: Dictionary = w.book.skills[id]
	if s.has("iyilestir"):
		w.book.vitals.heal(w.book.vitals.max_hp * w.n(id, "iyilestir"))
		for e: Dictionary in w.live:
			if e["tur"] == "yoldas":
				Mates.mend(w, e)
	hatch(w, id, from)
	Nine.heave(w, id, from, w.book.reach(id))
	Clock.after_nova(w, id, from)
	if s.has("donmusa_carpan"):
		Larder.shatter(w, id)
	if s.has("kiskirt"):
		Rattle.begin(w, id, from)

## Süzülürken dökülen ağır tüyler: kısa ömürlü küçük alan.
static func trail(w: RefCounted, id: String, at: Vector3) -> void:
	var last: Dictionary = {}
	for e: Dictionary in w.live:
		if e["tur"] == "alan" and e["id"] == id:
			last = e
	if last.is_empty() or (last["pos"] as Vector3).distance_to(at) > 1.1:
		w.live.append({"tur": "alan", "id": id, "pos": Vector3(at.x, 0, at.z), "left": w.n(id, "iz_sure", 3.0), "yas": 0.0, "sonraki": 0.05, "uyari": 0.0, "iz": true})

## Güçlenmeyle gelen perde: hasarı canın önünde karşılar.
static func veil(w: RefCounted, id: String, entry: Dictionary) -> void:
	Larder.arm(w, id, entry)
	Clock.arm(w, id)
	var share: float = w.n(id, "kalkan_oran")
	if share <= 0.0:
		return
	entry["perde"] = w.book.vitals.max_hp * share
	entry["perde_tam"] = entry["perde"]
	guarded(w)
	if w.book.skills[id].has("cagrilara"):
		for e: Dictionary in w.live:
			if e["tur"] == "yoldas":
				e["perde"] = e["tam"] * share * 2.0

static func guarded(w: RefCounted) -> void:
	w.book.vitals.ward = ward.bind(w)

## Darbenin karşılanan kısmı: önce azaltan yetenekler, sonra perde, en son kahramanın önüne geçen büyük yandaş.
static func ward(amount: float, w: RefCounted) -> float:
	var left := Larder.lessen(w, amount)
	for e: Dictionary in w.live:
		if e["tur"] == "guclen" and float(e.get("perde", 0.0)) > 0.0:
			var taken := minf(e["perde"], left)
			e["perde"] -= taken
			left -= taken
			w.book.acted.emit("perde", w.book.player.position if w.book.player else Vector3.ZERO, {"id": e["id"], "kalan": e["perde"]})
	return Nine.defy(w, amount, amount - left + Mates.shelter(w, left))

## Kahramanın darbeden kaçınma şansı: eşya ve yetenek (`kacinma`) ile içinde durulan `kor` alan.
static func unseen(w: RefCounted, hero: Vector3) -> float:
	var out: float = w.book.stats.total("kacinma")
	for e: Dictionary in w.live:
		if e["tur"] == "alan" and w.book.skills[e["id"]].has("kor") and (e["pos"] as Vector3).distance_to(hero) < w.book.reach(e["id"]) + 0.4:
			out = maxf(out, float(w.book.skills[e["id"]]["kor"]) + w.book.stats.total("kacinma"))
	return minf(out, 0.6)
