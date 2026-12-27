# 12 Benzersiz kimlik sistemi
Biçim `ÖNEK_NNN`. CHR karakter · ENM düşman · BOS boss · WPN silah · SKL yetenek · UPG seviye kartı · ITM eşya · AFX ek · TRP tuzak · MAP harita · ROM oda · WAV dalga · MDL model · SFX/MUS ses. Yeni önekler (ilk kullanan kart `tools/validate_ids.py` kalıbına ekler): NPC kasaba kişisi · QST görev · SET eşya seti · ZON bölge.

`data/id_registry.json` tek doğru listedir: `"CHR_001": {"ad": "Kurye", "status": "planned|active|deprecated"}`.
- planned: henüz veri dosyası yok. active: `data/` dosyası var. deprecated: kaldırıldı, `replaced_by` olabilir.

Tasarlanmış ama yapılmamış içerik `data_taslak/`dadır (kaydı planned). `python3 tools/taslak_denetle.py` denetler, `python3 tools/taslak_tasi.py <kimlik>` oyuna taşır.

## Yeni içerik ekleme
1. Registry'de o önekin en büyük numarasını bul, +1 al.
2. Registry'ye ekle → veri dosyası `data/<tür>/<kimlik>.json` (içinde aynı `id`) → metin.csv → model/ses.
3. `python3 tools/validate_ids.py`

## Yayınlanmış kimlikler
Her sürüm yayınında `python3 tools/validate_ids.py --lock` çalışır; kimlikler `data/id_lock.json`a yazılır. Kilitli kimlik kaybolursa doğrulama hata verir. Kilit dosyası elle düzenlenmez.

## Değişiklik türü → ne yapılır
| İstek | Doğru yol |
|---|---|
| Kurye'nin adı değişsin | yalnız metin.csv ve registry `ad`; kimlik aynı |
| Tümsek güçlensin | `data/enemies/ENM_001.json` |
| Yeni kılık/model | MDL dosyasını güncelle; bambaşka modelse yeni MDL kimliği |
| Düşman tamamen değişsin | yeni kimlik, eskisi `deprecated` + `replaced_by` |
| İçerik kaldırılsın | `deprecated`; veri dosyası kalır |

Doğrulayıcı şunları yakalar: çift/bozuk/kayıtsız kimlik, olmayan başvuru, kapısı kapalı veya kopuk oda, eksik çeviri, silinmiş kilitli kimlik.
