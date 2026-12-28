extends RefCounted
## Karo durumları ve çökme kuralları (GDD 06). Görüntüden bağımsız.
## Güvenlik kuralı: SAGLAM karolar her an tek parçadır.

enum { SAGLAM, UYARI, DUSUYOR, YOK, INIYOR, BOSLUK, SUTUN }

var width := 0
var height := 0
var state := PackedByteArray()
var time_left := PackedFloat32Array()
var cfg: Dictionary
var protected := {} ## İndeks -> true: hiç çökmeyen karolar.
var reserved := {} ## İndeks -> true: mekaniğin yeri; döşeyici süs koymaz.
var gone := {} ## Düşünce geri gelmeyecek karolar.
var active := {} ## Çökme döngüsündeki karolar.
var floor_count := 0
var rng := RandomNumberGenerator.new()

func setup(rows: Array, karo_cfg: Dictionary, seed_value: int) -> void:
	cfg = karo_cfg
	rng.seed = seed_value
	height = rows.size()
	width = (rows[0] as String).length()
	state.resize(width * height)
	time_left.resize(width * height)
	floor_count = 0
	active.clear()
	gone.clear()
	protected.clear()
	reserved.clear()
	for y in height:
		for x in width:
			var c: String = (rows[y] as String)[x]
			var s := BOSLUK if c == "_" else (SUTUN if c == "#" else SAGLAM)
			state[y * width + x] = s
			if s == SAGLAM:
				floor_count += 1

func neighbors(i: int) -> Array[int]:
	var out: Array[int] = []
	var x := i % width
	if x > 0:
		out.append(i - 1)
	if x < width - 1:
		out.append(i + 1)
	if i >= width:
		out.append(i - width)
	if i < width * (height - 1):
		out.append(i + width)
	return out

## `removed` yok sayılınca kalan SAGLAM karolar tek parça mı?
func is_connected_without(removed: Array[int]) -> bool:
	var skip := {}
	for i in removed:
		skip[i] = true
	var total := 0
	var start := -1
	for i in state.size():
		if state[i] == SAGLAM and not skip.has(i):
			total += 1
			start = i
	if total == 0:
		return false
	var seen := {start: true}
	var stack: Array[int] = [start]
	while not stack.is_empty():
		for n in neighbors(stack.pop_back()):
			if state[n] == SAGLAM and not skip.has(n) and not seen.has(n):
				seen[n] = true
				stack.append(n)
	return seen.size() == total

## Oyuncuya göre bir grup seçip UYARI başlatır. Seçilen karoları döndürür.
func try_collapse(player_tile: int) -> Array[int]:
	var budget := int(floor_count * float(cfg["en_cok_yok_orani"])) - active.size()
	var smallest := int(cfg["grup"][0])
	if budget < smallest:
		return []
	var start := _pick_start(player_tile)
	if start < 0:
		return []
	var size := mini(rng.randi_range(smallest, int(cfg["grup"][1])), budget)
	return _warn(_grow(start, size), smallest)

## Verilen karoları (yetenek, boss) güvenlik kuralından geçirerek çatlatır.
func crack(tiles: Array[int]) -> Array[int]:
	var group: Array[int] = []
	for i in tiles:
		if _can_collapse(i):
			group.append(i)
	var budget := int(floor_count * float(cfg["en_cok_yok_orani"])) - active.size()
	group.resize(mini(group.size(), maxi(budget, 0)))
	return _warn(group, 1)

## Kenardaki `rings` halkayı kalıcı olarak düşürür (boss son evresi).
func shrink(rings: int) -> void:
	var group: Array[int] = []
	for i in state.size():
		var edge := mini(mini(i % width, width - 1 - i % width), mini(i / width, height - 1 - i / width))
		if edge < rings:
			gone[i] = true
			if _can_collapse(i):
				group.append(i)
	_warn(group, 1)

func _warn(group: Array[int], smallest: int) -> Array[int]:
	# Sondan kırpmak büyütülen grubu bitişik bırakır.
	while group.size() >= smallest and not is_connected_without(group):
		group.pop_back()
	if group.size() < smallest:
		return []
	for i in group:
		state[i] = UYARI
		time_left[i] = cfg["uyari_sn"]
		active[i] = true
	return group

func _can_collapse(i: int) -> bool:
	return i >= 0 and i < state.size() and state[i] == SAGLAM and not protected.has(i)

func _pick_start(player_tile: int) -> int:
	if rng.randf() < float(cfg["oyuncu_alti_sans"]) and _can_collapse(player_tile):
		return player_tile
	var near: Array[int] = []
	var any: Array[int] = []
	var from := Vector2(player_tile % width, player_tile / width)
	for i in state.size():
		if _can_collapse(i):
			any.append(i)
			var d := from.distance_to(Vector2(i % width, i / width))
			if d >= float(cfg["uzaklik"][0]) and d <= float(cfg["uzaklik"][1]):
				near.append(i)
	var pool := near if not near.is_empty() else any
	return pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else -1

func _grow(start: int, size: int) -> Array[int]:
	var group: Array[int] = [start]
	var edge: Array[int] = [start]
	while group.size() < size and not edge.is_empty():
		var at := rng.randi_range(0, edge.size() - 1)
		var options: Array[int] = []
		for n in neighbors(edge[at]):
			if _can_collapse(n) and not group.has(n):
				options.append(n)
		if options.is_empty():
			edge.remove_at(at)
			continue
		var next := options[rng.randi_range(0, options.size() - 1)]
		group.append(next)
		edge.append(next)
	return group

func tick(delta: float) -> void:
	for i: int in active.keys():
		time_left[i] = maxf(time_left[i] - delta, 0.0)
		if time_left[i] > 0.0:
			continue
		match state[i]:
			UYARI:
				_start(i, DUSUYOR, cfg["dusme_sn"])
			DUSUYOR:
				_start(i, YOK, cfg["yok_sn"])
			YOK:
				if gone.has(i):
					state[i] = BOSLUK
					active.erase(i)
				elif _touches_solid(i):
					_start(i, INIYOR, cfg["inis_sn"])
			INIYOR:
				# Komşusu bu arada çöktüyse ada olmasın diye havada bekler.
				if _touches_solid(i):
					state[i] = SAGLAM
					active.erase(i)

func _start(i: int, s: int, time: float) -> void:
	state[i] = s
	time_left[i] = time

func _touches_solid(i: int) -> bool:
	for n in neighbors(i):
		if state[n] == SAGLAM:
			return true
	return false
