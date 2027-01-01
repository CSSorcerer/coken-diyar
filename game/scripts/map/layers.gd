extends Node3D
## Boyanmış parçaların çizimi: parça başına tek MultiMesh. Yalnız kameranın gördüğü hücreler
## doldurulur, bu yüzden harita büyüyünce çizim çağrısı da üçgen de artmaz.

const Models := preload("res://game/scripts/map/models.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const FINE := [0.03, 0.2, 1.0] ## Kaliteye göre çok tekrar eden süsün ağ inceliği; sade takımı olan bölgede düşük kalite SLACK kullanır.
const PLENTY := ["mantar", "agac", "moloz", "kristal", "sarkit", "egrelti", "kutuk", "mezar", "kemikler", "iri", "catlak", "toz"] ## Çok tekrar eden küçükler ve ağaç.
## Sade takımı olan bölgede (tools/blender/sade.py), düşük kalitede göz yumulan sapma (m): içe aktarıcının sade ağlarından hatası bunu aşmayan en yalını çizilir. Yazmayan parça tam çizilir.
## 1280 genişlikte oyun kamerasından yan yana bakılarak seçildi.
const SLACK := {"mumlar": 0.2, "fener": 0.26, "sutun": 0.3, "kutuk": 0.2, "vagon": 0.12, "ray": 0.21, "lahit": 0.18, "kemer": 0.3, "kok": 0.3,
	"mantar": 0.3, "agac": 0.3, "moloz": 0.24, "kristal": 0.3, "sarkit": 0.17, "mezar": 0.3, "kemikler": 0.17, "iri": 0.17, "catlak": 0.17, "toz": 0.17, "isik": 0.2, "buz": 0.3, "parmaklik": 0.17,
	"dalga": 0.2, "ev": 0.12, "asili": 0.1, "midye": 0.2, "cekmece": 0.12, "mektup": 0.15, "gemi": 0.15, "heykel": 0.12, "kayik": 0.12, "zincir": 0.15, "merdiven": 0.15, "pazar": 0.12, "posta": 0.12,
	"disli": 0.17, "boru": 0.17, "bant": 0.14, "ocak": 0.17, "kurek": 0.14, "regulator": 0.14, "zemberek": 0.2, "kadran": 0.17, "ibre": 0.17, "bekleme": 0.14}
const FLOORS := ["zemin", "ot", "saat", "kadran"] ## Boyu olmayan, yere yatan parçalar.
const STEP := 1.2 ## Kamera bu kadar kayınca (m) yeniden doldurulur.
const REACH := 3.4 ## Hücrenin görünme payı: karo köşesi, süsün boyu ve kamera kayması.
const FLAT := 2.7 ## Yere yatan parçanın (karo, ot) payı: köşesi ve kamera kayması; boyu yoktur.
const BULKY := 3.2 ## Bundan büyük parça tek tek sınanır.
const DEEP := -1.0 ## Bundan alçaktaki (bölge dışı ada, uçurum) de.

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
var _boxed := Vector3.INF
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
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.set_meta("parca", part) # Ölçüm (tools/olcum.gd) adıyla yazsın.
	_sets[part] = {"mm": mm, "dugum": node, "dolu": 0, "adet": 0, "var": 0, "ak": true, "yatik": FLOORS.has(_kind(part)) and part != "kadran_cam", "boy": mesh.get_aabb().size.length() * 0.5}

func _known(part: String) -> Dictionary:
	if not _sets.has(part):
		var id := part if part.contains(":") else kit + ":" + part
		define(part, Models.lean(id) if Settings.quality() == 0 else Models.mesh(id), null, true)
		_sets[part]["sade"] = Settings.quality() == 0 and Models.lean(id) != Models.mesh(id)
		_sets[part]["model"] = id
	return _sets[part]

func _ready() -> void:
	add_to_group("goruntu")

## Kalite oyunda değişti: sade takım ile aslı yer değiştirir, eskinin ağı kalmaz.
func apply_quality() -> void:
	for entry: Dictionary in _sets.values():
		if entry.has("model"):
			var mesh: Mesh = Models.lean(entry["model"]) if Settings.quality() == 0 else Models.mesh(entry["model"])
			entry["sade"] = mesh != Models.mesh(entry["model"])
			(entry["mm"] as MultiMesh).mesh = mesh
	_seen.origin = Vector3.INF

## Sonradan eklenecekler için boş yer: ekleme anında takılma olmasın.
func reserve(part: String, count: int) -> void:
	_known(part)["adet"] += count
	_seen.origin = Vector3.INF

func add(part: String, at: Vector3, basis: Basis, color := Color.WHITE, cell := Vector2i.MAX) -> Dictionary:
	var entry := _known(part)
	var place := cell if cell != Vector2i.MAX else cell_of(at)
	var item := {"tur": entry, "durus": basis, "kayma": at - center(place), "yer": Transform3D(basis, at), "renk": color, "sira": -1, "hucre": place}
	if entry["yatik"] and basis.get_scale().x < 1.05 and at.y > -0.5: # Kenarın büyütülmüş ve alçalmış karosu geniş payda kalır.
		item["yatik"] = true
	entry["var"] += 1
	entry["adet"] = maxi(entry["adet"], entry["var"])
	if color != Color.WHITE:
		entry["ak"] = false
	if entry["boy"] * basis.get_scale().x > BULKY or at.y < DEEP: # Aşağıdaki ada ekranda daha geniş yer tarar: sıra hesabı onu kıyıda geç gösteriyordu.
		item["iri"] = entry["boy"] * basis.get_scale().x + (STEP * 0.5 if at.y < DEEP else 0.0)
		_bulky.append(item)
	if _cells.has(place):
		(_cells[place] as Array).append(item)
	else:
		_cells[place] = [item]
		_low = Vector2i(mini(_low.x, place.x), mini(_low.y, place.y))
		_high = Vector2i(maxi(_high.x, place.x), maxi(_high.y, place.y))
	if _seen.origin != Vector3.INF and entry["dolu"] < (entry["mm"] as MultiMesh).instance_count:
		_show(item) # Boş yer var: bütün ekran yeniden doldurulmaz.
		(entry["mm"] as MultiMesh).visible_instance_count = entry["dolu"]
		entry["dugum"].visible = entry["dolu"] > 0
	else:
		_seen.origin = Vector3.INF
	return item

## Kırılan ya da solan parçayı kaldırır.
func remove(item: Dictionary) -> void:
	if item.has("silik"):
		return
	item["silik"] = true
	if item["sira"] >= 0:
		(item["tur"]["mm"] as MultiMesh).set_instance_transform(item["sira"], Transform3D(Basis.from_scale(Vector3.ZERO), item["yer"].origin))
		item["sira"] = -1
	item["tur"]["var"] -= 1
	for list: Array in [_cells[item["hucre"]], _bulky]:
		for n in list.size():
			if is_same(list[n], item):
				list.remove_at(n)
				break

## Bir parçanın bütün kopyalarını söker (ot sıklığı değişince).
func clear_part(part: String) -> void:
	if not _sets.has(part):
		return
	var entry: Dictionary = _sets[part]
	var gone := func(item: Dictionary) -> bool: return not is_same(item["tur"], entry)
	for cell: Vector2i in _cells:
		_cells[cell] = (_cells[cell] as Array).filter(gone)
	_bulky = _bulky.filter(gone)
	_live = _live.filter(gone)
	entry.merge({"dolu": 0, "adet": 0, "var": 0}, true)
	(entry["mm"] as MultiMesh).visible_instance_count = 0
	_seen.origin = Vector3.INF

## Parçayı karosuna göre yeniden durdurur (devrilen sütun, sallanan fener).
func move(item: Dictionary, to: Transform3D) -> void:
	item["yer"] = to
	item["durus"] = to.basis
	item["kayma"] = to.origin - center(item["hucre"])
	if item["sira"] >= 0:
		var place: Array = _places.get(item["hucre"], [center(item["hucre"]), true, 0.0])
		_write(item, place[0], place[2])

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
		if not eye.origin.is_equal_approx(_boxed):
			_frame(eye.origin)
		return
	_seen = eye
	# Kutu yalnız görünen yeri sarar: motor uzaklığı bilir ve gözün ayırmayacağı kadar yalın ağı (LOD) kendisi seçer.
	var level := Settings.quality()
	var spare := level == 0 and Models.has_lean(kit)
	var pixel := _pixel(camera, _frame(eye.origin))
	for id: String in _sets:
		var node: MultiMeshInstance3D = _sets[id]["dugum"]
		if spare:
			node.lod_bias = pixel / _slack(id) if _slack(id) > 0.0 and not _sets[id].get("sade", false) else 1.0
		else:
			node.lod_bias = FINE[level] if id == "sutun_kirik" or id.contains("_kirik") or PLENTY.has(_kind(id)) else 1.0 # Hikâyesi olan süs ve karo hep tam çizilir.
	fill(camera.get_frustum())

## Kutu kamerayla her karede yürür: uzaklık sabit kalır, sade ağ (LOD) adım başı değişip çarkı, dalgayı zıplatmaz.
func _frame(eye: Vector3) -> AABB:
	_boxed = eye
	var box := AABB(Vector3(eye.x - 40.0, -26.0, eye.z - 60.0), Vector3(80.0, 28.0, 58.6))
	for id: String in _sets:
		if _sets[id]["dugum"].visible or _seen.origin == eye:
			_sets[id]["dugum"].custom_aabb = box
	return box

## Kutunun kameraya en yakın yerinde bir noktanın boyu (m). Motor bütün kopyaların ağını o yere göre seçer; pencere büyüyünce de aynı sade ağ kalsın.
static func _pixel(camera: Camera3D, box: AABB) -> float:
	var front := -camera.global_basis.z
	var near := maxf((box.get_support(-front) - camera.global_position).dot(front), 1.0)
	return near * tan(deg_to_rad(camera.fov) * 0.5) * 2.0 / maxf(camera.get_window().size.y, 1.0)

static func _kind(id: String) -> String:
	return id.get_slice(":", id.get_slice_count(":") - 1).get_slice("_", 0)

static func _slack(id: String) -> float:
	return SLACK.get(_kind(id), 0.0)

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
		var span := _row_span(planes, origin.z + y * tile_size, REACH, 1.0)
		var flat := _row_span(planes, origin.z + y * tile_size, FLAT, 0.0)
		for x in range(span.x, span.y + 1):
			var edge := x < flat.x or x > flat.y
			for item: Dictionary in _cells.get(Vector2i(x, y), []):
				if not item.has("iri") and not (edge and item.has("yatik")):
					_show(item)
	for item in _bulky:
		var at: Vector3 = center(item["hucre"]) + item["kayma"] + Vector3(0, item["iri"] * 0.7 if item["kayma"].y >= DEEP else 0.0, 0)
		if planes.all(func(p: Plane) -> bool: return p.distance_to(at) < item["iri"]):
			_show(item)
	for id: String in _sets:
		(_sets[id]["mm"] as MultiMesh).visible_instance_count = _sets[id]["dolu"]
		_sets[id]["dugum"].visible = _sets[id]["dolu"] > 0

## Sıranın görünen ilk ve son hücresi. Düzlemler dışa bakar: a·x + b·y + c·z - d <= pay.
func _row_span(planes: Array[Plane], z: float, reach: float, y: float) -> Vector2i:
	var from := origin.x + _low.x * tile_size
	var to := origin.x + _high.x * tile_size
	for p in planes:
		var room := p.d + reach - p.normal.y * y - p.normal.z * z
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
