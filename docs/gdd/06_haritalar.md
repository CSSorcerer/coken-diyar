# 06 Haritalar, prosedür, çökme (oyunun kalbi)
| Kimlik | Tema | Palet | Çökme farkı | Aşama |
|---|---|---|---|---|
| MAP_001 | Çöken Mezarlık | lacivert, turuncu fener, yeşil göz | temel kural | DEMO |
| MAP_002 | Mantar Ormanı | mor, turkuaz | karo zıplatır, sonra düşer | TAM |
| MAP_003 | Buz Madeni | buz mavisi, beyaz | kayar, zincirleme çatlar | TAM |
| MAP_004 | Batık Şehir | koyu yeşil, altın | karolar suya batıp çıkar | TAM |
| MAP_005 | Saat Kulesi | pirinç, bordo | düzenli saat ritmiyle çöker | TAM |
| MAP_006 | Kül Ocağı | siyah, kor kırmızısı | düşen yerden alev çıkar | TAM |

## Üretim
- Karo 2x2 m, oda 12x12 karo, harita 3x3 oda (36x36 karo).
- Oda dosyası `izgara`: `.` zemin, `#` sütun, `T` tuzak, `_` boşluk. Kapılar her kenarın ortadaki iki karosu; bu yüzden her oda her yöne çevrilip aynalanabilir.
- Merkez oda her zaman `merkez_oda` (başlangıç ve boss arenası). Diğer 8 oda tohumla seçilir, döndürülür, aynalanır; aynı oda en çok 2 kez.
- Sıra: tohum → odalar → tuzak yerleşimi → flood-fill denetimi.
- Yalnız tohumlu `RandomNumberGenerator`. Harita için ayrı, dövüş/ganimet için ayrı RNG. Tohum ekranda yazar. Aynı tohum + aynı sürüm = aynı harita.

## Karo durum makinesi
SAĞLAM → UYARI (titrer, turuncu çatlak, SFX_004) → DÜŞÜYOR → YOK → İNİYOR → SAĞLAM. Süreler `denge.json: karo`.
- Dalganın `cokme_aralik` süresinde bir, oyuncuya 4-12 karo mesafede 4-10 bitişik karoluk grup seçilir; %30 olasılıkla oyuncunun altından başlar.
- **Güvenlik kuralı:** gruptaki karolar yok sayıldığında kalan SAĞLAM karolar tek parça olmalı (flood-fill); değilse o grubu küçült veya atla. Bu denetim UYARI başlamadan yapılır.
- Yetenek ve boss da karoları bu denetimden geçirerek çökertir (evre 3 dahil).
- Uyarısız çökme yok. YOK + DÜŞÜYOR + UYARI toplamı `en_cok_yok_orani`nı geçmez.
- Merkez odanın ortadaki 4x4 karosu ilk 10 dk çökmez.
- Oyuncu düşerse canının `dusme_can_orani` kadarı gider, son bastığı sağlam karoya en yakın sağlam karoya döner, 1.5 sn dokunulmaz.

## Uygulama notu
- Durumlar tek `PackedByteArray`de. Zemin sorgusu = konumdan karo indeksi; karo başına çarpışma gövdesi ve RigidBody YOK.
- Çizim: oda başına bir MultiMesh; titreme ve düşme karo dönüşümünü güncelleyerek yapılır (yalnız hareketli karolar).
