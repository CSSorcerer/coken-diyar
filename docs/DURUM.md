# DURUM
Aşama: TAM SÜRÜM, Aşama 1 (Diablo 2 tarzı ARPG; 2026-12-27'de GDD çevrildi)
Sıradaki kart: T-F14 ikinci dalga (TAM.md): canavar davranışları, son boss, konak ve görevler, Saatçi, final müziği
Son yapılan: T-F14 ilk dalga: Mezarcı Nine açık; 4. bölümün yer, tuzak ve canavar modelleri hazır ama haritaları kapalı (0.18.0).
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
