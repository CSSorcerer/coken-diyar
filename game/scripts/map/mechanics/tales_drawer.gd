extends RefCounted
## Gizli bölgenin anahtarı (GDD 17, MAP_022): saat vurunca ipten bir çorap düşer. O çantadayken posta sarayındaki "Kayıp Eşya" dolabı açılır.
## Çorap bir kez bulunur (`journey.heard`), dolap ondan sonra her gelişte açıktır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const SOCK := "TALE_CORAP" ## Kayıttaki iz.
const FALL := 1.4 ## Düşüş (sn).
const APART := 3.6 ## Öteki hikâyelerin düğmesinden uzaklık (tales_parts.gd clear_of ile aynı).
const DRAWER := Vector3(0, 0.95, 0.35) ## Aralık çekmece.

var t: RefCounted ## tales.gd
var at := Vector3.INF ## Dolabın yeri.
var sock := {} ## Yerdeki çorap: {"at", "t"}.

func begin(host: RefCounted) -> void:
	t = host
	at = _place()
	if at == Vector3.INF:
		return
	t.land.prop("MDL_090:cekmece_dolap", at + Vector3(0, 0, -0.25), 0.0, 1.15)
	t.add("DOLAP", at + Vector3(0, 0, 0.9), func(_s: Dictionary) -> void: _read(), func() -> bool: return not has_sock())
	t.add("DOLAP_AC", at + Vector3(0, 0, 0.9), func(_s: Dictionary) -> void: t.land.main.road.office.open_drawer(), has_sock)

func has_sock() -> bool:
	return t.land.main.hero.journey.heard.has(SOCK)

## Saray haritanın ortasındadır: ortaya en yakın, önü açık, boş karo.
func _place() -> Vector3:
	var land: Node3D = t.land
	for wide: float in [1.0, 0.5]: # Kalabalık tohumda daha dar yere razı olunur.
		var pool: Array = range(land.room.grid.state.size()).filter(func(tile: int) -> bool: return land.free_tile(tile) and land.room.solids.hit(land.room.tile_center(tile), wide).is_empty() and t._open_front(tile) \
			and t.spots.all(func(s: Dictionary) -> bool: return land.flat(s["at"], land.room.tile_center(tile)) > APART))
		var best: Vector3 = t.seated(pool, func(spot: Vector3) -> float: return spot.length(), [[Vector3(0, 0, -0.25), 0.5]])
		if best != Vector3.INF:
			land.keep(land.room.tile_at(best))
			return best
	return Vector3.INF # 0.5: daha genişi karonun arka köşelerini tıkar, hiçbir karo uymaz (0.23.4-0.25.4'te çekmece hiç konmuyordu).

func _read() -> void:
	t.land.say("kagit_doner", at)
	t.tell("TALE_DOLAP")

## Rüzgâr geçti: en zayıf mandaldaki çorap düşer.
func shed(line: Vector3) -> void:
	if has_sock() or not sock.is_empty() or at == Vector3.INF:
		return
	sock = {"at": line + Vector3(0.55, 0, 0.75), "t": t.clock}
	t.add("CORAP", sock["at"], _take, func() -> bool: return not has_sock() and t.clock - float(sock["t"]) > FALL)

func _take(_spot: Dictionary) -> void:
	t.tell(SOCK)
	t.land.main.hero.journey.mark(t.land.main.hero.journey.heard, SOCK)
	t.land.main.save_game()
	Audio.event("al_esya", sock["at"])

func draw(s: Node3D) -> void:
	if not sock.is_empty() and not has_sock() and s.seen(sock["at"], 16.0):
		var k := clampf((t.clock - float(sock["t"])) / FALL, 0.0, 1.0)
		var high := lerpf(1.9, 0.22, k * k)
		var sway := sin(k * 9.0) * 0.3 * (1.0 - k)
		s.sprites.now(Sprites.SOCK, Sprites.FACE, sock["at"] + Vector3(sway, high, 0), 0.62, 0.0, Color(1.0, 0.93, 0.8), 0.45, sway * 1.4)
		if k >= 1.0:
			s.sprites.now(Sprites.GLOW, Sprites.FLAT, sock["at"] + Vector3(0, 0.04, 0), 1.5 + 0.2 * sin(t.clock * 2.4), 0.0, Color(1.0, 0.8, 0.45, 0.5), 1.0, 0.0)
	if at != Vector3.INF and has_sock() and s.seen(at, 16.0): # Çekmece eşini duydu: içeriden ışık sızar.
		var warm := 0.5 + 0.12 * sin(t.clock * 2.0)
		s.sprites.now(Sprites.GLOW, Sprites.FACE, at + DRAWER, 1.5, 0.0, Color(1.0, 0.78, 0.42, warm), 1.0, 0.0)
