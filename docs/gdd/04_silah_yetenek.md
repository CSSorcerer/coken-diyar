# 04 Saldırı ve yetenek ağacı
Veri: `data/weapons/`, `data/skills/`.
- Saldırıyı oyuncu yapar (düğme). Hasarı ve hızı kuşanılan silah belirler.
- Her sınıfın **3 ağacı** vardır; ağaç başına 10 yetenek, 5 satır. Seviye kapıları 1/6/12/18/24/30. Kurye:

| Satır | Fener: menzil, korku, ışık | Teslimat: paket, damga, patlama | Yol: hareket, engel, buz |
|---|---|---|---|
| 1 | Işık Patlaması (SKL_019, sv 1) · Keskin Işık (SKL_020, sv 1, pasif) | Koli Fırlat (SKL_001, sv 1) · Ağır Koli (SKL_022, sv 1, pasif) | Fren İzi (SKL_002, sv 1) · Hızlı Ayak (SKL_024, sv 1, pasif) |
| 2 | Fener Işını (SKL_030, sv 6) · Uzun Menzil (SKL_021, sv 6, pasif) | Kapıda Ödeme (SKL_040, sv 6) · Çift Koli (SKL_023, sv 6, pasif) | Sapma (SKL_050, sv 6) · Sağlam Pabuç (SKL_025, sv 6, pasif) |
| 3 | Kör Eden Parıltı (SKL_031, sv 12) · Zincir Işık (SKL_032, sv 12) | Kırılacak Eşya (SKL_041, sv 12) · Posta Güvercini (SKL_042, sv 12) | Yol Kapalı (SKL_051, sv 12) · Ekspres Koşu (SKL_052, sv 12) |
| 4 | Nöbetçi Fener (SKL_033, sv 18) · Ağır Yanan Fitil (SKL_034, sv 18, pasif) | Göndericiye İade (SKL_043, sv 18) · Teslim Alındı (SKL_044, sv 18, pasif) | Paydos Saati (SKL_053, sv 18) · Uzun Yol (SKL_054, sv 18, pasif) |
| 5 | Bekçi Halesi (SKL_035, sv 24, pasif) · Son Işık (SKL_036, sv 30) | Jilet Sicim (SKL_045, sv 24, pasif) · Paket Fırtınası (SKL_046, sv 30) | Kara Buz (SKL_055, sv 24, pasif) · Kestirme (SKL_056, sv 30) |

- Yetenek puanı açar veya yükseltir (en çok 10). Ön koşul ve gerekli seviye veride.
- Aktif yetenek mana harcar, 4 yuvaya atanır (sağ tık ya da 1; 2, 3, 4).
- Yetenek ve nitelik puanları kasabada sıfırlanabilir (yetenek ekranı): her zorlukta ilki ücretsiz, sonrakiler altınla (seviye x `fiyat.sifirlama`).
- Eski roguelite seviye kartları (UPG_*) ve eski yetenek düğümleri (SKL_010..018) kullanımdan kalkar (`deprecated`); kodu kaldıran kart bunu işaretler.

## Yetenek motoru (bütün kahramanlar kullanır)
Kod: `skills/engine.gd` (kullanım), `engine_live.gd` (yaşayan parçalar), `status.gd` (etkiler), `skill_text.gd` (sayılar yazı olarak). Yeni yetenek yalnız veri dosyasıdır; yeni kod ancak yeni bir `davranis` türü gerekirse yazılır.

| `davranis` | Ne yapar | Başlıca alanlar |
|---|---|---|
| mermi | tek mermi ya da yelpaze | `adet yay hiz menzil delme gudum` |
| zincir | düşmandan düşmana atlar | `adet menzil sicrama_m azalma` |
| nova | çevreye ya da yelpaze darbesi, haykırış | `yaricap koni sifa fenerler` |
| yagmur | alana peş peşe düşer | `sure ara alan_m yaricap` |
| mayin, kapan, taret | yere kurulur | `sayac` / `tetik_m hak` / `ara menzil_ates`; hepsinde `sure en_cok_kurulu` |
| cagir | yardımcı çağırır | `adet sure ara hiz` |
| guclen, aura | kendini güçlendirir / öğrenilince hep açık hale | `statlar hizlanma kalkan geri` / `yaricap` |
| atil, isinlan, sicra | taşır | `mesafe hiz genislik` / `menzil` / `adet menzil ara` |
| kanal | sürekli ışın | `sure menzil genislik agir` |
| nefes | tutulan soğuk koni; birikince ikinci etki | `ara sure menzil koni agir biriktir birikince` |
| isaret | alana damga | `yaricap menzil` |

- Her sayı seviyeyle büyür: `x`, `x_seviye`, `x_tavan`. **Sinerji:** `"sinerji": {"SKL_019": 0.05}` o yeteneğin her puanı için hasarı %5 artırır.
- `hasar_turu`: fiziksel, isik, ates, buz, zehir. `etki`: durum etkileri; `hasarla: true` ise etki de eşyayla büyür.
- Pasif: `stat` + `artis`, ya da `davranis: aura`.
- Görüntü olayları `book.acted(ad, yer, veri)`; çizim `skills/view_*.gd`, hepsi tek çizim çağrısı (`yetenek.gdshader`) ve MDL_064 parçaları.

## Durum etkileri (`denge.json: etki`; canavar ve kahraman aynı kuralı kullanır)
| Etki | Sonuç |
|---|---|
| yanik, zehir, kanama | saniyede hasar, yığılır; kanayan gerçekten yürürse 1,5 kat kanar, durursa düz |
| yavas → donma | soğuk birikince dondurur; donan %25 fazla hasar alır, ölürse buz gibi kırılır |
| sersem | hiçbir şey yapamaz, %50 fazla hasar alır |
| korku | kaçar |
| zayif | ışıkla çarpılmış: her darbeden %15 fazla alır (eşyadan) |
| solgun | çevre etkisiyle yavaş; yavas ile toplanmaz, dondurmaz |
| isaret | fazla hasar alır; damgalıyken ölen altın ve mana öder |
| bagli | yürüyemez; kahraman atılarak kurtulur |

Denetim etkisi bitince kısa bağışıklık bırakır. Boss donmaz ve korkmaz, az sersemler; benzersizde süre yarıdır. Kahramanın direnci: eşya statı `direnc_<tür>`. Etkilerin tek yeri `skills/status.gd`: yetenek, eşya, canavar ve tuzak hepsi oradan geçer.
