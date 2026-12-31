# DURUM
Aşama: TAM SÜRÜM, Aşama 1 (Diablo 2 tarzı ARPG; 2026-12-27'de GDD çevrildi)
Sıradaki kart: yok, GDD tamam. Kullanıcı telefonda oynar; bulduğu hatalar ve istekleri sıradaki iştir.
Son yapılan: baştan sona denge ölçümü (0.24.1, sonuçlar gdd/19); ondan önce iki ek boss (0.24.0, K-25).
Önceki: arayüz kolaylığı (0.22.2, 0.23.3): eşya kilidi, geri alma, yerde ganimet uyarısı, klavye odağı, lisans ekranı, yazı boyu, renk körlüğü işaretleri.
Önceki: kayıt güvenliği ve hata raporu (0.23.0, K-24): kaydedilemedi uyarısı, bozuk kaydı saklama, kaydı dosyaya alma ve yükleme, tanınmayan eşyayı saklama, raporu kopyala.
Önceki: oyun yalnız İngilizce oldu, Türkçe adlar ve dil seçeneği kalktı (0.22.0, liste DECISIONS K-22).
Yarım kalan: yok
Açık hatalar: ender motor çökmesi (yol4'te ~200 koşuda 1), sebebi bilinmiyor; bak SYSTEM_INVENTORY.
Kararlar: Godot 4.7.2 + Blender. Hedef Windows (en zayıfında da akıcı), kontrol fare + klavye (kullanıcı, 2026-12-27). Kullanıcı telefondan web linkiyle dener; dokunmatik deneme için kalır.
Notlar:
- İş bölümü (kullanıcı, 2026-12-27): her kart alt ajanlara bölünür, her ajan kendi kopyasında çalışır.
- Birleştirme: kullanıcı 2026-12-28'de "Sormadan ekle" dedi; testleri geçen kart sorulmadan ana dala eklenir ve yayınlanır.
- Model resmi: `bash tools/vitrin.sh MAP_009 sira /tmp/a.png`.
- Oyunun bütününü açan sınamalar temiz kayıtla koşar: XDG_DATA_HOME=$(mktemp -d), --fixed-fps 60.
- Hızlı sınama: `bash tests/hizli.sh` (üç pay yan yana, temiz kayıt, 40 sn).
- Bütün sahneli yürüyüşler: tests/{yol3,yol4,son,boss2,boss3,boss4,durus}_oyun.gd (--fixed-fps 60, temiz kayıt).
- `s.packs` anahtarları: act4 -7 ve -9, son boss -11; yeni kural başka sayı alsın.
- Denge botla ölçüldü, insan denemedi. Gerçek telefonda ve zayıf bilgisayarda ölçüm yok.
- Web sesi: yollar `default_bus_layout.tres`te durur, kodda `add_bus` çağrılmaz (motor hatası sesi keser). Ölçüm: yayın adresi + `?ses=1`.
- `yol4_oyun.gd`nin ara sıra düşmesi 0.23.0'da çözüldü (sınamanın hatasıydı, bak SYSTEM_INVENTORY "Sınama notu").
- Ek bosslar: `s.packs` -13 ve -15 dolu; sınama `boss5_oyun.gd`, `boss6_oyun.gd` (`-- CHR_00x kabus|cehennem`), resim `ek5:`, `ek6:`. `boss4_oyun.gd` ana dalda da düşüyor ("okunan sayfa: 5"), sebebi araştırılmadı.
