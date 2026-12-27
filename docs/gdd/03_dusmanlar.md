# 03 Canavarlar ve bosslar
Veri: `data/enemies/`, `data/bosses/`. Koyu gövde, parlayan yeşil göz; tehlike turuncu.
| Kimlik | Ad | Davranış |
|---|---|---|
| ENM_001 | Tümsek | öbek halinde yaklaşır, yakından vurur |
| ENM_002 | Gözcü | mesafe korur, yavaş mermi atar |
| ENM_003 | Toslayan | hazırlanır (turuncu çizgi), düz hücum eder |
| BOS_001 | Mezar Bekçisi | kürek darbesi karo kırar · Tümsek çağırır · son evrede arena daralır |

Perde 2-4 canavarları (ENM_010..037) ve bossları (BOS_002..004): 17. Yeşil göz "yolda kalmış" demektir (16).

## Kurallar
- Sonsuz dalga YOK. Canavarlar bölgeye tohumla öbek öbek yerleştirilir (3-8 tane); öldürülen geri gelmez, yeni girişte harita ve öbekler yenilenir.
- Uyanma: oyuncu görüş yarıçapına girince veya öbekten biri vurulunca. Uzaklaşınca yerine döner.
- **Şampiyon:** daha güçlü, parlak çerçeveli. **Benzersiz:** adlı, 1-2 özel özellik (hızlı, zırhlı, ateşli). İkisi de iyi ganimet verir.
- Can, hasar ve tecrübe bölge seviyesine göre artar.
- Aynı anda uyanık canavar hedefi 40-60. Hareket: yönelme + itişme; canavar başına fizik gövdesi yok.
- Çöken bölgede canavar da boşluğa düşer (tam tecrübe verir). Boss düşmez.
