extends Node3D
## Sürüyü çizer (MultiMesh, tek çizimde ayrı pozlar) ve her karede yöneticiyi ilerletir.

const Swarm := preload("res://game/scripts/enemies/swarm.gd")
const DangerView := preload("res://game/scripts/enemies/danger_view.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const Anim := preload("res://game/scripts/enemies/swarm_anim.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")


const PackList := preload("res://game/scripts/core/pack_list.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const CORPSES := 40 ## Yerde en çok bu kadar ölü durur; en eskisi batar. Düşük kalitede azı (data/olay.json).
const SINK := 0.8
## Köşe rengiyle çarpılır: 1'den büyük değer parlatır.
const CHAMPION_TINT := Color(7.0, 4.5, 1.0)
const UNIQUE_TINTS := {"hizli": Color(1.5, 5.0, 9.0), "zirhli": Color(6.0, 6.0, 7.0), "atesli": Color(12.0, 3.0, 1.0),
	"cagiran": Color(4.0, 9.0, 3.0), "isinlanan": Color(8.0, 3.0, 10.0), "aura": Color(10.0, 7.0, 2.0), "vampir": Color(9.0, 1.2, 2.5), "tas": Color(4.0, 4.2, 4.6), "bolunen": Color(2.0, 9.0, 6.5),
	"buzlu": Color(3.0, 8.0, 11.0), "zehirli": Color(4.0, 6.5, 1.0), "yansitan": Color(9.0, 10.0, 12.0), "kalkanli": Color(9.0, 1.6, 1.4), "golgeli": Color(0.16, 0.15, 0.2), "zamansiz": Color(8.0, 5.6, 2.2), "ikiz": Color(3.0, 2.8, 9.0)}
## Durum etkisinin gövdedeki rengi. En parlak kanal 13,3 altında kalır: üstünü gölgelendirici darbe sayar, gövde düz beyaza döner.
const FX_TINTS := {"donma": Color(3.4, 8.6, 12.0), "yavas": Color(1.6, 3.2, 4.6), "yanik": Color(5.5, 2.4, 1.0), "zehir": Color(2.0, 4.6, 1.2), "zayif": Color(3.0, 2.8, 1.3)}
const STATUE_TINT := Color(0.8, 1.35, 1.75) ## Buz tutmuş vardiyacı: boyası okunur, rengi çekilmiştir.
const FLASH_TINT := Color(14.0, 14.0, 14.0)
const FLASH_GAP := 0.28 ## sn

var swarm := Swarm.new()
var room: Node
var corpse_cap := 24
var lie := 1.6 ## Yıkıldıktan sonra yerde kalma (sn).
var player: Node3D
var hurt_invuln := 0.0
var _shade: MultiMesh ## Ayak altı koyuluğu.
var _corpses: Array[Dictionary] = []
var _layers := {} ## Canavar kimliği -> MultiMesh.

func setup(defs: Dictionary, denge: Dictionary, tiles: Node, target: Node3D) -> void:
	swarm.defs = defs
	swarm.limit = denge["en_cok_dusman"]
	swarm.ground = tiles
	swarm.solids = tiles.solids
	swarm.rng.randomize()
	hurt_invuln = denge["dokunulmazlik_sn"]
	room = tiles
	player = target
	var danger := DangerView.new()
	add_child(danger)
	danger.setup(swarm)
	for id: String in defs:
		if not PackList.is_late(defs[id]["model"]): # İleri perdeninki bölgesinde kurulur (_meet).
			_layers[id] = _layer(null)
	_build_shade()
	swarm.removed.connect(_fall_down)
	add_to_group("goruntu")
	apply_quality()

## Kaliteye göre üç incelik; boss tek olduğu için hep tam.
func apply_quality() -> void:
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/olay.json"))
	corpse_cap = int(rules["sinir"]["olu"][Settings.quality()])
	lie = rules["olu_kalma_sn"]
	for id: String in _layers:
		_dress(id)

func _dress(id: String) -> void:
	(_layers[id] as MultiMesh).mesh = PoseBank.body(swarm.defs[id]["model"], 2 if swarm.defs[id].has("evre_esikleri") else Settings.quality())

## Katmanı olmayan canavar ilk kez görülüyor: bölge kurulurken doğanlar yükleme anına denk gelir.
func _meet() -> void:
	for id in swarm.kind:
		if not _layers.has(id):
			_layers[id] = _layer(null)
			_dress(id)

## Birazdan doğacak olanın çizimi şimdiden kurulur.
func expect(id: String) -> void:
	if swarm.defs.has(id) and not _layers.has(id):
		_layers[id] = _layer(null)
		_dress(id)

## İleri perdelerin canavarı bölgesinden çıkınca bellekten düşer.
func _part() -> void:
	for id: String in _layers.keys():
		var model: String = swarm.defs[id]["model"]
		if PackList.is_late(model):
			for node in get_children():
				if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh == _layers[id]:
					node.free()
					break
			_layers.erase(id)
			PoseBank.drop(model)
			Remains.drop(model)

## Ekranın dışındakiler çizilmez. Kenarda birden belirmesin diye nokta oyuncuya doğru çekilip sınanır.
func _seen(at: Vector3) -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera == null or camera.is_position_in_frustum(at.move_toward(player.position, 3.0) + Vector3.UP)

## Ölen canavar yerinde yıkılır (boşluğa düşen hariç).
func _fall_down(at: Vector3, data: Dictionary, fell: bool) -> void:
	var d: Dictionary = data["look"]
	if fell or not d.has("size"):
		return
	d["from"] = Anim.row(d, PoseBank.of(data["model"])["clips"])
	d.merge({"id": data["id"], "at": at, "clip": "die", "t": d.get("olum_an", 0.0), "mix": 0.0}, true)
	_corpses.append(d)
	if _corpses.size() > corpse_cap:
		for old in _corpses: # En eskisi yerine batar, birden silinmez.
			if not old.has("batsin") and not old.has("kalsin"):
				old["batsin"] = old["t"]
				break
	if _corpses.size() >= CORPSES:
		_corpses.pop_front()

## Bölge değişince canlısı ölüsü gider.
func clear() -> void:
	swarm.clear()
	_corpses.clear()
	_part()

func _build_shade() -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * 1.5
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/temas.gdshader")
	quad.material = mat
	_shade = MultiMesh.new()
	_shade.transform_format = MultiMesh.TRANSFORM_3D
	_shade.mesh = quad
	_shade.instance_count = swarm.limit + 1
	var node := MultiMeshInstance3D.new()
	node.multimesh = _shade
	add_child(node)

func _process(delta: float) -> void:
	if player == null:
		return
	var lost := swarm.decoy != Vector3.INF
	var hit := swarm.tick(delta, swarm.decoy if lost else player.position, 0.0)
	if lost: # Darbe eski adrese indi: kahramana hiçbir şey ulaşmaz.
		hit = 0.0
		swarm.breath.clear()
		swarm.tug = Vector3.ZERO
	Harm.strike_hero(player, swarm, hit, hurt_invuln)
	_draw_swarm(delta)

func _draw_swarm(delta: float) -> void:
	var used := {}
	_meet()
	_shade.visible_instance_count = swarm.count() + 1
	_shade.set_instance_transform(swarm.count(), Transform3D(Basis.IDENTITY, player.position + Vector3(0, 0.05, 0)))
	for id: String in _layers:
		used[id] = 0
	for i in swarm.count():
		var p := swarm.pos[i]
		var id := swarm.kind[i]
		var def: Dictionary = swarm.defs[id]
		var size: float = def.get("olcek", [1.25, 1.7, 2.2][swarm.champion[i]])
		var d := swarm.look[i]
		var seen := _seen(p)
		d["gorunmez"] = not seen
		if not seen and swarm.awake[i] == 0 and d.has("size"): # Ekran dışında uyuyan canlandırılmaz.
			d["at"] = p
			d["speed"] = 0.0
			_shade.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), p))
			continue
		Anim.advance(d, swarm, i, delta, player.position)
		d["tint"] = _tint(i)
		size *= float(swarm.mind[i].get("boy", 1.0))
		d["size"] = size * float(def.get("model_olcek", 1.0))
		if not seen:
			_shade.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), p))
			continue
		_shade.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size * 0.8), p + Vector3(0, 0.05, 0)))
		var mm: MultiMesh = _layers[id]
		var n: int = used[id]
		used[id] = n + 1
		mm.set_instance_transform(n, _stand(d, p))
		mm.set_instance_custom_data(n, Anim.custom(d, PoseBank.of(def["model"])["clips"]))
		mm.set_instance_color(n, Color(FLASH_TINT if _flashes(d, swarm.flash[i], delta) else d["tint"], Anim.wound(d)))
	_draw_corpses(delta, used)
	for id: String in _layers:
		(_layers[id] as MultiMesh).visible_instance_count = used[id]

