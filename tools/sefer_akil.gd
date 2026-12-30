extends RefCounted
## Ölçüm oyuncusunun aklı (tools/denge_sefer.gd): en yakına yürür, vurur, gecikerek kaçar, atılır, iksir içer.
## Kaçış insan gibi geç başlar (uyarının son 0,6 saniyesi); her zaman kusursuz değildir.

const Duel := preload("res://tools/denge_dovus.gd")
const Last := preload("res://game/scripts/enemies/last_master.gd")
const LAZY := 0.6 ## Tehlikeyi bu kadar kala görür (s).

var main: Node
var melee := false
var reach := 6.0
var way: Array[Vector3] = []
var n := 0
var drunk := 0
var _saw := false
var _prey := -1
var _count := 0
var _seen_from := {} ## Karo yolu ağacı: karo -> geldiği karo.

func _init(node: Node, tree: String) -> void:
	main = node
	melee = main.class_id in ["CHR_003", "CHR_004"] or tree == "saniye"
	reach = 1.7 if melee else 6.0

static func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Kahramandan karo karo ulaşılan her yer (genişlik öncelikli).
func survey() -> Dictionary:
	var room: Node3D = main.room
	var from: int = room.tile_at(main.player.position)
	_seen_from = {from: -1}
	var open: Array[int] = [from]
	var k := 0
	while k < open.size():
		var tile := open[k]
		k += 1
		for near: int in room.grid.neighbors(tile):
			if not _seen_from.has(near) and room.is_walkable(room.tile_center(near)) and not room.is_blocked(room.tile_center(near)):
				_seen_from[near] = tile
				open.append(near)
	return _seen_from

func reachable(at: Vector3) -> bool:
	var tile: int = main.room.tile_at(at)
	if _seen_from.has(tile):
		return true
	for near: int in main.room.grid.neighbors(tile) if tile >= 0 else []:
		if _seen_from.has(near):
			return true
	return false

func go(goal: Vector3) -> Vector2:
	var p: Vector3 = main.player.position
	var next: Vector3 = main.mouse.PathFinder.next_point(main.room, p, goal)
	return Vector2(next.x - p.x, next.z - p.z).normalized()

## En yakın ulaşılır canavar; yoksa -1.
func prey() -> int:
	var s: RefCounted = main.swarm_view.swarm
	if n % 8 != 0 and _prey >= 0 and s.count() == _count and s.falling[_prey] <= 0.0:
		return _prey
	_count = s.count()
	var best := -1
	var gap := INF
	for i: int in s.count():
		if s.falling[i] > 0.0:
			continue
		var d := flat(s.pos[i], main.player.position) + (0.0 if reachable(s.pos[i]) else 500.0)
		if d < gap:
			gap = d
			best = i
	_prey = best
	return best

