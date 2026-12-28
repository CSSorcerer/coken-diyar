extends RefCounted
## Asılı suyun çizim araçları: hanging.gd ve curtain.gd ortak kullanır (su.gdshader).

## Saydam suyun katmanı: ağ bölgenin takımındaki parçadır, boyası aynı atlas.
static func paint(where: Node3D, part: String, kind: float) -> void:
	if where.room.painted == null or where.room.painted.layers._sets.has(part):
		return
	var mat: ShaderMaterial = (load("res://game/scripts/map/air.gd") as GDScript).shader("su")
	var models: GDScript = where.room.painted.layers.Models
	mat.set_shader_parameter("renk", (models.paint(models.SETS[where.room.painted.layers.kit]) as ShaderMaterial).get_shader_parameter("renk"))
	mat.set_shader_parameter("tur", kind)
	mat.render_priority = -2 if kind > 1.5 else -1 # Olay resimleri hep suyun üstüne çizilir.
	where.room.painted.layers.define(part, models.mesh("%s:%s" % [where.room.painted.layers.kit, part]), mat)

static func put(where: Node3D, part: String, at: Vector3, basis := Basis.IDENTITY) -> Dictionary:
	if where.room.painted == null:
		return {}
	var layers: Node3D = where.room.painted.layers
	return layers.add(part, at, basis, Color(0, 0, 0.01), layers.cell_of(at))

## Takımın tek balığı; görünmezken ufacıktır.
static func fish(where: Node3D, at: Vector3) -> Dictionary:
	if where.room.painted == null:
		return {}
	return where.room.painted.layers.add("balik", at, Basis.from_scale(Vector3.ONE * 0.001), Color.WHITE, where.room.painted.layers.cell_of(at))

static func show(where: Node3D, item: Dictionary, at: Vector3, basis: Basis, tone: Color) -> void:
	if not item.is_empty():
		item["renk"] = tone
		where.room.painted.layers.move(item, Transform3D(basis, at))
