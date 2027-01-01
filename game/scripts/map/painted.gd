extends Node3D
## Boyanmış bölge (GDD 08): kırık karolar, süsler, ot, uzak katmanlar ve hava. Ayarlar data/gorunum.json'da.

const Theme_ := preload("res://game/scripts/map/theme.gd")
const Layers := preload("res://game/scripts/map/layers.gd")
const Air := preload("res://game/scripts/map/air.gd")
const Grass := preload("res://game/scripts/map/grass.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Dial := preload("res://game/scripts/map/dial.gd")
const FLAME := Vector3(0.62, 2.14, 0) ## Fenerin alevi, direğe göre.
const CANDLE := Vector3(0, 0.3, 0)

var room: Node3D
var look := "" ## Görünümün adı.
var theme: Dictionary
var layers := Layers.new()
var lanterns: Array[Dictionary] = [] ## {"yer": alev, "acik": bool, "hucre": karo, "guc": titreme çarpanı}
var props := {} ## Hücre -> süs kayıtları (yıkım: wreck/breakables.gd).
var rng := RandomNumberGenerator.new()
var _air := Air.new()
var _grass := 0 ## Ekili otun sıklığı (ayar).
var _lamp_at := {} ## Hücre -> o karodaki fenerler.

func setup(owner_room: Node3D, look_id: String) -> void:
	room = owner_room
	look = look_id
	theme = Theme_.dressed(look)
	rng.seed = 11
	add_child(layers)
	layers.kit = theme["takim"]
	layers.tile_size = room.tile_size
	layers.origin = room.tile_center(0)
	add_child(_air)
	_air.setup(theme, Vector2(room.grid.width, room.grid.height) * room.tile_size * 0.5)
	var halo := QuadMesh.new()
	halo.size = Vector2.ONE
	layers.define("hale", halo, Air.shader("hale"))
	var grid: RefCounted = room.grid
	var ground: String = theme.get("zemin", "zemin") # `kadran`: camdan saat (son arena).
	if ground == "kadran":
		Dial.ready_floor(layers)
	var twins: Dictionary = theme.get("zemin_es", {}) # Gösterişli karonun düz eşi ve payı: desen yinelenmesin.
	for i: int in grid.state.size():
		if grid.state[i] != TileGrid.BOSLUK:
			var x: int = i % grid.width
			var y: int = i / grid.width
			var part := "%s_%d" % [ground, posmod(y, 4) * 4 + posmod(x, 4)]
			if twins.has(part) and rng.randf() < float(twins[part][1]):
				part = twins[part][0]
			layers.add(theme.get("mekanik", {}).get(part, part), room.tile_center(i), Basis.IDENTITY) # Kulenin karosunda kor yerine çark var.
	_build_towers()
	if theme["ot"]["oran"] > 0.0:
		layers.define("ot", Grass.tuft(), Air.shader("ot"))
		_grass = Grass.Graphics.level("ot")
		Grass.plant(self)
		add_to_group("goruntu")

## Yalnız ot sıklığı değişince: ot yeniden ekilir.
func apply_quality() -> void:
	if _grass != Grass.Graphics.level("ot"):
		_grass = Grass.Graphics.level("ot")
		Grass.replant(self)

func cell(i: int) -> Vector2i:
	return Vector2i(i % room.grid.width, i / room.grid.width)

## Karo sarsılır, düşer, geri gelir: üstündeki süs, ot ve fener onunla gider.
func draw(i: int, pos: Vector3, shown: bool, heat: float) -> void:
	var at := cell(i)
	layers.follow(at, pos, shown, heat)
	for lamp: Dictionary in _lamp_at.get(at, []):
		lamp["acik"] = shown and not lamp.has("sonuk")
		lamp["yer"] = pos + lamp["kayma"]

## Sis içinde dev kuleler: kamerayla birlikte ağır ağır kayar, hep ufukta kalır.
func _build_towers() -> void:
	var far := Node3D.new()
	far.name = "Kuleler"
	add_child(far)
	for n in 3:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = (layers.Models.lean if Grass.Settings.quality() == 0 else layers.Models.mesh).call("%s:kule_%d" % [theme["takim"], n])
		var plan: Dictionary = theme["kule"]
		var count := int(plan["adet"])
		mm.instance_count = count
		for k in count:
			var x := (k - count * 0.5 + 0.5 + n * 0.35) * 119.0 / count + rng.randf_range(-3, 3)
			var tilt := Basis(Vector3.UP, rng.randf()) * Basis.from_euler(Vector3(0, 0, rng.randf_range(-0.06, 0.06)))
			mm.set_instance_transform(k, Transform3D(tilt, Vector3(x, float(plan["y"]) - n * 2.0, float(plan["z"]) - n * 7.0 - rng.randf() * 4.0)))
			mm.set_instance_color(k, Color.WHITE)
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.lod_bias = [0.12, 0.5, 1.0][Grass.Settings.quality()] # Sisin içindeki karaltı: düşükte sade ağ yeter.
		far.add_child(node)

## Süsleri yerleştirir: [parça, x, z, dönüş (derece), ölçek?, y?, yatış?]. "isik" yalnız ışıktır (ocak, pencere).
func furnish(list: Array) -> void:
	for entry: Array in list:
		var part: String = theme.get("mekanik", {}).get(entry[0], entry[0]) # Bölgenin kendi parçası (kovuğun ağzı).
		var size: float = entry[4] if entry.size() > 4 else 1.0
		var at := Vector3(entry[1], entry[5] if entry.size() > 5 else 0.0, entry[2])
		var basis := Basis(Vector3.UP, deg_to_rad(entry[3]))
		if entry.size() > 6:
			basis = basis * Basis(Vector3.BACK, deg_to_rad(entry[6]))
		basis = basis.scaled(Vector3.ONE * size)
		var place := layers.cell_of(at)
		var prop := {"tur": part.get_slice(":", part.get_slice_count(":") - 1), "at": at, "durus": basis, "hucre": place}
		if part != "isik":
			prop["parca"] = layers.add(part, at, basis, Color.WHITE, place)
			props[place] = props.get(place, []) + [prop]
		if prop["tur"] == "fener":
			prop.merge(_light(at + basis * FLAME, 3.4 * size, place))
		elif part == "isik":
			_light(at, 2.6 * size, place)
		elif part == "mumlar":
			prop["hale"] = layers.add("hale", at + basis * CANDLE, Basis.from_scale(Vector3.ONE * 1.5 * size), Color.WHITE, place)
	room.solids.grow(room, props)

func _light(flame: Vector3, halo: float, place: Vector2i) -> Dictionary:
	var glow := layers.add("hale", flame, Basis.from_scale(Vector3.ONE * halo), Color.WHITE, place)
	var lamp := {"yer": flame, "kayma": flame - layers.center(place), "acik": true, "hucre": place, "guc": 1.0}
	lanterns.append(lamp)
	_lamp_at[place] = _lamp_at.get(place, []) + [lamp]
	return {"hale": glow, "lamba": lamp}

func _process(delta: float) -> void:
	if theme.get("zemin", "") == "kadran":
		Dial.tick(delta)
	var camera := get_viewport().get_camera_3d()
	if camera == null or room.target == null:
		return
	layers.refresh(camera)
	var hero: Vector3 = room.target.position
	_air.follow(camera, hero)
	get_node("Kuleler").position = Vector3(hero.x * 0.86, 0, hero.z * 0.92)
	RenderingServer.global_shader_parameter_set("kahraman_yer", hero)
