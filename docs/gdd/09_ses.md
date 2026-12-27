# 09 Ses ve müzik
Veri: `data/audio/`. Kod sesi kimlikle çalar: `Audio.play("SFX_001")`. Dosya yoksa sessiz geçer, oyun çökmez.
| Kimlik | İçerik |
|---|---|
| MUS_001 | mezarlık sakin döngü: ağıtsı yaylı, tek ana melodi |
| MUS_002 | aynı melodinin davullu savaş katmanı |
| MUS_003 | boss: aynı melodi, hızlı ve koro |
| SFX_001..012 | vuruş, hasar, atılma, karo uyarı, karo düşüş, seviye, toplama, efsane düşüş, tuzak, düşman ölüm, boss kükreme, menü tık |

- Dosyalar: OGG, müzik döngüye uygun kesilmiş. Tarayıcı ilk dokunuştan önce ses çalmaz; ses o anda başlatılır.
- MUS_001/002 aynı tempo ve uzunlukta; savaşta yumuşak geçiş.
- Demo başında geçici sesler kodla üretilir; kaliteli dosyaları kullanıcı sonra `assets/audio/<kimlik>.ogg` olarak ekler.
- Yalnız ticari kullanım hakkı olan ses konur; kaynağı KAYNAKLAR.md'ye yazılır.
