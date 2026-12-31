extends RefCounted
## Kırılabilir süslerin dayanımı (GDD 15): darbe gelir, süs sallanır, eğilir, kırılır; mum söner, fener korkar.
## Kırılışın kendisi collapse.gd'de. Kayıtlar painted.props'ta durur: bölge yeniden kurulunca hepsi sıfırlanır.

const Collapse := preload("res://game/scripts/wreck/collapse.gd")
const Painted := preload("res://game/scripts/map/painted.gd")
const BIG := ["sutun", "sutun_kirik", "melek", "agac", "lahit", "duvar", "buz_sutun", "kadran", "disli"] ## Yalnız ağır darbe yıkar.
const OWN := {"sarkit": "kristal", "midye_kume": "midye", "cekmece_dolap": "dolap", "mektup_sepeti": "sepet"} ## Parça -> dayanım türü.
const NEARBY := 1.9 ## Darbe yarıçapının bu katına kadar fener sallanır, mum titrer.
const HEAVY := 40.0 ## Bundan güçlü darbe büyük yapının dibini çatlatır.

var w: Node3D ## ruin.gd
var flames: Array[Dictionary] = [] ## Titreyen ya da sönen alevler.

func clear() -> void:
	flames.clear()

## Süsün dayanım türü; kırılmıyorsa "".
static func kind_of(prop: Dictionary) -> String:
	var part: String = prop["tur"]
	if part in ["sutun", "sutun_kirik", "melek", "agac", "lahit", "mumlar", "fener", "kitabe", "posta_kutusu", "buz_sutun"]:
		return part
	if OWN.has(part):
		return OWN[part]
	var head := part.get_slice("_", 0)
	if part in ["boru_dikey", "numara_makinesi", "kadran_cam", "disli_orta"] or part.begins_with("mektup_yigini"): # Ocak ve kule (collapse_brass.gd).
		return head
	return head if head in ["duvar", "mezar", "vazo", "mantar", "kristal"] and not part.ends_with("kirik") and not part.begins_with("mantar_dev") else ""

