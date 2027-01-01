extends Node3D
## Görevlerin sahadaki nesneleri (GDD 06, 17) ve ulaşmamış mektuplar. Yaklaşınca ışığı kabarır; `topla` dokununca alınır,
## `etkiles` yanında durup düğmeyle kullanılır. Hikâyesini söyler, izi bölgede kalır; kimi nesnenin başında bekleyen vardır.
## Nesnenin yeri: keepsake_spots.gd.

const Models := preload("res://game/scripts/map/models.gd")
const Spots := preload("res://game/scripts/quests/keepsake_spots.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const REACH := 1.35
const NOTICE := 6.0 ## Bu kadar yakında ışığı kabarmaya başlar.
const USE := 1.9 ## Kullanılan nesneye bu kadar yaklaşılır.
const WHISPER := [9.0, 17.0] ## Taşınan mektuplar bu aralıkla fısıldar (sn).

var main: Node3D
var things: Array[Dictionary] = [] ## {"id", "at", "node", "glow"}
var close := {} ## Yanında durulan kullanılacak nesne; yoksa {}.
var lit: Array[Vector3] = [] ## Oyuncunun yaktığı fenerler: çevresinde spor bulutu oluşmaz (map/mechanics).
var spots := Spots.new()
var caption := Label.new()
var _told := 0.0
var _time := 0.0
var _place := ""
var _whisper := 6.0
var _whispered := 0

func setup(main_node: Node3D) -> void:
	main = main_node
	spots.main = main
	spots.host = self
	process_mode = Node.PROCESS_MODE_ALWAYS # Duraklayınca söz ekranların üstünde kalmasın.
	caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	caption.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caption.offset_bottom = -190.0
	caption.custom_minimum_size = Vector2(760, 0)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 21)
	caption.add_theme_color_override("font_color", Color(1.0, 0.9, 0.72))
	caption.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	caption.add_theme_constant_override("outline_size", 8)
	main.get_node("Ui").add_child(caption)

## Ekranın altında, okunacak kadar duran hikâye satırı.
func tell(text: String) -> void:
	var phone: bool = main.touch.visible # Telefonda büyük yazı, başparmak düğmelerinin arasında.
	caption.add_theme_font_size_override("font_size", roundi((24 if phone else 21) * Legible.zoom))
	caption.custom_minimum_size.x = main.touch.size.x - 660.0 if phone else 760.0
	caption.offset_bottom = -236.0 if phone else -190.0
	caption.text = text
	_told = 2.5 + text.length() * 0.055

## Ekrandaki söz hâlâ okunuyor mu? Kendiliğinden gelen söz bitmesini bekler.
func busy() -> bool:
	return _told > 0.0

func _process(delta: float) -> void:
	caption.visible = not get_tree().paused
	if get_tree().paused:
		return
	_told -= delta
	caption.modulate.a = clampf(_told, 0.0, 1.0)
	if main == null:
		return
	visible = not main.town.inside
	close = {}
	if not visible:
		return
	var place := "%s%d" % [main.map_id, main.map_seed]
	main.quests.place = main.map_id
	if place != _place:
		_place = place
		clear()
		_relight()
		spots.settle(true)
		main.traps.land.open("hikaye") # 4. perdenin dokunulan hikâyeleri; başka yerde boştur.
	_sync()
	_murmur(delta)
	_time += delta
	for n in range(things.size() - 1, -1, -1):
		var thing := things[n]
		var gap: float = thing["at"].distance_to(main.player.position)
		var near := 1.0 - clampf((gap - REACH) / NOTICE, 0.0, 1.0)
		thing["glow"].scale = Vector3.ONE * (0.75 + 0.5 * near + 0.08 * sin(_time * (3.0 + 5.0 * near)))
		thing["label"].position.y = float(thing["boy"]) + 0.1 * sin(_time * 2.2)
		if thing["kullan"]:
			if gap <= USE:
				close = thing
		elif gap <= REACH:
			things.remove_at(n)
			_find(thing)

## Yanındaki nesnenin düğme yazısı.
func offer() -> String:
	return tr(String(close["id"]) + "_DO") if not close.is_empty() else ""

func use() -> void:
	if close.is_empty():
		return
	var thing := close
	close = {}
	things.erase(thing)
	_find(thing)

