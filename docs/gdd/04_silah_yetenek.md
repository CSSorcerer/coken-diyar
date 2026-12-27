# 04 Saldırı ve yetenek ağacı
Veri: `data/weapons/`, `data/skills/`.
- Saldırıyı oyuncu yapar (düğme). Hasarı ve hızı kuşanılan silah belirler.
- Her sınıfın **3 ağacı** vardır. Demo, Kurye:
| Ağaç | Aktif | Pasif |
|---|---|---|
| Fener | Işık Patlaması (çevre hasarı) | Keskin Işık, Uzun Menzil |
| Teslimat | Koli Fırlat (SKL_001, alan hasarı, zemini çatlatır) | Ağır Koli, Çift Koli |
| Yol | Fren İzi (SKL_002, yanan iz) | Hızlı Ayak, Sağlam Pabuç |

- Yetenek puanı açar veya yükseltir (en çok 10). Ön koşul ve gerekli seviye veride.
- Aktif yetenek mana harcar, 2 yuvaya atanır.
- Yetenek ve nitelik puanları kasabada, kahraman başına bir kez sıfırlanabilir (yetenek ekranı).
- Eski roguelite seviye kartları (UPG_*) ve eski yetenek düğümleri (SKL_010..018) kullanımdan kalkar (`deprecated`); kodu kaldıran kart bunu işaretler.
