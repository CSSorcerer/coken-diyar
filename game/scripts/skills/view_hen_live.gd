extends RefCounted
## Tavuk Büyücüsü'nün yaşayan parçaları, her kare: civcivler, horoz, yumurtalar, yanan sarı, küçük güneş, tüy bulutu, huzme, göç. `h`: view_hen.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const RIM := Color(0.93, 0.9, 0.82)

var h: RefCounted
var _time := 0.0

func draw(delta: float) -> void:
	_time += delta
	for e: Dictionary in h.book.engine.live:
		match e["tur"]:
			"yoldas":
				_mate(e, delta)
			"mermi":
				_bolt(e)
			"alan":
				_field(e, delta)
			"kapan":
				_buried(e)
			"kanal":
				_beam(e, delta)
			"guclen":
				_wing(e)
	_bits(delta)
	for i: int in h.main.swarm_view.swarm.count(): # Gagalama Sırası: işaretlinin başında pençe döner.
		if h.main.swarm_view.swarm.fx[i].has("isaret"):
			h.fx.now(Fx.PECK, h.fx.facing(h.main.swarm_view.swarm.pos[i] + Vector3(0, 2.35 + 0.1 * sin(_time * 4.0 + i), 0), 0.75), Color(1.0, 0.34, 0.16), 0.0, 1.0, 0.4)

## Yandaş: hâline göre klip, yumuşak geçiş, yumurta ve kabuk şapka.
func _mate(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var chick: bool = e["birim"] == "civciv"
	var size := (0.95 + 0.07 * float(e["sira"] % 4)) * (1.25 if chick else 1.0)
	if e["hal"] == "yumurta": # İçeriden vuruldukça sallanır; çıkmaya yakın hızlanır.
		var near: float = e["yas"] / h.book.engine.n(e["id"], "dogus_sn")
		var knock: float = 0.16 * near * sin(_time * (9.0 + 14.0 * near)) * step(0.4, fmod(e["yas"], 1.3))
		h.brood.put("yumurta", Transform3D(Basis(Vector3.UP, e["yaw"]) * Basis(Vector3.BACK, knock), at))
		h.fx.now(Fx.SHADE, h.fx.flat(at, 0.5), Color.BLACK)
		if near > 0.7:
			h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, 0.2, 0), 0.7 + 0.5 * near), h.DOWNY, 0.4)
		return
	var clip := "idle"
	var time: float = e["omur"] + e["sira"] * 0.7
	var lift := 0.0
	match e["hal"]:
		"dogus":
			size *= clampf(e["yas"] / 0.3, 0.2, 1.0)
			lift = 0.35 * sin(minf(e["yas"] / 0.55, 1.0) * PI) if chick else 2.2 * (1.0 - minf(e["yas"] / 0.45, 1.0))
			clip = "attack" if chick else "die" # Horoz inerken kanat açıp öter.
			time = e["yas"]
		"olu":
			clip = "die"
			time = e["yas"]
		"vur":
			clip = "attack"
			time = e["yas"]
		_:
			if e["yuru"] > 0.4:
				clip = "run"
				time = e["omur"] * clampf(e["yuru"] / 5.0, 0.7, 1.5)
			elif e["omur"] - float(e.get("vuruldu", -9.0)) < 0.3:
				clip = "hit"
				time = e["omur"] - e["vuruldu"]
	if h.main.room and not h.main.room.is_walkable(at): # Boşluğun üstünde kanat çırpar.
		lift += 0.55 + 0.12 * sin(_time * 22.0)
		clip = "attack"
		time = fmod(_time, 0.45)
	if e.get("klip", "") != clip:
		e["onceki"] = e.get("klip", clip)
		e["onceki_an"] = e.get("klip_an", time)
		e["klip"] = clip
		e["gecis"] = 0.0
	e["klip_an"] = time
	e["gecis"] = minf(e.get("gecis", 0.0) + delta * 9.0, 1.0)
	e["yuk"] = lerpf(e.get("yuk", lift), lift, minf(delta * 12.0, 1.0))
	var tint := Color(1, 1, 1, 0)
	if e["omur"] - float(e.get("vuruldu", -9.0)) < 0.08:
		tint = Color(9.0, 6.0, 4.0, 0)
	elif chick: # Her biri biraz başka: saman, küllü, kızılca.
		tint = [Color(1, 1, 1, 0), Color(1.25, 1.12, 0.95, 0), Color(1.3, 1.0, 0.8, 0), Color(1.05, 1.1, 1.2, 0)][e["sira"] % 4]
	var fade: float = 1.0 - e["yas"] / 0.9 if e["hal"] == "olu" else 1.0
	var where := Transform3D(Basis(Vector3.UP, e["yaw"]).scaled(Vector3.ONE * size * (0.35 + 0.65 * minf(fade * 2.0, 1.0))), at + Vector3(0, e["yuk"], 0))
	h.brood.unit(e["birim"], where, clip, time, e["onceki"], e["onceki_an"], e["gecis"], tint, fade)
	h.fx.now(Fx.SHADE, h.fx.flat(at, 0.55 if chick else 2.1), Color.BLACK, 0.0, 1.0 - minf(float(e["yuk"]), 0.8))
	if chick and e["omur"] < 9.0 and e["hal"] in ["dogus", "gez", "vur"]: # Yeni çıkan, kabuğunu bir süre başında taşır.
		h.brood.put("kabuk", where * Transform3D(Basis(Vector3.RIGHT, PI + 0.25).scaled(Vector3.ONE * 0.6), Vector3(0, 0.375, 0.05)))
	elif not chick:
		h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, 1.9 + e["yuk"], 0), 2.6 + 0.2 * sin(_time * 5.0)), h.DAWN, 0.35)
		if randf() < delta * 5.0:
			h.out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.5, 0.5), randf_range(0.8, 2.2), randf_range(-0.5, 0.5)), Vector3(0, 0.9, 0), 1.0, 0.2, 0.05, Color(h.GOLD, 1.0), 1.0, -0.2, 0.4, 3.0)
	if float(e["perde"]) > 0.0:
		h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, 0.25 if chick else 1.4, 0), 0.9 if chick else 3.0), h.DOWNY, 0.3, 0.8)

