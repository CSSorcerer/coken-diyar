extends Control
## Alt kuşak: can ve mana küreleri (demir el ve kökler taşır), aradaki kemer, Kurye'nin yürüdüğü tecrübe yolu; üstte boss çubuğu ve FPS.
## Çizim sırası az çağrı içindir: çerçeve -> parça -> küre -> tutucu -> yazı.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Save := preload("res://game/scripts/core/save.gd")
const HudBelt := preload("res://game/scripts/ui/hud_belt.gd")
const RankMark := preload("res://game/scripts/ui/rank_mark.gd")
const ORB_SHADER := preload("res://game/scripts/ui/kure.gdshader")
const GLASS := preload("res://assets/arayuz/cam.webp")
const HOLD := 3.0 ## Tutucu resminin eni / küre yarıçapı.
const HOLD_UP := 1.05 ## Kürenin merkezi, resmin tepesinden (yarıçap).
const CRACK_AT := 0.3 ## Bu orandan sonra cam çatlar.

var player: Node3D
var swarm: RefCounted
var hero: RefCounted
var main: Node ## Çıkış oku ve kuşak için.
var _belt := HudBelt.new()
var _res := {} ## Sınıfın kaynağı: ad ve renk (CHR `kaynak`).
var _orbs := Control.new()
var _front := Control.new()
var _slosh := [0.0, 0.0]
var _last := [1.0, 1.0]
var _shown := [1.0, 1.0] ## Sıvı hedefe akarak gider.
var _boss_shown := 1.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.hero = Save.active_class()
	_res = Db.get_data(Kit.hero).get("kaynak", {})
	var glass := ShaderMaterial.new()
	glass.shader = ORB_SHADER
	var tones: Array = _res.get("renk", [])
	for k in tones.size():
		var c := Color(tones[k] as String)
		glass.set_shader_parameter(["kaynak_derin", "kaynak_govde", "kaynak_sicak"][k], Vector3(c.r, c.g, c.b))
	_orbs.material = glass
	_orbs.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for c: Control in [_belt, _orbs, _front]:
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_orbs.draw.connect(_draw_orbs)
	_front.draw.connect(_draw_front)

## Kürelerin yarıçapı ve ortadan uzaklığı: farede geniş kuşak, dokunmatikte dar.
func _radius() -> float:
	return 52.0 if main and main.touch.visible else 60.0

func _center(side: int) -> Vector2:
	var away := 130.0 if main and main.touch.visible else 392.0
	return Vector2(size.x * 0.5 + away * side, size.y - _radius() - 22.0)

func _process(delta: float) -> void:
	if player == null:
		return
	var h: RefCounted = player.health
	var now := [clampf(h.hp / h.max_hp, 0.0, 1.0), clampf(h.mana / maxf(h.max_mana, 1.0), 0.0, 1.0)]
	for k in 2:
		_slosh[k] = maxf(_slosh[k] - delta * 0.9, minf(absf(now[k] - _last[k]) * 5.0 + _slosh[k], 1.0) if absf(now[k] - _last[k]) > 0.02 else 0.0)
		_last[k] = now[k]
		_shown[k] = lerpf(_shown[k], now[k], 1.0 - exp(-delta * 9.0))
	_belt.main = main
	_belt.hero = hero
	for c: Control in [_belt, _orbs, _front]:
		c.queue_redraw()

func _draw_orbs() -> void:
	if player == null:
		return
	for k in 2:
		var r := _radius()
		var crack := clampf((CRACK_AT - _shown[k]) / CRACK_AT, 0.0, 1.0) if k == 0 else _owed()
		_orbs.draw_texture_rect(GLASS, Rect2(_center(k * 2 - 1) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(_shown[k], k, _slosh[k], crack))

## Borcun en büyüğüne oranı (0: borç yok ya da sınıf borçlanmaz).
func _owed() -> float:
	var h: RefCounted = player.health
	return clampf(-h.mana / h.debt, 0.0, 1.0) if h.debt > 0.0 else 0.0

func _draw_front() -> void:
	if player == null:
		return
	var boss := _boss()
	var bar := Rect2(size.x * 0.5 - 250, 14, 500, 40)
	if boss >= 0:
		Kit.nine(_front, "cubuk_boss", bar)
	for k in 2:
		var r := _radius()
		Kit.draw(_front, "kure_el" if k == 0 else "kure_kok", Rect2(_center(k * 2 - 1) - Vector2(HOLD * 0.5, HOLD_UP) * r, Vector2(HOLD, HOLD) * r))
	if boss >= 0:
		var full: float = swarm.mind[boss]["tam"]
		_boss_shown = lerpf(_boss_shown, clampf(swarm.hp[boss] / full, 0.0, 1.0), 1.0 - exp(-7.7 * get_process_delta_time()))
		Kit.draw(_front, "cubuk_dolgu", Rect2(bar.position + Vector2(39, 12), Vector2((bar.size.x - 78) * _boss_shown, 16)))
		Kit.draw(_front, "kurukafa", Rect2(bar.position + Vector2(6, -2), Vector2(42, 42)))
	for k in 2:
		RankMark.vital(_front, "can" if k == 0 else "mana", _center(k * 2 - 1) - Vector2(0, _radius() * 0.56), 18.0)
	_draw_exit_arrow()
	var h: RefCounted = player.health
	for k in 2:
		var low := minf(8.0, 23.0 - Kit.px(14) * 0.8) if k == 1 and _res.has("renk") else 8.0 # Büyük yazıda kaynağın adı sayıya değmez.
		Kit.write(_front, _center(k * 2 - 1) + Vector2(-60, low), str(ceili(h.hp) if k == 0 else floori(h.mana)), 120, 20, Color(1, 0.95, 0.88, 0.92))
	if _res.has("renk"): # Mana değilse adı da yazar.
		Kit.write(_front, _center(1) + Vector2(-60, 26), tr(_res["ad"]), 120, 14, Color(Color(_res["renk"][2] as String), 0.95))
	_belt.write_on(_front)
	if boss >= 0:
		Kit.write(_front, bar.position + Vector2(0, 62), swarm.title[boss] if swarm.title[boss] != "" else tr(swarm.kind[boss] + "_NAME"), bar.size.x, 26, Kit.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)

func _boss() -> int:
	if swarm == null or main == null or main.town.inside:
		return -1
	var boss: int = swarm.boss_index()
	return boss if boss >= 0 and swarm.awake[boss] and not swarm.mind[boss].has("diz") else -1

## Merdivenin yönünü gösteren tabela oku.
func _draw_exit_arrow() -> void:
	if main == null or main.town.inside or main.exit_at == Vector3.INF:
		return
	var to: Vector3 = main.exit_at - player.position
	if to.length() < 7.0:
		return
	var dir := Vector2(to.x, to.z).normalized()
	var nod := sin(Time.get_ticks_msec() * 0.004) * 5.0
	Kit.draw_turned(_front, "ok", size * 0.5 + dir * (138.0 + nod), Vector2(50, 34), dir.angle(), Color(1, 1, 1, 0.85))
