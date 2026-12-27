# 11 Teknik
## Klasörler
game/scenes · game/scripts/{core,player,enemies,weapons,map,ui} · data/<tür>/<KİMLİK>.json · data/denge.json · assets/{models,audio,textures} · localization · tests · tools · docs

## Mimari
- Autoload: `Db` (hazır: `Db.get_data("ENM_001")`), sonra gerektikçe `Events` (sinyaller), `Save`, `Audio`, `Log`.
- Betik 250 satırı geçerse böl. Tipli GDScript kullan. Sistemler birbirini doğrudan değil `Events` ile haberdar eder.
- Yeni düşman/eşya/oda = yalnız veri + model; kod değişmemeli. Davranış türleri veri dosyasındaki alanla seçilir.
- Stat adları: hasar, hiz, can, bekleme, toplama, alan, sans, yansitma. Yenisi eklenirse `tools/validate_ids.py`deki STAT da güncellenir.

## Performans (hedef: orta bilgisayarda 1080p 60 FPS, Steam Deck'te 60 FPS, 60 uyanık canavar; telefonda deneme için 30)
- Canavar, mermi, hasar yazısı: tek yönetici + dizi + MultiMesh. Canavar başına _process veya CharacterBody yok.
- Yakınlık için uzaysal ızgara (hücre 2 m). Çarpışma = daire mesafesi.

## Kayıt (`user://save.json`)
- `save_version`, `game_version`, kahramanlar (sınıf, seviye, tecrübe, nitelik, yetenek, envanter, kuşanılan, altın, görevler, geçitler), sandık, ayarlar.
- Kasabaya girişte, seviye atlayınca ve çıkışta kaydedilir. Geçici dosyaya yaz → eskisini `save.bak` yap → adını değiştir. Bozuksa yedeği aç.
- Format değişince `migrations.gd` + `tests/kayitlar/vN.json` testi.
- Bilinmeyen kimlik: atla, logla. `deprecated`: `replaced_by`ye çevir.

## Test ve derleme (hazır ve denendi)
- `tests/run.gd`: `test_` ile başlayan her fonksiyon çalışır. Autoload adlarına değil, script'i `load()` ederek eriş.
- `.github/workflows/derle.yml`: her push'ta doğrulama + test + derleme. Asıl ürün Windows sürümü ("Artifacts"ta `CokenDiyar-Windows`); web sürümü kullanıcının denemesi içindir ve yalnız ana daldan GitHub Pages'e gider.
- Steam: GodotSteam eklentisi (başarım, bulut kayıt) ve yükleme, Steam hesabı açılınca. Gizli anahtar ya da Steam şifresi depoya yazılmaz.
- İlk `--import`ta metin.*.translation bulunamadı hatası normaldir, ikinci çalıştırmada kaybolur.
- Actions hatasında yalnız kırılan adımın son 30 satırına bak.
- APK (yalnız deneme): `tools/build_apk.sh`, telefondan indirme: https://cssorcerer.github.io/coken-diyar/CokenDiyar.apk. İmza `tools/android/debug.keystore` (herkese açık deneme anahtarı; Play mağazası için gizli anahtar gerekir). Anahtar değişirse güncelleme eskisinin üstüne kurulmaz.
