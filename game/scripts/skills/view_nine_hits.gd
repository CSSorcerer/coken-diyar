extends RefCounted
## Nine'nin darbeleri: hazırlık, savrulan kürek, yarılan yer, inen taş, açılan ve kapanan çukur, işaretlenenin üstünde açan papatya, yeniden kalkış. `h`: view_nine.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted
var pits: Array[Dictionary] = [] ## Kapanmakta olan çukurlar: {at, t, life, en, boy}.

func draw(delta: float) -> void:
	for n in range(pits.size() - 1, -1, -1):
		var p := pits[n]
		p["t"] += delta
		if p["t"] >= p["life"]:
			pits.remove_at(n)
			continue
		var shut: float = clampf((p["life"] - p["t"]) / 0.45, 0.0, 1.0) * clampf(p["t"] / 0.08, 0.0, 1.0)
		h.live.pit(p["at"], p["en"], p["boy"], shut, h.GHOST, 0.4)
		h.live.heap(p["at"], p["en"] * 1.05, p["boy"] * 1.05, shut * 0.9)

func begin(id: String, at: Vector3, data: Dictionary) -> void:
	h.rig().next_clip = h.book.skills[id].get("klip", "")
	var way: Vector3 = data["yon"]
	var spot: Vector3 = data["yer"]
	match id:
		"SKL_184":
			h.dig(at, 1.6)
			pits.append({"at": at, "t": 0.0, "life": 0.9, "en": 1.7, "boy": 1.7})
		"SKL_187":
			h.stage.gust(spot, 8.0, 1.0)
			h.fx.ground(Fx.RING, spot, 8.0, 0.8, h.GHOST)
		"SKL_193": # Rahat Uyu: parmağıyla gösterir, adını söyler; ayağının dibinde papatyalar açar.
			h.fx.ground(Fx.RING, spot, 3.4, 0.6, h.GOLD)
			h.motes(spot, 8, h.GOLD, 0.7)
			for k in 6:
				h.folk.flower(spot + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 6.0) * 1.2, 0.05 * k, 2.4)
		"SKL_194":
			h.fx.ground(Fx.RING, spot, 7.0, 0.7, h.GHOST)
			h.mist(spot, 6, 2.2, 0.5)
		"SKL_196", "SKL_197":
			var big: bool = id == "SKL_197"
			h.fx.ground(Fx.TOLL, at, 11.0 if big else 7.0, 1.2, h.GHOST, 0.8)
			h.mist(at, 10 if big else 6, 2.4, 0.6)
			h.stage.gust(at, 9.0, 1.1)
			h.stage.flash(at + Vector3(0, 2.0, 0), h.GHOST, 3.4 if big else 2.2, 1.1, 10.0)
			h.main.camera.shake(0.2 if big else 0.1)
			if big: # Gökten değil yerden gelen ışık: her biri yattığı yerden kalkar.
				h.out().fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.3, 2.6, 7.0, Color(h.GHOST, 0.7), 1.0)
		"SKL_200":
			h.folk.add({"tur": "cay", "yer": way * 0.7, "size": 1.5, "left": 1.5})
			h.fx.ground(Fx.RING, at, 2.8, 0.5, h.TEA)
			h.out().burst(Sprites.DROP, Sprites.TUMBLE, at + way * 0.6 + Vector3(0, 1.5, 0), 5, 1.6, 1.2, 0.10, Color(1.0, 0.5, 0.2), 0.0, 9.0)
		"SKL_203":
			for k in 16: # Avucundan daire çizerek döker.
				var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 16.0)
				h.stage.later(0.025 * k, func() -> void: h.out().burst(Sprites.SPARK, Sprites.STREAK, at + side * h.book.reach(id) * 0.8 + Vector3(0, 0.7, 0), 3, 1.4, 0.5, 0.14, Color(0.95, 0.97, 1.0, 1.0), 0.9, 8.0, side))
		"SKL_204":
			h.fx.sprite(Fx.GLOW, h.rig().lantern_at(), 2.6, 0.5, h.GOLD)
			h.motes(at, 10, h.GOLD, 1.0)
			h.fx.ground(Fx.RING, at, 7.0, 0.8, h.GOLD)
		"SKL_207": # Daha Değil: işi bitmedi. Kendi yerini çizer, içine girmez.
			h.fx.ground(Fx.RING, at, 5.0, 0.8, h.GOLD)
			h.dig(at + way * 0.7, 1.2)
			h.out().fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.0, 1.8, 5.5, Color(h.GOLD, 0.7), 1.0)
			h.stage.flash(at + Vector3(0, 2.0, 0), h.GOLD, 3.0, 0.9, 9.0)
			h.main.town.say(TranslationServer.translate("CHR_004_HURT"), 1.8)

