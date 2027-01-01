extends Control
## Kahraman seçme ve oluşturma. Kahramanlar roster.gd'de; sınıf, verisi etkin olunca kendiliğinden açılır.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const CLASSES := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]
const NAMES := ["Aldric", "Maren", "Tobias", "Ysolde", "Corwin", "Hester", "Emeric", "Wilda", "Osric", "Thea", "Lorcan", "Brida"]
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const WebPage := preload("res://game/scripts/ui/web_page.gd")
const PAUSE := 0.6
const DIM := Color(Kit.INK, 0.7)
const SHEET := Rect2(428, 88, 824, 604) ## Seçilenin lonca kaydı; sol yanda kahramanların fişleri.

var on_close := Callable() ## Seçmeden dönünce (menüye).
var on_lost := Callable() ## Sahnedeki kahraman silindiyse: oyun menüden yeniden açılır.
var tiers: Control ## Zorluk seçimi (difficulty_screen.gd); menu.gd verir.
var _panel: Control
var _stage: Control
var _shown := 0 ## Listede seçilen kahraman.
var _making := false
var _class := "CHR_001"
var _name := ""
var _sure := false
var _armed := 0.0 ## Silme onayı bu kadar saniye sonra basılabilir olur: çift tık silmesin.
var _lost := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func is_ready(id: String) -> bool:
	return Db.registry[id]["status"] == "active"

func open() -> void:
	get_tree().call_group("kayit", "save_game")
	get_tree().paused = true
	var data := Roster.open(Save.PATH)
	_shown = int(data["secili"])
	_making = (data["kahramanlar"] as Array).is_empty()
	_name = NAMES.pick_random()
	_sure = false
	_build()
	Kit.enter(_panel)

func _process(delta: float) -> void:
	_armed = maxf(_armed - delta, 0.0)

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if _lost:
		on_lost.call()
	elif on_close.is_valid():
		on_close.call()

func _rebuild() -> void:
	_panel.queue_free()
	_build()

## Lonca defteri: solda kuryelerin fişleri, sağda açılan kayıt.
func _build() -> void:
	_panel = Kit.screen(self, 0.8)
	_stage = Kit.stage(_panel)
	Kit.layer(_stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(8, 72, 1264, 640))
		Kit.nine(ci, "kagit", SHEET)
		Kit.draw_fit(ci, "karakter", Rect2(30, 14, 54, 54)))
	Kit.label(_stage, tr("UI_HEROES"), Vector2(96, 18), 38, "Baslik")
	Kit.closer(_stage, close)
	var heroes: Array = Roster.open(Save.PATH)["kahramanlar"]
	var high := Kit.TAP + 3.0 if Kit.phone else minf(588.0 / Roster.LIMIT, 80.0)
	var left := List.page(_stage, Rect2(30, 96, 394, 600), high * mini(heroes.size() + 1, Roster.LIMIT), self, "liste")
	for n in heroes.size():
		var hero: Dictionary = heroes[n]
		var b := List.pass_(Kit.button(left, "", Rect2(2, 2 + n * high, 388 if high * Roster.LIMIT < 600.0 else 376, high - 3.0), _show_hero.bind(int(hero["no"])), "Satir"))
		b.disabled = not _making and int(hero["no"]) == _shown
		Kit.layer(b, func(ci: Control) -> void:
			var face := Kit.figure("portre", hero["sinif"])
			Kit.draw_fit(ci, face if face != "portre" else "karakter", Rect2(14, 8, 50, high - 20))
			Kit.write(ci, Vector2(76, high * 0.5 - 4 - (Kit.Legible.zoom - 1.0) * 10.0), hero["ad"], 290, 22, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, true, false, 42.0 if Kit.phone else 37.0)
			Kit.write(ci, Vector2(76, high * 0.5 + (24 if Kit.phone else 18) + (Kit.Legible.zoom - 1.0) * 8.0), "%s · %s %d" % [tr(String(hero["sinif"]) + "_NAME"), tr("UI_LEVEL"), int(hero.get("seviye", 1))], 290, 17, DIM, HORIZONTAL_ALIGNMENT_LEFT, false, false, 31.0 if Kit.phone else 23.0))
	if heroes.size() < Roster.LIMIT:
		List.pass_(Kit.button(left, "+ " + tr("UI_NEW_HERO"), Rect2(2, 2 + heroes.size() * high, 388 if high * Roster.LIMIT < 600.0 else 376, high - 3.0), _start_making, "", 23)).disabled = _making
	if _making:
		_build_maker()
	else:
		_build_hero()

func _show_hero(no: int) -> void:
	_shown = no
	_making = false
	_sure = false
	_rebuild()

func _start_making() -> void:
	_making = true
	_rebuild()