## Bölgenin içinde, ayakta duran karodaki süsler.
func near(at: Vector3, radius: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var painted: Node3D = w.room.painted
	var from: Vector2i = painted.layers.cell_of(at - Vector3(radius, 0, radius))
	var to: Vector2i = painted.layers.cell_of(at + Vector3(radius, 0, radius))
	for y in range(maxi(from.y, 0), mini(to.y, w.room.grid.height - 1) + 1):
		for x in range(maxi(from.x, 0), mini(to.x, w.room.grid.width - 1) + 1):
			for prop: Dictionary in painted.props.get(Vector2i(x, y), []):
				if not prop.has("kirik") and kind_of(prop) != "" and _stands(prop):
					out.append(prop)
	return out

func _stands(prop: Dictionary) -> bool:
	return w.room.is_walkable(prop["at"]) or w.room.is_blocked(prop["at"])

func gap(prop: Dictionary, at: Vector3) -> float:
	return maxf(Vector2(prop["at"].x - at.x, prop["at"].z - at.z).length() - (0.75 if kind_of(prop) in BIG else 0.2), 0.0)

## Alan darbesi. `from`: darbenin geldiği yer; süs ondan uzağa devrilir. `light`: büyük yapıyı yıkamaz.
func strike(at: Vector3, radius: float, force: float, from := Vector3.INF, light := false) -> void:
	w.stamps.poke(at, radius)
	for prop in near(at, radius * NEARBY + 1.0):
		var d := gap(prop, at)
		if d <= radius:
			hit(prop, force * (1.0 - 0.35 * d / radius), _away(prop, at if from == Vector3.INF else from), light)
		elif d <= radius * NEARBY:
			startle(prop, _away(prop, at))

func _away(prop: Dictionary, from: Vector3) -> Vector3:
	var way := Vector3(prop["at"].x - from.x, 0, prop["at"].z - from.z)
	return way.normalized() if way.length() > 0.05 else Vector3.RIGHT.rotated(Vector3.UP, w.rng.randf() * TAU)

func hit(prop: Dictionary, force: float, way: Vector3, light := false) -> void:
	var kind := kind_of(prop)
	var big := kind in BIG
	if prop.has("kirik") or prop.has("yikiliyor"):
		return
	var face: Vector3 = prop["at"] - way * (0.55 if big else 0.1) + Vector3(0, 0.9 if big else 0.4, 0)
	if big and light:
		w.chips(face, 2, -way)
		return
	prop["can"] = float(prop.get("can", w.cfg["can"][kind])) - force
	if prop["can"] <= 0.0:
		prop["yikiliyor"] = true
		Collapse.run(w, prop, kind, way)
		return
	# Dayandı: yonga, toz ve kalıcı eğilme. Bir sonraki darbede yıkılacağı görünür.
	w.chips(face, 5 if big else 3, -way)
	w.heard.emit("yonga", prop["at"])
	var worn: float = 1.0 - prop["can"] / float(w.cfg["can"][kind])
	if big:
		w.puffs.dust(face, 2, 0.7, -way, 0.35)
		if not prop.has("catlak") and force >= HEAVY:
			prop["catlak"] = true
			w.crack(prop["at"] + way * 0.9)
		w.topple.sway(prop["parca"], prop["at"], way, 0.02, 0.6, 0.055 * worn if kind != "duvar" else 0.0)
	elif kind == "fener":
		startle(prop, way)
	else:
		w.topple.sway(prop["parca"], prop["at"], way, 0.05, 0.5, 0.12 * worn)

## Yakına düşen darbe: fener sallanır ve alevi kısılır; mumun yarısı söner.
func startle(prop: Dictionary, way: Vector3) -> void:
	match kind_of(prop):
		"fener":
			w.topple.sway(prop["parca"], prop["at"], way, 0.06, 1.7)
			_flame(prop, 1.7, false)
			w.heard.emit("fener_sallanir", prop["at"])
		"mumlar":
			if w.rng.randf() < 0.5:
				snuff(prop)
			else:
				_flame(prop, 1.2, false)

## Mum söner: hale gider, ince duman kalır.
func snuff(prop: Dictionary) -> void:
	if prop.has("sonuk"):
		return
	prop["sonuk"] = true
	w.heard.emit("mum_soner", prop["at"])
	w.puffs.smoke(_tip(prop))
	w.room.painted.layers.remove(prop["hale"])

func _tip(prop: Dictionary) -> Vector3:
	if prop.has("dustu"):
		return prop["dustu"] # Kırık fenerin alevi yerdeki yağdadır.
	return (prop["parca"]["yer"] as Transform3D) * (Painted.FLAME if kind_of(prop) == "fener" else Painted.CANDLE)

## `dying`: devrilen fenerin alevi; birkaç kez parlar ve söner.
func _flame(prop: Dictionary, life: float, dying: bool) -> void:
	for f in flames:
		if is_same(f["prop"], prop):
			f["t"] = 0.0
			f["life"] = life
			f["dying"] = f["dying"] or dying
			return
	if not prop.has("sonuk") and prop.has("hale"):
		flames.append({"prop": prop, "t": 0.0, "life": life, "dying": dying, "size": prop["hale"]["durus"].get_scale().x})

func douse(prop: Dictionary, life: float) -> void:
	_flame(prop, life, true)

func tick(delta: float) -> void:
	for n in range(flames.size() - 1, -1, -1):
		var f := flames[n]
		var prop: Dictionary = f["prop"]
		if prop.has("sonuk"):
			flames.remove_at(n)
			continue
		f["t"] += delta
		var t: float = clampf(f["t"] / f["life"], 0.0, 1.0)
		var jump := 0.5 + 0.5 * sin(f["t"] * 31.0) * sin(f["t"] * 17.0 + 1.0)
		var power := (1.0 - t * t) * (0.45 + 0.8 * jump) if f["dying"] else lerpf(0.35 + 0.6 * jump, 1.0, t * t)
		# Karosu düşmekteyse alev de onunla iner (painted.draw).
		var at := _tip(prop)
		w.room.painted.layers.move(prop["hale"], Transform3D(Basis.from_scale(Vector3.ONE * maxf(f["size"] * power, 0.01)), at))
		if prop.has("lamba"):
			prop["lamba"]["guc"] = power
			prop["lamba"]["yer"] = at
			prop["lamba"]["kayma"] = at - w.room.painted.layers.center(prop["hucre"])
		if t >= 1.0:
			flames.remove_at(n)
			if f["dying"]:
				_die(prop)

func _die(prop: Dictionary) -> void:
	prop["sonuk"] = true
	w.heard.emit("alev_soner", prop["at"])
	w.room.painted.layers.remove(prop["hale"])
	w.puffs.smoke(prop["lamba"]["yer"] if prop.has("lamba") else _tip(prop), 0.55)
	if prop.has("lamba"):
		prop["lamba"]["sonuk"] = true
		prop["lamba"]["acik"] = false

## Kahramanın mermisi: küçük süsü kırıp geçer, sütundan yonga koparır.
func bolt(shot: Dictionary) -> void:
	if not w.alive:
		return
	w.stamps.poke(shot["pos"], 0.2)
	for prop in near(shot["pos"], 0.5):
		if gap(prop, shot["pos"]) < 0.3 and not is_same(shot.get("carpti"), prop):
			shot["carpti"] = prop
			hit(prop, w.cfg["guc"]["mermi"], (shot["vel"] as Vector3).normalized(), true)
			w.heard.emit("isik_tahtaya" if kind_of(prop) in ["agac", "posta_kutusu"] else "isik_tasa", shot["pos"])
