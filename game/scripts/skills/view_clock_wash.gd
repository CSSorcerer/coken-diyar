extends RefCounted
## Duran Saat'te renk çekilir: kuledeki duruşun aynısı (map/mechanics/halt.gd), ama bu kez onun isteğiyle. Ekran örtüsü yalnız dururken vardır.

var _wash: CanvasLayer

func open(view: Node) -> void:
	if _wash:
		return
	_wash = CanvasLayer.new()
	_wash.layer = 0
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/durus.gdshader")
	rect.material = mat
	rect.modulate.a = 0.0
	_wash.add_child(rect)
	view.add_child(_wash)

func draw(delta: float, h: RefCounted) -> void:
	if _wash == null:
		return
	var held: bool = h.v.is_visible_in_tree() and h.book.engine.live.any(func(e: Dictionary) -> bool: return e["tur"] == "durus")
	var rect: ColorRect = _wash.get_child(0)
	rect.modulate.a = move_toward(rect.modulate.a, 0.85 if held else 0.0, delta * (6.0 if held else 4.0))
	if not held and rect.modulate.a <= 0.0:
		_wash.queue_free()
		_wash = null
