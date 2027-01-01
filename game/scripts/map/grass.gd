extends RefCounted
## Boyanmış bölgenin otları: karo aralarında öbek öbek biter ve karosuyla birlikte düşer. Bölge başına tek çizim.

const Settings := preload("res://game/scripts/core/settings.gd")
const Graphics := preload("res://game/scripts/core/graphics.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

## Otlu karoların oranı görünümde yazılıdır; boşluk kenarında ve sütun dibinde daha sık.
static func plant(painted: Node3D, rng: RandomNumberGenerator = painted.rng) -> void:
	var grid: RefCounted = painted.room.grid
	var rate: float = float(painted.theme["ot"]["oran"]) * minf(float(Graphics.value("ot")), 1.0)
	var thick: float = maxf(float(Graphics.value("ot")), 1.0) ## 1'in üstü: karo başına daha çok öbek.
	var low := Color(painted.theme["ot"]["renk"][0] as String)
	var dry := Color(painted.theme["ot"]["renk"][1] as String)
	for i: int in grid.state.size():
		if grid.state[i] == TileGrid.BOSLUK:
			continue
		var wild := rate
		for n: int in grid.neighbors(i):
			if grid.state[n] != TileGrid.SAGLAM:
				wild += 0.2
		if rng.randf() > wild or rate <= 0.0:
			continue
		var center: Vector3 = painted.room.tile_center(i)
		for n in roundi(rng.randi_range(1, 5) * thick):
			var side := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.82, 1.0)
			var along := rng.randf_range(-1.0, 1.0)
			var at := center + (Vector3(side, -0.04, along) if rng.randf() < 0.5 else Vector3(along, -0.04, side))
			painted.layers.add("ot", at, Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.25)), low.lerp(dry, rng.randf() * rng.randf()), painted.cell(i))

## Ayar oyunda değişti: bölgenin otu sökülür, yeni sıklıkla ekilir. Haritanın kendi zarı (painted.rng) kıpırdamaz.
static func replant(painted: Node3D) -> void:
	painted.layers.clear_part("ot")
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	plant(painted, rng)

## Yedi yapraklı ot öbeği.
static func tuft() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := Settings.quality() == 0 ## Düşükte daha az, daha geniş yaprak.
	for n in (5 if lean else 7):
		var a := n * (1.26 if lean else 0.9) + 0.3
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * (0.032 if lean else 0.022)
		var root := out * 0.05
		var high := 0.2 + (n * 5 % 7) * 0.035
		var points: Array = [[root - side, 0.0], [root + side, 0.0], [root + out * 0.05 + Vector3(0, high * 0.6, 0) + side * 0.7, 0.6], [root + out * 0.05 + Vector3(0, high * 0.6, 0) - side * 0.7, 0.6], [root + out * 0.16 + Vector3(0, high, 0), 1.0]]
		for k: int in ([0, 1, 4] if lean else [0, 1, 2, 0, 2, 3, 3, 2, 4]):
			tool.set_uv(Vector2(0, points[k][1]))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(points[k][0])
	return tool.commit()