func nova(id: String, at: Vector3, data: Dictionary) -> void:
	var way: Vector3 = data["yon"]
	var wide: float = data["yari"] * 2.0
	match id:
		"SKL_180": # Küreğin Düzü: geniş, tok, terbiyeli.
			h.arc(at, way, data["yari"], data["koni"], Color(0.92, 0.95, 1.0), 0.32, 1.9)
			h.arc(at, way, data["yari"] * 0.7, data["koni"], h.EARTH, 0.24, 1.0)
			h.fx.sprite(Fx.FLASH, at + way * data["yari"] * 0.7 + Vector3(0, 0.9, 0), 2.2, 0.2, h.EARTH)
			h.folk.clods(at + way * 1.2, 5, 3.0, way, 0.8)
			h.v._dust(at + way * 1.2, 4, 0.9, way)
			h.main.camera.shake(0.12)
		"SKL_186": # Altüst: ayağının altındaki tarla bir örtü gibi silkelenir.
			for k in 3:
				h.stage.later(0.07 * k, func() -> void:
					h.fx.ground(Fx.RING, at, wide * (0.55 + 0.3 * k), 0.45, h.EARTH)
					for n in 8:
						h.dig(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + 0.5 * k) / 8.0) * data["yari"] * (0.35 + 0.3 * k), 0.5))
			h.crack(at, wide * 0.95, 12.0)
			for k in 6:
				h.crack(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 6.0) * data["yari"] * 0.65, 2.6, 10.0)
			h.stage.flash(at + Vector3(0, 1.0, 0), h.EARTH, 2.6, 0.4, wide)
			h.stage.gust(at, wide * 1.3, 1.5)
			h.main.camera.shake(0.42)
		"SKL_201": # Azar: ses halka halka gider; duyanın şapkası uçar.
			for k in 4:
				h.stage.later(0.12 * k, func() -> void: h.fx.ground(Fx.TOLL, at, wide * (0.6 + 0.2 * k), 0.6, h.GOLD, 0.7))
			h.arc(at, way, 1.8, 0.7, h.GOLD, 0.4, 0.8)
			h.stage.gust(at, wide * 1.2, 1.4)
			h.main.camera.shake(0.14)

## Yerine Yatır: altın iplik; her durakta bir düğüm, bir papatya.
func chain(path: Array) -> void:
	for k in path.size() - 1:
		h.fx.line(Fx.CHAIN, path[k], path[k + 1], 1.0, 0.45 + 0.06 * k, h.GOLD)
		h.fx.line(Fx.BEAM, path[k], path[k + 1], 0.35, 0.3 + 0.05 * k, h.GOLD)
		h.fx.sprite(Fx.GLOW, path[k + 1], 1.9, 0.4 + 0.05 * k, h.GOLD)
		h.fx.sprite(Fx.KNOT, path[k + 1], 1.3, 0.5, h.GOLD)
		h.folk.flower(path[k + 1] + Vector3(0.3, 0, 0.2), 0.08 * k, 3.5)
		h.motes(path[k + 1] - Vector3(0, 0.6, 0), 4, h.GOLD, 0.3)

