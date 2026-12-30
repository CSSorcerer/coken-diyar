// Ses deneyi: oyunun adresine ?ses=1 eklenince iner. Motoru resimsiz (--display-driver headless) ama GERÇEK ses sürücüsüyle açar,
// game/scripts/core/sound_check.gd sırayla olay, müzik ve çevre çalar; burada hoparlöre giden sinyal ölçülür ve yazıyla dökülür.
// Okuma: her satır "DUYULUR / SESSİZ | adım | rms | tepe | başlayan düğüm | ses durumu | veri yolları". Son satır SONUC.
'use strict';
window.sesDeneyi = (AYAR) => {
 const s = window.diyarSes;
 document.getElementById('acilis').style.display = 'none'; // Silinmez: indirme kodu çubuğuna yazmayı sürdürür.
 document.getElementById('canvas').remove();
 document.documentElement.style.overflow = document.body.style.overflow = 'auto';
 document.body.style.touchAction = 'auto';
 // Tuval 0x0 ve boyut kuralı 0: motorun web döngüsü "boy değişti mi" sorusuna hep hayır alır, resimsiz ekranda olmayan geri çağrıya gitmez.
 const tuval = Object.assign(document.createElement('canvas'), { id: 'canvas', width: 0, height: 0 });
 const dugme = Object.assign(document.createElement('button'), { id: 'baslat', textContent: 'Start sound check' });
 dugme.style.cssText = 'font-size:22px;padding:14px 24px;margin:12px';
 const kutu = Object.assign(document.createElement('pre'), { id: 'sonuc' });
 kutu.style.cssText = 'font:13px/1.5 monospace;white-space:pre-wrap;padding:12px;color:#e9dcc0;-webkit-user-select:text;user-select:text';
 document.body.append(dugme, kutu, tuval);
 const yaz = (m) => { kutu.textContent += m + '\n'; };
 const durum = () => s.ctx ? `${s.ctx.state} t=${s.ctx.currentTime.toFixed(2)}` : 'ses yok';
 const db = (v) => v > 0 ? (20 * Math.log10(v)).toFixed(1) + ' dB' : '-sonsuz';
 let kare = 0, adet = 0, top = 0, tepe = 0, ilk = 0, saat = 0, duyulan = 0, sessiz = [];
 const tampon = new Float32Array(2048);
 const ornek = () => {
  if (!s.olcer || s.ctx.state !== 'running') return;
  s.olcer.getFloatTimeDomainData(tampon);
  for (const v of tampon) { kare += v * v; tepe = Math.max(tepe, Math.abs(v)); }
  adet += tampon.length;
 };
 // Oyun çağırır (sound_check.gd).
 window.sesAdim = () => { kare = adet = tepe = 0; ilk = s.baslayan; clearInterval(saat); saat = setInterval(ornek, 40); };
 window.sesOlcum = (ad, beklenen, yollar) => {
  clearInterval(saat); ornek();
  const rms = adet ? Math.sqrt(kare / adet) : 0, var_ = rms > 1e-5;
  if (var_ === beklenen) duyulan++; else sessiz.push(ad);
  yaz(`${var_ ? 'DUYULUR' : 'SESSİZ '}${var_ === beklenen ? '' : ' (HATA)'} | ${ad} | rms ${rms.toExponential(2)} (${db(rms)}) | tepe ${tepe.toFixed(4)} | düğüm +${s.baslayan - ilk} | ${durum()} | ${yollar}`);
 };
 window.sesYaz = yaz;
 window.sesBitti = () => { yaz(`SONUC: ${duyulan} doğru, ${sessiz.length} hatalı${sessiz.length ? ': ' + sessiz.join(', ') : ''} | bekçinin kararı: ${s.karar()} | günlük: ${s.gunluk.join(' ; ') || 'boş'}`); };
 yaz(`tarayıcı: ${navigator.userAgent}`);
 yaz('Düğmeye bas. (Basmadan önce ses durumu "suspended" olmalı: kilit kodu bu basışla sınanır.)');
 let once = 'motor daha açılmadı';
 dugme.addEventListener('click', () => {
  dugme.remove(); yaz(`basıldı; basıştan önce: ${once}, basınca: ${durum()}`);
  setTimeout(() => yaz(`1 sn sonra: ${durum()}`), 1000);
  window.sesBasildi = true;
 });
 const motor = new Engine(Object.assign({}, AYAR, {
  canvas: tuval, canvasResizePolicy: 0, focusCanvas: false,
  args: ['--display-driver', 'headless', '--', '--ses-deney'],
  onPrint: (...a) => yaz('motor: ' + a.join(' ')),
  onPrintError: (...a) => { yaz('motor HATA: ' + a.join(' ')); console.error(...a); }
 }));
 window.diyarYaz = (yol, bayt) => motor.copyToFS(yol, bayt);
 window.addEventListener('error', (e) => yaz('SAYFA HATASI: ' + e.message));
 window.addEventListener('unhandledrejection', (e) => yaz('SAYFA HATASI: ' + ((e.reason && e.reason.message) || e.reason)));
 motor.startGame({}).then(() => { once = durum(); yaz(`motor açıldı, ses: ${once}`); }, (e) => yaz('MOTOR AÇILMADI: ' + (e && e.message ? e.message : e)));
};
