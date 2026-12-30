extends RefCounted
## Fareyle yürüyüşün süslerin arasından geçen yolu (path_finder.gd kurar, solids.gd'nin daireleri sınar).

const SUB := 5 ## solids.gd SUB ile aynı: karo, kenar başına bu kadar nokta.
const STRIDE := 14 ## Karo yolunun bir kerede ince aranan kısmı (karo).
const LOOK_DOTS := 10 ## Yolda bu kadar nokta ilerisine kestirilir.

var solids: WeakRef
var room: Node3D
var plan: Array[Vector3] = []
var _goal := Vector3.INF
var _step := 0

## Önü taşla kapalıyken `cells` karo yolunu izleyen, süslerin arasından geçen yolu kurar; ilk durağını verir.
## `_open_ways` o karoların noktaları arasında geçit olduğunu güvenceye alır. Yol varana dek değişmez: her karede yeniden
## seçilirse iki eş yol arasında gidip gelinir.
func around(from: Vector3, to: Vector3, next: Vector3, cells: Array[Vector2i]) -> Vector3:
	plan = _search(from, to, cells.slice(0, STRIDE))
	_step = 0
	_goal = to
	var at := follow(from, to)
	return next if at == Vector3.INF else at

## Kurulu yolda sıradaki durak; yol yoksa, bittiyse, hedef değiştiyse ya da yoldan savrulunduysa INF.
func follow(from: Vector3, to: Vector3) -> Vector3:
	if plan.is_empty() or _goal.distance_to(to) > 0.5:
		return Vector3.INF
	var own: RefCounted = solids.get_ref()
	if from.distance_to(plan[-1]) < 0.25 or own.free_line(from, own.rest(to, from)):
		plan.clear()
		return Vector3.INF
	for n in range(mini(_step + LOOK_DOTS, plan.size() - 1), _step - 1, -1):
		if own.free_line(from, plan[n]) or n == _step and from.distance_to(plan[n]) < 0.6:
			_step = n if from.distance_to(plan[n]) > 0.15 else mini(n + 1, plan.size() - 1)
			return plan[_step]
	plan.clear()
	return Vector3.INF

func _search(from: Vector3, to: Vector3, cells: Array[Vector2i]) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if cells.is_empty():
		return out
	var own: RefCounted = solids.get_ref()
	var width: int = room.grid.width
	var star := AStarGrid2D.new()
	var box := Rect2i(cells[0], Vector2i.ONE)
	for cell in cells:
		box = box.merge(Rect2i(cell, Vector2i.ONE))
	star.region = Rect2i(box.position * SUB, box.size * SUB)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	star.update()
	star.fill_solid_region(star.region)
	var tiles := {}
	for n in cells.size(): # Çapraz adımın iki yanındaki karolar da açıktır.
		tiles[cells[n]] = true
		if n > 0:
			tiles[Vector2i(cells[n].x, cells[n - 1].y)] = true
			tiles[Vector2i(cells[n - 1].x, cells[n].y)] = true
	var start := Vector2i.MAX
	var goal := Vector2i.MAX
	var near := INF
	var far := INF
	for cell: Vector2i in tiles:
		for y in SUB:
			for x in SUB:
				var at: Vector3 = own._spot(cell.y * width + cell.x, x, y)
				if not own.hit(at).is_empty():
					continue
				var dot := cell * SUB + Vector2i(x, y)
				star.set_point_solid(dot, false)
				if at.distance_squared_to(from) < near:
					near = at.distance_squared_to(from)
					start = dot
				if cell == cells[-1] and at.distance_squared_to(to) < far:
					far = at.distance_squared_to(to)
					goal = dot
	if start == Vector2i.MAX or goal == Vector2i.MAX:
		return out
	for dot: Vector2i in star.get_id_path(start, goal, true):
		out.append(own._spot(dot.y / SUB * width + dot.x / SUB, dot.x % SUB, dot.y % SUB))
	return out
