extends Control
## Son ekranı (GDD 16 "Sonlar"): boyanmış hikâye sayfaları. Resim ağır ağır yaklaşır, içindeki fenerler titrer, yazı satır satır belirir;
## tuş, tık ya da dokunuş önce yazıyı tamamlar, sonra çevirir. Cehennem denemesinde seçim sayfası vardır: orada yalnız iki düğme (ya da 1 / 2) çevirir.
## Sayfaların resmi tools/arayuz/son_resim.py'den çıkar (assets/arayuz/son_*.webp), 4. perdenin paketindedir.

signal finished
signal chosen(what: String) ## "teslim" ya da "iade"

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const LETTER_TIME := 0.03
const GUARD := 0.7 ## İlk anda basılan tuş yutulur.
const TURN := 0.9 ## Sayfalar arası erime (sn).
const WRITE_AT := 1.1
const SIZE := Vector2(1280, 720)
## Hikâye -> [resim, metin]. Sonuncunun ardından aynı resimde kahramanın kendi satırı gelir (OWN); iadede adı kapıya yazılır.
const TALES := {
	"0": [["son_teklif", "END_NORMAL_1"], ["son_kagit", "END_NORMAL_2"], ["son_yol", "END_NORMAL_3"]],
	"1": [["son_imza", "END_NIGHTMARE_1"], ["son_geri", "END_NIGHTMARE_2"], ["son_dogu", "END_NIGHTMARE_3"]],
	"teslim": [["son_fener", "END_DELIVER_1"], ["son_safak", "END_DELIVER_2"], ["son_pul", "END_DELIVER_3"]],
	"iade": [["son_kiz", "END_RETURN_1"], ["son_ev", "END_RETURN_2"], ["son_kapi", "END_RETURN_3"]],
}
const OWN := {"0": "END_ONE_", "1": "END_TWO_", "teslim": "END_HERO_", "iade": "END_HOME_"}
const CHOICE := ["son_secim", "END_HELL_1"]
## Resimdeki alevler: [x, y, çap, renk], 1280x720 üstünde.
const LAMPS := {
	"son_teklif": [[300, 600, 330, "ffb860"]], "son_kagit": [[115, 480, 520, "ffb050"]],
	"son_yol": [[750, 340, 220, "ffc070"], [424, 324, 170, "ffc070"], [850, 575, 240, "ffb860"]],
	"son_imza": [[700, 415, 380, "ffc070"]], "son_geri": [[310, 560, 330, "ffb860"]], "son_dogu": [[206, 330, 260, "ffb060"], [860, 370, 620, "ffc0a0"]],
	"son_secim": [[640, 380, 460, "ffc468"], [890, 390, 230, "ffc468"]], "son_fener": [[646, 415, 520, "ffd080"]], "son_safak": [[750, 296, 640, "ffe0a0"]],
	"son_pul": [[700, 380, 420, "ffe0a8"]], "son_kiz": [[876, 575, 400, "ffd080"]], "son_ev": [[770, 548, 300, "ffd080"], [530, 360, 260, "ffc060"]], "son_kapi": [[206, 460, 480, "ffc070"]],
}
## Kâğıda ya da kapıya basılan yazı: [metin, x, y, genişlik, boy, eğim, renk, başlık mı].
const PRINTS := {
	"son_kagit": [["END_SLIP_1", 640, 268, 330, 40, -0.05, "8a2018", true], ["END_SLIP_SORRY", 646, 326, 330, 25, -0.05, "2c2430", false]],
	"son_kapi": [["", 640, 292, 340, 40, 0.0, "e8c070", true], ["END_DOOR_TITLE", 640, 336, 340, 22, 0.0, "c8a060", false]],
}