# --- Var olan kahraman ---

func _build_hero() -> void:
	for hero: Dictionary in Roster.open(Save.PATH)["kahramanlar"]:
		if int(hero["no"]) != _shown:
			continue
		var id: String = hero["sinif"]
		Kit.layer(_stage, func(ci: Control) -> void:
			_portrait(ci, id, Rect2(470, 130, 236, 296), true)
			Kit.draw_turned(ci, "damga", Vector2(700, 414), Vector2(116, 116), -0.28, Color(Kit.WAX, 0.72)))
		_label(hero["ad"], Vector2(744, 126), 40, Kit.WAX, "MurekkepBaslik")
		_label("%s · %s %d" % [tr(id + "_NAME"), tr("UI_LEVEL"), int(hero.get("seviye", 1))], Vector2(746, 180), 22, DIM)
		var minutes := int(float(hero.get("oynama_sn", 0.0)) / 60.0)
		var places: Array = Save.Attempts.unfold(hero)["gecitler"]
		var worn := (hero.get("kusanilan", {}) as Dictionary).size()
		_label("%s: %d\n%s: %d:%02d\n%s: %s\n%s: %d / 10" % [tr("UI_GOLD"), int(hero.get("altin", 0)), tr("UI_TIME_PLAYED"), minutes / 60, minutes % 60, tr("UI_FARTHEST"), tr(String(places[-1]) + "_NAME"), tr("UI_WORN"), worn], Vector2(746, 230), 22)
		if (hero.get("denemeler", []) as Array).size() > 1: # Teslim denemesi: açıldıysa seçilir.
			_button("%s: %s" % [tr("UI_DIFF"), tr(tiers.rules_name(hero.get("zorluk", "normal")))], Rect2(744, 372, 440, Kit.tall(68)), _open_tiers.bind(hero), "Satir")
		_button(tr("UI_PLAY"), Rect2(744, 466, 440, 100), _play.bind(_shown)).add_theme_font_size_override("font_size", 32)
		_button(tr("UI_DELETE_SURE" if _sure else "UI_DELETE"), Rect2(744, 576, 440, Kit.tall(72)), _delete, "Satir")
		return

## Kahraman değişince saha silinir: yerde değerli kaldıysa önce sorulur (leave_screen.gd).
func _warn(go: Callable) -> bool:
	var leaving := get_parent().get_node_or_null("Geride")
	return not _lost and leaving != null and leaving.stop(go)

func _play(no: int, tier := "") -> void:
	if _warn(_play.bind(no, tier)):
		return
	var hero: Array = (Roster.open(Save.PATH)["kahramanlar"] as Array).filter(func(h: Dictionary) -> bool: return int(h["no"]) == no)
	Packs.open_hero(hero[0]["sinif"], func() -> void: # Dosyaları gelmeden seçim yazılmaz: vazgeçen eski kahramanıyla sürer.
		Save.hold = false
		if tier != "":
			hero[0]["zorluk"] = tier
		Roster.select(no, Save.PATH)
		_reload())

## Seçilen denemeyi kahramanın kaydına yazar ve onunla yola çıkar.
func _open_tiers(hero: Dictionary) -> void:
	Kit.leave(_panel)
	_panel = null
	tiers.on_close = open
	tiers.open(hero, func(id: String) -> void:
		_play(int(hero["no"]), id))

## Son kayıt başka kahramanın üstüne yazılmasın diye sahne kayıtsız yeniden kurulur.
func _reload() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

## İkinci basışta siler. Sandık bütün kahramanların olduğu için kalır.
func _delete() -> void:
	if not _sure:
		_sure = true
		_armed = PAUSE
		_rebuild()
		return
	if _armed > 0.0:
		return
	var was_current := int(Roster.open(Save.PATH)["secili"]) == _shown
	Roster.remove(_shown, Save.PATH)
	_lost = _lost or was_current
	Save.hold = _lost # Silinen kahraman sahnede duruyor: kendini geri yazmasın.
	_sure = false
	_shown = int(Roster.open(Save.PATH)["secili"])
	_making = _shown == 0
	_rebuild()

# --- Yeni kahraman ---

