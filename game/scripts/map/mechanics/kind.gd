extends RefCounted
## Bölge mekaniği türünün tabanı. Her tür kendi dosyasındadır; yalnız gerekeni üstüne yazar. `land`: mechanics.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")

var land: Node3D
var cfg := {} ## data/mekanik.json + haritanın satırı.
var rng: RandomNumberGenerator

func setup(owner_land: Node3D, settings: Dictionary, dice: RandomNumberGenerator) -> void:
	land = owner_land
	cfg = settings
	rng = dice
	place()

## Yerleşim: karolar kurulmuş, süsler henüz dizilmemiştir. Tutulan karo `land.keep` ile ayrılır.
func place() -> void:
	pass

## Süsler dizildikten sonra bir kez (fenerler bellidir).
func settle() -> void:
	pass

func tick(_delta: float) -> void:
	pass

func clear() -> void:
	pass

## O yerin kuralı: {"yavas", "kaygan", "mermi", "ray", "karanlik", "spor"}...
func affects(_at: Vector3) -> Dictionary:
	return {}

## Ateş değdi (yetenek, tuzak, patlama).
func heat(_at: Vector3, _radius: float) -> void:
	pass

## Soğuk değdi (yetenek).
func chill(_at: Vector3, _radius: float) -> void:
	pass

## Darbe geldi (kahramanın mermisi, yetenek).
func blow(_at: Vector3, _radius: float) -> void:
	pass

## Kahramanın bu karedeki adımı; `rush`: atılıyor.
func stride(_at: Vector3, move: Vector2, _delta: float, _rush: bool) -> Vector2:
	return move

## Canavarın bu karedeki adımı.
func pace(_s: RefCounted, _i: int, move: Vector3, _delta: float) -> Vector3:
	return move

## Her karede görüntü (fx/land_fx.gd çağırır). `s`: olay sahnesi.
func draw(_s: Node3D, _delta: float) -> void:
	pass

func near_hero(at: Vector3, reach := 24.0) -> bool:
	return land.flat(at, land.player.position) < reach