## Konuşan mektuplar çantadayken fısıldar; ne kadar çoksa o kadar sık.
func _murmur(delta: float) -> void:
	if _told > 0.0:
		return
	_whisper -= delta
	if _whisper > 0.0:
		return
	_whisper = randf_range(WHISPER[0], WHISPER[1])
	for id: String in main.quests.state:
		var count: int = main.quests.progress(id)
		if main.quests.defs[id].has("fisilti") and count > 0 and main.quests.status(id) in ["aktif", "hazir"]:
			_whisper *= 1.4 - count * 0.13
			_whispered += 1
			tell(tr("%s_WHISPER_%d" % [id, _whispered % int(main.quests.defs[id]["fisilti"]) + 1]))
			return

func clear() -> void:
	for child in get_children():
		child.queue_free()
	things.clear()
	lit.clear()

## Önceden yakılan fenerler bölge yeniden kurulunca da yanar.
func _relight() -> void:
	for id: String in main.quests.state:
		var data: Dictionary = main.quests.defs[id].get("nesne", {})
		if data.has("yanar") and main.quests.maps_of(id).has(main.map_id):
			for n: int in main.quests.progress(id):
				var at := spots.find(data["yer"], n, int(main.quests.defs[id]["sayi"]))
				if at != Vector3.INF:
					_burn(at, data["yanar"])
		elif data.has("kalir_yanik") and main.quests.maps_of(id).has(main.map_id): # QST_007: yakılan mumlar yeni kurulan bölgede de taşların başında yanar.
			for n: int in main.quests.progress(id):
				var at := spots.find(data["yer"], n, int(main.quests.defs[id]["sayi"]))
				if at != Vector3.INF:
					var node := Node3D.new()
					node.position = at
					add_child(node)
					main.room.protect(at)
					_leave(node, data)

## Sönük nesne takımın yanan parçasıyla değişir: ışığı bölgenin fenerleri gibi kalıcıdır.
func _burn(at: Vector3, part: String) -> void:
	main.room.painted.furnish([[part, at.x, at.z, spots.turn_at(at), 1.05]])
	main.room.protect(at)
	lit.append(at)
	main.traps.land.soothe(at, 6.0) # Yanan yol fenerinin çevresinde spor bulutu oluşmaz.

## Aktif görevlerin eksik nesnelerini yerleştirir; biten görevinkini kaldırır.
func _sync() -> void:
	var wanted: Dictionary = main.quests.wanted(main.map_id)
	for n in range(things.size() - 1, -1, -1): # Çorba dökülünce sofra da bekler: tas dolana dek düğmesi çıkmaz.
		var id: String = things[n]["id"]
		if main.quests.defs.has(id) and not wanted.has(id) and not main.quests.defs[id].has("dusurur"):
			things[n]["node"].queue_free()
			things.remove_at(n)
	for id: String in wanted:
		var here := things.filter(func(t: Dictionary) -> bool: return t["id"] == id).size()
		for n in int(wanted[id]) - here:
			var def: Dictionary = main.quests.defs[id]
			var at := spots.find(def["nesne"]["yer"], int(def["sayi"]) - int(wanted[id]) + here + n, int(def["sayi"]))
			if at == Vector3.INF:
				return
			_place_thing(id, at)

func _place_thing(id: String, at: Vector3) -> void:
	var data: Dictionary = main.quests.defs[id]["nesne"]
	var switch_ := spots.rail_trap(at) if data["yer"] == "ray" else {}
	if not switch_.is_empty(): # Hattın kendi makası zaten orada: üstüne ikincisi konmaz.
		data = data.duplicate()
		data.erase("parca")
	_put(id, data, at, main.quests.kind(id) in ["etkiles", "tasi"])

## Kesilen canavardan düşen görev parçası (isim plakası). Yerdekiler ve bulunanlar görevin sayısını aşmaz.
func drop_part(id: String, at: Vector3) -> bool:
	var here := things.filter(func(t: Dictionary) -> bool: return t["id"] == id).size()
	if here + main.quests.progress(id) >= int(main.quests.defs[id]["sayi"]):
		return false
	_put(id, main.quests.defs[id]["nesne"], at, false)
	return true