func open(id: String, at: Vector3, data: Dictionary) -> void:
	if id == "SKL_187":
		h.crack(at, data["yari"] * 1.8, 8.0)
		h.dig(at, 1.6)

func start(id: String, at: Vector3, radius: float) -> void:
	match id:
		"SKL_181": # Toprağı Yar: yarık ilerledikçe iki yana toprak açılır.
			h.crack(at, radius * 2.4, 12.0)
			h.dig(at, 1.5)
			h.fx.ground(Fx.RING, at, radius * 2.2, 0.35, h.EARTH)
			pits.append({"at": at, "t": 0.0, "life": 1.1, "en": radius * 1.1, "boy": radius * 0.8})
			h.main.camera.shake(0.12)
		"SKL_183":
			h.fx.ground(Fx.RING, at, radius * 2.5, 0.45, h.EARTH)
			h.crack(at, radius * 2.0, 10.0)
			h.dig(at, 2.2)
			h.stage.gust(at, radius * 2.6, 1.2)
			h.main.camera.shake(0.3)
		"SKL_187": # Altı Ayak: yer ağzını açar.
			for k in 8:
				h.dig(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0) * radius * 0.9, 0.9)
			h.fx.ground(Fx.TOLL, at, radius * 3.0, 0.9, h.GHOST, 0.8)
			h.mist(at, 9, radius * 0.6, 0.9)
			h.stage.flash(at + Vector3(0, 0.8, 0), h.GHOST, 3.6, 0.8, radius * 3.0)
			h.stage.gust(at, radius * 3.0, 1.5)
			h.main.camera.shake(0.46)
		"SKL_194":
			for k in 9:
				var spot := at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 9.0 + randf() * 0.3) * radius * randf_range(0.35, 0.9)
				if h.main.room.is_walkable(spot):
					h.folk.hand(spot, randf() * TAU, 0.05 * k, 1.8, randf_range(1.1, 1.6))
					h.dig(spot, 0.3)

func place(id: String, at: Vector3, thing: Dictionary) -> void:
	if id == "SKL_190":
		h.dig(at + Vector3(0, 0, -0.5), 1.5)
		h.dig(at + Vector3(0, 0, 0.6), 0.8)
	else: # Mum: gerçek ışık verir, bölgenin ışık listesine katılır (view_cast.gd).
		h.v._light_up(thing, at)
		h.fx.ground(Fx.RING, at, 3.0, 0.5, h.GOLD)
		h.v._dust(at, 2, 0.4)

func fall_in(at: Vector3, radius: float) -> void:
	pits.append({"at": at, "t": 0.08, "life": 2.7, "en": 1.5, "boy": 2.3}) # Tutulan çıkana kadar açık kalır.
	h.dig(at, 1.4)
	h.fx.ground(Fx.RING, at, radius * 2.4, 0.4, h.GHOST)
	for k in 4:
		h.folk.hand(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 4.0 + 0.4) * 0.75, TAU * k / 4.0, 0.05 * k, 2.2, 1.2)
	h.mist(at, 3, 0.6, 0.6)
	h.main.camera.shake(0.14)

func impact(id: String, at: Vector3) -> void:
	h.fx.sprite(Fx.GLOW, at, 1.3, 0.2, h.GOLD)
	h.motes(at - Vector3(0, 0.6, 0), 2, h.GOLD, 0.15)

func surface(at: Vector3, radius: float) -> void:
	h.rig().next_clip = "emerge"
	h.rig().cast()
	pits.append({"at": at, "t": 0.0, "life": 1.0, "en": 1.9, "boy": 1.9})
	h.dig(at, 2.4)
	h.crack(at, radius * 2.0, 10.0)
	h.fx.ground(Fx.RING, at, radius * 2.4, 0.4, h.EARTH)
	h.fx.sprite(Fx.FLASH, at + Vector3(0, 0.8, 0), radius * 1.4, 0.25, h.EARTH)
	h.stage.gust(at, radius * 2.6, 1.3)
	h.main.camera.shake(0.26)

