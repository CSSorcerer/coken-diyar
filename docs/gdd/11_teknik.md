# 11 Teknik
## Klasörler
game/scenes · game/scripts/{core,player,enemies,weapons,map,ui} · data/<tür>/<KİMLİK>.json · data/denge.json · assets/{models,audio,textures} · localization · tests · tools · docs

## Mimari
- Autoload: `Db` (hazır: `Db.get_data("ENM_001")`), sonra gerektikçe `Events` (sinyaller), `Save`, `Audio`, `Log`.
- Betik 250 satırı geçerse böl. Tipli GDScript kullan. Sistemler birbirini doğrudan değil `Events` ile haberdar eder.
- Yeni düşman/eşya/oda = yalnız veri + model; kod değişmemeli. Davranış türleri veri dosyasındaki alanla seçilir.
- Stat adları `tools/validate_ids.py: STAT` listesindedir. Yenisi eklenirse o liste, `UI_STAT_*` yazısı ve düz sayıysa `item_text.gd: FLAT` da güncellenir.

## Performans (hedef: en zayıf bilgisayarda bile akıcı)
| Sınıf | Örnek aygıt | Hedef |
|---|---|---|
| En zayıf | 10+ yıllık dizüstü, işlemci içi ekran kartı (Intel HD 4000 dengi), 4 GB bellek | Düşük, 720p, 60 FPS (en az 45) |
| Orta | basit ekran kartı | Orta, 1080p, 60 FPS |
| Güçlü | oyun bilgisayarı | Yüksek, 1080p ve üstü, 60+ FPS |

Kare bütçesi (Düşük kalite, en kalabalık an): çizim çağrısı ≤ 150 · üçgen ≤ 150 bin · doku belleği ≤ 256 MB · oyun mantığı ≤ 6 ms · uçuşan parça ≤ 150. Yüksek kalitede parça ≤ 800.
- **Detay önceden hazırlanır, oyunda hesaplanmaz:** ışık dokuya pişirilir, dokular ortak atlaslarda toplanır, kırılma parçaları Blender'da önceden kesilir.
- Canavar, mermi, parça, hasar yazısı: tek yönetici + dizi + MultiMesh + havuz. Tek tek `_process` veya fizik gövdesi yok. Yerde kalan izlerin sayısı sınırlı, en eskisi solar.
- Kaliteler aynı oyunu gösterir; gölge, parlama, parça sayısı ve çözünürlük değişir. İlk açılışta kalite kendiliğinden seçilir; kare hızı düşerse çözünürlük kendiliğinden iner.
- Her görsel kartta bütçe otomatik ölçülür; aşan kart bitmiş sayılmaz. Gerçek zayıf bilgisayarda deneme yapılmadan "hızlı" denmez.
- Ölçüm: `bash tools/olcum.sh <MAP_xxx|kasaba> <kalite 0-2> [resim.png]`. Boyanmış modeller: `tools/blender/sanat.py`, tek atlas; `--hizli` taslak pişirir.
- Yakınlık için uzaysal ızgara (hücre 2 m). Çarpışma = daire mesafesi.

## Kayıt (`user://save.json`)
- Sürüm 2 (`core/roster.gd`): `save_version`, `game_version`, `secili`, `sonraki`, `sandik` (ortak), `kahramanlar` (no, ad, oynama süresi, sınıf, seviye, tecrübe, nitelik, yetenek, envanter, kuşanılan, altın, görevler, geçitler). Ayarlar ayrı dosyadadır. Sürüm 1 (tek kahraman) açılırken çevrilir, eski dosya `save_v1.json` olarak da durur.
- Kasabaya girişte, seviye atlayınca ve çıkışta kaydedilir. Geçici dosyaya yaz → eskisini `save.bak` yap → adını değiştir. Bozuksa yedeği aç.
- Format değişince `migrations.gd` + `tests/kayitlar/vN.json` testi.
- Bilinmeyen kimlik: atla, logla. `deprecated`: `replaced_by`ye çevir.

## Test ve derleme (hazır ve denendi)
- `tests/run.gd`: `test_` ile başlayan her fonksiyon çalışır. Autoload adlarına değil, script'i `load()` ederek eriş.
- `.github/workflows/derle.yml`: her push'ta doğrulama + test + derleme. Asıl ürün Windows sürümü ("Artifacts"ta `CokenDiyar-Windows`); web sürümü kullanıcının denemesi içindir ve yalnız ana daldan GitHub Pages'e gider.
- İlk `--import`ta metin.*.translation bulunamadı hatası normaldir, ikinci çalıştırmada kaybolur.
- Actions hatasında yalnız kırılan adımın son 30 satırına bak.
- APK (yalnız deneme): `tools/build_apk.sh`, telefondan indirme: https://cssorcerer.github.io/coken-diyar/CokenDiyar.apk. İmza `tools/android/debug.keystore` (herkese açık deneme anahtarı; Play mağazası için gizli anahtar gerekir). Anahtar değişirse güncelleme eskisinin üstüne kurulmaz.
