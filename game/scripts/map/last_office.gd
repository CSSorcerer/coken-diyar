extends RefCounted
## Müdürün kapı arkası dünyası, kodla kurulur: masa, siyah kenarlı zarf, iki kanatlı kapı, kadrandan kopan kollar. Boyası MDL_091 takımının
## atlasındandır (ayrı dosya inmez). Her biri tek yüzeydir: tek çizim. Yer ve hareket core/last_post.gd ile enemies/last_master_view.gd'dedir.

const Models := preload("res://game/scripts/map/models.gd")
## Atlastaki yama (1024 üstünden): x0, y0, x1, y1.
const WOOD := Rect2(88, 344, 19, 40)
const PLANK := Rect2(466, 344, 11, 36)
const BRASS := Rect2(350, 684, 46, 40)
const BAR := Rect2(170, 976, 260, 12)
const IVORY := Rect2(156, 1013, 25, 6)
const IRON := Rect2(450, 855, 50, 90)
const DARK := Rect2(646, 396, 30, 26)

static func _uv(patch: Rect2, u: float, v: float) -> Vector2:
	return (patch.position + patch.size * Vector2(u, v)) / 1024.0

## Eğik de durabilen kutu. `at`: ortası.
static func box(st: SurfaceTool, at: Vector3, size: Vector3, patch: Rect2, turn := Basis.IDENTITY) -> void:
	for side in 6:
		var axis := side / 2
		var out := Vector3.ZERO
		out[axis] = 1.0 if side % 2 else -1.0
		var u := Vector3.ZERO
		var v := Vector3.ZERO
		u[(axis + 1) % 3] = 1.0
		v[(axis + 2) % 3] = 1.0
		if side % 2 == 0:
			var swap := u
			u = v
			v = swap
		var long: bool = (size * u).length() > (size * v).length() # Yamanın uzun yanı kutunun uzun yanına.
		var tall: bool = patch.size.y > patch.size.x
		var spots: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
		for n: int in [0, 2, 1, 0, 3, 2]:
			var c := spots[n]
			var t := (c + Vector2.ONE) * 0.5
			st.set_normal(turn * out)
			st.set_uv(_uv(patch, t.y, t.x) if long == tall else _uv(patch, t.x, t.y))
			st.add_vertex(at + turn * ((out + u * c.x + v * c.y) * size * 0.5))

## Yerde yatan düz levha: `rim` saat yönünde (x, z) noktaları.
static func slab(st: SurfaceTool, rim: PackedVector2Array, low: float, high: float, patch: Rect2) -> void:
	var area := Rect2(rim[0], Vector2.ZERO)
	for p in rim:
		area = area.expand(p)
	var tris := Geometry2D.triangulate_polygon(rim)
	var uv := func(p: Vector2) -> Vector2: return _uv(patch, (p.y - area.position.y) / area.size.y, (p.x - area.position.x) / area.size.x)
	for n in range(0, tris.size(), 3):
		var c: Array[Vector2] = [rim[tris[n]], rim[tris[n + 1]], rim[tris[n + 2]]]
		if (c[1] - c[0]).cross(c[2] - c[0]) < 0.0:
			c = [c[0], c[2], c[1]]
		for p: Vector2 in c:
			st.set_normal(Vector3.UP)
			st.set_uv(uv.call(p))
			st.add_vertex(Vector3(p.x, high, p.y))
	for n in rim.size():
		var a := rim[n]
		var b := rim[(n + 1) % rim.size()]
		var out := Vector3((b - a).y, 0, -(b - a).x).normalized()
		for c: Array in [[a, low], [b, high], [a, high], [a, low], [b, low], [b, high]]:
			st.set_normal(out)
			st.set_uv(_uv(patch, 0.95 if c[1] == high else 0.7, float(c[0] == b)))
			st.add_vertex(Vector3(c[0].x, c[1], c[0].y))

