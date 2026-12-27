extends RefCounted
## Odaları tohumla dizer (GDD 06): `boyut` yoksa 3x3 ve ortada merkez oda. Diğerleri döner ve aynalanır.

const SIDE := 3
const MAX_REPEAT := 2

## `rooms`: oda kimliği -> ızgara satırları. Dönen: birleşik satırlar.
static func build(map: Dictionary, rooms: Dictionary, seed_value: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var center: String = map.get("merkez_oda", "")
	var size: Array = map.get("boyut", [SIDE, SIDE])
	var pool: Array = (map["odalar"] as Array).filter(func(id: String) -> bool: return id != center)
	var used := {}
	var rows: Array = []
	for ry in int(size[1]):
		var line: Array = []
		for rx in int(size[0]):
			if center != "" and rx == 1 and ry == 1:
				line.append(rooms[center])
				continue
			var id: String = pool[rng.randi_range(0, pool.size() - 1)]
			used[id] = int(used.get(id, 0)) + 1
			if used[id] >= MAX_REPEAT:
				pool.erase(id)
			line.append(transform(rooms[id], rng.randi_range(0, 3), rng.randf() < 0.5))
		for y in (line[0] as Array).size():
			var row := ""
			for part: Array in line:
				row += part[y]
			rows.append(row)
	return rows

## `turns` kez saat yönünde döndürür, sonra istenirse aynalar.
static func transform(room: Array, turns: int, mirror: bool) -> Array:
	var out: Array = room.duplicate()
	var n := out.size()
	for t in turns:
		var next: Array = []
		for y in n:
			var row := ""
			for x in n:
				row += (out[n - 1 - x] as String)[y]
			next.append(row)
		out = next
	if mirror:
		for y in n:
			out[y] = (out[y] as String).reverse()
	return out
