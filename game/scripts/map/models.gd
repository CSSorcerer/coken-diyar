extends RefCounted
## Blender modellerine kimlikle erişim (MDL_xxx).

const Paint := preload("res://game/shaders/boya.gdshader")
const KitPaint := preload("res://game/shaders/boya_takim.gdshader")
const KITS := ["mezarlik", "zindan", "kasaba", "kirik_mezarlik", "kirik_zindan", "tuzak_mezar", "orman", "kirik_orman",
	"maden", "kirik_maden", "tuzak_orman", "tuzak_maden", "konak", "sehir", "pirinc", "kirik_saat", "tuzak_saat", "gelgit"] ## Yer ve süs takımları.
const GLOWING := ["orman", "tuzak_orman", "kirik_orman", "sapkali", "koklu", "mektuplu", "parsomen", "vardiya", "ustabasi", "damgali", "iskele", "sehir", "pirinc", "kirik_saat", "tuzak_saat"] ## Boyasının doygun yeri kendiliğinden ışır (boya.gdshaderinc `nur`).
const SETS := {"MDL_024": "mezarlik", "MDL_025": "kurye", "MDL_026": "tumsek", "MDL_027": "gozcu", "MDL_028": "toslayan", "MDL_029": "bekci",
	"MDL_030": "zindan", "MDL_031": "kasaba", "MDL_032": "satici", "MDL_033": "sifaci", "MDL_034": "bilge", "MDL_035": "esya", "MDL_153": "esya", "MDL_154": "esya", "MDL_036": "tuzak", "MDL_037": "kirik_mezarlik", "MDL_038": "kirik_zindan",
	"MDL_060": "geri_donen", "MDL_061": "yasci", "MDL_062": "guve", "MDL_063": "tuzak_mezar", "MDL_064": "yetenek",
	"MDL_070": "orman", "MDL_071": "kirik_orman", "MDL_072": "tuzak_orman", "MDL_082": "tuzak_maden",
	"MDL_073": "sapkali", "MDL_074": "sapkali", "MDL_075": "koklu", "MDL_077": "koklu", "MDL_076": "mektuplu", "MDL_078": "mektuplu", "MDL_079": "parsomen",
	"MDL_083": "vardiya", "MDL_084": "vardiya", "MDL_085": "kafesli", "MDL_086": "kafesli", "MDL_087": "donuk", "MDL_088": "donuk", "MDL_089": "ustabasi",
	"MDL_096": "iskele", "MDL_097": "iskele",
	"MDL_098": "curuf", "MDL_099": "curuf",
	"MDL_100": "saniye", "MDL_101": "saniye",
	"MDL_102": "mudur",
	"MDL_130": "ayiklama",
	"MDL_131": "adressiz", "MDL_132": "adressiz",
	"MDL_094": "damgali", "MDL_095": "damgali",
	"MDL_080": "maden", "MDL_081": "kirik_maden", "MDL_103": "yol_kisi", "MDL_104": "konak", "MDL_105": "gelgit",
	"MDL_156": "orman",
	"MDL_090": "sehir",
	"MDL_091": "pirinc", "MDL_092": "kirik_saat", "MDL_093": "tuzak_saat",
	"MDL_110": "tavuk", "MDL_114": "kulucka",
	"MDL_111": "sovalye", "MDL_117": "kiler",
	"MDL_113": "saatci", "MDL_116": "zemberek",
	"MDL_112": "nine", "MDL_115": "gomu",
	"MDL_161": "maden"} ## Boyanmış modellerin atlası.

const PackList := preload("res://game/scripts/core/pack_list.gd")
const HEROES := {"kurye": 0.62, "tavuk": 1.05, "sovalye": 0.85, "nine": 0.98, "saatci": 1.1, "mudur": 2.1} ## Kendi fenerinin altında duranların boya parlaklığı: patlamasın, kararmasın. Müdür'ün lacivert ceketi siyah camda okunsun.
const THIN := "_sade"
const TOWN_KIT := "MDL_031" ## Kasaba hep kuruludur.

static var kept: Array = [] ## Sahnedeki konağın takımları: bölge değişince de bellekte kalır (town/settlement.gd).
static var _kits := {} ## Takım -> {parça: ağ}.
static var _spots := {} ## `takım:parça` -> takımdaki duruşu.
static var _paints := {}
static var _lit := {}

## `MDL_024:kemer` takımın tek parçasıdır.
static func mesh(id: String) -> Mesh:
	var kit := _open(id.get_slice(":", 0))
	var part := id.get_slice(":", 1)
	if not kit.has(part):
		push_error("Takımda parça yok: " + id)
		return ArrayMesh.new()
	return kit[part]

