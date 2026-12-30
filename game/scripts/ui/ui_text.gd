extends RefCounted
## Arayüzün yazısı: boy, sığdırma, çizim. ui_kit.gd bunun üstüne kurulur; dışarıdan `Kit.write` diye çağrılır.

const THEME: Theme = preload("res://assets/arayuz/tema.tres")
const CREAM := Color("eadfc4")
const INK := Color("2b1a12")

static var phone := false ## Dokunmatik düzen mi? (touch_controls.gd yazar) Telefonda ekran 720 birimi ~360 css pikseline sığdırır: 24 birim = 12 css px.
static var trace: Variant = null ## Sınama: dizi verilirse çizilen her yazı buraya da not edilir (tests/ekran_oyun.gd).

static func font(title := false) -> Font:
	return THEME.get_font("font", "Baslik") if title else THEME.default_font

## Telefonda okunan en küçük yazı (12 css px) ve parmakla basılan en alçak düğme (44 css px).
const READ := 24
const TAP := 88.0

static func px(n: int) -> int:
	return maxi(n, READ) if phone else n

static func tall(n: float) -> float:
	return maxf(n, TAP) if phone else n

## Yazı kutuya sığmıyorsa küçülür: farede 13'e, telefonda 20'ye kadar.
static func fit(text: String, width: float, size: int, title := false) -> int:
	var least := 20 if phone else 13
	while width > 0.0 and size > least and font(title).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		size -= 1
	return size

static func write(ci: CanvasItem, at: Vector2, text: String, width: float, size: int, tint := CREAM, align := HORIZONTAL_ALIGNMENT_CENTER, title := false, shadow := true) -> void:
	var f := font(title)
	size = fit(text, width, px(size), title)
	var whole := text
	while width > 0.0 and text.length() > 2 and f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		text = text.trim_suffix("…").left(-1).strip_edges(false) + "…"
	if shadow:
		ci.draw_string(f, at + Vector2(1, 2), text, align, width, size, Color(0.02, 0.01, 0.03, tint.a * 0.85))
	ci.draw_string(f, at, text, align, width, size, tint)
	if trace != null:
		trace.append({"ci": ci, "at": at, "yazi": text, "tam": whole, "en": width, "boy": size, "hiza": align, "baslik": title, "a": tint.a, "satir": 1})

## Çok satırlı yazı; `lines` satırdan uzunsa küçülür.
static func write_lines(ci: CanvasItem, at: Vector2, text: String, width: float, size: int, lines: int, tint := INK, shown := "") -> void:
	size = px(size)
	while lines > 0 and size > (20 if phone else 13) and rows(text, width, size) > lines:
		size -= 1
	ci.draw_multiline_string(font(), at, shown if shown != "" else text, HORIZONTAL_ALIGNMENT_LEFT, width, size, lines, tint)
	if trace != null:
		trace.append({"ci": ci, "at": at, "yazi": text, "en": width, "boy": size, "hiza": HORIZONTAL_ALIGNMENT_LEFT, "baslik": false, "a": tint.a, "satir": lines})

static func rows(text: String, width: float, size: int) -> int:
	return roundi(font().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y / font().get_height(size))
