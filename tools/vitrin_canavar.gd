extends RefCounted
## Henüz oyuna girmemiş canavar modelinin oyun içi resmi (davranışı beklemez): `canavar:MDL_073+MDL_074[:klip[:0-1]]`.
## `DON=1.6` ortam değişkeni modeli o açıyla çevirir (yanı, arkası).
## Oyunun kendi poz dokusu ve gölgelendiricisi kullanılır; `sade` klip adının sonuna eklenirse (idle.sade) az üçgenli hâli çizilir.

const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const SIZE := {"MDL_073": 0.94, "MDL_076": 0.88, "MDL_079": 1.0, "MDL_089": 1.0, "MDL_102": 1.0, "MDL_130": 1.0, "MDL_131": 1.0, "MDL_132": 1.0} ## Oyundaki boyu (1.25 x model_olcek); kalanlar 1.25.

static func show(main: Node, scene: String) -> void:
	var ids := scene.get_slice(":", 1).split("+")
	var clip := scene.get_slice(":", 2) if scene.get_slice_count(":") > 2 else "idle"
	var at := float(scene.get_slice(":", 3)) if scene.get_slice_count(":") > 3 else 0.0
	for k in ids.size():
		var bank := PoseBank.of(ids[k])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.use_colors = true
		mm.mesh = PoseBank.body(ids[k], 0 if clip.ends_with(".sade") else 2)
		mm.instance_count = 1
		var size: float = SIZE.get(ids[k], 1.25)
		var side := (k - (ids.size() - 1) / 2.0) * 3.2 / maxf(ids.size() / 2.0, 1.0)
		var spot: Vector3 = main.player.position + (Vector3(side, 0, -0.1 - (1.7 - minf(absf(side), 1.7)) * 1.3) if ids.size() > 1 else (Vector3(2.3, 0, -0.9) if ids[k] in ["MDL_079", "MDL_089", "MDL_102", "MDL_130"] else (Vector3(2.1, 0, -2.4) if ids[k] == "MDL_131" else Vector3(1.6, 0, 0))))
		mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, (float(OS.get_environment("DON")) if OS.has_environment("DON") else 0.3 - side * 0.12)).scaled(Vector3.ONE * size), spot))
		var info: Dictionary = bank["clips"].get(clip.trim_suffix(".sade"), bank["clips"]["idle"])
		var row: float = info["row"] + at * info["length"] * PoseBank.FPS
		mm.set_instance_custom_data(0, Color(row, row, 1.0, 1.0))
		mm.set_instance_color(0, Color(1, 1, 1, 0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		main.add_child(node)
