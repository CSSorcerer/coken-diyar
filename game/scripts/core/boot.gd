extends CanvasLayer
## Açılış sahnesi: ağır işleri karelere böler, ilk ekran donmasın. Webde ilerlemeyi sayfaya bildirir
## (tools/web/kabuk.html: diyarAdim, diyarHazir); bilgisayarda kendi karanlık ekranını çizer.

const Models := preload("res://game/scripts/map/models.gd")
const PackList := preload("res://game/scripts/core/pack_list.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const Town := preload("res://game/scripts/town/town.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")
const Warm := preload("res://game/scripts/core/warm.gd")
const SoundCheck := preload("res://game/scripts/core/sound_check.gd")
const OneWindow := preload("res://game/scripts/core/one_window.gd")
const MAIN := "res://game/scenes/main.tscn"
## Sahnenin betikleri ağaç ağaç derlenir: toplam süre aynı, tek karede donma yok.
const SCRIPTS := ["enemies/swarm", "enemies/swarm_view", "skills/skill_view", "fx/stage", "fx/atmosphere", "ui/hud", "ui/menu", "map/furnisher", "map/traps", "core/main"]
const GOLD := Color("ffd894")

var _kept: Array[Resource] = [] ## Oyun sahnesi kurulana dek bellekten düşmesinler.
var _screen: ColorRect
var _bar: ColorRect
var _line: Label

func _ready() -> void:
	if SoundCheck.wanted(): # Sayfa ?ses=1 ile açıldı: oyun değil, ses deneyi (tools/web/ses_deney.js).
		add_child(SoundCheck.new())
		return
	_draw_screen()
	await _only_one()
	AutoQuality.begin()
	await _step(0.0, "UI_BOOT_PAINT")
	await _hero_here()
	var ids: Array = Models.at_start(Theme_.of(Db.get_data(Town.FIRST_MAP)["gorunum"]), Save.active_class())
	for i in ids.size():
		_kept.append(load("res://assets/models/%s.glb" % ids[i]))
		Models.paint(Models.SETS[ids[i]])
		await _step(0.5 * (i + 1) / ids.size(), "UI_BOOT_PAINT")
	var beasts := Db.all("ENM_")
	beasts.merge(Db.all("BOS_"))
	var n := 0
	for id: String in beasts:
		if not PackList.is_late(beasts[id]["model"]):
			PoseBank.body(beasts[id]["model"], 2 if beasts[id].has("evre_esikleri") else Settings.quality())
		n += 1
		await _step(0.5 + 0.2 * n / beasts.size(), "UI_BOOT_BEASTS")
	await _step(0.7, "UI_BOOT_TOWN")
	_open()

## Kayıt okunmadan önce: oyun başka pencerede açıksa o kaydedip durur, sonra burası açılır.
func _only_one() -> void:
	if not OneWindow.needed() or get_tree().root.has_node("TekPencere"):
		return
	var guard := OneWindow.new()
	get_tree().root.add_child.call_deferred(guard)
	await guard.ready
	await guard.enter(func(key: String) -> void: _line.text = tr(key))

## Kayıttaki kahramanın dosyaları ayrı pakette olabilir (web): gelmeden sahne kurulmaz.
## Sayfa açıkken yeni sürüm yayınlandıysa paket artık inmez: beklenmez, sayfayı yenileme düğmesi çıkar.
func _hero_here() -> void:
	var who := Save.active_class()
	var pack: int = PackList.pack_of(who)
	var stale := false
	while not Packs.has_hero(who):
		if Packs.state == Packs.STALE:
			if not stale:
				stale = true
				_tell_stale()
			await get_tree().process_frame
			continue
		Packs.fetch(pack)
		_tell(0.0, "UI_HERO_LOST" if Packs.lost else "UI_HERO_WAIT", int(Packs.ratio(pack) * 100.0))
		await get_tree().process_frame # Kare kare: indirme biter bitmez geçer.

func _tell_stale() -> void:
	_line.text = tr("UI_ROAD_STALE")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.diyarBayat && window.diyarBayat(%s, %s)" % [JSON.stringify(_line.text), JSON.stringify(tr("UI_ROAD_RELOAD"))], true)

func _open() -> void:
	var tree := get_tree()
	for i in SCRIPTS.size():
		_kept.append(load("res://game/scripts/%s.gd" % SCRIPTS[i]))
		await _step(0.7 + 0.07 * (i + 1) / SCRIPTS.size(), "UI_BOOT_TOWN")
	var scene: PackedScene = load(MAIN)
	await _step(0.78, "UI_BOOT_TOWN")
	var main: Node = scene.instantiate()
	await _step(0.8, "UI_BOOT_TOWN")
	tree.root.add_child(main)
	tree.current_scene = main
	_tell(0.88, "UI_BOOT_LANTERNS")
	process_mode = Node.PROCESS_MODE_ALWAYS # Açılış menüsü oyunu durdurur.
	await Warm.run(main, func(at: float) -> void: _tell(0.88 + 0.12 * at, "UI_BOOT_LANTERNS"))
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.diyarHazir && window.diyarHazir()", true)
		queue_free()
		return
	# Önce yazılar gider: menünün başlığıyla üst üste binmesin.
	var fade := create_tween()
	for child: CanvasItem in _screen.get_children():
		fade.parallel().tween_property(child, "modulate:a", 0.0, 0.2)
	fade.chain()
	fade.tween_property(_screen, "modulate:a", 0.0, 0.5)
	fade.tween_callback(queue_free)

func _step(ratio: float, key: String) -> void:
	_tell(ratio, key)
	await get_tree().process_frame

func _tell(ratio: float, key: String, percent := -1) -> void:
	_bar.scale.x = maxf(ratio if percent < 0 else percent / 100.0, 0.001)
	_line.text = tr(key) if percent < 0 else tr(key) % percent
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.diyarAdim && window.diyarAdim(%f, %s)" % [ratio, JSON.stringify(_line.text)], true)

func _draw_screen() -> void:
	_screen = ColorRect.new()
	_screen.color = Color("07080f")
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen)
	var title := _label(tr("UI_GAME_NAME").to_upper(), 64, GOLD, -70.0)
	title.add_theme_constant_override("outline_size", 12)
	title.add_theme_color_override("font_outline_color", Color(0.45, 0.18, 0.04, 0.35))
	_label(tr("UI_TAGLINE"), 22, Color("cbb68f"), 10.0)
	_line = _label("", 18, Color("b7a27c"), 120.0)
	var groove := _strip(Color("2a1c12"))
	groove.name = "Oluk"
	_bar = _strip(Color("e07a26"))

func _strip(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.set_anchors_preset(Control.PRESET_CENTER)
	r.offset_left = -240.0
	r.offset_right = 240.0
	r.offset_top = 96.0
	r.offset_bottom = 100.0
	_screen.add_child(r)
	return r

func _label(text: String, size_px: int, color: Color, y: float) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	l.anchor_top = 0.5
	l.anchor_bottom = 0.5
	l.offset_top = y
	l.offset_bottom = y
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	_screen.add_child(l)
	return l
