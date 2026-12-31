# 09 Ses ve müzik
Bütün sesler kodla sentezlenir (`tools/ses/`); hazır kayıt yoktur. Her ses dünyadaki bir şeye aittir; bip yoktur.

## Nasıl çalar
- `Audio.event("karo_duser", yer)`: olay adıyla. Hangi ses, güç (dB), perde payı, en çok kaç tane, bekleme, duyulma uzaklığı, önem, müziği kısma ve gecikmeli katmanlar (`ton`: sesin temel perdesi; aynı dosya kalınlaşıp incelerek yeni canavar ya da yetenek sesi olur) `data/ses_olaylari.json`dadır. Yer verilirse uzaklık ve yön hesaplanır. `Audio.play("SFX_001")` eski, yersiz yoldur.
- `data/audio/<kimlik>.json`: `dosya`, `cesit` (öbür çeşitler `<kimlik>_2.ogg` ...), `db`. Aynı çeşit üst üste gelmez. Dosya yoksa sessiz geçer.
- Olayın `kapsar` listesi, aynı anda gelen eski `Audio.play` çağrısını susturur. `sound_events.gd` bu yüzden `feedback.gd`den önce kurulur.
- Bağlar: `fx/sound_events.gd` (sinyaller), `fx/sound_watch.gd` (sinyali olmayan anlar), `fx/creature_sounds.gd` (canavarlar), yıkımda `ruin.gd: heard(olay, yer)`.
- Yankı bölgeye göredir (`oda`, `sonum`, `islak`). Tarayıcıda etki çalışmaz; orada `yankilar` gecikmeli kopya çalar.

| Kimlik | İçerik |
|---|---|
| MUS_001 / 002 | mezarlık ağıdı / üstüne savaş davulu (72 vuruş) |
| MUS_005 | zindan: aynı ezgi yarım hızda; 002 bunun da üstüne çalınır |
| MUS_004 | köy: ezgi majöre döner |
| MUS_003, 008, 009 | boss ve 2., 3. evre katmanları (112 vuruş, eş uzunluk) |
| MUS_006 / 007 | zafer / yenilgi ezgisi |
| MUS_010..012 | çevre yatağı: gece, zindan, köy |
| SFX_001..021 | vuruş, kahraman, adım, kumaş, fener |
| SFX_022..058 | asa, maddeye göre vuruş, canavar ve Bekçi sesleri |
| SFX_059..078 | yıkım ve tuzak |
| SFX_079..105 | yetenek, ganimet, eşya, geçit, görev |
| SFX_106..120 | arayüz ve çevrenin tekil sesleri |
| MUS_030 / 031 | BOS_005 ve 3. evre katmanı: kamış orgu, dişli, damga (112 vuruş) |
| MUS_032 / 033 | BOS_006 ve 3. evre katmanı: tel, baca ıslığı, dörtnala kazık (112 vuruş) |
| SFX_320..339 | BOS_005 The Sorting Engine (`ayiklama_*`, tools/ses/sesler_ekboss.py) |
| SFX_340..359 | BOS_006 No Fixed Address (`ev_*`); 359 Runaway Chair (`sandalye_*`) |

## Çevrenin anlamı
Uzak çan kayıp köyündür; ulak borusu yolda başka kuryeler olduğunu söyler; damla zindanın altındaki sudur; fener gıcırtısı gerçek ve yanan bir fenerin yerinden gelir. Canavar yakındayken baykuş ve karga susar. Uyuyan öbek homurdanır: görülmeden duyulur.

## Yeni içerik
- Yeni canavar: `canavarlar` listesine ad, sonra `<ad>_vurulur`, `_olur`... olayları. Yazılmazsa genel `canavar_*` çalar.
- Yeni bölge: `bolgeler`e görünüm adıyla satır. Yazılmazsa `varsayilan` çalar.

## Üretim ve sınama
`python3 tools/ses/uret.py [SFX_013]`, `python3 tools/ses/muzik.py [MUS_004]`, `python3 tools/ses/denetle.py --resim /tmp/x` (kırpma, tık, tek ton, benzerlik, döngü, tayf resmi), `bash tools/ses/dene.sh /tmp/k.wav` (oyunu oynatıp sesini kaydeder). Toplam ses 5 MB'ı aşmaz (testte sınanır).
- `python3 tools/ses/denetle_hepsi.py`: dinlemeden ölçüm. Her dosya (kırpma, baştaki sessizlik, uç tıkı, dikiş, tek ton, benzer çeşit), her olayın oyundaki düzeyi (tam bant ve küçük telefon hoparlörü), kapsam (`kapsam.py`: kod <-> kural <-> dosya). Uyarı kalmamalı.
- `bash tools/ses/gunluk.sh /tmp/k.log tools/ses/gez.gd -- 30 MAP_009`: bot bölgeleri gezer, çalan her ses günlüğe yazılır; `gunluk.py` sıklığı, müziğin hâlini ve karışımın maskelemesini döker.
- **Telefon:** kullanıcı telefondan dinler, 450 Hz altı orada yoktur. Yalnız bas olan sese `@ses(..., telefon=6)` verilir (`sentez.lift`). Uyarı sesleri (hamle, titreme, sallanma) telefonda -25 dB'nin altına inmez.
- Kahraman ve perde paketinin sesi ortak olaya konmaz (testte sınanır).
- Üst üste çalan müzikler aynı tempo ve uzunluktadır. Tarayıcı ilk dokunuştan önce ses çalmaz.
- Yalnız ticari kullanım hakkı olan ses konur; kaynağı KAYNAKLAR.md'ye yazılır.
