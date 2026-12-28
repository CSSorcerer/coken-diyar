extends RefCounted
## Kırık parça takımı (MDL_037 mezarlık, MDL_038 zindan). Hangi bölge hangisini kullanır: data/gorunum.json `yikim`.

const Models := preload("res://game/scripts/map/models.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
## Kaç çeşit çizilir (düşük, orta, yüksek): her çeşit bir çizim çağrısıdır. iri_3 düşmez: devrilen heykelindir.
const KINDS := {"parca": [4, 6, 8], "iri": [2, 3, 3], "catlak": [2, 4, 4], "toz_yigini": [1, 2, 2]}
## Oyun sırasında eklenenler için baştan ayrılan yer.
const SPARE := {"iri": 4, "kirik": 14, "catlak": 24, "toz_yigini": 24, "sutun_ust": 3, "sutun_alt": 8, "sutun_yatik": 8, "mezar_kirik": 10, "fener_kirik": 8}

var id := ""
var swap := {} ## Aynı takımı paylaşan bölgenin kendi taşı (gorunum.json `yikim.yerine`: sutun_alt -> mermer_alt).

func _init(kit: String) -> void:
	id = kit

static func variety(kind: String) -> int:
	return KINDS[kind][Settings.quality()]

func mesh(part: String) -> Mesh:
	var full := Models.mesh(name_of(part))
	return Models.leaner(full, 0.15) if part.begins_with("parca") and Settings.quality() == 0 else full

## Büyük parçaları bölgenin çizim katmanına tanıtır; dönen ad orada geçerlidir.
func name_of(part: String) -> String:
	return "%s:%s" % [id, swap.get(part, part)]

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
