# GELİŞTİRME YOL HARİTASI

**Bu belge öneridir. Aşağıdakilerin hiçbiri yapılmadı.** Son güncelleme: 2026-12-30, sürüm 0.21.2.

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

**Kullanıcı 2026-12-30'da "Şimdilik dokunma" dedi. İstemeden başlanmaz.**

| Hata | Öneri | Bağlı sistem |
|---|---|---|
| H1 rün sözü | Söz etkinken yuva açmayı engelle | Eşya, tezgâh |
| H2, H3 kaçınma ve vampir | Darbe sonucunu döndür, etkileri ona bağla | Savaş, tuzaklar |
| H4 dokunulmaz boss | Süreli hasarı ve can emmeyi dokunulmazlıkta durdur | Savaş, bosslar; denge değişebilir |
| H5 Saatçi sağ tık | Sağ tuşun bırakılmasını da izle | Kontrol, yetenek |
| H6 web açılışı | Sayfayı yenileme düğmesi göster | Açılış, paketler |

Her düzeltmede önce hatayı gösteren sınama yazılır.

## Aşama 2: kayıt güvenliği

- "Kaydedilemedi" uyarısı.
- Okunamayan ya da daha yeni sürümlü dosyayı silmeyip ayrı saklama.
- Kaydı dışarı alma ve geri yükleme. Webde tarayıcı verisi silinirse kayıt gider.
- Tanınmayan eşyayı silmek yerine kenarda tutma.

## Aşama 3: deneme kolaylığı

- Hata günlüğü ve "raporu kopyala" düğmesi. Denemeler telefondan yapıldığı için en çok işe yarayacak iş olabilir (tahmin).
- Gerçek telefonda ve zayıf bir bilgisayarda kare hızı ölçümü.
- Bir insanın baştan sona oynayıp zorluğu değerlendirmesi. Denge bugüne dek botla ölçüldü.

## Aşama 4: oynanış iyileştirmeleri

- Eşya kilidi ve satılanı geri alma.
- Bölgeden çıkarken yerde değerli eşya kaldı uyarısı.
- 25. seviyenin üstünde yeni ekler.
- Altınla tekrar yetenek sıfırlama.
- Kolla uzun yazı kaydırma, yazı boyu ayarı.

## Aşama 5: küçük mimari işler

Baştan yazmayı gerektiren bir şey görülmedi. Her iş tek başına ve sınamayla yapılır:

1. Kullanılmayan kodu kaldır (`S/combat/ailments.gd`, `quests.gd on_pick` ve `on_use`).
2. Yetenek tuşlarını görüntü betiğinden çıkar.
3. `s.packs`taki gizli sayıları ayrı bir yere taşı, `mind` anahtarlarına ad ver.
4. Ekranları açıp kapatan küçük bir yönetici.
5. Atılmayı kısa adımlarla denetle. Önce Saatçi'nin sütundan geçip geçmemesi gerektiğine karar verilmeli.
6. Harita kurmayı `main.gd`den ayır.
7. Uzaktaki uyuyan canavarları seyrek işle. Önce ölçüm yapılmalı.

## Kullanıcının kararını bekleyenler

- Başarımlar ve bulut kaydı istenir mi?
- BOS_005 ve BOS_006 yapılacak mı?
- Yeni bölüm ya da altıncı kahraman olacak mı? Arayüz bugün beş kahraman ve dört bölüme göre dizili.
- Eskimiş satırlar düzeltilsin mi? `BASLA.md`, `DURUM.md`deki "Açık hatalar: yok", `gdd/11_teknik.md` ([ARCHITECTURE.md](ARCHITECTURE.md) bölüm 14) ve öteki GDD dosyaları ([GAME_DESIGN.md](GAME_DESIGN.md) bölüm 17).
