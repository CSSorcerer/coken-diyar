// Ses deneyi: oyunun adresine ?ses=1 eklenince iner. Motoru resimsiz (--display-driver headless) ama GERÇEK ses sürücüsüyle açar,
// game/scripts/core/sound_check.gd sırayla olay, müzik ve çevre çalar; burada hoparlöre giden sinyal ölçülür ve yazıyla dökülür.
// Okuma: her satır "AUDIBLE / SILENT | adım | rms | peak | başlayan düğüm | ses durumu | veri yolları"; beklenmeyen satırda (WRONG) yazar. Son satır RESULT.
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
 const durum = () => s.ctx ? `${s.ctx.state} t=${s.ctx.currentTime.toFixed(2)}` : 'no context';
 const db = (v) => v > 0 ? (20 * Math.log10(v)).toFixed(1) + ' dB' : '-inf';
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
  yaz(`${var_ ? 'AUDIBLE' : 'SILENT '}${var_ === beklenen ? '' : ' (WRONG)'} | ${ad} | rms ${rms.toExponential(2)} (${db(rms)}) | peak ${tepe.toFixed(4)} | nodes +${s.baslayan - ilk} | ${durum()} | ${yollar}`);
 };
 window.sesYaz = yaz;
 window.sesBitti = () => { yaz(`RESULT: ${duyulan} right, ${sessiz.length} wrong${sessiz.length ? ': ' + sessiz.join(', ') : ''} | watchdog: ${s.karar()} | log: ${s.gunluk.join(' ; ') || 'empty'}`); };
 yaz(`browser: ${navigator.userAgent}`);
 yaz('Press the button. (Before it the context should be "suspended": the press also tests the unlock code.)');
 let once = 'engine not up yet';
 dugme.addEventListener('click', () => {
  dugme.remove(); yaz(`pressed; before: ${once}, at press: ${durum()}`);
  setTimeout(() => yaz(`1 s later: ${durum()}`), 1000);
  window.sesBasildi = true;
 });
 // Kare saati: görünmeyen sekmede requestAnimationFrame hiç gelmez, setTimeout seyrekleşir; işçinin saati şaşmaz. Yalnız bu deneyde.
 const asil = window.requestAnimationFrame.bind(window), sira = new Map(); let no = 0, vuran = 0, dondu = 0, hata = 0;
 (function say() { asil(() => { vuran++; say(); }); })();
 window.requestAnimationFrame = (f) => { sira.set(++no, f); return no; };
 window.cancelAnimationFrame = (n) => sira.delete(n);
 const isci = new Worker(URL.createObjectURL(new Blob(['setInterval(() => postMessage(0), 16)'], { type: 'text/javascript' })));
 isci.onmessage = () => {
  const simdi = [...sira.values()]; sira.clear(); dondu += simdi.length;
  for (const f of simdi) { try { f(performance.now()); } catch (e) { if (!hata++) yaz('FRAME ERROR: ' + (e && e.stack || e)); } }
 };
 let nabiz = 0;
 const atis = setInterval(() => { yaz(`pulse ${++nabiz}: own frames ${dondu}, browser frames ${vuran}, engine frames ${window.sesKare || 0}, page ${document.visibilityState}`); if (nabiz >= 4) clearInterval(atis); }, 5000);
 const motor = new Engine(Object.assign({}, AYAR, {
  canvas: tuval, canvasResizePolicy: 0, focusCanvas: false,
  args: ['--display-driver', 'headless', '--', '--ses-deney'],
  onPrint: (...a) => yaz('engine: ' + a.join(' ')),
  onPrintError: (...a) => { yaz('engine ERROR: ' + a.join(' ')); console.error(...a); }
 }));
 window.diyarYaz = (yol, bayt) => motor.copyToFS(yol, bayt);
 window.addEventListener('error', (e) => yaz('PAGE ERROR: ' + e.message));
 window.addEventListener('unhandledrejection', (e) => yaz('PAGE ERROR: ' + ((e.reason && e.reason.message) || e.reason)));
 motor.startGame({}).then(() => { once = durum(); yaz(`engine up, context: ${once}`); }, (e) => yaz('ENGINE FAILED: ' + (e && e.message ? e.message : e)));
};