## Düşük kalitede ekranı dolduran karo, duvar ve kulenin az üçgenli hâli (tools/blender/sade.py); sadesi olmayan parça olduğu gibi döner.
static func lean(id: String) -> Mesh:
	var thin := id.get_slice(":", 0) + THIN
	if not has_lean(id.get_slice(":", 0)):
		return mesh(id)
	return _open(thin).get(id.get_slice(":", 1), mesh(id))

static func has_lean(kit: String) -> bool:
	return _kits.has(kit + THIN) or exists(kit + THIN)

static func _open(id: String) -> Dictionary:
	if not _kits.has(id):
		_kits[id] = {}
		var scene := instance(id)
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			_kits[id][String(part.name)] = part.mesh
			_spots["%s:%s" % [id, part.name]] = part.transform
		scene.free()
	return _kits[id]

static func exists(id: String) -> bool:
	return ResourceLoader.exists("res://assets/models/%s.glb" % id)

## Takımın birkaç parçasından düğüm kurar; her parça kendi adıyla çocuktur (oynatmak için).
static func build(id: String, parts: Array) -> Node3D:
	var node := Node3D.new()
	for part: String in parts:
		var piece := MeshInstance3D.new()
		piece.name = part
		piece.mesh = lit("%s:%s" % [id, part])
		piece.transform = _spots.get("%s:%s" % [id, part], Transform3D.IDENTITY)
		node.add_child(piece)
	return node

## Parlayan yüzeyi olan parçanın tek çizimlik hâli; ışıksız parça olduğu gibi döner.
static func lit(id: String) -> Mesh:
	if not _lit.has(id):
		var source := mesh(id)
		_lit[id] = source
		if source.get_surface_count() > 1 and range(source.get_surface_count()).any(func(s: int) -> bool: return source.surface_get_material(s) is ShaderMaterial):
			var whole := merged(source)
			var mat := whole.surface_get_material(0).duplicate() as ShaderMaterial
			mat.shader = load("res://game/shaders/boya_isik.gdshader")
			whole.surface_set_material(0, mat)
			_lit[id] = whole
	return _lit[id]

