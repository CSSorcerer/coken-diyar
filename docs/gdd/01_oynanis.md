# 01 Oynanış
## Döngü
Kasabada görev al → kapıdan çık → canavar öbeklerini kes → ganimet ve altın topla → seviye atla (nitelik + yetenek puanı) → kasabaya dön, sat/al/iyileş → daha derine in → boss → yeni bölge.

## Kontroller (asıl: fare + klavye)
| Eylem | Fare / klavye | Kumanda | Dokunmatik (deneme) |
|---|---|---|---|
| yürü | sol tık yere, basılı tut: imleci izler; WASD de olur | sol çubuk | yüzen çubuk |
| saldır | sol tık canavara (menzile girip vurur), J | X / RT | büyük düğme |
| yerinde saldır | Shift + sol tık | - | - |
| yetenek 1 / 2 | sağ tık ya da 1 / 2 (imlece doğru) | B / Y | iki düğme |
| al, konuş, geçit, merdiven | sol tık: yanına yürür ve yapar; F | A (yakında bir şey varsa) | üstüne dokun |
| atılma | Boşluk (imlece doğru) | A (yakında bir şey yoksa) | düğme |
| iksirler | Q / E | LB / RB | iki düğme |
| çanta / karakter / yetenek / görev | I / C / K / L | yön tuşları ▶ ◀ ▲ ▼ | köşe düğmeleri |
| dönüş kapısı | T | R3 | köşe düğmesi |
| harita | Tab / M | Back | köşe düğmesi |
| köyde görev al / ver | düğme | X | düğme |
| ekranlarda | fare | yön ya da çubuk gezer, A seç, B kapat, X kuşan / tanımla | dokun |
| menü, ekranı kapat / tam ekran | Esc / F11 | Start | düğme |

Fareyle yürürken yol, boşluk ve sütunların etrafından dolaşır (`map/path_finder.gd`). Son kullanılan aygıta göre düzen değişir. J, kumanda ve dokunmatik en yakın canavara nişan alır.

## Can ve mana
Can ve mana iki küre. Mana yavaş dolar, yeteneklerde harcanır. Can kendiliğinden dolmaz: iksir, şifacı, seviye atlama ya da bunu veren eşya.

## Hasar
`hasar = silah hasarı x (1 + nitelik + yetenek + eşya artışları)`; artışlar toplanır, sonra bir kez çarpılır.
Silah darbesinin sırası (`combat/blows.gd`, sayılar `denge.json: savas`): silah hasarı → özel güç çarpanı → kritik (yalnız eşyadan; taban x1,5, şans en çok %60) → öğe hasarı eklenir → can / mana çalma.
- **Öğe hasarı** düz sayıdır, nitelikle çarpılmaz; canavarın `diren` değeri azaltır ya da (eksiyse) artırır. **Ateş:** ek hasar + 3 sn yanık (%60'ı). **Buz:** 2,5 sn %35 yavaş (boss yarısı). **Işık:** 3 sn her darbeden %15 fazla alır. **Zehir:** anında vurmaz, 5 sn'de işler.
- Yetenekler öğe, kritik ve çalmadan yararlanmaz; onlara `yetenek_hasar` ve `yetenek_bekleme` işler.
Alınan hasar: kalkan tutar mı (şans, en çok %50; düşme tutulmaz) → öğe direnci (en çok %75; Gözcü mermisi ışık, ateş halkası ve alev çatlağı ateş) → savunma düşülür (en az %25'i geçer) → mana kalkanı. Diken (`yansitma`), değen canavara zırhtan önceki darbenin payını geri verir.

## Atılma ve düşme
Atılma boşluğun üstünden geçer. Çöken bölgede düşersen canının bir kısmı gider, güvenli karoya dönersin.

## Ölüm
Kasabada uyanırsın. Eşya ve tecrübe kalır. Bölge bıraktığın gibi durur: canavarlar, yıkıntı, yerdeki ganimet, açtığın harita. Taşıdığın altının bir kısmı düştüğün yerde seni bekler. Geçitle geri yürürsün; geçidi olmayan arenaya geçit ekranındaki "Where you fell" ile dönülür (`core/fall.gd`). Oyun kapanınca bölge yeniden kurulur.
