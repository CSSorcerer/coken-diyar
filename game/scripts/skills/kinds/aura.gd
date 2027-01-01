extends RefCounted
## `aura` (aktif): süre boyunca kahramanla gelen halka. yaricap, sure, ara (`hasar` saniyelik), `statlar` ve `hizlanma` kahramana, `etki` değenlere.
## Pasif `aura` (Bekçi Halesi) engine_live.gd'de, `book.auras` ile yürür.

static func cast(w: RefCounted, id: String, s: Dictionary, from: Vector3, _spot: Vector3, _way: Vector3) -> void:
	for e: Dictionary in w.live:
		if e["tur"] == "aura" and e["id"] == id: # Yeniden kullanılınca süre tazelenir.
			e["left"] = w.n(id, "sure")
			return
	if s.has("statlar") or s.has("hizlanma"):
		w._empower(id, s)
	w.live.append({"tur": "aura", "id": id, "pos": from, "left": w.n(id, "sure"), "yas": 0.0, "sonraki": 0.2})
	w.Kinds.Larder.arm(w, id, w.live[-1])

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	e["yas"] += delta
	e["pos"] = hero
	e["sonraki"] -= delta
	if e["sonraki"] <= 0.0:
		var beat: float = w.n(e["id"], "ara", 0.5)
		e["sonraki"] = maxf(e["sonraki"], -delta) + beat
		if w.strike(e["id"], hero, w.book.reach(e["id"]), w.damage(e["id"], e) * beat) > 0:
			w.book.acted.emit("aura", hero, {"id": e["id"], "yari": w.book.reach(e["id"])})
	return true

static func close(_w: RefCounted, _e: Dictionary, _why: String) -> void:
	pass
