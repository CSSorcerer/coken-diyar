extends RefCounted
## Okunurluk ayarları: yazı boyu ve renk körlüğü kipi. Değerleri settings.gd yazar; yazıyı ui_text.gd ve grow.gd, renkleri item_text.gd, tehlikeyi leke.gdshader okur.

const ZOOMS := [1.0, 1.15, 1.3] ## Normal, büyük, en büyük.
const MOST := 40
const PLATES := "dunya_yazisi"
## Kırmızı-yeşil görmeyen göz için de ayrılan renkler (tests/bolum_okunur.gd ölçer); renkten önce işaret ve sözcük söyler.
const COLORS := {"siradan": Color("ffffff"), "buyulu": Color("4e78ff"), "nadir": Color("fef83d"), "set": Color("4aa394"), "benzersiz": Color("e84c0d"), "tas": Color("e1a9dd"), "run": Color("f6b59f")}
const INKS := {"siradan": Color("0d0a05"), "buyulu": Color("0b18a9"), "nadir": Color("684900"), "set": Color("073324"), "benzersiz": Color("661100"), "tas": Color("54104d"), "run": Color("684342")}
const GOOD := Color("6cc4ff")
const BAD := Color("ff8a1f")
const GOOD_INK := Color("0f3576")
const BAD_INK := Color("7a2a00")

static var zoom := 1.0
static var marks := false ## Renk körlüğü kipi: her renk bir de işaretle söylenir.
static var _grounds: Array[WeakRef] = [] ## Yerdeki işaretlerin malzemeleri.

## Ayarın büyüttüğü boy. Zaten iri olan başlık büyümez: yerini gövde yazısına bırakır.
static func big(size: int) -> int:
	return maxi(size, mini(roundi(size * zoom), MOST))

static func apply(step: float, aid: bool) -> void:
	zoom = ZOOMS[clampi(int(step), 0, ZOOMS.size() - 1)]
	marks = aid
	for ref in _grounds:
		_paint(ref.get_ref())
	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		for label: Label3D in tree.get_nodes_in_group(PLATES):
			label.pixel_size = float(label.get_meta("boy")) * zoom

## Oyuncunun okuduğu dünya yazısı (yerdeki eşya, kişi adı): ayar değişince o da büyür.
static func plate(label: Label3D) -> void:
	label.set_meta("boy", label.pixel_size)
	label.pixel_size *= zoom
	label.add_to_group(PLATES)

## Yer işaretinin malzemesi: kip açılınca kontur ve tarama kazanır.
static func ground(mat: ShaderMaterial) -> ShaderMaterial:
	_grounds = _grounds.filter(func(r: WeakRef) -> bool: return r.get_ref() != null)
	_grounds.append(weakref(mat))
	_paint(mat)
	return mat

static func _paint(mat: ShaderMaterial) -> void:
	if mat:
		mat.set_shader_parameter("yardim", 1.0 if marks else 0.0)
