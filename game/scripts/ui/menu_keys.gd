extends RefCounted
## Menülerde klavye: oklar ve Tab odağı gezdirir, Enter / Boşluk basar, X sağ tıktır, Page Up / Down, Home, End kaydırır. Çerçeve pad.gd'nindir.
## Yalnız ekran açıkken dinler; yazı kutusunun, tuş atamanın ve ekran açıp kapayan eylemlerin tuşuna dokunmaz.

const WAYS := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}
const PRESS := {KEY_ENTER: JOY_BUTTON_A, KEY_KP_ENTER: JOY_BUTTON_A, KEY_SPACE: JOY_BUTTON_A, KEY_X: JOY_BUTTON_X}
const PAGES := {KEY_PAGEUP: -0.85, KEY_PAGEDOWN: 0.85, KEY_HOME: -INF, KEY_END: INF} ## Kutunun boyu kadar.
const TOGGLES := ["inventory", "character", "skills"] ## Bunların ekranı kendi tuşuyla kapanır.

var on := false ## Çerçeveyi klavye mi gösteriyor?
var pad: Control

func _init(owner_pad: Control) -> void:
	pad = owner_pad

## Tuş menününse yapar ve doğru döner: gerisine (oyuna, ekrana) gitmez.
func take(event: InputEventKey) -> bool:
	if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
		return false
	var code := event.keycode if event.keycode != KEY_NONE else event.physical_keycode
	if not (WAYS.has(code) or PRESS.has(code) or PAGES.has(code) or code == KEY_TAB):
		return false
	if pad.controls().is_empty() or pad.asks_key() or TOGGLES.any(func(action: String) -> bool: return event.is_action(action)):
		return false
	var edit := pad.get_viewport().gui_get_focus_owner() as LineEdit
	if edit and edit.is_editing():
		if not (code in [KEY_TAB, KEY_UP, KEY_DOWN]): # Tek satırlık kutuda bunların işi yok: çıkış.
			return false
		if event.pressed:
			edit.release_focus()
			on = true
			pad.enter(edit)
	if PRESS.has(code):
		if not event.pressed:
			pad.arm(PRESS[code], false)
		elif not event.echo and _show(): # İlk basış yalnız çerçeveyi gösterir: görünmeyen düğmeye basılmaz.
			pad.arm(PRESS[code], true)
		return true
	if not event.pressed:
		return true
	if PAGES.has(code):
		pad.turn(PAGES[code])
	elif _show():
		if code == KEY_TAB:
			pad.step(-1 if event.shift_pressed else 1)
		else:
			pad.move(WAYS[code])
	return true

## Çerçeve zaten görünüyor muydu? Değilse gösterir.
func _show() -> bool:
	var was: bool = on and pad.valid()
	on = true
	if not was:
		pad.pick()
	return was or pad.apart()
