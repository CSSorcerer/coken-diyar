extends Node3D
## Kahramanın modeli ve iskelet animasyonları: idle, run, attack, run_attack, cast, hit, die (klipler Blender'dan gelir).
## Modelinde varsa: glide (süzülen atılma), call ve channel (yetenek), scratch (durunca) ve rest (20 sn boşta).
## `govde.atilma` atılırken, `govde.dongu` dönen yetenek klipleridir (Şövalye: shoulder, guard, breath). Yakın dövüşte vuruş klibi `phase`e uyar.
## CHR verisindeki `govde` ışığın ve merminin doğduğu yeri, kaynağa göre kısılan alevi, silahın görünen başını söyler (fx/, atmosphere.gd).

const Stamp := preload("res://game/scripts/player/stamp_head.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Save := preload("res://game/scripts/core/save.gd")
const ParcelMarks := preload("res://game/scripts/player/parcel_marks.gd")
const LOOPS := ["idle", "run", "attack", "run_attack", "glide", "channel"]
const SCRATCH_AT := 2.5 ## Durduktan sonra (sn).
const REST_AT := 20.0
const BLEND := 0.12

@export var model_id := "" ## Boşsa seçili kahramanın modeli.

var anim: AnimationPlayer
var _bones: Skeleton3D
var _lantern := -1
var _parcel := -1
var _last := Vector3.ZERO
var _hold := 0.0 ## Tek seferlik animasyon sürerken başkasına geçilmez.
var _swoosh := 0.0 ## Atılmada gövde öne yatar.
var next_clip := "" ## Sıradaki yeteneğin klibi (skills/view_*.gd); boşsa "cast".
var held_clip := "" ## Sürdükçe oynayan yetenek klibi; her kare yeniden istenir.
var flare := 0.0 ## Alevin parlaması; söner.
var _body := {} ## CHR `govde`.
var phase := -1.0 ## Savurmanın neresinde (weapons/swings.gd); eksiyse klip kendi hızında döner.
var _dash := "glide"
var _flames: Array[int] = []
var _heads := {} ## WPN kimliği -> silah başının kemiği.
var _weapon := ""
var seal := "" ## Eldeki silahın ITM kimliği (combat/war.gd): damganın hangisi olduğu.
var _seal := ""
var _stamp := Stamp.new() ## Her sınıfın taşıyabildiği damga çekicinin başı.
var marks: Node3D ## Kolinin damgaları (parcel_marks.gd); ilk denemede null.
var _warm := 1.0
var _still := 0.0 ## Ne kadardır boşta.
var _empty := 0.0 ## Koli fırlatıldı: sırtına yenisi binene kadar yok.

func _ready() -> void:
	var data: Dictionary = Db.get_data(Save.active_class())
	if model_id == "":
		model_id = data["model"]
	if model_id == data["model"]:
		_body = data.get("govde", {})
	var model := Models.instance(model_id)
	add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	_bones = model.find_children("*", "Skeleton3D", true, false)[0]
	_lantern = _bones.find_bone(_body.get("isik_kemik", "fener"))
	_parcel = _bones.find_bone("koli")
	ParcelMarks.World.wake(Save) # Kahraman sahnenin kendisinden önce hazır olur.
	marks = ParcelMarks.dress(_bones, _body.get("koli_kutu", []))
	for bone: String in _body.get("alev", []):
		_flames.append(_bones.find_bone(bone))
	for id: String in _body.get("silah_basi", {}):
		_heads[id] = ([_body["silah_basi"][id]] if _body["silah_basi"][id] is String else _body["silah_basi"][id]).map(_bones.find_bone) # Çift silah: iki kemik.
	if not _flames.is_empty() or not _heads.is_empty():
		anim.mixer_applied.connect(_dress)
	_dash = _body.get("atilma", "glide")
	for id: String in (LOOPS + _body.get("dongu", [])).filter(anim.has_animation):
		anim.get_animation(id).loop_mode = Animation.LOOP_LINEAR
	anim.play("idle")

## Kahramanın ışığı, dünyada: Kurye'de fenerin camı, Tavuk'ta ibiğin alevi.
func lantern_at() -> Vector3:
	return _point(_lantern, _spot("isik_yer", Vector3(-0.5, 1.485, 0.3)))

## Silah mermisinin doğduğu yer.
func muzzle_at() -> Vector3:
	return _point(_bones.find_bone(_body["namlu_kemik"]), _spot("namlu_yer", Vector3.ZERO)) if _body.has("namlu_kemik") else lantern_at()

func _spot(key: String, otherwise: Vector3) -> Vector3:
	return Vector3(_body[key][0], _body[key][1], _body[key][2]) if _body.has(key) else otherwise

## Duruş hâlindeki `at` noktası, kemiğin şimdiki pozunda.
func _point(bone: int, at: Vector3) -> Vector3:
	if bone < 0 or not is_inside_tree():
		return position + Vector3(0, 1.4, 0)
	return _bones.global_transform * (_bones.get_bone_global_pose(bone) * (_bones.get_bone_global_rest(bone).affine_inverse() * at))

## Klibin üstüne: alev kaynağa göre kısılır, kuşanılmayan silah başı gizlenir.
func _dress() -> void:
	var beat := sin(Time.get_ticks_msec() * 0.021) * 0.05 + sin(Time.get_ticks_msec() * 0.0087) * 0.06
	var tall := lerpf(0.42, 1.0, _warm) * (1.0 + flare) + beat
	for bone in _flames:
		_bones.set_bone_pose_scale(bone, Vector3(lerpf(0.7, 1.0, _warm) + flare * 0.25, tall, lerpf(0.7, 1.0, _warm) + flare * 0.25))
	for id: String in _heads:
		for bone: int in _heads[id]:
			_bones.set_bone_pose_scale(bone, Vector3.ONE * (1.0 if id == _weapon else 0.001))

## `govde` içindeki tek sözcüklük huy ("" yoksa).
func body_word(key: String) -> String:
	return _body.get(key, "")

func arm(weapon: String) -> void:
	if (weapon != _weapon or seal != _seal) and Stamp.ID in [weapon, _weapon]:
		_stamp.show(_bones, _heads.values()[0][0] if not _heads.is_empty() else _lantern, weapon == Stamp.ID, seal == Stamp.LAST)
	_weapon = weapon
	_seal = seal

func _once(id: String, speed := 1.0) -> void:
	_still = 0.0
	_hold = anim.get_animation(id).length / speed
	anim.stop(true)
	anim.play(id, 0.06, speed)

func cast(_behavior := "") -> void:
	_once(next_clip if anim.has_animation(next_clip) else "cast")
	flare = 0.6 if next_clip == "" else 1.1
	next_clip = ""

## Değerli bir şey bulundu: feneri kaldırıp başını eğer. Vuruşu ya da yeteneği bölmez.
func salute() -> void:
	if _hold <= 0.0 and not Input.is_action_pressed("attack"):
		_once("cast", 0.6)

func hit(_amount := 0.0) -> void:
	if _hold <= 0.0:
		_once("hit")

func swoosh() -> void:
	_swoosh = 1.0 if not anim.has_animation(_dash) else 0.0

func drop_parcel(time: float) -> void:
	_empty = time

func die() -> void:
	# Oyun duraklasa da yere yıkılsın.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_once("die")
	_hold = INF

## Kasabada uyanınca yerden doğrulur (core/fall.gd).
func rise() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_hold = 1.5
	anim.stop(true)
	anim.play("die", 0.0, -0.75, true)

func _process(delta: float) -> void:
	_swoosh = move_toward(_swoosh, 0.0, delta * 4.5)
	rotation.x = 0.38 * _swoosh
	flare = move_toward(flare, 0.0, delta * 1.6)
	var hero := get_parent()
	if "health" in hero and hero.health.max_mana > 0.0:
		_warm = lerpf(_warm, clampf(hero.health.mana / hero.health.max_mana, 0.0, 1.0), minf(delta * 4.0, 1.0))
	if _empty > 0.0:
		_empty -= delta
		_bones.set_bone_pose_scale(_parcel, Vector3.ONE * clampf(1.0 - _empty * 4.0, 0.01, 1.0))
	_hold -= delta
	var moved := Vector2(global_position.x - _last.x, global_position.z - _last.z).length()
	_last = global_position
	var forced := held_clip
	held_clip = ""
	if forced == "" and anim.has_animation(_dash) and "health" in hero and hero.is_dashing() and hero.health.hp > 0.0:
		forced = _dash
	if forced != "" and anim.has_animation(forced):
		_hold = 0.0
		_still = 0.0
		if anim.current_animation != forced:
			anim.play(forced, BLEND)
		return
	if _hold > 0.0:
		return
	var running := moved > 0.5 * delta
	var wanted := "run" if running else "idle"
	if Input.is_action_pressed("attack"):
		wanted = "run_attack" if running else "attack"
	_idle(delta, wanted == "idle")
	if _hold > 0.0:
		return
	var swinging := phase >= 0.0 and wanted.ends_with("attack")
	if wanted == "attack": # Mızrak saplar, kürek savurur.
		wanted = _body.get("silah_klibi", {}).get(_weapon, wanted)
	if anim.current_animation != wanted:
		anim.play(wanted, BLEND, 0.0 if swinging else 1.0)
	if swinging:
		anim.seek(phase * anim.current_animation_length)

## Boşta bekleyen kahramanın küçük hâlleri: önce toprağı eşeler, uzun beklerse dinlenir.
func _idle(delta: float, resting: bool) -> void:
	var before := _still
	_still = _still + delta if resting else 0.0
	for row: Array in [["scratch", SCRATCH_AT], ["rest", REST_AT]]:
		if before < row[1] and _still >= row[1] and anim.has_animation(row[0]):
			var kept := _still
			_once(row[0])
			Audio.event("eselenir" if row[0] == "scratch" else "pelerin")
			_still = kept
