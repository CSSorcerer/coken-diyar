# 13 Güncelleme ve hata düzeltme
Sürüm `BÜYÜK.KÜÇÜK.YAMA` (demo 0.x, tam 1.0.0). `version.txt` tek kaynak.

## Hata düzeltme
1. GitHub Issue (`.github/ISSUE_TEMPLATE/hata.md`): sürüm, tohum, karakter kimliği, ne oldu, log.
2. Önce yeniden üret (mümkünse test yaz), sonra düzelt, testi çalıştır.
3. Ayrı dal (`fix/issue-12`); test geçince birleştir.

## Yayın listesi
doğrulama temiz → testler geçti → eski kayıt açılıyor → version.txt ve DEGISIKLIKLER.md güncel → `--lock` → git etiketi `v0.1.0` → yama notu (TR/EN, oyuncu diliyle).

Yayında bozulursa önceki etikete dön.

## Altın kurallar
- Bir güncelleme = bir konu. Yeni içerikle hata düzeltmesi aynı dalda olmaz.
- Eski kayıt örnekleri `tests/kayitlar/`da birikir, silinmez.
- Düzeltilen her hata için bir test kalır; aynı hata geri gelirse Actions yakalar.
