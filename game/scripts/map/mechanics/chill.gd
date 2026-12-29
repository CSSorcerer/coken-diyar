extends "res://game/scripts/map/mechanics/kind.gd"
## Ayaz (GDD 17): sıcaktan uzak kaldıkça gösterge dolar; doluyken adım ağırlaşır ama öldürmez. Yanan fener, ateş varili, ateş yeteneği ısıtır.
## Hazırlık: nefes koyulaşır, ekran kenarı kırağılanır. An: adım ağırlaşır. Çevre: sıcak yerin çevresinde yumuşak ışık halkası. İz: ısınınca damla damla su. Ses: diş takırtısı, derin nefes.
## Çorba tası (QST_018) taşınırken `soup` açılır: ayaz dolmaz.

var cold := 0.0 ## 0-1
var soup := false
var _warm := false
var _breath := 0.0
var _teeth := 0.0
var _screen: CanvasLayer
var _mat: ShaderMaterial

func place() -> void:
	if land.main == null:
		return
	_screen = CanvasLayer.new()
	_screen.layer = 0
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://game/shaders/ayaz.gdshader")
	_mat.set_shader_parameter("gurultu", (load("res://game/scripts/map/air.gd") as GDScript).noise)
	rect.material = _mat
	_screen.add_child(rect)
	_screen.visible = false
	land.add_child(_screen)

func clear() -> void:
	cold = 0.0
	if _screen:
		_screen.queue_free()
		_screen = null

## Konaktaki ocak ve kasaba ayazı sıfırlar.
func left() -> void:
	cold = 0.0
	if _screen:
		_screen.visible = false

func warm(at: Vector3) -> bool:
	if land.room.painted == null:
		return false
	for lamp: Dictionary in land.room.painted.lanterns:
		if lamp["acik"] and not lamp.has("renk") and land.flat(lamp["yer"], at) < float(cfg["isinma_yaricap"]):
			return true
	return false

func affects(at: Vector3) -> Dictionary:
	return {"sicak": true} if warm(at) else {}

func heat(at: Vector3, radius: float) -> void:
	if land.flat(at, land.player.position) < radius + 2.0:
		_thaw(0.25)

func _thaw(amount: float) -> void:
	if cold > 0.35 and cold - amount <= 0.35:
		land.say("isinir", land.player.position)
	cold = maxf(cold - amount, 0.0)

func tick(delta: float) -> void:
	var before := cold
	_warm = warm(land.player.position)
	if _warm:
		_thaw(delta / float(cfg["isinma"]))
	elif not soup and not (land.player.stats and land.player.stats.total("ayaz_yok") > 0.0): # Sıcak Çorba kemeri.
		cold = minf(cold + delta / float(cfg["dolum"]), 1.0)
	if cold >= 1.0:
		land.player.afflict("solgun", float(cfg["yavas"]), 0.4)
		if before < 1.0:
			land.did.emit("ayaz_doldu", land.player.position, {})
	_teeth -= delta
	if cold > 0.7 and not _warm and _teeth <= 0.0:
		_teeth = rng.randf_range(3.0, 6.0)
		land.say("dis_takirdar", land.player.position)
	if _screen:
		_screen.visible = cold > 0.2 and land.active()
		_mat.set_shader_parameter("miktar", smoothstep(0.2, 1.0, cold))

func draw(s: Node3D, delta: float) -> void:
	var hero: Vector3 = land.player.position
	_breath -= delta
	if _breath <= 0.0 and cold > 0.12:
		_breath = lerpf(2.6, 1.2, cold)
		var way := Vector3(land.player.facing.x, 0, land.player.facing.y)
		for n in 2 if cold < 0.6 else 3:
			s.sprites.fly(Sprites.MIST + n % 2, Sprites.FACE, hero + Vector3(0, 1.25, 0) + way * (0.3 + n * 0.1), way * 0.7 + Vector3(0, 0.25, 0), 1.0, 0.16, 0.55 + 0.35 * cold, Color(0.9, 0.96, 1.0, 0.18 + 0.4 * cold), 0.15, 0.0, 1.4)
	if _warm and cold > 0.05 and s.rng.randf() < 0.2: # Isınınca pelerinden su damlar.
		s.sprites.fly(Sprites.DROP, Sprites.STREAK, hero + Vector3(s.rng.randf_range(-0.3, 0.3), 0.9, s.rng.randf_range(-0.2, 0.3)), Vector3(0, -0.3, 0), 0.7, 0.12, 0.1, Color(0.65, 0.85, 1.0), 0.3, 9.0)
	for lamp: Dictionary in land.room.painted.lanterns: # Sıcağın sınırı yerde görünür.
		if lamp["acik"] and not lamp.has("renk") and cold > 0.3 and s.seen(lamp["yer"], 13.0):
			s.sprites.now(Sprites.RING, Sprites.FLAT, Vector3(lamp["yer"].x, 0.12, lamp["yer"].z), float(cfg["isinma_yaricap"]) * 2.0, 0.0, Color(1.0, 0.62, 0.28, 0.22 * cold), 0.8)
