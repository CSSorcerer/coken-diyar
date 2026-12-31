# GELİŞTİRME YOL HARİTASI

**Bu belge öneridir. Aşama 1 dışında hiçbiri yapılmadı.** Son güncelleme: 2026-12-30, sürüm 0.21.3.

- Bir iş, kullanıcı onu isteyince başlar.
- Biten işler [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md)ye taşınır, buradan silinir.
- İlk büyük plan (`gorevler/TAM.md`) 0.20.0 ile tamamlandı.
- Hata numaraları (H1-H6) [SYSTEM_INVENTORY.md](SYSTEM_INVENTORY.md)dedir.

## Her işin bitiş koşulu

1. `bash tests/hizli.sh` ve `python3 tools/validate_ids.py` hatasız.
2. Dokunulan sistemin tam yürüyüşü hatasız.
3. Eski kayıtlar açılıyor.
4. Görüntü değiştiyse bütçe ölçüldü.
5. İlgili belge güncel.

## Aşama 0: koruma

Oynanışı değiştirmez, sonraki bütün işleri güvenli yapar.

| İş | Neden | Risk |
|---|---|---|
| Yayınlanmış kimlikleri kilitle | 991 kimliğin 120'si kilitli; silinen kimlik fark edilmez | Düşük |
| 2-3 tam yürüyüşü derlemeye ekle | Bugün `main.tscn`yi açan otomatik sınama yok | Düşük, derleme uzar |
| Python kitaplıklarının sürümünü yaz | Varlıklar yeniden üretilince değişebilir | Düşük |

## Aşama 1: doğrulanmış hatalar

H1-H6 0.21.3'te düzeltildi ([DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md)).

## Aşama 2: kayıt güvenliği (yapıldı, 0.23.0, K-24)

- "Kaydedilemedi" uyarısı.
- Okunamayan ya da daha yeni sürümlü dosyayı silmeyip ayrı saklama.
- Kaydı dışarı alma ve geri yükleme. Webde tarayıcı verisi silinirse kayıt gider.
- Tanınmayan eşyayı silmek yerine kenarda tutma.

## Aşama 3: deneme kolaylığı

- (Yapıldı, 0.23.0) Hata günlüğü ve "raporu kopyala" düğmesi. Denemeler telefondan yapıldığı için en çok işe yarayacak iş olabilir (tahmin).
- Gerçek telefonda ve zayıf bir bilgisayarda kare hızı ölçümü.
- Bir insanın baştan sona oynayıp zorluğu değerlendirmesi. Denge bugüne dek botla ölçüldü.

## Aşama 4: oynanış iyileştirmeleri

- Eşya kilidi ve satılanı geri alma. (Yapıldı, 0.22.2)
- Bölgeden çıkarken yerde değerli eşya kaldı uyarısı.
- 25. seviyenin üstünde yeni ekler: yapıldı (AFX_070-099).
- Altınla tekrar yetenek sıfırlama: yapıldı.
- Kolla uzun yazı kaydırma, yazı boyu ayarı.

## Aşama 5: küçük mimari işler

Baştan yazmayı gerektiren bir şey görülmedi. Her iş tek başına ve sınamayla yapılır:

1. Kullanılmayan kodu kaldır (`S/combat/ailments.gd`, `quests.gd on_pick` ve `on_use`).
2. Yetenek tuşlarını görüntü betiğinden çıkar.
3. `s.packs`taki gizli sayıları ayrı bir yere taşı, `mind` anahtarlarına ad ver.
4. Ekranları açıp kapatan küçük bir yönetici.
5. (Yapıldı, 0.22.1, K-23) Atılmayı kısa adımlarla denetle.
6. Harita kurmayı `main.gd`den ayır.
7. (Yapıldı, 0.23.1, ölçülerek) Uzaktaki uyuyan canavarları seyrek işle.

## Kullanıcının kararını bekleyenler

- Başarımlar ve bulut kaydı istenir mi?
- (Yapıldı, 0.24.0, K-25) BOS_005 ve BOS_006.
- Yeni bölüm ya da altıncı kahraman olacak mı? Arayüz bugün beş kahraman ve dört bölüme göre dizili.
- Eskimiş satırlar düzeltilsin mi? `BASLA.md`, `DURUM.md`deki "Açık hatalar: yok", `gdd/11_teknik.md` ([ARCHITECTURE.md](ARCHITECTURE.md) bölüm 14) ve öteki GDD dosyaları ([GAME_DESIGN.md](GAME_DESIGN.md) bölüm 17).
