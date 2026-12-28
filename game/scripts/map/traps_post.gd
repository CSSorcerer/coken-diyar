extends RefCounted
## Mermi atan tuzak (GDD 07): Ölü Mektup Kutusu. Kapağı tıkırdar, içi kızarır, ağzının önündeki hatta yanan mektuplar fırlatır. `w`: traps.gd.

const REACH := 0.55 ## Mektubun değme yarıçapı.

## Kutu, ağzını en uzun açık yola çevirir; tuzak duvara ateş etmez.
static func placed(w: Node3D, trap: Dictionary) -> void:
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
			w.hurt_hero(data)
			gone = true
		var i: int = -1 if gone else w.swarm.first_within(l["pos"], REACH)
		if i >= 0 and w.swarm.awake[i]:
			w.hurt_monster(i, data)
			gone = true
		if gone:
			w.stirred.emit(l["pos"], "mektup", {})
			w.letters.remove_at(n)
