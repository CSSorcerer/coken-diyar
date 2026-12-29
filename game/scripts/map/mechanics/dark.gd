extends "res://game/scripts/map/mechanics/kind.gd"
## Karanlık (GDD 17): fenerlerin bir kısmı sönüktür. Ulak yanında bir an durunca fitili kendi feneriyle tutuşturur; vurulup sönen de yeniden yanar.
## Hazırlık: alev kısılır. An: söner. Çevre: görüş daralır, karanlıkta gözler açılır. İz: is lekesi. Ses: fitil cızırtısı.

const Settings := preload("res://game/scripts/core/settings.gd")
const BARE := "fener_sonuk"

var lamps: Array[Dictionary] = [] ## {"sus", "yan": yakma ilerlemesi}
var gloom := 0.0 ## 0 aydınlık, 1 zifirî.
var _eyes: Array[Dictionary] = []
var _eye_wait := 3.0

func settle() -> void:
	var painted: Node3D = land.room.painted
	if painted == null:
		return
	for list: Array in painted.props.values():
		for prop: Dictionary in list:
			if prop["tur"] == "fener" and prop.has("lamba") and land.inside(prop["at"]):
				lamps.append({"sus": prop, "yan": 0.0})
	if lamps.is_empty():
		return
	var full: Mesh = painted.layers.Models.mesh("%s:fener" % painted.layers.kit)
	var bare := ArrayMesh.new() # Alevi olmayan fener: parlayan yüzeyi çıkarılmış.
	for n in full.get_surface_count():
		if full.surface_get_material(n) is ShaderMaterial:
			bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, full.surface_get_arrays(n))
			bare.surface_set_material(0, full.surface_get_material(n))
			break
	painted.layers.define(BARE, bare, null, true)
	# İlk fener hep yanar; sönükler dağınıktır.
	var out: int = roundi(lamps.size() * (1.0 - float(cfg["fener_oran"])))
	var order := range(1, lamps.size())
	for n in mini(out, order.size()):
		var k: int = rng.randi_range(0, order.size() - 1)
		_douse(lamps[order.pop_at(k)]["sus"])

func _douse(prop: Dictionary) -> void:
	prop["sonuk"] = true
	prop["lamba"]["sonuk"] = true
	prop["lamba"]["acik"] = false
	land.room.painted.layers.remove(prop["hale"])
	_dress(prop, BARE)

func _dress(prop: Dictionary, part: String) -> void:
	var layers: Node3D = land.room.painted.layers
	var stands: Transform3D = prop["parca"]["yer"]
	layers.remove(prop["parca"])
	prop["parca"] = layers.add(part, stands.origin, stands.basis, Color.WHITE, prop["hucre"])
	prop["ciplak"] = part == BARE

func _light(prop: Dictionary) -> void:
	var layers: Node3D = land.room.painted.layers
	prop.erase("sonuk")
	prop["lamba"].erase("sonuk")
	prop["lamba"]["acik"] = true
	prop["lamba"]["guc"] = 1.0
	_dress(prop, "fener")
	prop["hale"] = layers.add("hale", prop["lamba"]["yer"], Basis.from_scale(Vector3.ONE * 3.4), Color.WHITE, prop["hucre"])
	land.say("fitil_tutusur", prop["at"])
	land.did.emit("fener_yandi", prop["at"], {})
	var s: Node3D = land.stage()
	if s:
		s.flash(prop["lamba"]["yer"], Color(1.0, 0.7, 0.35), 3.2, 0.6, 7.0)
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, prop["lamba"]["yer"], 8, 2.0, 0.8, 0.13, Color(1.0, 0.75, 0.35), 1.0, 5.0)

func clear() -> void:
	lamps.clear()
	_eyes.clear()
	left()

func lit_near(at: Vector3) -> float:
	var best := INF
	for lamp: Dictionary in land.room.painted.lanterns:
		if lamp["acik"]:
			best = minf(best, land.flat(lamp["yer"], at))
	return best

func affects(at: Vector3) -> Dictionary:
	return {"karanlik": true} if land.room.painted and lit_near(at) > float(cfg["aydinlik"]) else {}