static func _node(st: SurfaceTool, name: String) -> MeshInstance3D:
	st.generate_tangents()
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = st.commit()
	node.material_override = Models.paint("pirinc") if ResourceLoader.exists("res://assets/textures/%s_renk.jpg" % "pirinc") else null
	return node

static func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

## Masa: üstünde hokka, damga yastığı ve bir çocuğun boyunda bırakılmış alçak tabure. Ön yüzü ziyaretçiye dönüktür (+Z).
static func desk() -> MeshInstance3D:
	var st := _tool()
	box(st, Vector3(0, 0.90, 0), Vector3(1.9, 0.09, 0.95), WOOD)
	box(st, Vector3(0, 0.955, 0), Vector3(1.55, 0.02, 0.62), IRON) # Yazı altlığı
	for x: float in [-0.68, 0.68]:
		box(st, Vector3(x, 0.43, 0), Vector3(0.42, 0.86, 0.80), PLANK)
		for y: float in [0.22, 0.46, 0.70]: # Çekmeceler: en alttaki aralık kalmış.
			box(st, Vector3(x, y, 0.41 + (0.10 if x > 0.0 and y < 0.3 else 0.0)), Vector3(0.36, 0.19, 0.04), WOOD)
			box(st, Vector3(x, y, 0.445 + (0.10 if x > 0.0 and y < 0.3 else 0.0)), Vector3(0.10, 0.035, 0.03), BRASS)
	box(st, Vector3(0, 0.62, -0.30), Vector3(0.96, 0.46, 0.04), WOOD)
	box(st, Vector3(0, 0.905, 0.485), Vector3(1.92, 0.05, 0.02), BRASS)
	box(st, Vector3(-0.72, 1.0, -0.28), Vector3(0.14, 0.12, 0.14), DARK) # Hokka
	box(st, Vector3(-0.72, 1.07, -0.28), Vector3(0.10, 0.02, 0.10), BRASS)
	box(st, Vector3(-0.66, 1.14, -0.28), Vector3(0.015, 0.26, 0.03), IVORY, Basis(Vector3.BACK, -0.35))
	box(st, Vector3(0.68, 0.985, -0.22), Vector3(0.30, 0.05, 0.20), BRASS) # Damga yastığı
	box(st, Vector3(0.68, 1.012, -0.22), Vector3(0.25, 0.01, 0.15), DARK)
	for n in 3: # Yanıtlanmamış üç kâğıt; hep aynı düzende.
		box(st, Vector3(-0.42 + n * 0.02, 0.968 + n * 0.006, 0.16), Vector3(0.26, 0.004, 0.34), IVORY, Basis(Vector3.UP, 0.10 + n * 0.09))
	box(st, Vector3(1.32, 0.30, 0.22), Vector3(0.40, 0.05, 0.36), WOOD) # Küçük tabure: biri ayakta beklemesin.
	for x: float in [-0.15, 0.15]:
		for z: float in [-0.13, 0.13]:
			box(st, Vector3(1.32 + x, 0.14, 0.22 + z), Vector3(0.05, 0.28, 0.05), PLANK)
	return _node(st, "Masa")

## Siyah kenarlı zarf: haber. Kapağı `Kapak` çocuğudur, son sahnede kalkar.
static func envelope() -> MeshInstance3D:
	var st := _tool()
	box(st, Vector3.ZERO, Vector3(0.50, 0.022, 0.34), DARK)
	box(st, Vector3(0, 0.008, 0), Vector3(0.44, 0.012, 0.28), IVORY)
	for side: float in [-1.0, 1.0]:
		box(st, Vector3(side * 0.115, 0.016, 0.02), Vector3(0.27, 0.004, 0.010), DARK, Basis(Vector3.UP, side * 0.50))
	var node := _node(st, "Zarf")
	st = _tool()
	slab(st, PackedVector2Array([Vector2(-0.24, 0), Vector2(0.24, 0), Vector2(0.02, 0.18), Vector2(-0.02, 0.18)]), 0.0, 0.008, DARK)
	slab(st, PackedVector2Array([Vector2(-0.19, 0.012), Vector2(0.19, 0.012), Vector2(0.012, 0.15), Vector2(-0.012, 0.15)]), 0.006, 0.013, IVORY)
	box(st, Vector3(0, 0.018, 0.15), Vector3(0.055, 0.014, 0.055), DARK, Basis(Vector3.UP, 0.78)) # Mühür: kara mum
	var flap := _node(st, "Kapak")
	flap.position = Vector3(0, 0.014, -0.16)
	node.add_child(flap)
	return node

