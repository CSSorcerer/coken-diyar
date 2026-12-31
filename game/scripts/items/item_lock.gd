extends RefCounted
## Eşya kilidi: kilitli eşya satılmaz, yere atılmaz, tezgâhta harcanmaz; kuşanılır, taşınır, sandığa konur.
## Kayıtta eşyanın isteğe bağlı "kilit" anahtarıdır; açılınca silinir, eski kayıtlarda hiç yoktur.

const KEY := "kilit"

static func on(item: Dictionary) -> bool:
	return bool(item.get(KEY, false))

static func toggle(item: Dictionary) -> void:
	if on(item):
		item.erase(KEY)
	else:
		item[KEY] = true
