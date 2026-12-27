# 03 Düşmanlar ve bosslar
Veri: `data/enemies/`, `data/bosses/`. Koyu gövde, parlayan yeşil göz; tehlike bildirimi turuncu.
| Kimlik | Ad | Davranış |
|---|---|---|
| ENM_001 | Tümsek | sürü halinde üstüne yürür, tek vuruşluk |
| ENM_002 | Gözcü | mesafe korur, yavaş mermi atar |
| ENM_003 | Toslayan | hazırlanır (turuncu çizgi), düz hücum eder; boşluğa uçabilir |
| BOS_001 | Mezar Bekçisi | evre 1: kürek darbesi hattaki karoları kırar · evre 2: + Tümsek çağırır · evre 3: + dış karolar geri gelmez, arena daralır |

## Kurallar
- Doğum: görüş alanının hemen dışındaki sağlam karolarda. Üst sınır `denge.json: en_cok_dusman`; dolunca yeni doğum olmaz.
- Can ve hasar dakika başına `denge.json` oranında artar (boss hariç).
- Hareket: oyuncuya yönelme + ızgara hücresine göre itişme. Düşman başına fizik gövdesi veya NavigationAgent YOK.
- Yürüyen düşmanlar uyarı veren karodan kaçmaz (oyunun esprisi bu); Gözcü kaçar.
- Boşluğa düşen düşman tam tecrübe, yarı ganimet şansı verir. Boss düşmez.
- Tam sürüm: her temaya 3-4 düşman + 1 boss (BOS_002..006).
