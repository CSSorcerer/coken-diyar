extends RefCounted
## Bölgenin dışı: oyun alanı boş siyahta yüzmesin diye kopmuş zemin, yıkıntı ve uzak adalar.
## Oyuncu buraya çıkamaz; ön kenara yalnız alçak parça konur ki görüşü kapatmasın.

const TALL := {"mezarlik": ["agac", "melek", "sutun", "sutun_kirik", "sutun_kirik"], "arena": ["melek", "melek", "sutun_kirik", "sutun", "agac"],
	"zindan": ["sutun", "sutun_kirik", "sutun"], "kasaba": ["agac", "agac", "sutun"], "dusen_sokak": ["agac", "agac", "posta_direk"],
	"orman": ["mantar_dev_0", "mantar_dev_1", "agac", "sutun", "sutun_kirik"], "maden": ["buz_sutun", "sutun", "kristal_1", "buz_sutun", "sutun_kirik"],
	"okuma_halkasi": ["mantar_dev_0", "mantar_dev_1", "mantar_dev_0", "sutun", "sutun_kirik"], "lamba_golu": ["buz_sutun", "kristal_1", "sutun", "buz_sutun", "sutun_kirik"],
	"sehir": ["sutun", "sutun_kirik", "gemi_direk", "duvar_0", "duvar_2"],
	"ocak": ["sutun", "boru_dikey", "sutun_kirik", "boru_dikey"], "kule": ["sutun", "disli_orta", "sutun_kirik", "disli_orta"], "kadran_ustu": ["disli_orta", "sutun_kirik", "ibre_buyuk", "sutun"], "tasnif": ["sutun", "boru_dikey", "disli_orta", "sutun_kirik"]}
const LOW := {"mezarlik": ["mezar_1", "mezar_2", "mezar_3", "mezar_4"], "arena": ["kemikler", "mezar_4", "sutun_kirik"], "zindan": ["lahit_kirik", "vazo_kirik", "moloz_2"],
	"kasaba": ["cit", "moloz_1", "odun", "moloz_2"], "dusen_sokak": ["cit", "moloz_1", "cit", "fici", "moloz_2"], "orman": ["mantar_0", "mantar_2", "egrelti", "kutuk", "moloz_2"], "maden": ["kristal_1", "sarkit", "moloz_1", "moloz_4"],
	"okuma_halkasi": ["mantar_0", "mantar_2", "kutuk", "egrelti"], "lamba_golu": ["kristal_1", "sarkit", "vagon_devrik", "moloz_1"], "sehir": ["midye_kume", "moloz_2", "moloz_3", "zincir_capa", "moloz_0"],
	"ocak": ["mektup_yigini_1", "moloz_0", "moloz_3", "boru_kose"], "kule": ["disli_kucuk", "sarkac_agirlik", "moloz_2", "moloz_4"], "kadran_ustu": ["disli_kucuk", "moloz_4", "sarkac_agirlik"], "tasnif": ["mektup_yigini_0", "disli_kucuk", "moloz_4", "moloz_0"]}
const VILLAGE := ["kasaba", "dusen_sokak"] ## Köyün takımıyla kurulan: kapı kemeri ve kırık sütunu yoktur.
const WALLED := ["zindan", "kovuk", "ocak", "kule", "tasnif"] ## Kapalı yer: arkasında duvar vardır.
const GATE := {"orman": "kok_kemer", "okuma_halkasi": "kok_kemer", "kovuk": "kapi", "sehir": "posta_sarayi_kapi"} ## Bölgeye giren eski kapı; öbürlerinde `kemer`.

static func place(f: RefCounted) -> void:
	var w: int = f.grid.width
	var h: int = f.grid.height
	if WALLED.has(f.mood):
		_back_wall(f)
	for y in range(-3, h + 3):
		for x in range(-3, w + 3):
			var ring := maxi(maxi(-x, x - w + 1), maxi(-y, y - h + 1))
			if ring > 0 and not f.solid.has(Vector2i(x, y)) and f.chance([0.5, 0.3, 0.16][ring - 1]):
				_chunk(f, Vector2i(x, y), ring, y >= h)
	if not f.style in VILLAGE:
		_gate(f)
	_islands(f)

