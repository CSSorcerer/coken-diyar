extends RefCounted
## Saatçi'nin darbeleri: fırlayan ibre, duran an, basılan düğme, fırlatan yay, boşalan zemberek, inen maşa, geri sarılan yol, yeniden inen darbe. `h`: view_clock.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Wash := preload("res://game/scripts/skills/view_clock_wash.gd")

var h: RefCounted
var springs: Array[Dictionary] = [] ## Fırlayan kapanlar: {at, t}.
var wash := Wash.new() ## Duran Saat'te solan renk.

func begin(id: String, at: Vector3, data: Dictionary) -> void:
	h.rig().next_clip = h.book.skills[id].get("klip", "")
	var way: Vector3 = data["yon"]
	var spot: Vector3 = data["yer"]
	var hand := at + way * 0.5 + Vector3(0, 1.1, 0)
	match id:
		"SKL_220", "SKL_233", "SKL_244": # Bileğinden çıkar: kıvılcım, ince yay.
			var tone: Color = h.tone(id)
			h.fx.sprite(Fx.FLASH, hand, 1.1 if id == "SKL_220" else 1.6, 0.16, tone)
			h.arc(at, way, 1.2, 0.7, tone, 0.18, 0.7)
			h.sparks(hand, 5, tone, way)
			if id == "SKL_244": # Üç olasılık: seçilmeyenlerin hâli de bir an yanında durur.
				h.ghost.leave(0.35, h.SORRY)
				h.fx.ground(Fx.REWIND, at, 2.4, 0.4, h.SORRY)
		"SKL_221":
			h.fx.line(Fx.BEAM, hand, spot + Vector3(0, 0.3, 0), 0.4, 0.3, h.COLD)
			h.stamp(at, 1.6, 0.5, h.COLD)
		"SKL_226": # Ödünç Zaman: ibre tam tur atar, ayağının altındaki saniyeler ona geçer.
			h.kit.watch(Vector3(0, 2.75, 0), 0.7, 1.1, 0.0, 3.0, true)
			h.fx.ground(Fx.RING, at, 4.6, 0.6, h.COLD)
			h.fx.ground(Fx.REWIND, at, 5.0, 0.7, h.COLD)
			h.motes(at, 14, h.COLD, 1.6)
			h.stage.gust(at, 5.0, 1.0)
		"SKL_234":
			h.fx.sprite(Fx.GLOW, hand, 1.6, 0.3, h.BRASS)
			h.kit.cogs(hand, 3, 2.0, way, 0.4)
		"SKL_240": # Yankı: bir adım yana çekilir, bıraktığı hâli yerinde kalmaz.
			h.ghost.leave(0.6, h.SORRY)
			h.fx.ground(Fx.RING, at, 3.4, 0.6, h.SORRY)
			h.stamp(at, 2.6, 0.8, h.SORRY, 0.94)
			h.motes(at, 9, h.SORRY, 0.9)
		"SKL_243":
			h.fx.line(Fx.CHAIN, hand, spot + Vector3(0, 1.0, 0), 0.5, 0.35, h.SORRY)
			h.fx.ground(Fx.RING, spot, 3.0, 0.5, h.SORRY)
			h.stamp(spot, 2.6, 0.8, h.SORRY, 0.0)
		"SKL_247": # Bir Dakika Önce: saat 11:59'dan 11:58'e döner. Bütün oyunun istediği budur.
			h.kit.watch(Vector3(0, 3.1, 0), 0.9, 1.7, 12.0, 0.0, true)
			h.ghost.road(h.SORRY)
			for k in 3:
				h.stage.later(0.16 * k, func() -> void: h.fx.ground(Fx.REWIND, at, 9.0 - 2.0 * k, 0.8, h.SORRY))
			h.stamp(at, 5.5, 1.6, h.BRASS, 0.967)
			h.stage.later(0.5, func() -> void:
				h.fx.sprite(Fx.DAWN, h.main.player.position + Vector3(0, 2.6, -1.0), 7.0, 1.5, h.BRASS)
				h.out().fly(Sprites.BEAM, Sprites.STAND, h.main.player.position, Vector3.ZERO, 1.2, 2.2, 6.5, Color(h.BRASS, 0.7), 1.0)
				h.motes(h.main.player.position, 16, h.BRASS, 1.4))
			h.stage.flash(at + Vector3(0, 2.0, 0), h.SORRY, 4.0, 1.4, 11.0)
			h.stage.gust(at, 9.0, 1.4)
			h.main.camera.shake(0.24)

