# 06 Dünya, bölgeler, prosedür, çökme
## Perde 1: Çöken Mezarlık (DEMO)
| Bölge | İçerik |
|---|---|
| Kasaba: Fenerli Köy | güvenli; satıcı, şifacı, bilge, sandık, geçit taşı |
| Mezarlık Yolu (MAP_009) | ilk bölge; ince uzun yol, ilk öbekler, zemin sağlam |
| Eski Mezarlık (MAP_001) | çöken bölge, şampiyonlar |
| Yeraltı Mezarı | zindan, benzersiz canavar |
| Bekçi Arenası | BOS_001, çöken zemin |

Perde 2-4: 17 (MAP_002..006, MAP_011..022; odalar ROM_015..060, konaklar, bölge mekanikleri).

- **Geçit taşı:** bulunan taşlar arasında ışınlanma; taş, bölgeye ilk girişte bulunur ve kayda yazılır. **Harita** (Tab / M): gezilen yerleri oyunun üstüne yarı saydam çizer. **Dönüş tomarı:** kasabaya kapı açar.
- Karo 2x2 m, oda 12x12. Bölge, tohumla dizilen odalardan kurulur (3x3 ile 5x5). Oda simgeleri: `.` zemin, `#` sütun, `T` tuzak, `_` boşluk. `#` zindanda bitişikse duvar, tekse sütun ya da lahit olur; mezarlıkta melek, ağaç ya da sütun. Kapılar kenar ortasında; odalar döndürülüp aynalanabilir.
- Yalnız tohumlu `RandomNumberGenerator`; harita ve ganimet ayrı RNG. Yeni oyuna girişte bölgeler yeniden kurulur.

## Çökme (yalnız "çöken" işaretli bölge ve boss)
SAĞLAM → UYARI → DÜŞÜYOR → YOK → İNİYOR. Süreler `denge.json: karo`.
- **Güvenlik kuralı:** SAĞLAM karolar her an tek parça. Uyarısız çökme yok.
- Aralık bölge verisinde. Düşen oyuncu canının `dusme_can_orani` kadarını kaybeder.