## Vuruşun beyaz parlayışı; saniyede çok kez vuran yetenekte (kar fırtınası) canavar bembeyaz kalmasın diye arası en az FLASH_GAP.
func _flashes(d: Dictionary, left: float, delta: float) -> bool:
	d["parla"] = float(d.get("parla", 0.0)) - delta
	if left > 0.06 and d["parla"] <= 0.0:
		d["parla"] = FLASH_GAP
	return d["parla"] > FLASH_GAP - 0.045

func _tint(i: int) -> Color:
	if swarm.mind[i].has("heykel"):
		return STATUE_TINT
	for kind: String in FX_TINTS:
		if swarm.fx[i].has(kind):
			return FX_TINTS[kind]
	if swarm.champion[i] == 2:
		return UNIQUE_TINTS[swarm.traits[i][0]]
	if swarm.traits[i].has("golgeli"):
		return UNIQUE_TINTS["golgeli"]
	if swarm.champion[i] == 0 and not swarm.traits[i].is_empty(): # Cehennem'in tek özellikli sıradanı: soluk bir pay.
		return Color.WHITE.lerp(UNIQUE_TINTS[swarm.traits[i][0]], 0.3)
	return CHAMPION_TINT if swarm.champion[i] == 1 else Color.WHITE

func _stand(d: Dictionary, at: Vector3) -> Transform3D:
	var turn := Basis(Vector3.UP, d["face"]).scaled(Vector3(1, d.get("basik", 1.0), 1) * d["size"])
	var push: Vector3 = d.get("itme", Vector3.ZERO) # Darbe: gövde savrulur ve geriye yatar; yeri değişmez (fx/hits.gd).
	if push != Vector3.ZERO:
		turn = Basis(Vector3(push.z, 0, -push.x).normalized(), minf(push.length() * 0.9, 0.5)) * turn
	return Transform3D(turn, at + push)