func nova(id: String, at: Vector3, data: Dictionary) -> void:
	var wide: float = data["yari"] * 2.0
	if id == "SKL_223": # Kronometre: tık. Yalnız yakındakiler duyar.
		h.stamp(at, wide * 1.02, 1.3, h.COLD, 0.0)
		h.fx.ground(Fx.RING, at, wide * 1.1, 0.4, h.COLD)
		h.fx.sprite(Fx.FLASH, at + Vector3(0, 1.2, 0), 2.6, 0.2, h.COLD)
		h.motes(at, 16, h.COLD, data["yari"] * 0.7)
		h.kit.watch(Vector3(0, 2.6, 0), 0.55, 0.9, 0.983, 1.0, true)
		h.stage.flash(at + Vector3(0, 1.0, 0), h.COLD, 2.6, 0.5, wide)
		h.main.camera.shake(0.14)
	elif id == "SKL_227": # Duran Saat: bir kere yapmıştı.
		h.kit.watch(Vector3(0, 3.3, 0), 1.05, 2.3, 0.9, 0.983, true)
		for k in 4:
			h.stage.later(0.06 * k, func() -> void: h.fx.ground(Fx.TOLL, at, wide * (0.5 + 0.2 * k), 1.0, h.COLD, 0.8))
		h.fx.ground(Fx.RING, at, wide * 1.05, 0.7, h.COLD)
		h.motes(at, 26, h.COLD, data["yari"] * 0.7, 3.0)
		h.stage.flash(at + Vector3(0, 2.0, 0), h.COLD, 4.6, 1.0, wide * 1.2)
		h.main.camera.shake(0.4)
		wash.open(h.v)

func draw(delta: float) -> void:
	wash.draw(delta, h)
	for n in range(springs.size() - 1, -1, -1): # Boşalan yay: fırlar, üç kez sallanır, dağılır.
		var s := springs[n]
		s["t"] += delta
		if s["t"] > 0.75:
			h.kit.cogs(s["at"] + Vector3(0, 0.8, 0), 5, 2.6, Vector3.ZERO, 0.6)
			springs.remove_at(n)
			continue
		var tall: float = 1.0 + 1.5 * exp(-s["t"] * 5.0) * cos(s["t"] * 34.0) + 0.7 * clampf(s["t"] * 12.0, 0.0, 1.0)
		h.live.trap(s["at"], maxf(tall, 0.15), 0.12 * sin(s["t"] * 41.0), 0.0)

func chain(path: Array) -> void: # Çınlama: aynı nota, her durakta bir halka.
	for k in path.size() - 1:
		h.fx.line(Fx.CHAIN, path[k], path[k + 1], 0.9, 0.4 + 0.06 * k, h.SORRY)
		h.fx.line(Fx.BEAM, path[k], path[k + 1], 0.3, 0.25 + 0.05 * k, h.BRASS)
		var at: Vector3 = path[k + 1]
		h.stage.later(0.05 * k, func() -> void:
			h.fx.ground(Fx.TOLL, at, 3.4, 0.7, h.SORRY, 0.9)
			h.fx.sprite(Fx.GLOW, at, 1.7, 0.35, h.BRASS)
			h.motes(at - Vector3(0, 0.6, 0), 3, h.SORRY, 0.3))

func start(id: String, at: Vector3, radius: float) -> void:
	if id == "SKL_221":
		h.stamp(at, radius * 2.0, 1.2, h.COLD, 0.25)
		h.fx.ground(Fx.RING, at, radius * 2.2, 0.6, h.COLD)
		h.motes(at, 12, h.COLD, radius * 0.7)
		h.stage.gust(at, radius * 2.0, 0.6)

