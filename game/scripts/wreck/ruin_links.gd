extends RefCounted
## Yıkımın olaylara bağı: tuzak, boss, çöken karo, ağır canavar, yetenek ve boştayken kıpırdayan yıkıntı.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Brain := preload("res://game/scripts/enemies/brain.gd")

var w: Node3D ## ruin.gd
var _state := {} ## Hareketli karo -> son görülen durumu.
var _worn := {} ## Tuzak karosu -> {"catlak", "tas"}: çevresinde dökülecek bir şey kalmayınca susar.
var _queue: Array[Dictionary] = [] ## Boss evresinin sıraya dizilmiş yıkımı.
var _rain := 0.0 ## 3. evre yağmurunun yoğun kısmı.
var _raining := false
var _next_rain := 0.0
var _idle := 5.0
var _burn_gap := 0
var _last := Vector3.ZERO

func clear() -> void:
	_state.clear()
	_worn.clear()
	_queue.clear()
	_raining = false
	_idle = 5.0

func connect_all(traps: Node3D, book: RefCounted) -> void:
	traps.fired.connect(_trap)
	w.swarm.slammed.connect(_slam)
	w.swarm.boss_stage.connect(_stage)
	w.swarm.rammed.connect(_ram)
	w.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		if data.has("evre_esikleri"):
			_raining = false # Bekçi ölünce arena susar.
			_queue.clear())
	book.landed.connect(_skill)
	book.burned.connect(_burn)

func tick(delta: float) -> void:
	_tiles()
	_feet(delta)
	for n in range(_queue.size() - 1, -1, -1):
		_queue[n]["wait"] -= delta
		if _queue[n]["wait"] <= 0.0:
			var job: Dictionary = _queue.pop_at(n)
			(job["do"] as Callable).call()
	if _raining:
		_rain -= delta
		_next_rain -= delta
		if _next_rain <= 0.0:
			var boss: Dictionary = w.cfg["boss"]
			_next_rain = float(boss["evre3_ara"] if _rain > 0.0 else boss["evre3_sonra_ara"]) * w.rng.randf_range(0.8, 1.2)
			w.fallers.drop_near(w.player.position, boss["evre3_uzaklik"])
	_idle -= delta
	if _idle <= 0.0:
		_idle = w.rng.randf_range(4.0, 10.0)
		_settle()

# --- Tuzak: her çalışmada çevresi yorulur ---

func _trap(at: Vector3, id: String, tile: int) -> void:
	if not w.alive:
		return
	var cfg: Dictionary = w.cfg["tuzak"]
	var worn: Dictionary = _worn.get_or_add(tile, {"catlak": 0, "tas": 0})
	w.breakables.strike(at, cfg["yaricap"], w.cfg["guc"]["tuzak"])
	if worn["catlak"] < int(cfg["catlak_en_cok"]):
		worn["catlak"] += 1
		w.crack(at + Vector3.RIGHT.rotated(Vector3.UP, w.rng.randf() * TAU) * w.rng.randf_range(1.2, 1.9))
	w.debris.scatter(at + Vector3(0, 0.15, 0), 4, 3.4, Vector3.ZERO, 0.7, 0.8)
	w.puffs.dust(at, 3, 1.1, Vector3.ZERO, 0.35)
	if id == "TRP_002":
		w.puffs.embers(at + Vector3(0, 0.3, 0), 6, 2.2)
		if not worn.has("yanik"):
			worn["yanik"] = true
			w.marks.add(w.marks.SCORCH, at, Vector2.ONE * 3.0, w.marks.COOL)
	# Üstten hep biraz kum; bazen büyük parça.
	w.leak(at + Vector3(w.rng.randf_range(-1.5, 1.5), 8.0, w.rng.randf_range(-1.5, 1.5)), 0.5)
	if worn["tas"] < int(cfg["tas_en_cok"]) and w.rng.randf() < float(cfg["tas_sans"]):
		if w.fallers.drop_near(at, cfg["tas_uzaklik"]):
			worn["tas"] += 1

# --- Boss ---

func _slam(at: Vector3, radius: float) -> void:
	if not w.alive:
		return
	var boss: int = w.swarm.boss_index()
	w.breakables.strike(at, radius, w.cfg["guc"]["boss"], w.swarm.pos[boss] if boss >= 0 else at)
	for n in 2:
		w.crack(at + Vector3.RIGHT.rotated(Vector3.UP, w.rng.randf() * TAU) * w.rng.randf_range(0.2, radius * 0.6))
	w.debris.scatter(at + Vector3(0, 0.2, 0), 14, 5.4, Vector3.ZERO, 1.1, 0.8)
	w.puffs.dust(at, 7, radius * 0.9, Vector3.ZERO, 0.6)
	w.marks.add(w.marks.RING, at, Vector2.ONE * radius * 3.4, 0.6, 0.0, w.puffs.tone)
	if boss >= 0 and w.swarm.defs[w.swarm.kind[boss]].has("tas_dusmez"): # Açık sokağın üstünde düşecek taş yoktur.
		return
	if w.rng.randf() < float(w.cfg["boss"]["darbe_tas_sans"]):
		w.fallers.drop_near(at, [2.0, 5.0])

