extends RefCounted
## Canavarların kullandığı çevre: mezar, fener, ışık, tuzak karosu. Yetenekler de buradan ışık arar.

var room: Node3D
var ruin: Node3D ## Yıkım (wreck/ruin.gd); yoksa yalnız bakılır.
var beacons: Array[Dictionary] = [] ## Kahramanın diktiği fenerler: {"yer", "acik"}.

func tile_at(at: Vector3) -> int:
	return room.tile_at(at)

func _props(at: Vector3, reach: float, wanted: Callable) -> Dictionary:
	var best := {}
	if room.painted == null:
		return best
	var from: Vector2i = room.painted.layers.cell_of(at - Vector3(reach, 0, reach))
	var to: Vector2i = room.painted.layers.cell_of(at + Vector3(reach, 0, reach))
	for y in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			for prop: Dictionary in room.painted.props.get(Vector2i(x, y), []):
				var gap: float = (prop["at"] as Vector3).distance_to(at)
				if gap <= reach and not prop.has("kirik") and wanted.call(prop["tur"]):
					best = prop
					reach = gap
	return best

## En yakın mezarın önü (kameraya bakan yanı); zindanda lahit. Yoksa INF.
func grave_near(at: Vector3, reach: float) -> Vector3:
	var prop := _props(at, reach, func(kind: String) -> bool: return kind.begins_with("mezar") or kind == "lahit")
	return prop["at"] + Vector3(0, 0, 1.25 if prop["tur"] == "lahit" else 0.75) if not prop.is_empty() else Vector3.INF

## En yakın yanan fener direği (devrilebilir).
func lamp_near(at: Vector3, reach: float) -> Dictionary:
	var prop := _props(at, reach, func(kind: String) -> bool: return kind == "fener")
	return {} if prop.has("sonuk") else prop

func topple(prop: Dictionary, way: Vector3) -> void:
	if ruin and ruin.alive:
		ruin.breakables.hit(prop, 999.0, Vector3(way.x, 0, way.z).normalized())

## En yakın ışık: bölgenin feneri ya da kahramanın nöbetçisi.
func light_near(at: Vector3, reach: float) -> Dictionary:
	var best := {}
	var list: Array = beacons.duplicate()
	if room.painted:
		list.append_array(room.painted.lanterns)
	for lamp: Dictionary in list:
		var gap := Vector2(lamp["yer"].x - at.x, lamp["yer"].z - at.z).length()
		if lamp["acik"] and not lamp.has("sonuk") and gap <= reach:
			best = lamp
			reach = gap
	return best

func lights_within(at: Vector3, reach: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if room.painted:
		for lamp: Dictionary in room.painted.lanterns:
			if lamp["acik"] and not lamp.has("sonuk") and Vector2(lamp["yer"].x - at.x, lamp["yer"].z - at.z).length() <= reach:
				out.append(lamp)
	return out

## Güveler ışığı boğar: fener direği yerinde kalır, alevi söner.
func smother(lamp: Dictionary) -> void:
	if beacons.has(lamp):
		lamp["bogulan"] = true
		return
	if ruin == null or not ruin.alive or not lamp.has("hucre"):
		return
	for prop: Dictionary in room.painted.props.get(lamp["hucre"], []):
		if prop.has("lamba") and is_same(prop["lamba"], lamp) and not prop.has("kirik"):
			ruin.breakables.douse(prop, 1.4)
			return