func _build_maker() -> void:
	var foot := 148.0 if Kit.phone else 180.0 # Portrenin boyu: telefonda tanıtım yazısına yer açılır.
	var top := 150.0 if Kit.phone else 164.0
	_label(tr("UI_CHOOSE_CLASS"), Vector2(464, 104 if Kit.phone else 112), 32, Kit.WAX, "MurekkepBaslik")
	Kit.layer(_stage, func(ci: Control) -> void:
		for n in CLASSES.size():
			var id: String = CLASSES[n]
			var box := Rect2(456 + n * 154, top, 148, foot)
			if id == _class:
				Kit.draw(ci, "isik", box.grow(46), Color(1.0, 0.55, 0.15, 0.9))
			_portrait(ci, id, box, is_ready(id))
		for n in CLASSES.size():
			var id: String = CLASSES[n]
			var tint := Kit.WAX if id == _class else (Kit.INK if is_ready(id) else Color(Kit.INK, 0.55))
			var words := tr(id + "_NAME").split(" ")
			if not is_ready(id):
				words.append("(%s)" % tr("UI_NOT_YET"))
			for k in words.size():
				Kit.write(ci, Vector2(456 + n * 154, top + foot + 24 + k * (22 if Kit.phone else 19)), words[k], 148, 17, tint, HORIZONTAL_ALIGNMENT_CENTER, false, false, 24.0))
	for n in CLASSES.size():
		_button("", Rect2(456 + n * 154, top, 148, foot + (50 if Kit.phone else 70)), _choose.bind(CLASSES[n]), "Duz").disabled = not is_ready(CLASSES[n])
	var told := tr(_class + "_INTRO") if tr(_class + "_INTRO") != _class + "_INTRO" else "" # Neden yola çıktığı (GDD 18).
	var res: Dictionary = Db.get_data(_class).get("kaynak", {})
	if res.has("huy"): # Kaynağının huyu.
		told += " %s: %s" % [tr(res["ad"]), tr(res["huy"])]
	if Kit.phone:
		var body := List.column(List.scroll(_stage, Rect2(464, 354, 764, 124)), Vector2.ZERO, 746.0, 2)
		List.row(body, tr(_class + "_ROLE"), 24)
		List.row(body, told, 24, "Murekkep", DIM)
	else:
		_label(tr(_class + "_ROLE"), Vector2(464, 420), 20, Kit.INK, "Murekkep", 750.0)
		_label(told, Vector2(464, 444), 16, DIM, "Murekkep", 760.0)
	_label(tr("UI_NAME"), Vector2(464, 508 if Kit.phone else 502), 24)
	var edit := LineEdit.new()
	edit.text = _name
	edit.max_length = Roster.NAME_LIMIT
	edit.position = Vector2(556, 484 if Kit.phone else 488)
	edit.custom_minimum_size = Vector2(330, Kit.tall(60))
	edit.add_theme_font_size_override("font_size", Kit.px(24))
	edit.text_changed.connect(func(text: String) -> void: _name = text)
	edit.text_submitted.connect(func(_text: String) -> void: _create())
	WebPage.type_into(edit, tr("UI_NAME"))
	_stage.add_child(edit)
	_button(tr("UI_ANOTHER_NAME"), Rect2(900, 484, 300, Kit.tall(68)), func() -> void:
		_name = NAMES.pick_random()
		_rebuild(), "Satir")
	_button(tr("UI_BEGIN"), Rect2(556, 580 if Kit.phone else 570, 430, 98), _create).add_theme_font_size_override("font_size", 32)

func _choose(id: String) -> void:
	_class = id
	if not Packs.has_hero(id): # Yazıyı okurken inmeye başlasın.
		Packs.fetch(Packs.List.pack_of(id))
	_rebuild()

func _create() -> void:
	var clean := Roster.clean_name(_name)
	if clean == "":
		_name = NAMES.pick_random()
		_rebuild()
		return
	if _warn(_create):
		return
	Packs.open_hero(_class, func() -> void:
		Save.hold = false
		if Roster.create(clean, _class, Save.PATH) > 0:
			_reload())

## Portre çerçevesi. Yolu henüz açılmamış sınıf karanlıkta bir gölgedir.
func _portrait(ci: Control, id: String, box: Rect2, known: bool) -> void:
	Kit.draw(ci, "beyaz", box, Color(0.13, 0.10, 0.16, 0.95))
	if known:
		var own := Kit.figure("portre", id)
		var from := Kit.slice(own).size
		var inner := box.grow(-4)
		from *= minf(inner.size.x / from.x, inner.size.y / from.y)
		ci.draw_texture_rect_region(Kit.sheet(own), Rect2(inner.position + (inner.size - from) * 0.5, from), Kit.slice(own))
	else:
		Kit.draw_fit(ci, "yer_bilinmez", box.grow(-34), Color(0.5, 0.46, 0.56, 0.5))
	Kit.nine(ci, "nad_benzersiz" if known and id == _class else "nad_siradan", box.grow(7))

func _button(text: String, rect: Rect2, action: Callable, kind := "") -> Button:
	return Kit.button(_stage, text, rect, action, kind, 23)

func _label(text: String, at: Vector2, size_px: int, tint := Kit.INK, kind := "Murekkep", width := 0.0) -> Label:
	return Kit.label(_stage, text, at, size_px, kind, tint, width)
