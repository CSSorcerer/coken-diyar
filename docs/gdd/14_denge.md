# 14 Denge
Sayılar: `data/`. Kodda sabit denge sayısı yok.
- Tecrübe: sonraki seviye = `denge.json` tabanı + çarpan x seviye^2. 1. bölüm sonu hedef seviye 9-12. Normal zorlukta sınır 30; son yetenek kapıları da 30'dadır.
- Normal öbek: 3-6 vuruşta canavar ölür; şampiyon 3 kat can; boss 90-180 sn (iyi kuşanan bir oyuncu daha hızlı keser).
- Ganimet (T-F10): dakikada 1 kadar büyülü, 10 dakikada 1-4 nadir, saatte 2-3 benzersiz ve set, 2 taş, 1-2 rün; boss'tan en az 1 adlı eşya. İlk saatte ortalama 2-5 dakikada bir yükseltme.
- **Canavar canı tek yoldan gelir** (`swarm.full_hp`): tür canı x rütbe x bölge gücü `guc` x bölge dayanımı `dayanim`. `guc` tecrübe ve hasarı da büyütür, `dayanim` yalnız canı: oyuncunun o bölgedeki eşya ve yeteneği güçlendikçe vuruş sayısı aynı kalsın diye. 3,4 / 4,2 / 5,0 / arena 5,5. Yeni haritaya `dayanim` yazılmazsa canavarlar tek vuruşta ölür.
- Ölçülen (benzetim, 2., 4., 7., 10., 13. seviye): asa vuruşu Tümsek 2-3, Güve 3-4, Gözcü 3-5, Geri Dönen 3-5, Toslayan ve Yasçı 5-9; yetenekle öbek 2-7 sn; boss üç ağaçla 102-118 sn.
- Tahmin: `python3 tools/denge_sim.py ganimet` (kahramanı oynatır; gerçek denemenin yerini tutmaz).
- İksir tek dövüşte 1-2 tane gerektirsin; altın her kasaba dönüşünde kemeri doldurmaya yetsin.
- Dört perde ve üç zorluğun hesabı: `python3 tools/denge_tam.py` (17, 19).
- Denge değişikliği: tek seferde tek değer, DEGISIKLIKLER.md'ye eski → yeni.
- **Dövüş benzetimi:** `godot --headless --script tools/denge_dovus.gd` gerçek sürü ve yetenek koduyla silah darbesi ve ortalama eşyayla her ağacı 5 basamakta 6 öbeğe, bir şampiyona ve boss'a karşı dövüştürür (süre, can kaybı, asa vuruşu). Baştan sona gerçek oyun: `tools/denge_sefer.gd` (T-F16); karmaşa ve kayıt denemesi: `tools/karmasa.gd`; fareyle yürüyüş: `tools/yuru_dene.gd`. Uzun deneme: `tools/dayanim.gd`. Kaba bir akıl oynar; sonuç karşılaştırma içindir, oynamanın yerini tutmaz.
