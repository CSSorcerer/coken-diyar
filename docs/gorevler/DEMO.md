# DEMO kartları — Diablo 2 tarzı, sırayla
**Hepsi yapıldı. Sıradaki kartlar: `BILGISAYAR.md`, sonra `TAM.md`.**
Boy: K küçük, O orta. Kart büyükse böl. "Oku" sayıları docs/gdd/ numarasıdır.
Tamamlanan temel: T-D01..D08 (depo, hareket, çökme, can, sürü yöneticisi, mermi, tecrübe, vuruş hissi).

## T-R02 (O) Elle saldırı, can ve mana küreleri
Model: Opus
Oku: 01, 10
Yap: Saldırı düğmesi (basılı tut), en yakına nişan, mana ve dolumu, iki küre. Otomatik ateş kalkar.
Bitti: düğmeyle vuruluyor, küreler çalışıyor.

## T-R03 (O) Canavar öbekleri
Model: Opus
Oku: 03, 06
Yap: Dalga yerine tohumlu öbekler, uyanma/geri dönme, şampiyon. WAV_001 deprecated.
Bitti: haritada öbekler bekliyor, yaklaşınca saldırıyor.

## T-R04 (O) Seviye ve nitelikler
Model: Sonnet
Oku: 02, 14
Yap: Tecrübe doğrudan gelir (taş yok), 4 nitelik, karakter ekranı. 3 kart ekranı kalkar, UPG_* deprecated.
Bitti: puan dağıtınca güç değişiyor.

## T-R05 (O) Büyük harita ve kamera
Model: Opus
Oku: 06
Yap: 3x3 oda, döndürme/aynalama, tohum, bölge verisi; çökme yalnız çöken bölgede.
Bitti: gezilecek büyük bir mezarlık var.

## T-R06 (O) Ganimet ve altın
Model: Opus
Oku: 05
Yap: Eşya üretimi, nadirlik, yerde etiket, dokununca alma, altın.
Bitti: canavardan renkli eşya ve altın düşüyor.

## T-R07 (O) Envanter ve kuşanma
Model: Opus
Oku: 05, 10
Yap: 10x4 ızgara, 10 yuva, karşılaştırma, tanımlama.
Bitti: kuşanılan eşya gücü değiştiriyor.

## T-R08 (O) Yetenek ağacı
Model: Opus
Oku: 04
Yap: 3 ağaç, 2 yetenek düğmesi, mana bedeli; Işık Patlaması, Koli Fırlat, Fren İzi.
Bitti: puanla açılıp kullanılıyor.

## T-R09 (K) İksirler
Model: Sonnet
Oku: 05
Yap: 4 yuvalı kemer, can/mana iksiri, düşme.
Bitti: iksir içiliyor.

## T-R10 (O) Kayıt
Model: Sonnet
Oku: 11
Yap: Kahraman kaydı, yedek, taşıma iskeleti, bozuk dosya testi.
Bitti: kapat-aç sonrası kahraman duruyor.

## T-R11 (O) Kasaba ve kişiler
Model: Sonnet
Oku: 06, 05
Yap: Fenerli Köy, satıcı, şifacı, bilge, sandık, geçit, ölünce kasaba.
Bitti: alışveriş ve saklama çalışıyor.

## T-R12 (K) Görevler
Model: Sonnet
Oku: 03, 06
Yap: 3 görev, günlük, ödül.
Bitti: görev alınıp teslim ediliyor.

## T-R13 (K) KARAR NOKTASI
Model: Sonnet
Oku: 14
Yap: Kullanıcı yarım saat oynar; yalnız his ve sayı ayarla.
Bitti: kullanıcı 'devam' dedi.

## T-R14 (O) Blender altyapısı, karo, sütun, mezarlık dekoru
Model: Sonnet
Oku: 08
Yap: common.py ve ilk modeller.
Bitti: oyunda görünüyor.

## T-R15 (O) Kurye modeli ve animasyonları (Blender)
Model: Opus
Oku: 08, 02
Yap: Parçalı model, idle/run/attack/cast/hit/die.
Bitti: oyunda akıcı.

## T-R16 (O) Canavar, kasaba kişisi ve eşya modelleri (Blender)
Model: Sonnet
Oku: 08, 03
Yap: MDL_002.. ve yeni modeller.
Bitti: 256 px'te ayırt ediliyor.

## T-R17 (O) Gözcü, Toslayan, benzersiz canavar
Model: Sonnet
Oku: 03
Yap: Davranışlar ve özellikler.
Bitti: hepsi haritada.

## T-R18 (O) Zindan ve Mezar Bekçisi
Model: Opus
Oku: 03, 06
Yap: Yeraltı mezarı, arena, 3 evre.
Bitti: boss yenilebiliyor.

## T-R19 (O) Menüler, ışık, sis, ses
Model: Sonnet
Oku: 08, 09, 10
Yap: Ana menü, ayarlar, atmosfer, müzik.
Bitti: iki dilde tam.

## T-R20 (O) APK ve demo 0.9
Model: Sonnet
Oku: 13
Yap: Actions'ta Android APK, yayın listesi.
Bitti: APK telefona kurulup baştan sona oynandı.
