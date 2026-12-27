# 06 Dünya, bölgeler, prosedür, çökme
## Perde 1: Çöken Mezarlık (DEMO)
| Bölge | İçerik |
|---|---|
| Kasaba: Fenerli Köy | güvenli; satıcı, şifacı, bilge, sandık, geçit taşı |
| Mezarlık Yolu | ilk öbekler, zemin sağlam |
| Eski Mezarlık (MAP_001) | çöken bölge, şampiyonlar |
| Yeraltı Mezarı | zindan, benzersiz canavar |
| Bekçi Arenası | BOS_001, çöken zemin |

Perde 2-4 (TAM): MAP_002..006 temaları kullanılır.

- **Geçit taşı:** bulunan taşlar arasında ışınlanma. **Dönüş tomarı:** kasabaya kapı açar.
- Karo 2x2 m, oda 12x12. Bölge, tohumla dizilen odalardan kurulur (3x3 ile 5x5). Oda simgeleri: `.` zemin, `#` sütun, `T` tuzak, `_` boşluk. Kapılar kenar ortasında; odalar döndürülüp aynalanabilir.
- Yalnız tohumlu `RandomNumberGenerator`; harita ve ganimet ayrı RNG. Yeni oyuna girişte bölgeler yeniden kurulur.

## Çökme (yalnız "çöken" işaretli bölge ve boss)
SAĞLAM → UYARI → DÜŞÜYOR → YOK → İNİYOR. Süreler `denge.json: karo`.
- **Güvenlik kuralı:** SAĞLAM karolar her an tek parça. Uyarısız çökme yok.
- Aralık bölge verisinde. Düşen oyuncu canının `dusme_can_orani` kadarını kaybeder.