var page := -1
var pages: Array = []
var _panel: Control
var _art: Control
var _text: Label
var _buttons: Array[Button] = []
var _t := 0.0
var _choosing := false
var _shut := -1 ## Son sayfayı kapatan basışın fizik adımı: aynı tuş oyunda atılma olmasın.
var _hero := ""
var _signed := "" ## Kahramanın adı: kapıya yazılan.
var _now: Texture2D
var _old: Texture2D
var _was := "" ## Eriyen sayfanın resmi.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Hikâyeyi baştan anlatır; bitince `finished`.
func tell(attempt: int, ending: String, hero: String, signed := "") -> void:
	_hero = hero
	_signed = signed
	pages = (TALES[ending if attempt == 2 else str(attempt)] as Array).duplicate()
	pages.append([pages[-1][0], OWN[ending if attempt == 2 else str(attempt)] + hero]) # Her hikâye kahramanın kendi satırıyla biter.
	_choosing = false
	_open()

## Son bildirim: iki seçenek; seçilince `chosen`.
func choose() -> void:
	pages = [CHOICE]
	_choosing = true
	_open()

func _open() -> void:
	if _panel == null:
		get_tree().paused = true
		_panel = Kit.screen(self, 1.0)
		_panel.color = Color("07060c")
		var stage := Kit.stage(_panel)
		stage.clip_contents = false
		_art = Kit.layer(stage, _paint)
		_text = Kit.label(stage, "", Vector2(130, 560), 33, "", Color("f2e6c8"), 1020.0)
		_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_text.add_theme_constant_override("outline_size", 7)
		_text.add_theme_color_override("font_outline_color", Color(0.02, 0.015, 0.03, 0.92))
		Kit.enter(_panel, "SFX_007")
	page = -1
	_shut = -1
	_next()

func _next() -> void:
	page += 1
	_old = _now
	_was = pages[page - 1][0] if page > 0 else ""
	var path := "res://assets/arayuz/%s.webp" % pages[page][0]
	if page == 0 or pages[page][0] != pages[page - 1][0]:
		_now = load(path) if ResourceLoader.exists(path) else null
		_t = 0.0
	else: # Aynı resim: yalnız söz değişir.
		_old = _now
		_t = TURN
	_text.text = tr(pages[page][1])
	_text.visible_characters = 0
	Audio.event("sayfa_cevrilir")
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	if _choosing:
		_text.position.y = 530
		for n in 2:
			var what: String = ["teslim", "iade"][n]
			var b := Kit.button(Kit.stage(_panel), tr(["END_CHOICE_DELIVER", "END_CHOICE_RETURN"][n]), Rect2(210 + n * 450, 604, 410, 84), pick.bind(what), "", 27)
			_buttons.append(b)
	else:
		_text.position.y = 560

func done() -> bool:
	return _t > WRITE_AT + _text.text.length() * LETTER_TIME

## Seçim düğmesi ya da 1 / 2 tuşu; oklar ve kol çerçeveyi gezdirir (pad.gd): geri dönüşü yok, tek okla seçilmez.
func pick(what: String) -> void:
	if not _choosing or _t < GUARD:
		return
	_choosing = false
	Audio.event("damga_basilir")
	_close()
	chosen.emit(what)

func skip() -> void:
	if _panel == null or _choosing or _t < GUARD:
		return
	if not done():
		_t = WRITE_AT + _text.text.length() * LETTER_TIME + 0.01
	elif page + 1 < pages.size():
		_next()
	elif _shut < 0:
		_shut = Engine.get_physics_frames()

func _close() -> void:
	Kit.leave(_panel)
	_panel = null
	_buttons.clear()
	_now = null
	_old = null
	get_tree().paused = false

func _process(delta: float) -> void:
	if _panel == null:
		return
	if _shut >= 0 and Engine.get_physics_frames() > _shut:
		_close()
		finished.emit()
		return
	_t += delta
	_text.visible_characters = int(maxf(_t - WRITE_AT, 0.0) / LETTER_TIME)
	_art.queue_redraw()

