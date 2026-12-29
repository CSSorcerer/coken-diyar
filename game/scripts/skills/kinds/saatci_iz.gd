extends RefCounted
## Geri sarma tamponu (SKL_241, `geri_sar`): kahramanın son üç saniyesi, saniyede on kare: yer, can. Yalnız sağlam yerde yazılır; bölge değişince silinir, kayda girmez.
## Geri dönülen yer bu arada çöktüyse yol üstündeki en eski sağlam kare, o da yoksa en yakın sağlam karo seçilir.

const RATE := 0.1
const JUMP := 9.0 ## Bir karede bundan uzağa giden bölge değiştirmiştir.

static func frames(w: RefCounted) -> Array:
	if not w.has_meta("gecmis"):
		w.set_meta("gecmis", [])
	return w.get_meta("gecmis")

static func note(w: RefCounted, delta: float, hero: Vector3) -> void:
	var wait: float = float(w.get_meta("gecmis_an", 0.0)) - delta
	if wait > 0.0:
		w.set_meta("gecmis_an", wait)
		return
	w.set_meta("gecmis_an", maxf(wait + RATE, 0.0))
	var past := frames(w)
	if not past.is_empty() and (past[-1]["yer"] as Vector3).distance_to(hero) > JUMP:
		past.clear()
	if w.book.room == null or w.book.room.is_walkable(hero):
		past.append({"yer": Vector3(hero.x, 0, hero.z), "can": w.book.vitals.hp})
	while past.size() > _span(w):
		past.pop_front()

static func _span(w: RefCounted) -> int:
	for s: Dictionary in w.book.skills.values():
		if s.has("geri_sar"):
			return roundi(float(s["geri_sar"]) / RATE)
	return 1

static func forget(w: RefCounted) -> void:
	if w.has_meta("gecmis"):
		w.get_meta("gecmis").clear()
		w.get_meta("yanki", []).clear()
		w.get_meta("dusunce", []).clear()

static func take_back(w: RefCounted, id: String) -> void:
	var hero: Vector3 = w.book.player.position if w.book.player else Vector3.ZERO
	var past := frames(w)
	var goal: Dictionary = {"yer": hero, "can": w.book.vitals.hp}
	var road: Array[Vector3] = [hero]
	for k in range(past.size() - 1, -1, -1):
		if k % 3 == 0:
			road.append(past[k]["yer"])
	for frame: Dictionary in past:
		if w.book.room == null or (w.book.room.is_solid(frame["yer"]) and not w.book.room.is_blocked(frame["yer"])):
			goal = frame
			break
	var to: Vector3 = goal["yer"]
	if w.book.room and not w.book.room.is_solid(to):
		to = w.book.room.nearest_safe(to)
	road.append(to)
	var most := 0.0 ## Bu üç saniyede olunan en yüksek can: kaybedilenin payı geri gelir.
	for frame: Dictionary in past:
		most = maxf(most, frame["can"])
	var back: float = maxf(most - w.book.vitals.hp, 0.0) * w.n(id, "can_geri")
	if w.book.player:
		w.book.player.position = to
		w.book.player.last_solid = to
		w.book.player.push = Vector3.ZERO
		w.book.player.fx.clear() # O anda üstünde olmayan yanık, zehir ve bağ geride kalır.
		w.book.vitals.invulnerable = maxf(w.book.vitals.invulnerable, 0.45)
	if back > 0.0:
		w.book.vitals.heal(back)
	past.clear()
	w.strike(id, to, w.book.reach(id), w.damage(id))
	w.book.acted.emit("geri", hero, {"id": id, "yer": to, "yol": road, "can": back})
	w.book.landed.emit(to, w.book.reach(id), "koli")

## Duruş (kulenin mekaniği) Saatçi'yi tutamaz: saati o yaptı. Silahı ve yetenekleri akmayı sürdürür, çevresi donuk kalır (GDD 18).
static func unbound(main: Node) -> void:
	var land: Node3D = main.player.terrain
	if land and main.player.timeless and land.by.has("durus") and land.by["durus"].held():
		for node: Node in [main.arsenal_view, main.skill_view]:
			node.set_process(true)
