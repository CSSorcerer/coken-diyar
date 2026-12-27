extends RefCounted
## Kırık parça takımı (MDL_037 mezarlık, MDL_038 zindan). Hangi bölge hangisini kullanır: data/gorunum.json `yikim`.

const Models := preload("res://game/scripts/map/models.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
## Kaç çeşit çizilir (düşük, orta, yüksek): her çeşit bir çizim çağrısıdır. iri_3 düşmez: devrilen heykelindir.
const KINDS := {"parca": [4, 6, 8], "iri": [2, 3, 3], "catlak": [2, 4, 4], "toz_yigini": [1, 2, 2]}
## Oyun sırasında eklenenler için baştan ayrılan yer.
const SPARE := {"iri": 4, "kirik": 14, "catlak": 24, "toz_yigini": 24, "sutun_ust": 3, "sutun_alt": 8, "sutun_yatik": 8, "mezar_kirik": 10, "fener_kirik": 8}

var id := ""

func _init(kit: String) -> void:
	id = kit

static func variety(kind: String) -> int:
	return KINDS[kind][Settings.quality()]

func mesh(part: String) -> Mesh:
	return Models.mesh("%s:%s" % [id, part]) if Models.exists(id) else _gecici(part)

## Büyük parçaları bölgenin çizim katmanına tanıtır; dönen ad orada geçerlidir.
func name_of(part: String) -> String:
	return "%s:%s" % [id, part]

func ready_layers(layers: Node3D) -> void:
	for n in 4: # Her iri parçanın bir sahibi var (dal ağacın, kanat meleğin): hepsi hazır durur.
		_define(layers, "iri_%d" % n, SPARE["iri"], true)
		_define(layers, "iri_%d_kirik" % n, SPARE["kirik"], true)
	for kind: String in ["catlak", "toz_yigini"]:
		for n in variety(kind):
			_define(layers, "%s_%d" % [kind, n], SPARE[kind], false)
	for part: String in ["sutun_ust", "sutun_alt", "sutun_yatik", "mezar_kirik", "fener_kirik"]:
		_define(layers, part, SPARE[part], true)

## Parçanın ağırlığının durduğu yön (yerel): yatan fener hangi yana devrildiyse oraya çevrilir.
func lies_toward(part: String) -> float:
	var middle := mesh(part).get_aabb().get_center()
	return atan2(-middle.z, middle.x)

func _define(layers: Node3D, part: String, spare: int, shadow: bool) -> void:
	layers.define(name_of(part), mesh(part), null, shadow)
	layers.reserve(name_of(part), spare)

## GECICI: takımlar gelince bu işlev ve mesh() içindeki koşul silinecek. Eldeki molozdan benzer boyda parça kurar.
static func _gecici(part: String) -> Mesh:
	var kind := part.get_slice("_", 0)
	var n := int(part.get_slice("_", 1))
	var source := "MDL_024:moloz_%d" % (n % 5)
	var to := Transform3D(Basis.from_scale(Vector3.ONE * (0.22 + 0.04 * (n % 4))), Vector3.ZERO)
	match kind:
		"iri":
			to = Transform3D(Basis.from_scale(Vector3.ONE * 1.5 if not part.ends_with("kirik") else Vector3(2.0, 0.9, 2.0)), Vector3.ZERO)
		"toz":
			to = Transform3D(Basis.from_scale(Vector3(1.6, 0.35, 1.6)), Vector3.ZERO)
		"catlak":
			to = Transform3D(Basis.from_scale(Vector3(1.6, 0.04, 0.5)), Vector3(0, 0.02, 0))
		"mezar":
			source = "MDL_024:mezar_4"
			to = Transform3D(Basis.from_scale(Vector3(0.9, 0.5, 0.9)), Vector3.ZERO)
		"fener":
			source = "MDL_024:fener"
			to = Transform3D(Basis(Vector3.BACK, -PI / 2).scaled(Vector3.ONE * 0.8), Vector3(-0.8, 0.15, 0))
		"sutun":
			source = "MDL_024:sutun_kirik"
			to = Transform3D(Basis.from_scale(Vector3(1, 0.65, 1)), Vector3.ZERO)
			if part == "sutun_ust":
				source = "MDL_024:sutun"
				to = Transform3D(Basis.from_scale(Vector3(0.9, 0.66, 0.9)), Vector3.ZERO)
			elif part == "sutun_yatik":
				source = "MDL_024:sutun"
				to = Transform3D(Basis(Vector3.BACK, PI / 2).scaled(Vector3(0.56, 0.85, 0.85)), Vector3(1.1, 0.5, 0))
	var tool := SurfaceTool.new()
	tool.append_from(Models.mesh(source), 0, to)
	tool.set_material(Models.paint("mezarlik"))
	return tool.commit()