## 2. evre: kenardaki fenerler ve sütunlar sırayla yıkılır. 3. evre: daralan arenaya taş yağar.
func _stage(stage: int) -> void:
	if not w.alive:
		return
	var cfg: Dictionary = w.cfg["boss"]
	var center: Vector3 = w.swarm.pos[w.swarm.boss_index()]
	w.breakables.strike(center, 3.0, w.cfg["guc"]["boss"])
	w.puffs.dust(center, 8, 2.2, Vector3.ZERO, 0.6)
	if stage == 2:
		var own: Dictionary = w.swarm.defs[w.swarm.kind[w.swarm.boss_index()]]
		var lamps: Array = _props(func(p: Dictionary) -> bool: return p["tur"] == "fener" and not p.has("kirik") and not own.has("isik_zaaf") and not own.has("tas_dusmez")) # Sokağın fenerini map/mechanics/lost_street.gd söndürür. Işıktan zayıflayan boss'un lambaları devrilmez, söner: yeniden yakılacak.
		var pillars: Array = _rim().slice(0, int(cfg["evre2_sutun"]))
		for n in mini(int(cfg["evre2_fener"]), lamps.size()):
			# Birer atlayarak: arena büsbütün karanlık kalmaz.
			var lamp: Dictionary = lamps[(n * 2) % lamps.size()]
			_later(n * float(cfg["evre2_ara"]) * 1.7, func() -> void:
				w.breakables.hit(lamp, 999.0, (lamp["at"] - center).normalized()))
		for n in pillars.size():
			var pillar: Dictionary = pillars[n]
			_later(0.3 + n * float(cfg["evre2_ara"]), _topple_far.bind(pillar, center))
	else:
		_raining = not w.swarm.defs[w.swarm.kind[w.swarm.boss_index()]].has("arena") # Arenası kendine özgü olan boss'a taş yağmaz.
		_rain = cfg["evre3_yagmur_sn"]
		_next_rain = 0.4
		for pillar: Dictionary in _rim().slice(0, 3):
			_later(w.rng.randf_range(0.2, 2.5), _topple_far.bind(pillar, center))

func _later(time: float, action: Callable) -> void:
	_queue.append({"wait": time, "do": action})

func _props(wanted: Callable) -> Array:
	var out: Array = []
	for cell: Vector2i in w.room.painted.props:
		for prop: Dictionary in w.room.painted.props[cell]:
			if wanted.call(prop):
				out.append(prop)
	return out

## Arenayı dışarıdan seyreden sütun ve heykeller; ekranda en iyi görülen (arka kenar) önce.
func _rim() -> Array:
	var hero: Vector3 = w.player.position
	var out := _props(func(p: Dictionary) -> bool:
		return p["tur"] in ["sutun", "sutun_kirik", "melek"] and not w.inside(p["at"]) and not p.has("kirik") and w.breakables.gap(p, hero) < 18.0)
	var view := hero + Vector3(0, 0, -7)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].distance_to(view) < b["at"].distance_to(view))
	return out

## Kenardaki dev, boşluğa devrilir: gözle görülür, kimseye değmez.
func _topple_far(prop: Dictionary, center: Vector3) -> void:
	if prop.has("kirik"):
		return
	prop["kirik"] = true
	var at: Vector3 = prop["at"]
	var way := Vector3(at.x - center.x, 0, at.z - center.z).normalized().rotated(Vector3.UP, w.rng.randf_range(-0.9, 0.9))
	w.puffs.dust(at + Vector3(0, 0.6, 0), 4, 1.3, Vector3.ZERO, 0.5)
	w.debris.scatter(at + Vector3(0, 0.8, 0), 6, 3.0, way, 1.4)
	w.shake.emit(0.22)
	w.heard.emit("uzak_devrilir", at)
	w.topple.tip(prop["parca"], at + way * 0.5, way, 2.3, 0.25, func() -> void:
		w.room.painted.layers.remove(prop["parca"])
		w.debris.scatter(at + way * 2.0 + Vector3(0, -0.8, 0), 8, 3.0, way, 2.0)
		w.puffs.dust(at + way * 2.0 + Vector3(0, -0.8, 0), 4, 1.6, way * 0.3, 0.5))

# --- Canavar ve kahraman ---

func _ram(at: Vector3, way: Vector3) -> void:
	if not w.alive:
		return
	var hit := at + way * 1.0
	w.breakables.strike(hit, 0.9, w.cfg["guc"]["toslayan"], at)
	w.debris.scatter(at + way * 0.6 + Vector3(0, 0.8, 0), 6, 3.4, -way)
	w.puffs.dust(at + way * 0.5, 4, 1.0, -way * 0.4, 0.5)
	w.shake.emit(0.14)
	w.heard.emit("dokuntu", hit)