## Bir karelik oyun. Dövüşte mi, onu döndürür.
func play(target: int) -> bool:
	n += 1
	var p: Node3D = main.player
	var s: RefCounted = main.swarm_view.swarm
	var health: RefCounted = p.health
	if health.hp < health.max_hp * 0.4 and n % 30 == 0 and main.inventory.drink("can", health, main.potion_rules["can"]):
		drunk += 1
	if health.mana < health.max_mana * 0.15 and n % 30 == 0:
		main.inventory.drink("mana", health, main.potion_rules["mana"])
	Input.action_release("dash")
	var at: Vector3 = s.pos[target]
	var gap := flat(at, p.position)
	var out := Vector2(p.position.x - at.x, p.position.z - at.z).normalized()
	var hidden: bool = s.mind[target].has("gizli") or s.awake[target] == 0 and gap > 3.0
	var sees: bool = not hidden and gap < reach + 1.0 and (n % 5 != 0 and _saw or s.Brain.sees(s, p.position, at))
	_saw = sees
	var steer := Vector2.ZERO
	if gap > reach or not sees:
		steer = go(at) if n % 10 == 0 or p.steer == Vector2.ZERO else p.steer
	elif not melee and gap < 2.4:
		steer = out.rotated(0.6)
	var flee := _danger(p, s)
	var dash := false
	if flee != Vector3.ZERO:
		steer = Vector2(flee.x, flee.z).normalized()
		dash = flee.y > 0.5 and p.cooldown_left <= 0.0
	var step := p.position + Vector3(steer.x, 0, steer.y) * 1.0
	if steer != Vector2.ZERO and (not main.room.is_solid(step) or main.room.is_blocked(step)):
		var turn := [0.8, -0.8, 1.6, -1.6, 2.4, -2.4].filter(func(a: float) -> bool:
			var q: Vector3 = p.position + Vector3(steer.x, 0, steer.y).rotated(Vector3.UP, -a)
			return main.room.is_solid(q) and not main.room.is_blocked(q))
		steer = (steer.rotated(turn[0]) if flee != Vector3.ZERO else go(at)) if not turn.is_empty() else go(at)
		dash = false
	p.steer = steer
	if dash:
		p.face(steer)
		Input.action_press("dash")
	main.arsenal_view.arsenal.aim = at if gap < reach + 1.5 else Vector3.INF
	main.arsenal_view.mouse_attack = gap < reach + 1.5
	if gap < 7.5 and n % 30 == 0:
		var book: RefCounted = main.skill_view.book
		if steer == Vector2.ZERO:
			p.face(-out)
		book.aim = at
		for slot in 4:
			if book.slots[slot] != "" and float(book.cooldowns.get(book.slots[slot], 0.0)) <= 0.0:
				main.skill_view.use(slot)
				if float(book.cooldowns.get(book.slots[slot], 0.0)) > 0.0:
					break
	return gap < 10.0

## Kaçış yönü; y = 1: atılacak kadar yakın. Tehlike yoksa ZERO.
func _danger(p: Node3D, s: RefCounted) -> Vector3:
	for o: Dictionary in s.omens + s.slams:
		var off: Vector3 = p.position - o["pos"]
		off.y = 0.0
		var left := float(o.get("left", 0.5))
		if off.length() < float(o.get("yari", o.get("radius", 1.0))) + 0.4 and left < LAZY:
			var clear := off.normalized() if off.length() > 0.1 else Vector3.BACK
			return Vector3(clear.x, float(left < 0.3), clear.z)
	for sign: Dictionary in s.signs:
		if float(sign["left"]) > LAZY:
			continue
		var off: Vector3 = p.position - sign["pos"]
		var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
		if sign["tur"] == 6.0 and sign["ton"] != Color.WHITE: # Okunan satırda altın boşluğa.
			var over := -off.dot(side)
			if absf(over) > 0.3:
				return side * signf(over)
		if (sign["tur"] == 8.0 and off.length() < sign["alan"].x * 0.55) or (sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.5 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5):
			return side * (1.0 if off.dot(side) >= 0.0 else -1.0)
	var b: Dictionary = s.packs.get(Last.KEY, {})
	if not (b.get("guvenli", {}) as Dictionary).is_empty() and flat(p.position, b["guvenli"]["pos"]) > 2.0:
		var home: Vector3 = b["guvenli"]["pos"] - p.position
		home.y = 0.0
		return home.normalized()
	for hand: Dictionary in b.get("kol", []):
		var gap := fposmod(Last.angle_of(p.position) - float(hand["aci"]), TAU)
		var out := Vector2(p.position.x, p.position.z).length()
		if hand["bek"] <= 0.0 and gap < 0.45 and out > 1.4 and out < 9.8:
			var along: Vector3 = Last.way(float(hand["aci"]) + PI * 0.5)
			var ready: bool = p.cooldown_left <= 0.0
			along *= -1.0 if ready else 1.0
			return Vector3(along.x, float(ready and gap * out < 1.5), along.z)
	return Vector3.ZERO