static func step(edge: float, x: float) -> float:
	return 1.0 if x >= edge else 0.0

func _bolt(e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	var way: Vector3 = (e["vel"] as Vector3).normalized()
	match e["id"]:
		"SKL_100":
			h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.5, at + way * 0.2, 0.7), h.DAWN)
			h.fx.now(Fx.SUN, h.fx.facing(at, 0.85), h.DAWN, 0.0, 1.0, 0.2)
			h.fx.now(Fx.GLOW, h.fx.flat(at, 2.0), h.DAWN, 0.2, 0.8)
			if randf() < 0.5:
				h.out().fly(Sprites.PETAL, Sprites.FACE, at, way * 0.4 + Vector3(randf_range(-0.5, 0.5), randf_range(0.1, 0.8), 0), 0.6, 0.2, 0.05, Color(h.GOLD, 1.0), 1.0, 0.0, 1.0, 4.0)
		"SKL_111":
			var far: float = e["left"] * h.book.engine.n(e["id"], "hiz") / (h.book.engine.n(e["id"], "menzil") * 1.3)
			var high := Vector3(0, 1.0 * sin(clampf(far, 0.0, 1.0) * PI), 0)
			h.brood.put("yumurta", Transform3D(Basis(way.cross(Vector3.UP).normalized(), -_time * 13.0).scaled(Vector3.ONE * 1.25) * Basis.IDENTITY, at + high - Vector3(0, 0.2, 0)))
			h.fx.now(Fx.GLOW, h.fx.facing(at + high, 0.9), h.DOWNY, 0.3)
			h.fx.now(Fx.SHADE, h.fx.flat(at, 0.55), Color.BLACK)
		_:
			h.fx.now(Fx.QUILL, h.fx.between(at - way * 0.5, at + way * 0.55, 0.34), Color(0.8, 0.82, 0.95), 0.0, 1.0, fmod(at.x * 0.31 + 5.0, 1.0))
			h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.5, at - way * 0.2, 0.35), h.SKY, 0.2, 0.7)