## Koşan kahraman yatan taşa çarpar; hücum eden Toslayan ve Bekçi küçük süsü ezip geçer.
func _feet(delta: float) -> void:
	var step: Vector3 = w.player.position - _last
	_last = w.player.position
	if step.length() > delta * 2.0 and step.length() < 1.0:
		w.debris.kick(w.player.position, 0.45, step / delta)
	for i: int in w.swarm.count():
		var boss: bool = w.swarm.kind[i].begins_with("BOS_")
		if not boss and (w.swarm.phase[i] != Brain.HUCUM or not w.swarm.defs[w.swarm.kind[i]].has("hucum_hizi")):
			continue
		var at: Vector3 = w.swarm.pos[i]
		w.debris.kick(at, 0.9, Vector3.ZERO if boss else w.swarm.aim[i] * 8.0)
		for prop: Dictionary in w.breakables.near(at, 0.6):
			if w.breakables.gap(prop, at) < (0.8 if boss else 0.45) and not w.breakables.kind_of(prop) in w.breakables.BIG:
				w.breakables.hit(prop, w.cfg["guc"]["toslayan"], w.breakables._away(prop, at))

func _skill(at: Vector3, radius: float, behavior: String) -> void:
	if not w.alive:
		return
	w.breakables.strike(at, radius, w.cfg["guc"][behavior], Vector3.INF, true)
	w.debris.scatter(at + Vector3(0, 0.2, 0), 8, 4.2, Vector3.ZERO, 0.8, radius * 0.4)
	w.puffs.dust(at, 5, radius * 0.7, Vector3.ZERO, 0.4)
	w.crack(at)

## Fren İzi: iki adımda bir yanık bırakır.
func _burn(at: Vector3) -> void:
	_burn_gap += 1
	if w.alive and _burn_gap % 2 == 0 and w.standing(at):
		w.marks.add(w.marks.SCORCH, at, Vector2.ONE * 1.5, w.marks.COOL)
		w.puffs.smoke(at, 0.25)

# --- Çöken karo ---

func _tiles() -> void:
	var grid: RefCounted = w.room.grid
	for tile: int in _state.keys():
		if not grid.active.has(tile):
			if grid.state[tile] == TileGrid.SAGLAM:
				# Yerine oturan karo: tok ses ve ince toz.
				w.puffs.dust(w.room.tile_center(tile), 2, 0.9, Vector3.ZERO, 0.3)
			_state.erase(tile)
	for tile: int in grid.active:
		var now: int = grid.state[tile]
		var at: Vector3 = w.room.tile_center(tile)
		if _state.get(tile, -1) != now:
			_state[tile] = now
			if now == TileGrid.UYARI:
				var side: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, w.rng.randf() * TAU) * 0.8
				w.puffs.dust(at + side, 1, 0.8, Vector3.ZERO, 0.45)
				w.debris.scatter(at + side + Vector3(0, 0.1, 0), 2, 1.6, Vector3.ZERO, 0.6)
			elif now == TileGrid.DUSUYOR:
				_fall(grid, tile, at)
		elif now == TileGrid.UYARI and w.rng.randf() < 0.06:
			w.debris.rattle(tile)

## Düşen karo kenarını da koparır: komşulardan taş ve kum akar, yakındaki süs sarsılır.
func _fall(grid: RefCounted, tile: int, at: Vector3) -> void:
	w.debris.drop_tile(tile)
	w.debris.scatter(at + Vector3(0, 0.1, 0), 3, 2.0, Vector3.ZERO, 1.2, 0.8)
	w.puffs.dust(at - Vector3(0, 0.6, 0), 2, 1.2, Vector3.ZERO, 0.5)
	for side: int in grid.neighbors(tile):
		if grid.active.has(side) or grid.state[side] == TileGrid.BOSLUK:
			continue
		var edge: Vector3 = (at + w.room.tile_center(side)) * 0.5
		var pull: Vector3 = (at - edge).normalized()
		w.debris.scatter(edge - pull * 0.25 + Vector3(0, 0.12, 0), 2, 1.3, pull, 0.7, 0.4)
		w.breakables.strike(edge - pull * 0.5, 0.7, w.cfg["guc"]["karo"], edge - pull * 2.0)

# --- Boşta: yıkıntı kendiliğinden de dökülür ---

func _settle() -> void:
	var spot: Vector3 = w.player.position + Vector3(w.rng.randf_range(-8, 8), 0, w.rng.randf_range(-7, 3))
	if not w.standing(spot):
		return
	w.heard.emit("kum_sizar", spot)
	for prop: Dictionary in w.breakables.near(spot, 5.0):
		if w.breakables.kind_of(prop) in ["sutun", "melek", "duvar", "agac"]:
			w.debris.launch(prop["at"] + Vector3(0.5, 1.5, 0.5), Vector3(0.6, 0, 0.6), 0.6)
			w.puffs.trickle(prop["at"] + Vector3(0.5, 1.8, 0.5))
			return
	w.leak(spot + Vector3(0, 8.0, 0), 0.25)