## Ölünün nasıl dağıldığını fx/deaths.gd yazar: "yavas" (klip hızı), "sakla" (gövde parçalanınca görünmez), "basik" (boşalan kefen), "kor" (gözün sönme süresi).
func _draw_corpses(delta: float, used: Dictionary) -> void:
	for n in range(_corpses.size() - 1, -1, -1):
		var d := _corpses[n]
		var clips: Dictionary = PoseBank.of(swarm.defs[d["id"]]["model"])["clips"]
		var length: float = clips["die"]["length"] / d.get("yavas", 1.0)
		d["yas"] = d.get("yas", 0.0) + delta
		d["t"] += delta * d.get("yavas", 1.0)
		d["mix"] = minf(d["mix"] + delta / Anim.BLEND, 1.0)
		var sink := clampf((d["yas"] - length - lie) / SINK, 0.0, 1.0)
		if d.has("kalsin"): # Boss'tan kalan: kapalı kitap.
			sink = 0.0
		elif d.has("batsin"):
			sink = clampf((d["t"] - d["batsin"]) / SINK, sink, 1.0)
		if not room.is_walkable(d["at"]): # Karosu düştü: ölü de devrilerek iner.
			d["dusus"] = d.get("dusus", 0.0) + delta
		var fall: float = d.get("dusus", 0.0)
		if sink >= 1.0 or fall > 0.9 or d["yas"] >= d.get("sakla", INF):
			_corpses.remove_at(n)
			continue
		var mm: MultiMesh = _layers[d["id"]]
		var k: int = used[d["id"]]
		used[d["id"]] = k + 1
		var pose := _stand(d, d["at"] - Vector3(0, sink * 0.9 * d["size"] + fall * fall * 11.0, 0))
		if fall > 0.0:
			pose.basis = Basis(Vector3(cos(d["face"]), 0, sin(d["face"])), fall * 1.6) * pose.basis
		mm.set_instance_transform(k, pose)
		mm.set_instance_color(k, Color(d["tint"], Anim.wound(d)))
		mm.set_instance_custom_data(k, Anim.custom(d, clips, 1.0 - clampf(d["yas"] / d.get("kor", length), 0.0, 1.0)))

func _layer(mesh: Mesh) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = swarm.limit + CORPSES
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	return mm