func tick(delta: float) -> void:
	if land.room.painted == null:
		return
	var hero: Vector3 = land.player.position
	for one in lamps:
		var prop: Dictionary = one["sus"]
		if prop.has("kirik") or not prop.has("sonuk"):
			continue
		if not prop.get("ciplak", false): # Savaşta söndü: is lekesi kalır, camı kararır.
			_dress(prop, BARE)
			land.say("fener_soner", prop["at"])
			var s: Node3D = land.stage()
			if s:
				s.sprites.mark(Sprites.PUFFRING, prop["at"], 1.3, 40.0, Color(0.05, 0.04, 0.05, 0.8))
		if land.flat(prop["at"], hero) < float(cfg["yakma_yaricap"]):
			if one["yan"] == 0.0:
				land.say("fitil", prop["at"])
			one["yan"] += delta / float(cfg["yakma_sn"])
			if one["yan"] >= 1.0:
				one["yan"] = 0.0
				_light(prop)
		else:
			one["yan"] = 0.0
	gloom = move_toward(gloom, 1.0 if lit_near(hero) > float(cfg["aydinlik"]) else 0.0, delta * 0.8)
	_dim()
	_eye_wait -= delta
	if _eye_wait <= 0.0 and gloom > 0.7:
		_eye_wait = rng.randf_range(3.0, 7.0)
		var spot := hero + Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(PI, TAU)) * rng.randf_range(7.0, 10.0)
		_eyes.append({"at": spot + Vector3(0, rng.randf_range(0.5, 1.5), 0), "t": 0.0, "sure": rng.randf_range(1.4, 2.6)})

## Ortam ışığı ve kahramanın fenerinin menzili karanlıkla daralır (atmosphere.gd bölge değişince temelini yeniden yazar).
func _dim() -> void:
	if land.main == null or not land.active():
		return
	var theme: Dictionary = land.room.painted.theme
	var env: Environment = (land.main.get_node("Ortam") as WorldEnvironment).environment
	env.ambient_light_energy = float(theme["ortam"]["guc"]) * lerpf(1.0, float(cfg["ortam_kat"]), gloom)
	var share: float = 0.75 if Settings.quality() < 1 else 0.24 # atmosphere.gd apply_quality ile aynı pay.
	(land.main.get_node("Isik") as DirectionalLight3D).light_energy = share * float(theme["ay"]["guc"]) * lerpf(1.0, float(cfg["ortam_kat"]) * 0.6, gloom)
	var s: Node3D = land.stage()
	if s and s.lamp:
		s.lamp.omni_range = lerpf(8.5, float(cfg["gorus"]) + 1.0, gloom) * _sight()

func left() -> void:
	gloom = 0.0
	var s: Node3D = land.stage()
	if s and s.lamp:
		s.lamp.omni_range = 8.5 * _sight()

## Yirmi dördüncü lamba görüşü açar.
func _sight() -> float:
	return 1.0 + (land.player.stats.total("gorus") if land.player.stats else 0.0)

func draw(s: Node3D, delta: float) -> void:
	for one in lamps:
		if one["yan"] > 0.0: # Ulağın feneri fitile değer: kıvılcım, sonra küçük alev.
			var tip: Vector3 = one["sus"]["lamba"]["yer"]
			s.sprites.now(Sprites.GLOW, Sprites.FACE, tip, 0.3 + 0.7 * one["yan"], 0.0, Color(1.0, 0.6, 0.25, 0.8), 1.0)
			if s.rng.randf() < 0.3:
				s.sprites.burst(Sprites.SPARK, Sprites.FACE, tip, 1, 1.4, 0.5, 0.08, Color(1.0, 0.8, 0.4), 1.0, 6.0)
	for n in range(_eyes.size() - 1, -1, -1): # Işıksız yerde bakan gözler: sayılmaz, yaklaşınca yoktur.
		var e := _eyes[n]
		e["t"] += delta
		if e["t"] > e["sure"] or gloom < 0.3:
			_eyes.remove_at(n)
			continue
		var open := 0.0 if fposmod(e["t"], 1.1) > 1.0 else sin(e["t"] / e["sure"] * PI)
		for side: float in [-0.09, 0.09]:
			s.sprites.now(Sprites.GLOW, Sprites.FACE, e["at"] + Vector3(side, 0, 0), 0.11, 0.0, Color(1.0, 0.72, 0.3, open), 1.0)