## Kapının iki kanadı, kemerin gözüne; menteşe kendi dış kenarındadır. `side`: -1 sol, 1 sağ.
static func leaf(side: float) -> MeshInstance3D:
	var st := _tool()
	var wide := 1.42
	for n in 4:
		box(st, Vector3(-side * wide * (n + 0.5) / 4.0, 1.42, 0), Vector3(wide / 4.0 - 0.015, 2.84, 0.09), WOOD if n % 2 else PLANK)
	for y: float in [0.45, 2.35]:
		box(st, Vector3(-side * wide * 0.5, y, 0.055), Vector3(wide, 0.13, 0.035), BAR)
	if side < 0.0: # Mektup ağzı: içeriden çivilenmiş; altında yarın gelinmesini söyleyen kâğıt.
		box(st, Vector3(wide * 0.52, 1.36, 0.065), Vector3(0.52, 0.15, 0.04), BRASS)
		box(st, Vector3(wide * 0.52, 1.36, 0.088), Vector3(0.38, 0.045, 0.01), DARK)
		box(st, Vector3(wide * 0.50, 1.86, 0.058), Vector3(0.34, 0.42, 0.012), IVORY, Basis(Vector3.BACK, 0.06))
	else:
		box(st, Vector3(-wide + 0.14, 1.30, 0.075), Vector3(0.09, 0.26, 0.05), BRASS)
		box(st, Vector3(-wide + 0.16, 1.34, 0.12), Vector3(0.20, 0.045, 0.045), BRASS)
	return _node(st, "Kanat")

## Kadrandan kopup yükselen kol: göbekten -Z'ye uzanır. Akrep kısa ve maça uçludur, yelkovan ince ve sivri.
static func hand(long: float, spade: bool) -> MeshInstance3D:
	var st := _tool()
	var w := 0.34 if spade else 0.24
	var rim := PackedVector2Array([Vector2(-w, 1.6), Vector2(-w, -0.6), Vector2(-w * 0.45, -long * 0.60)])
	if spade:
		rim.append_array([Vector2(-0.85, -long * 0.72), Vector2(-0.52, -long * 0.84), Vector2(-0.10, -long * 0.90)])
	else:
		rim.append(Vector2(-0.30, -long * 0.74))
	rim.append(Vector2(0, -long))
	for n in range(rim.size() - 2, -1, -1):
		rim.append(Vector2(-rim[n].x, rim[n].y))
	slab(st, rim, 0.0, 0.14, IRON)
	var inner := PackedVector2Array()
	for p in rim: # Üstünde pirinç kabuk: gövdenin küçüğü.
		inner.append(Vector2(p.x * 0.58, lerpf(p.y, -long * 0.45, 0.05)))
	slab(st, inner, 0.12, 0.20, BAR)
	for n in 12: # Halka
		var a := TAU * n / 12.0
		box(st, Vector3(cos(a) * 0.62, 0.16, -long * 0.46 + sin(a) * 0.62), Vector3(0.10, 0.12, 0.36), BRASS, Basis(Vector3.UP, -a))
		box(st, Vector3(cos(a) * 0.72, 0.13, sin(a) * 0.72), Vector3(0.22, 0.26, 0.42), BRASS, Basis(Vector3.UP, -a))
	return _node(st, "Kol")