func place(id: String, at: Vector3, thing: Dictionary) -> void:
	h.fx.ground(Fx.RING, at, 2.2, 0.4, h.BRASS)
	h.v._dust(at, 3, 0.7)
	h.sparks(at + Vector3(0, 0.4, 0), 6, h.BRASS, Vector3.UP)
	match id:
		"SKL_230": # Muhafızın gözü gerçek ışık verir (view_cast.gd).
			h.v._light_up(thing, at)
		"SKL_237":
			h.fx.ground(Fx.GEAR, at, h.book.reach(id) * 2.0, 0.9, h.BRASS)
			h.stage.gust(at, 9.0, 1.3)
			h.v._dust(at, 10, 2.4)
			h.stage.flash(at + Vector3(0, 2.0, 0), h.BRASS, 3.4, 0.8, 10.0)
			h.main.camera.shake(0.36)

func snap(at: Vector3, radius: float) -> void:
	springs.append({"at": at, "t": 0.0})
	h.fx.sprite(Fx.FLASH, at + Vector3(0, 0.7, 0), radius * 2.0, 0.22, h.BRASS)
	h.fx.ground(Fx.RING, at, radius * 2.6, 0.35, h.BRASS)
	h.sparks(at + Vector3(0, 0.5, 0), 10, h.BRASS, Vector3.UP, 4.6)
	h.stage.gust(at, radius * 2.4, 1.1)
	h.main.camera.shake(0.16)

func muzzle(at: Vector3) -> void:
	h.live.recoil[at] = 1.0
	h.fx.sprite(Fx.GLOW, at + Vector3(0, 0.75, 0), 1.0, 0.14, h.BRASS)
	h.v._dust(at, 1, 0.4)

func impact(id: String, at: Vector3) -> void:
	var tone: Color = h.tone(id)
	h.fx.sprite(Fx.FLASH, at, 0.9, 0.15, tone)
	h.sparks(at, 3, tone)
	if id in ["SKL_230", "SKL_233"] and randf() < 0.4:
		h.kit.cogs(at, 1, 2.2, Vector3.ZERO, 0.45)

## Atla: bir saniye eksik. Bıraktığı yerde basılı kalır, üstüne basan ağırlaşır.
func skip(at: Vector3, to: Vector3) -> void:
	h.ghost.leave(0.8, h.COLD)
	h.stamp(at, 3.4, 1.2, h.COLD)
	h.fx.sprite(Fx.FLASH, at + Vector3(0, 0.9, 0), 2.6, 0.2, h.COLD)
	h.fx.line(Fx.SLASH, at + Vector3(0, 0.9, 0), to + Vector3(0, 0.95, 0), 1.6, 0.3, h.COLD)
	h.stamp(to, 2.0, 0.5, h.COLD, 0.0)
	h.motes((at + to) * 0.5, 12, h.COLD, 1.8)
	h.main.camera.shake(0.12)

## Geri Al: yolun üstündeki her hâli bir an görünür; vardığı yerde halkalar içe kapanır.
func back(at: Vector3, data: Dictionary) -> void:
	h.ghost.road(h.SORRY)
	var road: Array = data["yol"]
	for k in road.size() - 1:
		h.fx.line(Fx.SLASH, road[k] + Vector3(0, 0.8, 0), road[k + 1] + Vector3(0, 0.8, 0), 0.9, 0.35 + 0.03 * k, h.SORRY)
	var to: Vector3 = data["yer"]
	h.fx.ground(Fx.REWIND, at, 3.6, 0.5, h.SORRY)
	h.fx.ground(Fx.REWIND, to, h.book.reach(data["id"]) * 2.6, 0.7, h.SORRY)
	h.stamp(to, h.book.reach(data["id"]) * 2.2, 0.9, h.SORRY, 0.75)
	h.kit.watch(Vector3(0, 2.6, 0), 0.6, 0.9, 3.0, 0.0, true)
	if float(data["can"]) > 0.5:
		h.motes(to, 10, h.BRASS, 0.5)
	h.stage.flash(to + Vector3(0, 1.2, 0), h.SORRY, 3.0, 0.6, 6.0)
	h.main.camera.shake(0.18)