## Boyalı ve parlayan yüzeyleri tek yüzeye toplar: her model tek çizim çağrısı olur. Parlayan köşenin rengi CUSTOM0'dadır (boya_isik.gdshader, boya_poz.gdshader).
## `lists`: yüzey başına dizi grupları (surface_get_arrays gibi; UV2 taşınır).
static func merged(source: Mesh, lists: Array = []) -> ArrayMesh:
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	var spots := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var extra := PackedVector2Array()
	var shine := PackedFloat32Array()
	var index := PackedInt32Array()
	var mat: Material
	for s in source.get_surface_count():
		var arrays: Array = source.surface_get_arrays(s) if lists.is_empty() else lists[s]
		var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var own := source.surface_get_material(s)
		var color := Color(0, 0, 0, 0)
		if own is ShaderMaterial:
			mat = own
		elif lists.is_empty():
			color = Color((own as StandardMaterial3D).albedo_color / 1.6, 1.0)
		else:
			color = Color(own.resource_name.trim_prefix("isik_").left(6))
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			index.append(i + spots.size())
		spots.append_array(arrays[Mesh.ARRAY_VERTEX])
		normals.append_array(arrays[Mesh.ARRAY_NORMAL])
		var own_tangents := PackedFloat32Array() if arrays[Mesh.ARRAY_TANGENT] == null else arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array
		var own_uvs := PackedVector2Array() if arrays[Mesh.ARRAY_TEX_UV] == null else arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
		if own_tangents.is_empty():
			for n in count:
				own_tangents.append_array([1.0, 0.0, 0.0, 1.0])
		own_uvs.resize(count)
		tangents.append_array(own_tangents)
		uvs.append_array(own_uvs)
		if arrays[Mesh.ARRAY_TEX_UV2] != null:
			extra.append_array(arrays[Mesh.ARRAY_TEX_UV2])
		for n in count:
			shine.append_array([color.r, color.g, color.b, color.a])
	out[Mesh.ARRAY_VERTEX] = spots
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TANGENT] = tangents
	out[Mesh.ARRAY_TEX_UV] = uvs
	if extra.size() == spots.size():
		out[Mesh.ARRAY_TEX_UV2] = extra
	out[Mesh.ARRAY_CUSTOM0] = shine
	out[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mesh.surface_set_material(0, mat)
	return mesh

## İskeletli ya da parçalı modelin kopyası.
static func instance(id: String) -> Node3D:
	var scene: Node3D = (load("res://assets/models/%s.glb" % id) as PackedScene).instantiate()
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			var own := part.mesh.surface_get_material(i) as ShaderMaterial
			if own and own.get_shader_parameter("renk") == null: # Dosyası hâlâ bellekte ama atlası bırakılmış (let_go): yeniden boyanır.
				part.mesh.surface_set_material(i, paint(SETS[id.trim_suffix(THIN)]))
			var mat := part.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and mat.resource_name.begins_with("boya"):
				part.mesh.surface_set_material(i, paint(SETS[id.trim_suffix(THIN)]))
			elif mat and mat.resource_name.begins_with("isik_"):
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.albedo_color = mat.emission * 1.6
				mat.emission_enabled = false
	return scene

## Açılışta yüklenenler: kahraman, kişiler, 1. perdenin canavarları, kasaba ve ilk bölgenin (`look`) takımı. Öbürleri bölgesine girilince.
static func at_start(look: Dictionary, class_id := "") -> Array:
	return SETS.keys().filter(func(id: String) -> bool:
		return not PackList.is_late(id) and PackList.hero_of(id) in ["", class_id] and (not SETS[id] in KITS or id in [TOWN_KIT, look["takim"], look["yikim"]["takim"]]))

## Bölge değişirken: yalnız `kits` takımları ve kasaba bellekte kalır; başka bölgenin takımı ve ileri perdelerin modeli düşer.
## Bir daha gerekirse kendiliğinden yeniden yüklenir.
static func hold(kits: Array) -> void:
	for id: String in SETS:
		if id != TOWN_KIT and not kits.has(id) and not kept.has(id) and (SETS[id] in KITS or PackList.is_late(id)):
			drop(id)

## Birazdan silinecek bölgenin atlasları kurulumdan önce bırakılır: iki bölgenin dokusu telefonun belleğinde üst üste binmesin.
## Yalnız eski bölge bir daha çizilmeyecekken (kapalı perdenin arkasında) çağrılır. `next`: yeni bölgenin takımları.
static func let_go(next: Array) -> void:
	var stay := (next + kept + [TOWN_KIT]).map(func(id: String) -> String: return SETS.get(id, ""))
	for id: String in SETS:
		if SETS[id] in KITS and not SETS[id] in stay:
			var mats: Array = [_paints.get(SETS[id])]
			for key: String in _lit:
				if key.begins_with(id + ":"):
					for s in (_lit[key] as Mesh).get_surface_count():
						mats.append((_lit[key] as Mesh).surface_get_material(s))
			for mat: Material in mats:
				if mat is ShaderMaterial:
					mat.set_shader_parameter("renk", null)
					mat.set_shader_parameter("kabartma", null)
	for atlas: String in _paints.keys():
		if atlas in KITS and not atlas in stay:
			_paints.erase(atlas)

static func drop(id: String) -> void:
	_kits.erase(id)
	_kits.erase(id + THIN)
	_paints.erase(SETS.get(id, ""))
	for cache: Dictionary in [_lit, _spots]:
		for key: String in cache.keys():
			if key.begins_with(id + ":"):
				cache.erase(key)

## Bir atlasın ortak malzemesi: aynı takım tek malzemeyle çizilir.
static func paint(atlas: String) -> ShaderMaterial:
	if not _paints.has(atlas):
		var mat := ShaderMaterial.new()
		mat.shader = KitPaint if atlas in KITS else Paint
		mat.set_shader_parameter("renk", load("res://assets/textures/%s_renk.jpg" % atlas))
		mat.set_shader_parameter("kabartma", load("res://assets/textures/%s_kabartma.png" % atlas))
		mat.set_shader_parameter("kenar", 0.12 if atlas in KITS else 0.32)
		# Kurye hep kendi fenerinin altında: boyası patlamasın.
		mat.set_shader_parameter("parlak", 1.35 if atlas in KITS else float(HEROES.get(atlas, 1.1)))
		if atlas in GLOWING:
			mat.set_shader_parameter("nur", 1.15 if atlas != "sehir" else 0.5)
		mat.set_shader_parameter("su_isik", 1.0 if atlas == "sehir" else 0.0) # Tepedeki denizden süzülen ışık ağı
		_paints[atlas] = mat
	return _paints[atlas]

## Aynı ağın az üçgenli hâli: içe aktarırken hazırlanan sade listelerden `share` payını koruyan en küçüğü (küçük uçan parçalar için).
static func leaner(source: Mesh, share: float) -> Mesh:
	var arrays := source.surface_get_arrays(0)
	var full: int = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
	var info := RenderingServer.mesh_get_surface(source.get_rid(), 0)
	for lod: Dictionary in info.get("lods", []):
		var bytes: PackedByteArray = lod["index_data"]
		if int(info["vertex_count"]) > 65536 or bytes.size() / 2 < full * share or bytes.size() / 2 >= (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size():
			continue
		var list := PackedInt32Array()
		list.resize(bytes.size() / 2)
		for n in list.size():
			list[n] = bytes.decode_u16(n * 2)
		arrays[Mesh.ARRAY_INDEX] = list
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out.surface_set_material(0, source.surface_get_material(0))
	return out