## Gömülen: çukur kapanır, üstünde papatya açar. Alay yok; hepsi eninde sonunda yatar.
func bury(at: Vector3) -> void:
	h.dig(at, 1.2)
	h.mist(at, 4, 0.4, 1.4)
	h.motes(at, 6, h.GHOST, 0.4)
	for k in 3:
		h.folk.flower(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 3.0 + randf()) * 0.4, 0.5 + 0.15 * k)

func rest(at: Vector3) -> void:
	for k in 4:
		h.folk.flower(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 4.0 + randf()) * randf_range(0.15, 0.6), 0.1 * k, 12.0)
	h.fx.ground(Fx.RING, at, 2.6, 0.7, h.GOLD)
	var hero: Vector3 = h.main.player.position
	h.fx.line(Fx.BEAM, at + Vector3(0, 0.4, 0), hero + Vector3(0, 1.0, 0), 0.4, 0.5, h.GOLD)
	h.motes(hero, 6, h.GOLD, 0.4)

## Ölümcül darbeden kalkış: önce kürek, sonra kendisi. Gömülenler onu yukarı iter.
func rise(at: Vector3) -> void:
	h.rig().next_clip = "emerge"
	h.rig().cast()
	pits.append({"at": at, "t": 0.0, "life": 1.8, "en": 1.8, "boy": 2.4})
	h.dig(at, 2.6)
	for k in 8:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0)
		h.folk.hand(at + side * 1.1, TAU * k / 8.0, 0.03 * k, 1.3, 1.4)
		h.folk.flower(at + side * 1.7, 0.4 + 0.06 * k, 8.0)
	h.fx.ground(Fx.TOLL, at, 9.0, 1.2, h.GOLD)
	h.fx.sprite(Fx.DAWN, at + Vector3(0, 2.6, -1.0), 7.0, 1.6, h.GOLD)
	h.stage.flash(at + Vector3(0, 1.6, 0), h.GOLD, 4.4, 1.4, 12.0)
	h.stage.gust(at, 10.0, 1.7)
	h.main.camera.shake(0.4)
	h.main.town.say(TranslationServer.translate("CHR_004_HURT"), 2.4)

func wake(at: Vector3) -> void:
	h.dig(at, 0.5)
	h.mist(at, 2, 0.3, 0.9)
	h.fx.ground(Fx.RING, at, 1.8, 0.5, h.GHOST)

func end(id: String, at: Vector3, data: Dictionary) -> void:
	match id:
		"SKL_183":
			h.dig(at, 1.2)
		"SKL_187": # Kapanan çukurun üstü ot tutar.
			h.fx.ground(Fx.RING, at, h.book.reach(id) * 2.0, 0.7, h.EARTH)
			h.dig(at, 1.8)
			for k in 7:
				h.folk.flower(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 7.0 + randf()) * h.book.reach(id) * randf_range(0.2, 0.8), 0.1 * k, 10.0)
		"SKL_190":
			if data["neden"] != "":
				h.dig(at, 0.8)
		"SKL_191": # Mum söner: ince duman, ışık listesinden düşer.
			h.v._end(at, data)
			h.out().fly(Sprites.WISP, Sprites.FACE, at + Vector3(0, 0.7, 0), Vector3(0, 0.6, 0), 1.6, 0.25, 0.9, Color(0.8, 0.78, 0.74, 0.5), 0.0, 0.0, 0.4)
		"SKL_194":
			h.mist(at, 4, 1.8, 0.4)
		"SKL_203":
			h.fx.ground(Fx.RING, at, h.book.reach(id) * 2.0, 0.5, h.GOLD, 0.6)
