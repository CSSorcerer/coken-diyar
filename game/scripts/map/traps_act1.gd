extends RefCounted
## 1. bölümün sonradan eklenen tuzakları (GDD 07). `w`: traps.gd, `trap`: kaydı.
## TRP_004 Aç Mezar: basınca toprak kabarır, eller fırlar, yakalayanı tutar; atılan kurtulur.
## TRP_005 Ölü Mektup Kutusu: kapağı tıkırdar, içi kızarır, ağzının önündeki hatta yanan mektuplar fırlatır.

const PARTS := {"TRP_004": ["mezar", "eller"], "TRP_005": ["kutu", "kapak"]} ## MDL_063; ikincisi oynar.
const MODEL := "MDL_063"
const Harm := preload("res://game/scripts/enemies/harm.gd")
const REST := 1.5 ## Ellerin dışarıda kaldığı süre.
const DEEP := -1.25 ## Ellerin toprağın altındaki yeri.
const REACH := 0.55 ## Mektubun değme yarıçapı.

## Kutu, ağzını en uzun açık yola çevirir; tuzak duvara ateş etmez.
static func placed(w: Node3D, trap: Dictionary) -> void:
	if trap["id"] != "TRP_005":
		return
	var best := -1
	var at: Vector3 = trap["node"].position
	for turn in 4:
		var way := Vector3.BACK.rotated(Vector3.UP, turn * PI / 2.0)
		var long := 0
		while long < 5 and _open(w, at + way * (long + 1) * 2.0):
			long += 1
		if long > best:
			best = long
			trap["node"].rotation.y = turn * PI / 2.0
	trap["yon"] = trap["node"].basis.z
	trap["mektup"] = 0

## Bölgenin içinde, yürünür karo mu? (tile_at dışarıyı kenara yapıştırır.)
static func _open(w: Node3D, at: Vector3) -> bool:
	return w.room.is_walkable(at) and w._flat(w.room.tile_center(w.room.tile_at(at)), at) < 1.0

static func tick(w: Node3D, trap: Dictionary, delta: float, data: Dictionary, at: Vector3) -> void:
	if trap["id"] == "TRP_004":
		_grave(w, trap, delta, data, at)
	else:
		_box(w, trap, delta, data, at)

static func _grave(w: Node3D, trap: Dictionary, delta: float, data: Dictionary, at: Vector3) -> void:
	trap["time"] -= delta
	if trap["phase"] == "" and w._someone_on(at):
		trap["phase"] = "kuruldu"
		trap["time"] = data["gecikme"]
		w.stirred.emit(at, trap["id"], {"sure": data["gecikme"]})
	elif trap["phase"] == "kuruldu" and trap["time"] <= 0.0:
		trap["phase"] = "cikti"
		trap["time"] = REST
		w._fire(trap, at)
		if w._on_tile(w.player.position, at):
			hurt_hero(w, data)
		for i in range(w.swarm.count() - 1, -1, -1):
			if w.swarm.awake[i] and w.swarm.falling[i] <= 0.0 and w._on_tile(w.swarm.pos[i], at):
				hurt_monster(w, i, data)
	elif trap["phase"] == "cikti" and trap["time"] <= 0.0:
		trap["phase"] = ""

static func _box(w: Node3D, trap: Dictionary, delta: float, data: Dictionary, at: Vector3) -> void:
	var before: float = trap["time"]
	trap["time"] = before + delta
	var quiet: float = float(data["aralik"]) - float(data["uyari"])
	if before < quiet and trap["time"] >= quiet:
		w.stirred.emit(at, trap["id"], {"sure": data["uyari"], "yon": trap["yon"], "uzun": data["menzil"]})
	if trap["time"] < float(data["aralik"]):
		return
	if trap["mektup"] == 0:
		w._fire(trap, at + trap["yon"] * 0.8)
	trap["mektup"] += 1
	var side: Vector3 = trap["yon"].rotated(Vector3.UP, PI / 2.0) * (0.25 * ((trap["mektup"] % 3) - 1))
	w.letters.append({"pos": at + trap["yon"] * 0.5 + side + Vector3(0, 0.75, 0), "vel": trap["yon"] * float(data["mermi_hizi"]), "left": float(data["menzil"]) / float(data["mermi_hizi"]), "id": trap["id"]})
	trap["time"] = float(data["aralik"]) - float(data["ara"])
	if trap["mektup"] >= int(data["adet"]):
		trap["mektup"] = 0
		trap["time"] = 0.0

## Uçan mektuplar: ilk değdiğini yakar, sütunda söner.
static func fly(w: Node3D, delta: float) -> void:
	for n in range(w.letters.size() - 1, -1, -1):
		var l: Dictionary = w.letters[n]
		l["pos"] += l["vel"] * delta
		l["left"] -= delta
		var data: Dictionary = w.defs[l["id"]]
		var gone: bool = l["left"] <= 0.0 or w.room.is_blocked(l["pos"])
		if not gone and w._flat(w.player.position, l["pos"]) < REACH and w._can_hurt():
			hurt_hero(w, data)
			gone = true
		var i: int = -1 if gone else w.swarm.first_within(l["pos"], REACH)
		if i >= 0 and w.swarm.awake[i]:
			hurt_monster(w, i, data)
			gone = true
		if gone:
			w.stirred.emit(l["pos"], "mektup", {})
			w.letters.remove_at(n)

static func hurt_hero(w: Node3D, data: Dictionary) -> void:
	if not w._can_hurt() or w.player.health.invulnerable > 0.0:
		return
	w.player.health.damage(float(data["hasar"]) * w.swarm.power, w.INVULN, false, data["tur"])
	for kind: String in data["etki"]:
		w.player.afflict(kind, float(data["etki"][kind][0]) * (w.swarm.power if kind != "bagli" else 1.0), float(data["etki"][kind][1]))

static func hurt_monster(w: Node3D, i: int, data: Dictionary) -> void:
	for kind: String in data["etki"]:
		Harm.afflict(w.swarm, i, kind, float(data["etki"][kind][0]) * w.swarm.power, float(data["etki"][kind][1]))
	w.swarm.hit(i, float(data["hasar"]) * w.swarm.power, data["tur"])

static func show(_w: Node3D, trap: Dictionary, delta: float, data: Dictionary) -> void:
	var part: Node3D = trap["part"]
	if trap["id"] == "TRP_004":
		# Boştayken de parmak uçları yoklar; uyarıda bilekler çıkar.
		trap["nabiz"] = float(trap.get("nabiz", trap["tile"])) + delta
		var goal: float = {"": DEEP + 0.2 * maxf(sin(trap["nabiz"] * 0.9), 0.0), "kuruldu": -0.72, "cikti": 0.0}[trap["phase"]]
		part.position.y = goal if delta == 0.0 else move_toward(part.position.y, goal, delta * (11.0 if trap["phase"] == "cikti" else 1.6))
		var grip := sin(trap["nabiz"] * (22.0 if trap["phase"] == "kuruldu" else 7.0)) * (0.0 if trap["phase"] == "" else 0.05)
		part.rotation = Vector3(grip, grip * 1.5, -grip)
		part.visible = part.position.y > DEEP + 0.02
		return
	var quiet: float = float(data["aralik"]) - float(data["uyari"])
	var open := 0.0
	if trap["mektup"] > 0:
		open = 1.25
	elif trap["time"] >= quiet:
		open = 0.25 + 0.2 * absf(sin(trap["time"] * 26.0))
	part.rotation.x = move_toward(part.rotation.x, -open, maxf(delta, 0.001) * 9.0)
