extends "res://game/scripts/wreck/debris_pool.gd"
## Uçuşan ve yerde kalan küçük parçaların hareketi (GDD 15).
## Parça uçar, döner, seker, yuvarlanır; boşluğun üstündeyse düşer, zemindeyse iz olarak kalır.

## Patlama gibi saçar: `way` yönüne ağırlıklı, sıfırsa her yöne.
func scatter(at: Vector3, count: int, power: float, way := Vector3.ZERO, scale_by := 1.0, spread := 0.35) -> void:
	for n in count:
		var turn := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU)
		var out := (turn + way * 1.4).normalized() if way != Vector3.ZERO else turn
		var from := at + turn * rng.randf_range(0.0, spread) + Vector3(0, rng.randf_range(0.0, spread), 0)
		launch(from, out * power * rng.randf_range(0.35, 1.0) + Vector3(0, power * rng.randf_range(0.45, 1.1), 0), scale_by)

## Oyuncunun ve ağır canavarın ayağı yatan taşı iter.
func kick(at: Vector3, radius: float, way: Vector3) -> void:
	var tile := _index(at)
	if tile < 0 or not on_tile.has(tile):
		return
	for i: int in (on_tile[tile] as Array).duplicate():
		var gap := Vector3(pos[i].x - at.x, 0, pos[i].z - at.z)
		if gap.length() < radius:
			_wake(i, way * rng.randf_range(0.25, 0.5) + gap.normalized() * 1.2 + Vector3(0, rng.randf_range(0.6, 1.6), 0))

## Karo düşüyor: üstündeki her şey onunla gider.
func drop_tile(tile: int) -> void:
	for i: int in (on_tile.get(tile, []) as Array).duplicate():
		_wake(i, Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(0.2, 1.4), rng.randf_range(-0.5, 0.5)))

## Titreyen karoda taşlar zıplar: çökmenin ilk habercisi.
func rattle(tile: int) -> void:
	for i: int in (on_tile.get(tile, []) as Array).duplicate():
		if rng.randf() < 0.35:
			_wake(i, Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.7, 1.5), rng.randf_range(-0.4, 0.4)))

func _wake(i: int, speed: Vector3) -> void:
	if flying.size() + guest >= fly_cap:
		return
	resting.remove_at(resting.find(i))
	_leave_tile(i)
	state[i] = FLYING
	vel[i] = speed
	spin[i] = rng.randf_range(-7.0, 7.0)
	flying.append(i)

func _leave_tile(i: int) -> void:
	var tile := _index(pos[i])
	(on_tile.get(tile, []) as Array).erase(i)

func tick(delta: float) -> void:
	var ground: PackedByteArray = room.grid.state
	for k in range(flying.size() - 1, -1, -1):
		var i := flying[k]
		var v := vel[i]
		v.y -= GRAVITY * delta
		var was := _index(pos[i])
		var next := pos[i] + v * delta
		var tile := _index(next)
		var s: int = ground[tile] if tile >= 0 else TileGrid.BOSLUK
		if s == TileGrid.SUTUN and next.y < 1.1 and (was < 0 or ground[was] != TileGrid.SUTUN):
			# Duvara, sütuna çarpan geri seker.
			v.x *= -0.35
			v.z *= -0.35
			next = pos[i] + v * delta
			tile = _index(next)
			s = ground[tile] if tile >= 0 else TileGrid.BOSLUK
		var low := 0.03 + 0.06 * size[i]
		if next.y <= low and next.y > low - 0.8 and (s == TileGrid.SAGLAM or s == TileGrid.UYARI or s == TileGrid.SUTUN):
			next.y = low
			if left[i] < 0.0: # Diken, kürek: ucu yere saplanır.
				pos[i] = Vector3(next.x, 0.03, next.z)
				axis[i] = Vector3(v.z, 0, -v.x).normalized() if Vector2(v.x, v.z).length() > 0.1 else Vector3.RIGHT
				angle[i] = rng.randf_range(-0.7, 0.2)
				left[i] = 0.0
				flying.remove_at(k)
				_rest(i, tile)
				continue
			if v.y < -2.2:
				v = Vector3(v.x * 0.62, v.y * -0.36, v.z * 0.62)
				spin[i] *= 0.7
			else:
				# Yuvarlanır, sürtünür, durur.
				v.y = 0.0
				var flat := v.length()
				v = v * maxf(1.0 - 4.5 * delta, 0.0)
				spin[i] = signf(spin[i]) * flat * 5.0
				if flat < 0.25:
					pos[i] = next
					flying.remove_at(k)
					_rest(i, tile)
					continue
		pos[i] = next
		vel[i] = v
		angle[i] += spin[i] * delta
		if next.y < DEEP:
			flying.remove_at(k)
			_release(i)
			continue
		_write(i)
	for k in range(sinking.size() - 1, -1, -1):
		var i := sinking[k]
		left[i] -= delta
		if left[i] <= 0.0:
			sinking.remove_at(k)
			_release(i)
		else:
			pos[i].y -= delta * 0.12
			_write(i)

func _rest(i: int, tile: int) -> void:
	state[i] = RESTING
	resting.append(i)
	if not on_tile.has(tile):
		on_tile[tile] = []
	on_tile[tile].append(i)
	_write(i)
	while resting.size() > rest_cap:
		var old := resting[0]
		resting.remove_at(0)
		_leave_tile(old)
		state[old] = SINKING
		left[old] = SINK_TIME
		sinking.append(old)