func _field(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var wide: float = h.book.reach(e["id"]) * 2.0
	if e.has("iz"):
		return
	var age: float = e["yas"] - e["uyari"]
	var near: float = clampf(age / 0.35, 0.0, 1.0) * clampf(e["left"] / 0.6, 0.0, 1.0)
	match e["id"]:
		"SKL_101":
			var on: float = clampf((age - 0.16) / 0.2, 0.0, 1.0) * clampf(e["left"] / 0.8, 0.0, 1.0)
			h.fx.now(Fx.YOLK, h.fx.flat(at, wide * (0.6 + 0.55 * on), at.x), h.DAWN, 1.0 - sqrt(on), 1.0, fmod(absf(at.x + at.z) * 0.37, 1.0))
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.4), h.DAWN, 0.4, on * (0.8 + 0.2 * sin(_time * 11.0)))
			if on > 0.4 and randf() < delta * 16.0:
				var spot := at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * wide * 0.4
				h.out().fly(Sprites.TONGUE + randi() % 2, Sprites.FACE, spot + Vector3(0, 0.3, 0), Vector3(0, 0.8, 0), 0.6, 0.75, 0.2, Color(h.DAWN.lerp(h.GOLD, randf()), 1.0), 1.0, 0.0, 0.5, 0.0, randf_range(-0.25, 0.25))
		"SKL_107":
			var rise := clampf(e["yas"] / maxf(e["uyari"], 0.1), 0.0, 1.0)
			var set_: float = clampf(e["left"] / 0.7, 0.0, 1.0)
			var high := at + Vector3(0, lerpf(0.2, 2.5, rise * rise) * (0.4 + 0.6 * set_) + 0.08 * sin(_time * 1.7), 0)
			var size: float = lerpf(0.7, 3.9, rise) * set_
			h.fx.now(Fx.SUN, h.fx.facing(high, size), h.DAWN, 0.0, 1.0, 0.6)
			h.fx.now(Fx.GLOW, h.fx.facing(high, size * 2.4), h.GOLD, 0.45)
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.DAWN, 0.0, near)
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.3), h.GOLD, 0.25, near)
			e["parla"] = float(e.get("parla", 0.0)) - delta
			if e["parla"] <= 0.0: # Küçük güneş gerçekten aydınlatır.
				e["parla"] = 0.25
				h.stage.flash(high + Vector3(0, 0.6, 0), h.GOLD, 6.5 * rise * set_ + 0.1, 1.6, 13.0)
				h.out().fly(Sprites.PETAL, Sprites.FACE, high + Vector3(randf_range(-0.7, 0.7), -0.4, 0), Vector3(randf_range(-0.6, 0.6), -1.0, 0), 1.0, 0.3, 0.08, Color(h.GOLD, 1.0), 1.0, 1.0, 0.5, 3.0)
		"SKL_123":
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.SKY, 0.0, 0.6 * near)
			for k in 22:
				var a := _time * (0.5 + 0.05 * (k % 5)) + k * 2.4
				var far := wide * 0.5 * (0.25 + 0.75 * fmod(k * 0.618, 1.0))
				var spot := at + Vector3(cos(a) * far, 0.35 + 0.9 * fmod(k * 0.37, 1.0) + 0.15 * sin(_time * 1.3 + k), sin(a) * far)
				var turn := Basis.from_euler(Vector3(-0.9 + 0.5 * sin(_time + k), a, 0.6 * sin(_time * 1.7 + k * 2.0)))
				h.fx.now(Fx.QUILL, Transform3D(turn.scaled_local(Vector3(0.62, 0.34, 1.0)), spot), RIM, 0.0, near, fmod(k * 0.21, 1.0))
			if randf() < delta * 7.0:
				h.out().fly(Sprites.MIST + randi() % 2, Sprites.FACE, at + Vector3(randf_range(-1, 1), 0.2, randf_range(-1, 1)).normalized() * wide * 0.3 * randf(), Vector3(randf_range(-0.4, 0.4), 0.3, 0), 1.6, 1.2, 2.2, Color(0.75, 0.76, 0.82, 0.3), 0.0, 0.0, 0.6, 0.4)

