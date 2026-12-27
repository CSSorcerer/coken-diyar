extends Node3D
## Boyanmış parçaların çizimi: parça başına tek MultiMesh. Yalnız kameranın gördüğü hücreler
## doldurulur, bu yüzden harita büyüyünce çizim çağrısı da üçgen de artmaz.

const Models := preload("res://game/scripts/map/models.gd")
const STEP := 1.2 ## Kamera bu kadar kayınca (m) yeniden doldurulur.
const REACH := 3.4 ## Hücrenin görünme payı: karo köşesi, süsün boyu ve kamera kayması.
const BULKY := 3.2 ## Bundan büyük parça tek tek sınanır.

var kit := "" ## Öneksiz parça adının takımı.
var tile_size := 2.0
var origin := Vector3.ZERO ## (0, 0) hücresinin ortası.
var _sets := {} ## Parça -> {"mm", "dolu", "adet", "ak"}; ak: hepsi beyaz, renk yazılmaz.
var _cells := {} ## Hücre -> parçalar.
var _places := {} ## Kıpırdayan hücre -> [konum, görünür, ısı].
var _bulky: Array[Dictionary] = []
var _live: Array[Dictionary] = [] ## Şu an çizilenler.
var _low := Vector2i.ZERO
var _high := Vector2i.ZERO
var _seen := Transform3D(Basis.IDENTITY, Vector3.INF)

func cell_of(at: Vector3) -> Vector2i:
	return Vector2i(roundi((at.x - origin.x) / tile_size), roundi((at.z - origin.z) / tile_size))

func center(cell: Vector2i) -> Vector3:
	return origin + Vector3(cell.x, 0, cell.y) * tile_size

## Takım dışı parça (hale, ot, huzme) kendi ağıyla tanıtılır.
func define(part: String, mesh: Mesh, mat: Material = null, shadow := false) -> void:
	var node := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	node.multimesh = mm
	node.material_override = mat
	# Kendi seçimimizi yapıyoruz; motorun kutu hesabı gerekmez.
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	_sets[part] = {"mm": mm, "dolu": 0, "adet": 0, "ak": true, "boy": mesh.get_aabb().size.length() * 0.5}

func add(part: String, at: Vector3, basis: Basis, color := Color.WHITE, cell := Vector2i.MAX) -> void:
	if not _sets.has(part):
		define(part, Models.mesh(part if part.contains(":") else kit + ":" + part), null, true)
	var place := cell if cell != Vector2i.MAX else cell_of(at)
	var item := {"tur": _sets[part], "durus": basis, "kayma": at - center(place), "yer": Transform3D(basis, at), "renk": color, "sira": -1, "hucre": place}
	_sets[part]["adet"] += 1
	if color != Color.WHITE:
		_sets[part]["ak"] = false
	if _sets[part]["boy"] * basis.get_scale().x > BULKY:
		item["iri"] = _sets[part]["boy"] * basis.get_scale().x
		_bulky.append(item)
	if _cells.has(place):
		(_cells[place] as Array).append(item)
	else:
		_cells[place] = [item]
		_low = Vector2i(mini(_low.x, place.x), mini(_low.y, place.y))
		_high = Vector2i(maxi(_high.x, place.x), maxi(_high.y, place.y))
	_seen.origin = Vector3.INF

## Hücre sarsılır, düşer ya da yok olur; üstündeki her şey onunla gider.
func follow(cell: Vector2i, at: Vector3, shown: bool, heat: float) -> void:
	var before: Array = _places.get(cell, [at, true, 0.0])
	_places[cell] = [at, shown, heat]
	if before[1] != shown:
		_seen.origin = Vector3.INF
		return
	for item: Dictionary in _cells.get(cell, []):
		if item["sira"] >= 0:
			_write(item, at, heat)

func _write(item: Dictionary, at: Vector3, heat: float) -> void:
	var entry: Dictionary = item["tur"]
	var mm: MultiMesh = entry["mm"]
	mm.set_instance_transform(item["sira"], Transform3D(item["durus"], at + item["kayma"]))
	if heat > 0.0 and entry["ak"]:
		entry["ak"] = false
	if not entry["ak"]:
		mm.set_instance_color(item["sira"], Color(item["renk"], 1.0 - heat))

func refresh(camera: Camera3D) -> void:
	var eye := camera.global_transform
	if eye.origin.distance_to(_seen.origin) < STEP and eye.basis.is_equal_approx(_seen.basis):
		return
	_seen = eye
	fill(camera.get_frustum())

## Düzlem sırası Camera3D.get_frustum() gibidir.
func fill(planes: Array[Plane]) -> void:
	for item in _live:
		item["sira"] = -1
	_live.clear()
	for id: String in _sets:
		var entry: Dictionary = _sets[id]
		entry["dolu"] = 0
		if (entry["mm"] as MultiMesh).instance_count < entry["adet"]:
			(entry["mm"] as MultiMesh).instance_count = entry["adet"]
			for n: int in entry["adet"]:
				(entry["mm"] as MultiMesh).set_instance_color(n, Color.WHITE)
	planes.remove_at(1) # Uzak düzlem gerekmez.
	for y in range(_low.y, _high.y + 1):
		var span := _row_span(planes, origin.z + y * tile_size)
		for x in range(span.x, span.y + 1):
			var cell := Vector2i(x, y)
			for item: Dictionary in _cells.get(cell, []):
				if not item.has("iri"):
					_show(item)
	for item in _bulky:
		var at: Vector3 = center(item["hucre"]) + item["kayma"] + Vector3(0, item["iri"] * 0.7, 0)
		if planes.all(func(p: Plane) -> bool: return p.distance_to(at) < item["iri"]):
			_show(item)
	for id: String in _sets:
		(_sets[id]["mm"] as MultiMesh).visible_instance_count = _sets[id]["dolu"]

## Sıranın görünen ilk ve son hücresi. Düzlemler dışa bakar: a·x + b·y + c·z - d <= pay.
func _row_span(planes: Array[Plane], z: float) -> Vector2i:
	var from := origin.x + _low.x * tile_size
	var to := origin.x + _high.x * tile_size
	for p in planes:
		var room := p.d + REACH - p.normal.y - p.normal.z * z
		if absf(p.normal.x) < 0.0001:
			if room < 0.0:
				return Vector2i(0, -1)
		elif p.normal.x > 0.0:
			to = minf(to, room / p.normal.x)
		else:
			from = maxf(from, room / p.normal.x)
	return Vector2i(ceili((from - origin.x) / tile_size), floori((to - origin.x) / tile_size))

func _show(item: Dictionary) -> void:
	var place: Variant = _places.get(item["hucre"])
	if place != null and not place[1]:
		return
	var entry: Dictionary = item["tur"]
	item["sira"] = entry["dolu"]
	entry["dolu"] += 1
	_live.append(item)
	if place != null:
		_write(item, place[0], place[2])
		return
	(entry["mm"] as MultiMesh).set_instance_transform(item["sira"], item["yer"])
	if not entry["ak"]:
		(entry["mm"] as MultiMesh).set_instance_color(item["sira"], item["renk"])
