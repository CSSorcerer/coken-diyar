extends RefCounted
## GECICI: takım dosyası ya da parçası henüz yokken yerine geçen ağ. Bütün takımlar birleşince bu dosya
## ve models.gd'deki çağrıları silinir.

const LIKE := {"duvar_0": "sutun_kirik", "duvar_1": "sutun_kirik", "duvar_2": "sutun_kirik", "duvar_3": "sutun_kirik",
	"lahit": "mezar_3", "lahit_kirik": "mezar_4", "kafatasi_yigini": "kemikler", "kitabe": "mezar_1", "cit": "parmaklik",
	"direk": "fener", "posta_direk": "fener"}
const BOX := {"ev_0": Vector3(4, 4, 3), "ev_1": Vector3(4, 4.5, 3), "ev_2": Vector3(4, 3.6, 3), "tezgah": Vector3(1.8, 1.2, 1),
	"kuyu": Vector3(1.4, 1, 1.4), "araba": Vector3(2, 1.1, 1.2), "kopru": Vector3(3, 0.3, 4), "merdiven": Vector3(1.6, 0.3, 1.6),
	"gecit_tasi": Vector3(2, 0.08, 2), "plaka": Vector3(1.8, 0.06, 1.8), "diken": Vector3(1.2, 0.8, 1.2), "catlak": Vector3(1.8, 0.04, 0.5),
	"alev": Vector3(1.4, 1.6, 0.3), "can_direk": Vector3(0.2, 3.4, 0.2), "can": Vector3(0.8, 0.8, 0.8), "sandik": Vector3(1.2, 0.6, 0.8),
	"sandik_kapak": Vector3(1.2, 0.2, 0.8), "altin": Vector3(0.3, 0.12, 0.3), "govde": Vector3(0.6, 1.8, 0.5)}

static func mesh(kit_file: Dictionary, part: String) -> Mesh:
	var like: String = LIKE.get(part, part)
	if not BOX.has(part) and kit_file.has(like):
		return kit_file[like]
	var box := BoxMesh.new()
	box.size = BOX.get(part, Vector3(0.4, 0.4, 0.4))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("6b5a48")
	box.material = mat
	var tool := SurfaceTool.new()
	tool.append_from(box, 0, Transform3D(Basis.IDENTITY, Vector3(0, box.size.y * 0.5, 0)))
	tool.set_material(mat)
	return tool.commit()