func _input(event: InputEvent) -> void:
	if _panel == null or not event.is_pressed() or event.is_echo():
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION and not _choosing: # Parmağın yankısı fare: tek dokunuş iki kez sayılıp sayfayı okutmadan çevirmesin.
		get_viewport().set_input_as_handled()
		return
	if _choosing:
		if event is InputEventKey and event.keycode in [KEY_1, KEY_KP_1, KEY_2, KEY_KP_2]:
			pick("teslim" if event.keycode in [KEY_1, KEY_KP_1] else "iade")
			get_viewport().set_input_as_handled()
		return # Fare, dokunuş, kol ve oklar düğmelere gider.
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
		skip()

# --- Çizim ---

func _paint(ci: Control) -> void:
	var melt := clampf(_t / TURN, 0.0, 1.0)
	if _old and melt < 1.0:
		_plate(ci, _old, _was, 1.0, 14.0)
	_plate(ci, _now, pages[page][0], smoothstep(0.0, 1.0, melt), _t)
	# Yazının altı koyulur; üst ve alt kenar kâğıt gibi yanıktır.
	for n in 16:
		ci.draw_rect(Rect2(-400, 500 + n * 14, 2080, 260), Color(0.027, 0.023, 0.047, 0.115))
	var cord := 510.0 if _choosing else 538.0
	Kit.draw(ci, "ip", Rect2(430, cord, 190, 12), Color(1, 1, 1, 0.75))
	Kit.draw(ci, "ip", Rect2(660, cord, 190, 12), Color(1, 1, 1, 0.75))
	Kit.draw(ci, "fiyonk", Rect2(612, cord - 14, 56, 38), Color.WHITE)
	if not _choosing and done():
		Kit.write(ci, Vector2(0, 704), tr("UI_GO_ON"), 1280, 22, Color(Kit.CREAM, 0.7 + 0.2 * sin(_t * 3.0)))

## Bir sayfanın resmi: ağır ağır yaklaşır; alevi titrer, üstünde ince toz uçar, basılı yazısı resimle birlikte yürür.
func _plate(ci: Control, picture: Texture2D, name: String, alpha: float, time: float) -> void:
	if picture == null:
		return
	var zoom := 1.0 + 0.045 * (1.0 - exp(-time * 0.09))
	var from := SIZE * 0.5 - SIZE * 0.5 * zoom - Vector2(0, 30.0 * (zoom - 1.0))
	ci.draw_set_transform(from, 0.0, Vector2.ONE * zoom)
	ci.draw_texture_rect(picture, Rect2(Vector2.ZERO, SIZE), false, Color(1, 1, 1, alpha))
	for lamp: Array in LAMPS.get(name, []):
		var beat := 0.55 + 0.14 * sin(time * 7.3) + 0.09 * sin(time * 17.0 + 1.0)
		var wide := float(lamp[2]) * (0.96 + 0.05 * beat)
		Kit.draw(ci, "isik", Rect2(float(lamp[0]) - wide * 0.5, float(lamp[1]) - wide * 0.5, wide, wide), Color(Color(lamp[3] as String), 0.30 * beat * alpha))
	for print_: Array in PRINTS.get(name, []):
		var word: String = tr(print_[0]) if print_[0] != "" else (_signed if _signed != "" else tr(_hero + "_NAME"))
		ci.draw_set_transform(from + Vector2(print_[1], print_[2]) * zoom, print_[5], Vector2.ONE * zoom)
		Kit.write(ci, Vector2(-float(print_[3]) * 0.5, 0), word, print_[3], print_[4], Color(Color(print_[6] as String), 0.9 * alpha), HORIZONTAL_ALIGNMENT_CENTER, print_[7], false)
	ci.draw_set_transform(Vector2.ZERO)
	for n in 14: # Toz: fener ışığında süzülür.
		var x := fposmod(n * 193.0 + time * (6.0 + n % 5 * 3.0), 1320.0) - 20.0
		var y := fposmod(n * 91.0 - time * (4.0 + n % 3 * 3.0), 540.0)
		var small := 5.0 + n % 4 * 2.0
		Kit.draw(ci, "isik", Rect2(x, y, small, small), Color(1.0, 0.86, 0.6, (0.35 + 0.25 * sin(time * 1.3 + n)) * alpha))
