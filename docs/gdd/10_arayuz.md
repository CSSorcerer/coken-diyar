# 10 Arayüz
Ekranlar: Ana menü · Kahraman seçimi/oluşturma · HUD · Envanter + kuşanma · Karakter (nitelik) · Yetenek ağacı · Satıcı · Sandık · Görev günlüğü · Harita/geçit · Duraklat · Ayarlar.
- HUD: altta iki cam küre (canı demir el, manayı kökler taşır), arada kurye kemeri (atılma, iki yetenek, dört iksir ilmeği), üstünde küçük Kurye'nin yürüdüğü tecrübe yolu; köşelerde simgeli düğmeler; üstte boss çubuğu ya da imlecin altındaki canavar.
- Bir ekran açıkken oyun durur.
- Tüm yazılar `localization/metin.csv`de (anahtar, tr, en). Kodda düz yazı yok.
- **Asıl dil İngilizce** (oyunun adı: Crumbling Realm). Aygıtın dili ne olursa olsun oyun İngilizce açılır; Türkçe yalnız ana menüdeki "Language" düğmesiyle seçilir (ayar anahtarı `language`). Yeni yazı önce İngilizce düşünülür; kısa, karanlık masal havasında. Kayıt klasörü eski adla kalır (`project.godot` custom_user_dir_name), değiştirme.
- Asıl düzen bilgisayar: 1280x720 taban, 1080p ve geniş ekrana uyar; küçük köşe düğmeleri tuş harfiyle. Geniş ekranda ekranlar 1280x720 sahnede ortalanır. Yazı en az 13 px.
- Dokunulunca telefon düzenine geçer: düğme en az 72 px, yazı en az 18 px.
- Ayarlar: ses, dil, sarsıntı, tam ekran, çözünürlük, görüntü kalitesi, klavye tuş atama. Tuş adları son kullanılan aygıta göre yazılır.

## Deri (T-F07): her ekran kuryenin bir eşyasıdır
| Ekran | Nesne | Neden |
|---|---|---|
| Ana menü | gece köyü, fener dibinde bekleyen Kurye | oyun burada başlar; dünya menüde de yaşar |
| Ayarlar | açılmış mektup, ses = ayak izi | ayar da bir haberdir |
| Çanta | deri çanta, Kurye'nin üstünde yuvalar, altta eşyanın kâğıt etiketi | taşıdığını giyer |
| Karakter | iki yapraklı lonca kimliği | damgasız kurye çalışamaz; nitelik puanı = mum mühür |
| Yetenek | köyden çıkan üç yol, 5 basamak (yer veride: `satir`, `sutun`); aktif = demir pul, pasif = posta pulu | öğrenilen durağa kırmızı ayak izi gider |
| Görev | iple bağlı teslim fişleri, damga = durum, çentik = sayım | iş, teslim edilince biter |
| Kahramanlar | lonca defteri: solda fişler, sağda açılan kayıt | her kahraman kayıtlı bir kuryedir |
| Tezgâh / Kapalı çıkın | Hüsnü'nün tahta tezgâhı, üç kâğıt / bağlı koliler, içindeki yalnız gölge | takılan taş çıkmaz, çıkının içini kimse bilmez |
| Satıcı / Sandık | satıcının defteri / demir kuşaklı sandığın içi | alışveriş yazılır, emanet saklanır |
| Geçit / Harita | rota haritası / mürekkepli katlı harita (Tab: küçük, büyük, kapalı) | gezilmeyen yer çizilmemiştir |
| Perde ekranı | gece, perdenin gravürü, fenere yürüyen kurye | yol uzundur, ışık hep bir adım öndedir |
| Mektuplar | posta gözü ve açılan mektup; okunmayanın yeri kesik çizgi | geç geldi, yine de geldi |
| Söz | konuşanın yanında tek kâğıt parçası | kimse uzun konuşmaz |
| Ölüm | geri dönen koli, geç basılan damga | teslimat yarım kaldı |
| Tecrübe | taş yol, sonunda fener | seviye = bir sonraki fener |
- Küre: vurulunca çalkalanır, azalınca kararıp kalp gibi atar, %30 altında camı çatlar (`kure.gdshader`).
- Nadirlik yalnız renkle değil köşe biçimiyle de ayrılır (perçin, düğüm, pençe).

### Yeni ekran nasıl yapılır (`game/scripts/ui/ui_kit.gd`)
```
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
_panel = Kit.screen(self)                     # karartma + ortalanmış 1280x720 sahne (kol gezinmesi _panel'e bakar)
var stage := Kit.stage(_panel)
Kit.layer(stage, func(ci: Control) -> void:   # bütün süs tek katmanda: önce nine, sonra draw, en son write
	Kit.nine(ci, "kagit", Rect2(100, 60, 800, 500))
	Kit.draw_fit(ci, "koli", Rect2(120, 80, 64, 64)))
Kit.label(stage, tr("UI_X"), Vector2(200, 90), 34, "MurekkepBaslik")
Kit.button(stage, tr("UI_Y"), Rect2(120, 480, 240, 76), act)     # tür: "" deri, "Satir" kâğıt, "Muhur" mühür, "Duz" görünmez
Kit.closer(stage, close); Kit.enter(_panel)   # kapatırken: Kit.leave(_panel); _panel = null
```
- Yazı türleri: "" (koyu zemin), "Baslik", "Soluk"; kâğıt üstünde "Murekkep", "MurekkepBaslik". Kutular: PanelContainer türleri "Kagit", "Tahta", "Ipucu", "Etiket". Kaydırma, sürgü, yazı kutusu temadan gelir.
- Eşya ızgarası ve yuva: `item_board.gd` (`grid`, `well`, `add`); eşya sayısı artsa da çizim çağrısı artmaz. Yuvalı eşyanın taşı da `add` ile üstüne konur.
- Çerçeveler `cerceve.webp`, geri kalanı `atlas.webp`tedir; adlar `data/arayuz.json`. HUD'a yeni düğüm değil, var olan katmana çizim ekle.

- Perde gravürü, rota yeri, zarf: `tools/arayuz/yol.py` -> `yol.webp` (ana atlastan ayrı), oyunda `ui/road_ink.gd`.

### Yeni simge (`tools/arayuz/`)
- Hiçbir şey yapmasan da olur: yeni `data/items` ve `data/skills` kaydı `python3 tools/arayuz/atlas.py` çalışınca yuvasına ya da ağacına göre kendiliğinden çizilir (malzemesi kimliğinden seçilir). Betik çalışmadıysa oyun yuvanın genel simgesini gösterir.
- Özel çizim: `simgeler.py` içinde `ITEMS` ya da `SKILLS`e bir satır. Örnek: `"ITM_030": lambda: staff(axe("altin"), "deri_koyu", "kizil"),`. Kalıplar: staff blade shield coat boots gloves cap belt finger_ring amulet gem rune parcel lantern; malzemeler `parca3b.py: TONES`.
- Yeni çerçeve ya da işaret: `cerceve.py: PARTS`. Oyunun adı: `yazi.py`. Kurye resimleri: `figur.py`. Yalnız çerçeve değiştiyse `atlas.py --simgesiz`.
- Betikler ara resimleri `build/arayuz/`ye yazar; ilk çalıştırma bütün simgeleri çeker (10 dakika kadar), sonra yalnız değişeni.
- Ekran resmi ve çizim çağrısı: `bash tools/vitrin_arayuz.sh hepsi /tmp/ekran [dokun] [tr]`.
