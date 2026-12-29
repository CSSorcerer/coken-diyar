# DURUM
Aşama: TAM SÜRÜM, Aşama 1 (Diablo 2 tarzı ARPG; 2026-12-27'de GDD çevrildi)
Sıradaki kart: T-F15 D4 (oyun sonu: MAP_020, MAP_022, QST_026, mektup koleksiyonu) ve D5 (hikâye ekranları), sonra T-F16
Son yapılan: T-F14 bütünüyle, T-F15 D1-D3 (0.19.0).
Yarım kalan: yok
Açık hatalar: yok
Kararlar: Godot 4.7.2 + Blender. Hedef Windows (en zayıfında da akıcı), kontrol fare + klavye (kullanıcı, 2026-12-27). Kullanıcı telefondan web linkiyle dener; dokunmatik deneme için kalır.
Notlar:
- ROM_001'in kalıcı delikleri canavarları çok yutuyor (R05'te bak).
- İş bölümü (kullanıcı, 2026-12-27): her kart alt ajanlara bölünür, her ajan kendi kopyasında çalışır.
- Birleştirme: kullanıcı 2026-12-28'de "Sormadan ekle" dedi; testleri geçen kart sorulmadan ana dala eklenir ve yayınlanır.
- Model resmi: `bash tools/vitrin.sh MAP_009 sira /tmp/a.png`.
- Gerçek üçgen yükü: 2. ve 3. bölüm ≤200 bin; 1. bölümde MAP_007 341 bin, zayıf bilgisayarda denenmedi (T-F16).
- Oyunun bütününü açan sınamalar temiz kayıtla koşar: XDG_DATA_HOME=$(mktemp -d), --fixed-fps 60.
- Hızlı sınama: `bash tests/hizli.sh` (üç pay yan yana, temiz kayıt, 40 sn).
- Bütün sahneli yürüyüşler: tests/{yol3,yol4,son,boss2,boss3,boss4,durus}_oyun.gd (--fixed-fps 60, temiz kayıt).
- MAP_005 düşük kalitede 211 bin gerçek üçgen (hedef 200, T-F16).
- `s.packs` anahtarları: act4 -7 ve -9, son boss -11; yeni kural başka sayı alsın.