## Kopmuş zemin parçası; dışarı gittikçe alçalır ve yatar.
static func _chunk(f: RefCounted, at: Vector2i, ring: int, front: bool) -> void:
	if WALLED.has(f.mood) and at.y == -1:
		return
	var y: float = -0.15 - ring * f.rng.randf_range(0.2, 0.7)
	var turn: float = 90.0 * f.rng.randi_range(0, 3)
	f.put("zemin_%d" % f.rng.randi_range(0, 15), at, 0, 0, turn, f.rng.randf_range(0.85, 1.0), y, f.rng.randf_range(-7, 7))
	if f.chance(0.38):
		var kinds: Array = (LOW if front or f.chance(0.5) else TALL)[f.style]
		var kind: String = f.pick(kinds)
		if kind.begins_with("mantar_dev") and at.y >= 0: # Dev şapka yalnız arkada: önde ve yanda oyuncunun üstünü örter.
			kind = "agac"
		f.put(kind, at, f.rng.randf_range(-0.3, 0.3), f.rng.randf_range(-0.3, 0.3), f.rng.randf_range(-30, 30), 0.0, y, f.rng.randf_range(-8, 8))

## Zindanın arka duvarı: kesintili, köşelere doğru yıkılmış.
static func _back_wall(f: RefCounted) -> void:
	for x in range(-1, int(f.grid.width) + 1):
		var at := Vector2i(x, -1)
		f.put("zemin_%d" % f.rng.randi_range(0, 15), at, 0, 0, 0.0, 1.0)
		if f.chance(0.85):
			f.put("duvar_%d" % posmod(x * 3 + f.rng.randi_range(0, 1), 4), at, 0, 0, 90.0 * f.rng.randi_range(0, 3), 1.0)
		else:
			f.put(f.rubble(), at)

## Arka kenarda yıkık kemer: bölgeye giren eski kapı. Büyük olduğu için bir ya da iki tane.
static func _gate(f: RefCounted) -> void:
	var w: int = f.grid.width
	var gates: Array = []
	for n in (2 if w > 20 else 1):
		var x: int = int(w * (n * 2 + 1) / (4.0 if w > 20 else 2.0)) + f.rng.randi_range(-1, 1)
		var back := -3 if WALLED.has(f.mood) else -2
		for side in range(-1, 3):
			f.put("zemin_%d" % f.rng.randi_range(0, 15), Vector2i(x + side - 1, back), 0, 0, 0.0, 1.0, -0.12)
		f.put(GATE.get(f.mood, GATE.get(f.style, "kemer")), Vector2i(x, back), -1.0, 0, f.rng.randf_range(-5, 5), 1.0, -0.12)
		gates.append(x)
	if f.style == "sehir":
		f.City.sea_wall(f, gates)

## Aşağıda ve uzakta kopuk adalar.
static func _islands(f: RefCounted) -> void:
	var half: Vector2 = Vector2(f.grid.width, f.grid.height) * f.size * 0.5
	var count: int = int(30 + (half.x + half.y) * 0.9)
	for n in count:
		# Kenar boyunca eşit dağılır, sonra dışa itilir.
		var t: float = (n + f.rng.randf()) / count * 4.0
		var edge: Vector2 = [Vector2(t * 2 - 1, -1), Vector2(1, (t - 1) * 2 - 1), Vector2((t - 2) * 2 - 1, 1), Vector2(-1, (t - 3) * 2 - 1)][int(t)]
		var away: float = f.rng.randf_range(7.0, 24.0)
		var spot: Vector2 = edge * half + edge.normalized() * away
		var y: float = -1.2 - away * 0.28 - f.rng.randf() * 2.0
		var turn: float = f.rng.randf_range(0, 360)
		f.out.append(["zemin_%d" % (n % 5 * 3), spot.x, spot.y, turn, f.rng.randf_range(1.0, 1.5), y, f.rng.randf_range(-6, 6)])
		if n % 4 == 0:
			f.out.append(["agac" if f.style in VILLAGE else "sutun_kirik", spot.x, spot.y, turn, 1.0, y, f.rng.randf_range(-6, 6)])
