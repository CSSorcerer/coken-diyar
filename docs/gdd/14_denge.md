# 14 Denge
Sayılar: `data/`. Kodda sabit denge sayısı yok.
- Tecrübe: sonraki seviye = `denge.json` tabanı + çarpan x seviye^2. Demo sonu hedef seviye 10-12.
- Normal öbek: 3-6 vuruşta canavar ölür; şampiyon 3 kat can; boss 90-150 sn.
- Ganimet: ortalama 3 dakikada bir büyülü, demo boyunca 3-5 nadir, boss'tan en az 1 nadir.
- İksir tek dövüşte 1-2 tane gerektirsin; altın her kasaba dönüşünde kemeri doldurmaya yetsin.
- Denge değişikliği: tek seferde tek değer, DEGISIKLIKLER.md'ye eski → yeni.
- Sıradan canavar canı `dusman_can_carpan` ile topluca ayarlanır (boss hariç).
- **Dövüş benzetimi:** `godot --headless --script tools/denge_dovus.gd` gerçek sürü ve yetenek koduyla her ağacı 6 seviyede 6 öbeğe karşı dövüştürür (süre, can kaybı, asa vuruşu). Uzun deneme: `tools/dayanim.gd`. Kaba bir akıl oynar; sonuç karşılaştırma içindir, oynamanın yerini tutmaz.