## Gömülü yumurta: tepesi topraktan görünür; canavar yaklaştıkça titrer ve çatlaklarından ışık sızar.
func _buried(e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	var sink: float = clampf(e["yas"] / 0.35, 0.0, 1.0)
	var close: Array[Vector3] = h.main.swarm_view.swarm.nearest(at, 4.0, 1)
	var fear := 0.0 if close.is_empty() else clampf(1.0 - close[0].distance_to(at) / 4.0, 0.0, 1.0)
	h.brood.put("kazik", Transform3D(Basis(Vector3.UP, at.x * 3.0).scaled(Vector3.ONE * (0.4 + 0.6 * sink)), at))
	h.brood.put("yumurta", Transform3D(Basis(Vector3.BACK, 0.12 + 0.13 * fear * sin(_time * 32.0)) * Basis(Vector3.UP, at.z), at + Vector3(0, 0.2 - 0.3 * sink, 0)))
	h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, 0.15, 0), 0.6 + 1.0 * fear), h.GOLD, 0.3, 0.35 + 0.65 * fear)

func _beam(e: Dictionary, delta: float) -> void:
	h.rig().held_clip = h.book.skills[e["id"]].get("klip", "")
	var hero: Vector3 = h.main.player.position
	var way: Vector3 = e["yon"]
	if e["id"] == "SKL_106": # Huzme: asanın ucundaki güneşten akan geç ışık.
		var hand: Vector3 = h.rig().muzzle_at()
		var far: Vector3 = hero + way * maxf(e["uzun"], 1.0) + Vector3(0, 0.7, 0)
		var thick: float = h.book.engine.n(e["id"], "genislik") * 2.6
		h.fx.now(Fx.BEAM, h.fx.between(hand, far, thick), h.DAWN)
		h.fx.now(Fx.BEAM, h.fx.between(hand, far, thick * 0.45), h.GOLD, 0.0, 1.0, 0.8)
		h.fx.now(Fx.SUN, h.fx.facing(hand, 1.35 + 0.1 * sin(_time * 17.0)), h.DAWN)
		h.fx.now(Fx.FLASH, h.fx.facing(far, 2.4), h.GOLD, 0.2, 1.0, fmod(_time * 3.0, 1.0))
		h.fx.now(Fx.YOLK, h.fx.flat(far, 1.6), h.DAWN, 0.25, 0.8, 0.4)
		return
	# Büyük Göç: binlerce kuşun hayali sırtından gelip ışığın yönüne akar.
	var side := way.cross(Vector3.UP).normalized()
	var width: float = h.book.engine.n(e["id"], "genislik")
	var fade: float = clampf(e["left"] / 0.6, 0.0, 1.0) * clampf((h.book.engine.n(e["id"], "sure") - e["left"]) / 0.4, 0.0, 1.0)
	var face: Basis = h.fx._face
	var lean := atan2(-(way.dot(face.x)), way.dot(face.y)) # Ekrandaki uçuş yönü.
	for k in 46:
		var go := fmod(_time * (0.62 + 0.13 * fmod(k * 0.618, 1.0)) + k * 0.617, 1.0)
		var row := (fmod(k * 0.381, 1.0) - 0.5) * 2.0
		var spot := hero + way * lerpf(-7.0, 13.5, go) + side * row * width * (0.8 + 0.25 * go) + Vector3(0, 1.1 + 0.9 * fmod(k * 0.27, 1.0) + 0.2 * sin(_time * 2.0 + k), 0)
		var size := 0.9 + 0.7 * fmod(k * 0.73, 1.0)
		var turn := Transform3D((face * Basis(Vector3.BACK, lean)).scaled_local(Vector3(size, size, 1)), spot)
		h.fx.now(Fx.BIRD, turn, h.SKY, fmod(_time * 2.1 + k * 0.29, 1.0), fade * sin(go * PI))
	for k in 6:
		var go := fmod(_time * 1.3 + k * 0.167, 1.0)
		var a := hero + way * lerpf(-4.0, 11.0, go) + side * (k - 2.5) * width * 0.34 + Vector3(0, 0.6, 0)
		h.fx.now(Fx.SLASH, h.fx.between(a, a + way * 2.8, 0.8), h.SKY, 0.35, fade * sin(go * PI))
	if randf() < delta * 14.0:
		h.feathers(hero + way * randf_range(-2.0, 9.0) + side * randf_range(-1, 1) * width + Vector3(0, 2.0, 0), 1, 1.0, way)

