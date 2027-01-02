# DURUM
Aşama: TAM SÜRÜM, Aşama 1 (Diablo 2 tarzı ARPG; 2026-12-27'de GDD çevrildi)
Sıradaki kart: yok, GDD tamam. Kullanıcı telefonda oynar; bulduğu hatalar ve istekleri sıradaki iştir.
Son yapılan: süreli hasar, son bossun süresi, görüntü turu, tarayıcı kaydının geç hatası (0.26.1, K-38).
Önceki: grafik ayarları sayfası (27 seçenek) ve kabartmalı ayak izleri (0.26.0, K-37).
Önceki: ilk girişteki donma perdenin arkasına alındı, kapanışta yerdeki eşya sorusu, onaylanan kararlar (0.25.14, K-31..K-36).
Önceki: ender çökme (0.25.13, K-30); bölge girişindeki takılma (0.25.12); kahraman ve zorluk değişiminde bellek geri dönüyor (T27, 0.25.11); T38, rafta, yardım satırında ve büyük haritada kesilen ve değen yazılar (0.25.10).
Önceki: iki pencere birbirinin kaydını ezmiyor (T5, 0.25.9, K-29); T15, yetenek kâğıdı (0.25.8, K-28).
Önceki: baştan sona test (0.25.2-0.25.7): bulgular T1-T38, SYSTEM_INVENTORY "Baştan sona test".
Önceki: arayüz kolaylığı (0.22.2, 0.23.3): eşya kilidi, geri alma, yerde ganimet uyarısı, klavye odağı, lisans ekranı, yazı boyu, renk körlüğü işaretleri.
Yarım kalan: yok
Açık hatalar: bilinen yok. Yeni grafik seçeneklerinin hızı gerçek ekran kartında ve telefonda ölçülmedi. Geçiş perdesinin süresi gerçek telefonda ölçülmedi; bak DEVELOPMENT_LOG 0.25.14.
Kararlar: Godot 4.7.2 + Blender. Hedef Windows (en zayıfında da akıcı), kontrol fare + klavye (kullanıcı, 2026-12-27). Kullanıcı telefondan web linkiyle dener; dokunmatik deneme için kalır.
Notlar:
- İş bölümü (kullanıcı, 2026-12-27): her kart alt ajanlara bölünür, her ajan kendi kopyasında çalışır.
- Birleştirme: kullanıcı 2026-12-28'de "Sormadan ekle" dedi; testleri geçen kart sorulmadan ana dala eklenir ve yayınlanır.
- Model resmi: `bash tools/vitrin.sh MAP_009 sira /tmp/a.png`.
- Oyunun bütününü açan sınamalar temiz kayıtla koşar: XDG_DATA_HOME=$(mktemp -d), --fixed-fps 60.
- Hızlı sınama: `bash tests/hizli.sh` (üç pay yan yana, temiz kayıt). Sahneli yürüyüşler: `bash tests/yuruyus.sh [ad…]`.
- `s.packs` anahtarları: act4 -7 ve -9, son boss -11; yeni kural başka sayı alsın.
- Kullanıcı gerçek aygıt, kol, denge, ses ve kalite turunu zamanı gelince kendisi isteyecek (K-36).
- Denge botla ölçüldü, insan denemedi. Gerçek telefonda ve zayıf bilgisayarda ölçüm yok.
- Web sesi: yollar `default_bus_layout.tres`te durur, kodda `add_bus` çağrılmaz (motor hatası sesi keser). Ölçüm: yayın adresi + `?ses=1`.
- `yol4_oyun.gd`nin ara sıra düşmesi 0.23.0'da çözüldü (sınamanın hatasıydı, bak SYSTEM_INVENTORY "Sınama notu").
- Ek bosslar: `s.packs` -13 ve -15 dolu; sınama `boss5_oyun.gd`, `boss6_oyun.gd` (`-- CHR_00x kabus|cehennem`), resim `ek5:`, `ek6:`.