## Ana Zemberek boşalır: çizgi boyunca havayı yırtar, dibinde yer çatlar.
func release(at: Vector3, data: Dictionary) -> void:
	var way: Vector3 = data["yon"]
	var long: float = data["uzun"]
	var power: float = data["guc"]
	h.rig().next_clip = "throw"
	h.rig().cast()
	for side: float in [-0.45, 0.0, 0.45]:
		var off := way.cross(Vector3.UP) * side
		h.fx.line(Fx.SLASH if side != 0.0 else Fx.BEAM, at + off + way * 0.4 + Vector3(0, 0.8, 0), at + off * 0.4 + way * long + Vector3(0, 0.8, 0), 0.8 + 1.4 * power, 0.28 + 0.12 * power, h.BRASS if side != 0.0 else h.COLD)
	for k in int(2 + 4 * power):
		var spot := at + way * long * (k + 1.0) / (3.0 + 4.0 * power)
		h.sparks(spot + Vector3(0, 0.7, 0), 3, h.BRASS, way, 4.0)
		h.v._dust(spot, 1, 0.9, way)
	h.kit.cogs(at + way * 0.8 + Vector3(0, 0.9, 0), int(3 + 6 * power), 3.6, way, 0.6)
	h.fx.sprite(Fx.FLASH, at + way * 0.9 + Vector3(0, 1.0, 0), 1.6 + 2.2 * power, 0.25, h.BRASS)
	if h.main.room.is_walkable(at + way * 1.4):
		h.out().mark(Sprites.CRACK, at + way * 1.4, 1.4 + 1.8 * power, 9.0, Color(0, 0, 0, 0.85), randf() * TAU)
	h.stage.gust(at + way * 2.0, 5.0 + 4.0 * power, 1.0 + power)
	h.main.camera.shake(0.10 + 0.32 * power)

func swing(at: Vector3, data: Dictionary) -> void: # Tak.
	var wide: float = data["yari"] * 2.0
	h.fx.ground(Fx.RING, at, wide * 1.02, 0.3, h.BRASS, 0.7)
	h.sparks(at + Vector3(0, 1.5, 0), 5, h.BRASS)
	h.main.camera.shake(0.16 if int(data["vurulan"]) > 0 else 0.08)
	for k in 2:
		var side := Vector3.RIGHT.rotated(Vector3.UP, h.live.arm_angle(data["sey"]) + PI * k)
		h.v._dust(at + side * data["yari"] * 0.9, 2, 0.7, side)

## Yankı ya da ikinci düşünce: aynı yara, bir an sonra, yandan.
func again(at: Vector3, tone: Color, big: bool) -> void:
	var over := at + Vector3(0, 0.9, 0)
	var side := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * (1.2 if big else 0.7)
	h.fx.line(Fx.SLASH, over - side, over + side + Vector3(0, 0.3, 0), 1.2 if big else 0.7, 0.22, tone)
	if big:
		h.fx.ground(Fx.REWIND, at, 3.6, 0.6, tone)
		h.fx.sprite(Fx.FLASH, over, 2.6, 0.26, tone)
		h.stamp(at, 2.4, 0.6, tone, 0.0)
		h.motes(at, 8, tone, 0.6)
		h.main.camera.shake(0.12)

func wake(at: Vector3) -> void:
	h.fx.sprite(Fx.GLOW, at + Vector3(0, 1.2, 0), 1.4, 0.3, h.BRASS)
	h.sparks(at + Vector3(0, 1.2, 0), 4, h.BRASS)

func end(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_230": # Kurması bitti: başı düşer, dişlileri dökülür.
			h.v._end(at, data)
			h.kit.cogs(at + Vector3(0, 0.6, 0), 7, 2.6, Vector3.ZERO, 0.6)
		"SKL_231":
			if data["neden"] != "":
				h.kit.cogs(at + Vector3(0, 0.2, 0), 3, 1.8, Vector3.ZERO, 0.5)
		"SKL_237":
			h.kit.cogs(at + Vector3(0, 1.0, 0), 14, 4.2, Vector3.ZERO, 1.0)
			h.v._dust(at, 8, 2.0)
			h.fx.ground(Fx.RING, at, 7.0, 0.6, h.BRASS)
			h.main.camera.shake(0.2)
		"SKL_221", "SKL_227":
			if data["tur"] in ["alan", "durus"]: # Zaman yetişir: asılı zerreler birden düşer.
				h.fx.ground(Fx.RING, at, h.book.reach(id) * 2.0, 0.5, h.COLD, 0.7)
				h.out().burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 1.6, 0), 9, 2.2, 0.6, 0.14, Color(h.COLD, 1.0), 1.0, 12.0)
