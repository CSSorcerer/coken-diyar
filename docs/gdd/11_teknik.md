# 11 Teknik
## Klasörler
game/scenes · game/scripts/{core,player,enemies,weapons,map,ui} · data/<tür>/<KİMLİK>.json · data/denge.json · assets/{models,audio,textures} · localization · tests · tools · docs

## Mimari
- Autoload: `Db` (hazır: `Db.get_data("ENM_001")`), sonra gerektikçe `Events` (sinyaller), `Save`, `Audio`, `Log`.
- Betik 250 satırı geçerse böl. Tipli GDScript kullan. Sistemler birbirini doğrudan değil `Events` ile haberdar eder.
- Yeni düşman/eşya/oda = yalnız veri + model; kod değişmemeli. Davranış türleri veri dosyasındaki alanla seçilir.
- Stat adları: hasar, hiz, can, bekleme, toplama, alan, sans, yansitma. Yenisi eklenirse `tools/validate_ids.py`deki STAT da güncellenir.

## Performans (hedef: orta PC 60 FPS, 150 düşman; web/telefon sürümü akıcı test için 30 FPS yeter)
- Düşman, mermi, taş, hasar yazısı: tek yönetici betik + dizi + MultiMesh. Düşman başına _process veya CharacterBody yok.
- Yakınlık sorgusu için uzaysal ızgara (hücre 2 m). Çarpışma = daire mesafesi.
- `?debug` web parametresi veya F3: FPS, düşman sayısı, tohum.

## Kayıt (tarayıcıda da `user://` çalışır)
- `user://save.json`: `save_version`, `game_version`, `ruh_parasi`, `acik_dugumler` (kimlik listesi), ayarlar. Tur ortası kaydedilmez.
- Yazma: geçici dosyaya yaz → eskisini `save.bak` yap → adını değiştir. Bozuksa yedeği aç.
- Format değişince `migrations.gd`ye v(N)→v(N+1) ekle ve `tests/kayitlar/vN.json` örneğiyle test yaz.
- Bilinmeyen kimlik: atla, logla. `deprecated`: `replaced_by`ye çevir.

## Test ve derleme (hazır ve denendi)
- `tests/run.gd`: `test_` ile başlayan her fonksiyon çalışır. Autoload adlarına değil, script'i `load()` ederek eriş.
- `.github/workflows/derle.yml`: her push'ta doğrulama + test + derleme. Windows exe "Artifacts"ta; web sürümü yalnız ana daldan GitHub Pages'e gider.
- İlk `--import`ta metin.*.translation bulunamadı hatası normaldir, ikinci çalıştırmada kaybolur.
- Actions hatasında yalnız kırılan adımın son 30 satırına bak.
