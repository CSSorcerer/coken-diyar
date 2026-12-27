# ÇÖKEN DİYAR (çalışma adı) — her oturumda geçerli kurallar

3D, sabit eğik kameralı, Diablo 2 tarzı karanlık aksiyon RPG. Godot 4.7.2 (GDScript, Compatibility). Modeller Blender Python ile kodla üretilir (GLB).
**Hedef: Windows bilgisayar, en zayıfında bile akıcı. Mağaza işi planda yok; kullanıcı açmadan sözünü etme.** Öncelik: resim gibi görüntü (08), her olayda beş katman detay (15), sıkı performans bütçesi (11). Kontrol fare + klavye. Kullanıcının bilgisayarı yok: telefondan web sürümünde dener, bu yüzden dokunmatik kontroller deneme için korunur. APK yalnız kullanıcı isterse konuşulur.
**Her işin sonunda oynama linkini yaz:** https://cssorcerer.github.io/coken-diyar/ (önce yayınlandığını doğrula).
**Oyunun ana dili İngilizce; ekrana çıkan her yazı İngilizce olur. Eklenen her şey aşırı detaylı ve anlamlı olur (15).**
Kullanıcı Türkçe konuşur, yazılımcı değildir, telefondan çalışır. Kısa ve sade Türkçe yaz.

## Kullanıcının kalıcı talimatı
Sıradaki kartları sormadan, art arda yap ve ana dala birleştir (bir oturumda birden çok kart olabilir). Yalnız kullanıcının oynayıp karar vermesi gereken kartta (T-D09 gibi) veya büyük tasarım kararında dur.

## Oturum akışı ("Sıradaki görevi yap" = bu adımlar; bir oturum = bir kart)
1. `docs/DURUM.md` oku. Sıradaki kartı al: `docs/gorevler/TAM.md`.
2. Yalnız kartın "Oku" satırındaki dosyaları oku (sayılar = `docs/gdd/` numarası).
3. `bash tools/setup.sh` ile Godot'yu kur (saniyeler sürer).
4. Yap. Her çalışan adımda commit: `T-D04: kısa açıklama`.
5. Doğrula: `python3 tools/validate_ids.py` · `godot --headless --import 2>&1 | tail -5` · `godot --headless --script tests/run.gd | tail -15`. Hata varken "bitti" deme. Çalıştırmadığın şeyi çalıştırdım deme.
6. `docs/DURUM.md` güncelle (en çok 25 satır), `docs/DEGISIKLIKLER.md`ye bir satır, push, pull request aç; derleme yeşilse ana dala kendin birleştir (kullanıcı kalıcı onay verdi, sorma).
7. En çok 6 satır rapor: ne yapıldı, linkte ne denenecek, **oynama linki**, sıradaki kart.

## Kimlik kuralları (ASLA bozma) — ayrıntı `docs/gdd/12_kimlikler.md`
- Her içeriğin benzersiz kimliği var (CHR_001). Tek liste: `data/id_registry.json`.
- Kimlik değişmez, silinmez, yeniden kullanılmaz. Kaldırılan içerik `deprecated` olur.
- Kod ve kayıt içeriğe yalnız kimlikle başvurur. Can, hasar, süre gibi sayılar kodda değil `data/`dadır.

## Token tasarrufu
- Depoyu tarama; `grep` ile hedefli ara. `.glb .png .import .translation .godot/ build/` okuma. Çıktıları `| tail` ile kısalt.
- `tools/build.sh` oturumda çalıştırma; derleme Actions'ın işi.
- Kart dışında iyileştirme yapma; fikri DURUM.md "Notlar"a tek satır yaz.
- Aynı hatayı 3 denemede çözemezsen dur, bulguyu DURUM.md'ye yaz, kullanıcıya söyle.
- Kart sığmayacaksa: çalışan hali commit et, kalan adımları DURUM.md'ye yaz, dur.

## Karar gerektiğinde
- Godot API'sinden emin değilsen 4.7 belgesine bak. Motor sürümünü kendiliğinden yükseltme.
- GDD'de cevabı olmayan büyük tasarım kararında tek soru sor; küçükse sade olanı seç ve DURUM.md'ye yaz.
