extends "res://game/scripts/map/mechanics/kind.gd"
## Parlak mantar (GDD 17): mavi ışık gömülü mektuptur; ulak yaklaşınca utanıp kısılır, vurulunca söner ve içindeki tek cümleyi fısıldar.
## Hazırlık: ışık titrer. An: kısılır. Çevre: gölgeler uzar, ışığa gelen canavar yönünü kaybeder. İz: sönen mantar gri kalır. Ses: fısıltı.
## Işıklar `painted.lanterns` listesine girer: güve, Yitik Güvercin ve Fener Yutan onları fener gibi görür.

const BLUE := Color(0.3, 0.72, 1.0)
const WHISPERS := 12

var list: Array[Dictionary] = [] ## {"at", "sus", "isik": fener kaydı, "guc", "sonuk"}
var _line := 0

func place() -> void:
	var grid: RefCounted = land.room.grid
	# Kökün, boşluğun ya da duvarın dibinde biter; yolun ortasında durmaz.
	var beside := func(t: int) -> bool: return grid.neighbors(t).any(func(n: int) -> bool: return grid.state[n] in [land.TileGrid.SUTUN, land.TileGrid.BOSLUK])
	var spots: Array[int] = land.pick(rng, int(cfg["sayi"]), 3.0, beside)
	for tile in spots:
		_grow(tile)
	for tile in land.pick(rng, int(cfg["sayi"]) - spots.size(), 3.0):
		_grow(tile)
	_line = rng.randi_range(0, WHISPERS - 1)

func _grow(tile: int) -> void:
	var at: Vector3 = land.room.tile_center(tile) + Vector3(rng.randf_range(-0.55, 0.55), 0, rng.randf_range(-0.55, 0.2))
	land.keep(tile)
	var size := rng.randf_range(0.95, 1.5)
	var one := {"at": at, "sus": land.prop(land.look("mantar"), at, rng.randf_range(-0.6, 0.6), size), "guc": 1.0, "sonuk": false, "yazilan": -1.0, "t": rng.randf() * 9.0}
	if land.room.painted:
		var painted: Node3D = land.room.painted
		var glow: Dictionary = painted._light(at + Vector3(0, 0.5 * size, 0), 1.7 * size, one["sus"]["hucre"])
		glow["lamba"]["renk"] = BLUE
		glow["hale"]["renk"] = BLUE
		glow["hale"]["tur"]["ak"] = false
		(one["sus"] as Dictionary).merge(glow)
		one["isik"] = glow["lamba"]
	list.append(one)

func clear() -> void:
	list.clear()

func affects(at: Vector3) -> Dictionary:
	for one in list:
		if not one["sonuk"] and land.flat(one["at"], at) < 1.6:
			return {"mektup_isigi": one["guc"]}
	return {}

func tick(delta: float) -> void:
	for one in list:
		if one["sonuk"] or not near_hero(one["at"]):
			continue
		one["t"] += delta
		if one.has("isik") and one["isik"].has("sonuk"): # Güve ya da güvercin boğdu.
			_out(one, false)
			continue
		var gap: float = land.flat(one["at"], land.player.position)
		var far: float = cfg["kisilma_yaricap"]
		var goal := lerpf(float(cfg["en_kisik"]), 1.0, smoothstep(0.7, far, gap))
		if land.player.stats and land.player.stats.total("mektup_sonmez") > 0.0: # Okur Lambası yanında mantar kısılmaz.
			goal = 1.0
		elif gap > far and gap < far + 1.2:
			goal = 0.75 + 0.25 * sin(one["t"] * 19.0) # Hazırlık: ayak sesini duyunca titrer.
		if one["guc"] > 0.6 and goal < 0.45 and one["yazilan"] >= 0.0:
			land.say("mantar_kisilir", one["at"])
		one["guc"] = move_toward(one["guc"], goal, delta * (2.4 if goal < one["guc"] else 0.7))
		_show(one)

func _show(one: Dictionary) -> void:
	if not one.has("isik") or absf(one["yazilan"] - one["guc"]) < 0.02:
		return
	one["yazilan"] = one["guc"]
	var g: float = one["guc"]
	one["isik"]["guc"] = g * 0.85
	one["isik"]["acik"] = g > 0.18
	var item: Dictionary = one["sus"]["parca"]
	item["renk"] = Color(g, g, g)
	item["tur"]["ak"] = false
	land.room.painted.layers.move(item, item["yer"])
	var halo: Dictionary = one["sus"]["hale"]
	halo["renk"] = Color(BLUE.r * g, BLUE.g * g, BLUE.b * g)
	land.room.painted.layers.move(halo, halo["yer"])

func blow(at: Vector3, radius: float) -> void:
	for one in list:
		if not one["sonuk"] and land.flat(one["at"], at) < radius + 0.35:
			_out(one, true)

## Söner: mühür kırılır, cümle bir kez duyulur, mantar gri kalır.
func _out(one: Dictionary, spoken: bool) -> void:
	one["sonuk"] = true
	one["guc"] = 0.0
	_show(one)
	if one.has("isik"):
		one["isik"]["sonuk"] = true
		one["isik"]["acik"] = false
		land.room.painted.layers.remove(one["sus"]["hale"])
		one["sus"]["sonuk"] = true
		one["sus"]["parca"]["renk"] = Color(0.02, 0.02, 0.02)
		land.room.painted.layers.move(one["sus"]["parca"], one["sus"]["parca"]["yer"])
	land.say("mantar_soner", one["at"])
	land.did.emit("mantar_soner", one["at"], {})
	if not spoken:
		return
	_line = (_line + 5) % WHISPERS
	land.say("fisilti", one["at"])
	if land.main and near_hero(one["at"], 14.0):
		land.main.town.say(land.tr("WHISPER_%d" % (_line + 1)), float(cfg["fisilti_sn"]))
	var s: Node3D = land.stage()
	if s:
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, one["at"] + Vector3(0, 0.5, 0), 7, 2.0, 0.9, 0.16, BLUE, 1.0, 2.0)
		s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, one["at"] + Vector3(0, 0.6, 0), Vector3(0.3, 1.5, 0.2), 2.4, 0.34, 0.3, Color(0.8, 0.92, 1.0), 0.35, 1.6, 1.6, 2.0)
		s.flash(one["at"] + Vector3(0, 0.7, 0), BLUE, 2.2, 0.5, 4.0)

func draw(s: Node3D, _delta: float) -> void:
	for one in list:
		if not one["sonuk"] and one["guc"] > 0.3 and s.seen(one["at"], 11.0):
			var up := fposmod(one["t"] * 0.22, 1.0)
			s.sprites.now(Sprites.RUNE + int(one["t"] * 0.22) % 2, Sprites.FACE, one["at"] + Vector3(0.12 * sin(one["t"]), 0.6 + up * 0.8, 0), 0.15, 0.0, Color(BLUE, one["guc"] * sin(up * PI) * 0.8), 1.0) # Okunmayan harfler buhar gibi çıkar.
