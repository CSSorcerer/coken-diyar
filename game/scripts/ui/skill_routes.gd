extends RefCounted
## Yetenek ağacını üç yola dizer: satır (seviye kapısı) yükseldikçe durak yukarı çıkar; aynı satırdakiler `sutun` sırasıyla yolun iki yanına ortalanır. Yer veridedir.

const TOP := 146.0 ## İlk ve son durağın merkezi.
const BOTTOM := 560.0
const LANE := 276.0
const LEFT := 178.0 ## İlk yolun ortası.
const START_Y := 640.0
const SIDE := 124.0 ## Yan yana iki durağın aralığı.
const TIGHT := 92.0 ## Üç durak yan yanaysa.

var spots := {} ## Kimlik -> durağın merkezi.
var links: Array[Dictionary] = [] ## {bas, son, kimlik}: ayak izleri.
var node_size := 96.0

func _init(skills: Dictionary, trees: Array) -> void:
	var rows := 1
	var beside := {} ## "ağaç/satır" -> sütunlar.
	for id: String in skills:
		beside.get_or_add("%s/%d" % [skills[id]["agac"], int(skills[id]["satir"])], []).append(int(skills[id]["sutun"]))
		rows = maxi(rows, int(skills[id]["satir"]) + 1)
	var gap := (BOTTOM - TOP) / maxf(rows - 1, 1.0)
	node_size = clampf(gap - 14.0, 60.0, 96.0)
	if beside.values().any(func(list: Array) -> bool: return list.size() > 2):
		node_size = minf(node_size, TIGHT - 8.0)
	for id: String in skills:
		var lane := trees.find(skills[id]["agac"])
		var row := int(skills[id]["satir"])
		var list: Array = beside["%s/%d" % [skills[id]["agac"], row]]
		list.sort()
		var side: float = (list.find(int(skills[id]["sutun"])) - (list.size() - 1) * 0.5) * (SIDE if list.size() < 3 else TIGHT)
		# Yol hafifçe kıvrılır: basamaklar bir sağa bir sola kayar.
		spots[id] = Vector2(LEFT + lane * LANE + side + (9.0 if row % 2 == 0 else -9.0), BOTTOM - gap * row)
	for id: String in spots:
		var need: Variant = skills[id].get("on_kosul", [])
		var before: Array = need if need is Array else [need]
		if before.is_empty():
			before = [""]
		for from: String in before:
			var lane := trees.find(skills[id]["agac"])
			links.append({"bas": spots[from] if spots.has(from) else Vector2(LEFT + lane * LANE, START_Y), "son": spots[id], "kimlik": id})

## Bir bağın ayak izleri: hafif kıvrımlı yol üstünde [yer, açı].
func steps_of(link: Dictionary) -> Array:
	var out := []
	var a: Vector2 = link["bas"]
	var b: Vector2 = link["son"]
	var span := a.distance_to(b)
	var bend := (b - a).orthogonal().normalized() * minf(span * 0.12, 26.0) * (1.0 if int(a.x + b.y) % 2 == 0 else -1.0)
	var count := int(span / 21.0)
	for k in range(1, count):
		var t := float(k) / count
		var at := a.lerp(b, t) + bend * sin(t * PI)
		if at.distance_to(b) > node_size * 0.5 and at.distance_to(a) > (node_size * 0.5 if a.y < START_Y else 14.0):
			out.append([at, (b - a + bend * cos(t * PI) * PI / 1.0).angle()])
	return out