## Ana Kanadı: iki büyük kanat kahramanı sarar; perde azaldıkça solar.
func _wing(e: Dictionary) -> void:
	if float(e.get("perde", 0.0)) <= 0.0:
		return
	var left: float = clampf(e["perde"] / e["perde_tam"], 0.0, 1.0)
	var at: Vector3 = h.main.player.position + Vector3(0, 1.0, 0)
	var face: Basis = h.fx._face
	var beat := 0.05 * sin(_time * 2.4)
	for side: float in [-1.0, 1.0]:
		var turn := face * Basis(Vector3.BACK, side * (-0.25 + beat))
		var where := Transform3D(turn.scaled_local(Vector3(side * 1.9, 2.0, 1.0)), at + face.x * side * (0.78 + beat) + face.y * 0.15 + face.z * 0.4)
		h.fx.now(Fx.WING, where, h.DOWNY, 0.0, 0.35 + 0.65 * left)
	h.fx.now(Fx.HALO, h.fx.flat(at, 2.4), h.DOWNY, 0.0, 0.6 * left)

## Savrulan kabuk düşer ve kalır, telek süzülür ya da saplanır, yumurtalar sırayla çatlar.
func _bits(delta: float) -> void:
	for n in range(h.bits.size() - 1, -1, -1):
		var b: Dictionary = h.bits[n]
		b["left"] -= delta
		b["yas"] += delta
		if b["left"] <= 0.0:
			h.bits.remove_at(n)
			if b["tur"] == "yumurta":
				h.shells(b["at"], 2, 2.4, 0.7)
				h.fx.sprite(Fx.FLASH, b["at"] + Vector3(0, 0.3, 0), 1.6, 0.25, h.DOWNY)
				h.fx.ground(Fx.YOLK, b["at"], 1.1, 1.8, h.DAWN)
				if n % 3 == 0:
					h.feathers(b["at"] + Vector3(0, 0.3, 0), 2, 2.0, Vector3.ZERO, 0.2)
			continue
		match b["tur"]:
			"kabuk":
				if b["at"].y > 0.06 or b["vel"].y > 0.0:
					b["vel"].y -= 12.0 * delta
					b["at"] += b["vel"] * delta
					if b["at"].y <= 0.06 and h.main.room.is_walkable(b["at"]):
						b["at"].y = 0.06
						b["vel"] = b["vel"] * 0.35 * Vector3(1, -1, 1)
						b["spin"] *= 0.4
						if b["vel"].y < 0.7:
							b["vel"] = Vector3.ZERO
							b["spin"] = 0.0
					elif b["at"].y < -8.0:
						b["left"] = 0.0
				b["aci"] = float(b.get("aci", 0.0)) + b["spin"] * delta
				h.brood.put("kabuk", Transform3D(Basis(b["axis"], b["aci"]).scaled(Vector3.ONE * b["size"] * clampf(b["left"] * 2.0, 0.01, 1.0)), b["at"]))
			"telek":
				b["at"] += b["vel"] * delta
				b["at"].y = maxf(b["at"].y, 0.04)
				var tilt := Basis(Vector3.RIGHT, -1.15) if b.has("dik") else Basis(Vector3.BACK, 0.5 * sin(b["yas"] * 4.0) * step(0.1, b["at"].y))
				h.brood.put("tuy", Transform3D((Basis(Vector3.UP, b["yaw"]) * tilt).scaled(Vector3.ONE * clampf(b["left"] * 2.0, 0.01, 1.0)), b["at"]))
			"yumurta":
				var up: float = clampf(b["yas"] / 0.15, 0.1, 1.0)
				h.brood.put("yumurta", Transform3D((Basis(Vector3.UP, b["yaw"]) * Basis(Vector3.BACK, 0.2 * sin(b["yas"] * 45.0))).scaled(Vector3.ONE * up * 1.2), b["at"]))
			"atilan":
				var t: float = clampf(b["yas"] / 0.18, 0.0, 1.0)
				var spot: Vector3 = (b["from"] as Vector3).lerp(b["at"], t) + Vector3(0, sin(t * PI) * 1.2, 0)
				h.brood.put("yumurta", Transform3D(Basis(Vector3.RIGHT, _time * 14.0), spot))
				h.fx.now(Fx.GLOW, h.fx.facing(spot, 0.9), h.DAWN, 0.3)
