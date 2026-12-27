# 14 Denge
Sayılar: `data/`. Kodda sabit denge sayısı yok.
- Tecrübe: sonraki seviye = `denge.json` tabanı + çarpan x seviye^2. Demo sonu hedef seviye 10-12.
- Normal öbek: 3-6 vuruşta canavar ölür; şampiyon 3 kat can; boss 90-150 sn.
- Ganimet (T-F10): dakikada 1 kadar büyülü, 10 dakikada 1-4 nadir, saatte 2-3 benzersiz ve set, 2 taş, 1-2 rün; boss'tan en az 1 adlı eşya. İlk saatte ortalama 2-5 dakikada bir yükseltme.
- `dayanim` (bölge verisi): canavar canının ek çarpanı. Eşya güçlendikçe vuruş sayısı düşmesin diye 1,2 / 1,7 / 2,3 / arena 3,0.
- Tahmin: `python3 tools/denge_sim.py ganimet` (kahramanı oynatır; gerçek denemenin yerini tutmaz).
- İksir tek dövüşte 1-2 tane gerektirsin; altın her kasaba dönüşünde kemeri doldurmaya yetsin.
- Denge değişikliği: tek seferde tek değer, DEGISIKLIKLER.md'ye eski → yeni.
