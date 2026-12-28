# 02 Sınıflar ve nitelikler
Her sınıf `data/characters/<kimlik>.json`. Sayılar orada.
| Kimlik | Ad | Oynanış | Aşama |
|---|---|---|---|
| CHR_001 | Kurye | çevik; fener asasıyla uzaktan vurur, koli ve iz yetenekleri | DEMO |
| CHR_002 | Tavuk Büyücüsü | büyü ve çağırma | TAM |
| CHR_003 | Buzdolabı Şövalyesi | yakın dövüş, dayanıklı | TAM |
| CHR_004 | Mezarcı Nine | kürek, zemini kırar | TAM |
| CHR_005 | Saatçi | zamanı yavaşlatır | TAM |

## Nitelikler (seviye başına 5 puan)
| Nitelik | Etki |
|---|---|
| Güç | savunma; ağır eşya kuşanma (`gerekli_guc`) |
| Çeviklik | hasar |
| Canlılık | azami can |
| Enerji | azami mana, mana dolumu |

Ayrıca her seviyede 1 yetenek puanı. Seviye sınırı 30 (Normal) (yetenek kapıları 30'a kadar uzanır; 1. bölüm 10-12'de biter).

**Kahraman ekranı** (`ui/hero_select.gd`): en çok 8 kahraman, ortak sandık. Yeni kahramana ad ve sınıf seçilir. Sınıfın verisi yoksa kartı kapalı durur ("not yet"); `id_registry.json`da durumu `active` olunca kendiliğinden açılır. Portre arayüz atlasındaki `portre` parçasıdır; kapalı sınıf karanlıkta gölgedir.
CHR_002..005 ayrıntısı, ağaçları ve ölçüleri: 18.


**Kurye görünüşü:** kırmızı pelerin, sırtında koli, elinde fener asası (docs/referans/konsept.jpg). Animasyonlar: idle, run, attack, cast, hit, die.