## Kesilenin yanında kalan mektup. Aynı anda yerde tek mektup durur.
func drop_letter(id: String, at: Vector3) -> void:
	if not things.any(func(t: Dictionary) -> bool: return String(t["id"]).begins_with("LETTER")):
		_put(id, {"renk": "ffe2a8", "parca": ["MDL_035", "tomar"], "olcek": 1.15}, at, false)

func _put(id: String, data: Dictionary, at: Vector3, by_hand: bool) -> void:
	var node := Node3D.new()
	node.position = at
	add_child(node)
	var glow := Glow.disc(Color(Color(data["renk"] as String), 0.6), 2.4)
	node.add_child(glow)
	var tall := 1.7
	if data.has("parca"):
		var piece := Models.build(data["parca"][0], [data["parca"][1]])
		piece.name = "Parca"
		piece.scale = Vector3.ONE * float(data["olcek"])
		piece.rotation.y = deg_to_rad(spots.turn_at(at)) if data.has("yanar") else 0.0
		if data.has("yanar"):
			Props.unlit(piece.get_child(0), "%s:%s" % data["parca"])
		node.add_child(piece)
		tall = maxf(1.5, (piece.get_child(0) as MeshInstance3D).mesh.get_aabb().size.y + 0.5)
	var label := Label3D.new()
	label.text = "!"
	label.modulate = Color("ffd36b")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 72
	label.outline_size = 18
	label.pixel_size = 0.008
	node.add_child(label)
	main.room.protect(at)
	things.append({"id": id, "at": at, "node": node, "glow": glow, "label": label, "boy": tall, "kullan": by_hand})

func _find(thing: Dictionary) -> void:
	var id: String = thing["id"]
	if id.begins_with("LETTER"):
		_read(id, thing)
		return
	var data: Dictionary = main.quests.defs[id]["nesne"]
	main.quests.on_found(id)
	for child: Node in thing["node"].get_children():
		if not (data.has("kalir") and child.name == "Parca"):
			child.queue_free()
	_leave(thing["node"], data)
	if data.has("isik"):
		var spot: Vector3 = thing["at"] + Vector3(data["isik"][0], 0, data["isik"][2])
		main.room.painted.furnish([["isik", spot.x, spot.z, 0, 0.8, data["isik"][1]]])
	if data.has("yanar"):
		_burn(thing["at"], data["yanar"])
	spots.answer(id, data, thing["at"])
	var step: int = main.quests.progress(id)
	var key := "%s_FOUND_%d" % [id, step]
	if data.has("yanar") or tr(key) != key or tr(id + "_FIND") == id + "_FIND":
		tell(tr(key) if tr(key) != key else tr(id + "_FOUND"))
	else:
		tell(tr(id + "_FIND"))
	spots.wake_guards(data.get("bekci", {}), thing["at"])
	get_tree().call_group("kayit", "save_game")

## Bulunanın yerde kalan izi.
func _leave(node: Node3D, data: Dictionary) -> void:
	node.add_child(Glow.disc(Color(Color(data["renk"] as String), 0.4 if data.has("sonra") else 0.14), 2.0))
	if data.has("sonra"):
		var left := Models.build(data["sonra"][0], [data["sonra"][1]])
		left.name = "Kalan"
		var on: Array = data.get("sonra_yer", [0, 0, 0])
		left.transform = Transform3D(Basis.from_scale(Vector3.ONE * float(on[3] if on.size() > 3 else 1.0)), Vector3(on[0], on[1], on[2]))
		node.add_child(left)

## Ulaşan mektup: zarf açılır, yeşil ışığın son zerresi altına döner, sözü okunur ve günlüğe girer.
func _read(id: String, thing: Dictionary) -> void:
	thing["node"].queue_free()
	Audio.play("SFX_007", 0.85)
	var props: Object = main.arsenal_view.arsenal.props
	if props and props.w.alive:
		props.w.puffs.embers(thing["at"] + Vector3(0, 0.5, 0), 6, 1.2)
	if main.has_node("Olaylar"):
		main.get_node("Olaylar").parts["found"].arrive(thing["at"])
	main.road.read_letter(id)
	tell("%s: %s" % [tr("UI_LETTER_FOUND"), tr(id)])
	get_tree().call_group("kayit", "save_game")
