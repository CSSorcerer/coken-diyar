extends RefCounted
## Yetenek ağacını üç yola dizer: gerekli seviye yükseldikçe durak yukarı çıkar. Yeni yetenek kendiliğinden yer bulur.

const TOP := 172.0 ## İlk ve son durağın merkezi.
const BOTTOM := 566.0
const LANE := 276.0
const LEFT := 178.0 ## İlk yolun ortası.
const START_Y := 640.0
const SIDE := 100.0 ## Yan yana durakların aralığı.

var spots := {} ## Kimlik -> durağın merkezi.
var links: Array[Dictionary] = [] ## {bas, son, kimlik}: ayak izleri.
var node_size := 96.0

func _init(skills: Dictionary, trees: Array) -> void:
	for lane in trees.size():
		var levels := {}
		for id: String in skills:
			if skills[id]["agac"] == trees[lane]:
				var need := int(skills[id]["gerekli_seviye"])
				levels[need] = levels.get(need, []) + [id]
		var steps := levels.keys()
		steps.sort()
		var gap := (BOTTOM - TOP) / maxf(steps.size() - 1, 1.0)
		if steps.size() > 1:
			node_size = minf(node_size, maxf(gap - 8.0, 60.0))
		for k in steps.size():
			var row: Array = levels[steps[k]]
			for n in row.size():
				var x := (n - (row.size() - 1) * 0.5) * SIDE
				# Tek duraklı basamak bir sağa bir sola: yol kıvrılır.
				if row.size() == 1:
					x = 30.0 if k % 2 == 0 else -34.0
				spots[row[n]] = Vector2(LEFT + lane * LANE + x, BOTTOM - gap * k)
	for id: String in spots:
		var before: String = skills[id].get("on_kosul", "")
		var lane := trees.find(skills[id]["agac"])
		links.append({"bas": spots[before] if spots.has(before) else Vector2(LEFT + lane * LANE, START_Y), "son": spots[id], "kimlik": id})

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
