// Sayfanın telefon işlerini tarayıcısız dener: node tools/web/telefon.mjs — geri tuşu, arka plan, tam ekran, ad yazma.
import fs from 'node:fs';
import vm from 'node:vm';

const html = fs.readFileSync(new URL('kabuk.html', import.meta.url), 'utf8');
const kod = html.match(/<script id="telefon">([\s\S]*?)<\/script>/)[1];
let bozuk = 0;
const bak = (ad, ok) => { console.log(ok ? 'TAMAM' : 'HATA ', ad); if (!ok) bozuk++; };
const oge = () => { const d = {}; return { style: {}, value: '', dinle: d, addEventListener: (a, f) => { d[a] = f; }, blur() {}, focus() { this.odak = true; }, select() {}, querySelector(q) { return this[q] ||= oge(); } }; };
const o = {}, dinle = {}, yigin = [null, null];
let kilit = '';
const s = {
 document: { hidden: false, fullscreenElement: null, getElementById: (i) => o[i] ||= oge(), addEventListener: (a, f) => { dinle[a] = f; }, exitFullscreen: async () => { s.document.fullscreenElement = null; }, documentElement: { requestFullscreen: async () => { s.document.fullscreenElement = {}; } } },
 screen: { orientation: { lock: async (y) => { kilit = y; } } },
 history: { get state() { return yigin.at(-1); }, pushState: (d) => yigin.push(d), back: () => { yigin.pop(); if (yigin.length) dinle.popstate(); } },
 addEventListener: (a, f) => { dinle[a] = f; }
};
s.window = s;
vm.createContext(s);
vm.runInContext(kod, s);
const olaylar = [];
s.diyarOlay = (a) => olaylar.push(a);
s.diyarGeri(); s.diyarGeri();
bak('oyun açılınca geçmişe tek durak konur', yigin.length === 3);
s.history.back();
bak('geri tuşu oyuna gider, sayfa kalır', olaylar.join() === 'geri' && yigin.length === 3);
s.document.hidden = true; dinle.visibilitychange();
bak('arka plana geçiş oyuna haber verilir', olaylar.join() === 'geri,gizli');
s.diyarTam(true); await new Promise((r) => setTimeout(r, 5));
bak('tam ekran açılır, yan kilitlenir', s.document.fullscreenElement && kilit === 'landscape');
s.diyarTam(false);
bak('tam ekran kapanır', s.document.fullscreenElement === null);
let ad = '';
s.diyarYazi('Name', 'Osric', 14, (v) => { ad = v; });
bak('ad kutusu açılır', o.yazi.style.display === 'flex' && o.yaziKutu.value === 'Osric' && o.yaziKutu.maxLength === 14);
o.yaziKutu.value = 'Wilda';
s.history.back();
bak('geri tuşu ad kutusunu kapatır, adı yazar', o.yazi.style.display === 'none' && ad === 'Wilda' && olaylar.length === 2);
let soru = 0;
const kapat = () => { soru = 0; dinle.beforeunload({ preventDefault() { soru = 1; } }); return soru; };
bak('yerde bir şey yokken sekme sormadan kapanır', kapat() === 0);
s.diyarYerde = true;
bak('yerde değerli eşya varken tarayıcı sorar', kapat() === 1);
s.diyarYerde = false;
s.diyarCik();
bak('ana menüde geri sayfadan çıkar', yigin.length <= 1);
process.exit(bozuk ? 1 : 0);
