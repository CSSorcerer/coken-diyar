// Tarayıcı deposunun geç hatası (kabuk.html `diyarDepo`), gerçek tarayıcıda: NODE_PATH=$(npm root -g) node tools/web/depo.mjs [build/web]
// Motorsuz sayfada: dolu depo, kopan bağlantı, hiç bitmeyen yazma; sonra düzelme. Derlenmiş web verilirse gerçek motorun kaydı da denenir.
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');

const yer = process.argv[2];
const html = fs.readFileSync(new URL('kabuk.html', import.meta.url), 'utf8').replace(/<script src="\$GODOT_URL">[\s\S]*?<\/script>\s*<script>[\s\S]*?<\/script>/, '').replace('$GODOT_HEAD_INCLUDE', '');
const TUR = { '.html': 'text/html', '.js': 'text/javascript' };
const sunucu = http.createServer((q, r) => {
 const u = decodeURIComponent(q.url.split('?')[0]);
 if (u === '/bos') { r.setHeader('Content-Type', 'text/html'); r.end(html); return; }
 const ad = yer && path.join(yer, path.normalize(u).replace(/\/$/, '/index.html'));
 if (!ad || !fs.existsSync(ad)) { r.writeHead(404); r.end(); return; }
 r.writeHead(200, { 'Content-Type': TUR[path.extname(ad)] || 'application/octet-stream', 'Content-Length': fs.statSync(ad).size });
 fs.createReadStream(ad).pipe(r);
});
await new Promise((t) => sunucu.listen(0, '127.0.0.1', t));
const kok = `http://127.0.0.1:${sunucu.address().port}/`;
let bozuk = 0;
const bak = (ad, ok, ek = '') => { console.log(ok ? 'TAMAM' : 'HATA ', ad, ok ? '' : ek); if (!ok) bozuk++; };
const tarayici = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });

const s = await tarayici.newPage();
const hatalar = [];
s.on('pageerror', (e) => hatalar.push(e.message));
await s.goto(kok + 'bos');
const sonuc = await s.evaluate(async () => {
 const bekle = (ms) => new Promise((t) => setTimeout(t, ms));
 const db = await new Promise((t) => { const i = indexedDB.open('/sinama', 1); i.onupgradeneeded = () => i.result.createObjectStore('D'); i.onsuccess = () => t(i.result); });
 const yaz = (boz) => new Promise((t) => { let tr; try { tr = db.transaction('D', 'readwrite'); } catch (h) { t('atti'); return; } tr.oncomplete = () => t('oldu'); tr.onabort = () => t('olmadi'); tr.objectStore('D').put('x', 'a'); if (boz) tr.abort(); });
 const oku = () => new Promise((t) => { const tr = db.transaction('D', 'readonly'); tr.oncomplete = () => t(); tr.objectStore('D').get('a'); });
 const g = {};
 g.bas = diyarDepo();
 await yaz(); g.saglam = diyarDepo();
 await yaz(true); g.kesilen = diyarDepo();
 await oku(); g.okuma = diyarDepo(); // Okumak hatayı silmez.
 await yaz(); g.duzelen = diyarDepo();
 // Hiç bitmeyen yazma: saat ileri alınır.
 const asil = performance.now.bind(performance); const tr = db.transaction('D', 'readwrite'); tr.objectStore('D').put('y', 'b');
 performance.now = () => asil() + 31000; g.takili = diyarDepo(); performance.now = asil; await new Promise((t) => { tr.oncomplete = t; }); g.cozulen = diyarDepo();
 db.close(); g.kopuk = await yaz(); g.kopukHata = diyarDepo();
 await bekle(300); g.yeniden = await yaz(); g.yenidenHata = diyarDepo();
 return g;
});
bak('sağlam depoda hata yok', sonuc.bas === '' && sonuc.saglam === '', JSON.stringify(sonuc));
bak('yarıda kalan yazma duyulur, okumak silmez', sonuc.kesilen !== '' && sonuc.okuma !== '', JSON.stringify(sonuc));
bak('sonraki sağlam yazma hatayı siler', sonuc.duzelen === '', JSON.stringify(sonuc));
bak('bitmeyen yazma duyulur, bitince silinir', sonuc.takili === 'Timeout' && sonuc.cozulen === '', JSON.stringify(sonuc));
bak('kopan bağlantı duyulur', sonuc.kopuk === 'atti' && sonuc.kopukHata === 'InvalidStateError', JSON.stringify(sonuc));
bak('bağlantı yenilenir, yazma sürer', sonuc.yeniden === 'oldu' && sonuc.yenidenHata === '', JSON.stringify(sonuc));
bak('sayfa hatası yok', hatalar.length === 0, hatalar.join(' | '));
await s.close();

if (yer) { // Gerçek motor: depoya yazma kota hatasıyla kesilir, sonra düzelir.
 const pencere = await tarayici.newContext({ viewport: { width: 640, height: 360 } });
 const kur = await pencere.newPage(); // Motorsuz sayfa: depoya bir kahraman konur (pencere.mjs gibi).
 await kur.goto(kok + 'bos');
 await kur.evaluate((metin) => new Promise((tamam, olmadi) => {
  const i = indexedDB.open('/userfs', 21);
  i.onupgradeneeded = () => i.result.createObjectStore('FILE_DATA').createIndex('timestamp', 'timestamp', { unique: false });
  i.onerror = () => olmadi(i.error);
  i.onsuccess = () => {
   const t = i.result.transaction('FILE_DATA', 'readwrite'), d = t.objectStore('FILE_DATA');
   let yol = '/userfs';
   for (const ad of ['godot', 'app_userdata', 'Çöken Diyar']) { yol += '/' + ad; d.put({ timestamp: new Date(), mode: 16895 }, yol); }
   d.put({ timestamp: new Date(), mode: 33206, contents: new TextEncoder().encode(metin) }, yol + '/save.json');
   t.oncomplete = () => { i.result.close(); tamam(); };
  };
 }), fs.readFileSync(new URL('../../tests/kayitlar/v3.json', import.meta.url), 'utf8'));
 await kur.close();
 const o = await pencere.newPage();
 await o.addInitScript(() => {
  const koy = IDBObjectStore.prototype.put;
  IDBObjectStore.prototype.put = function (...a) { if (window.depoDolu) { const t = this.transaction; const r = koy.apply(this, a); queueMicrotask(() => { try { t.abort(); } catch (e) { /* bitmiş */ } }); return r; } return koy.apply(this, a); };
 });
 o.on('console', (m) => { if (/depo:|IDB/.test(m.text())) console.log('  konsol:', m.text().slice(0, 200)); });
 await o.goto(kok);
 await o.waitForFunction(() => window.diyarOlay && !document.getElementById('acilis'), null, { timeout: 150000, polling: 250 });
 await o.waitForTimeout(3000);
 const ilk = await o.evaluate(() => diyarDepo());
 bak('motor: açılışta hata yok', ilk === '', ilk);
 await o.evaluate(() => { window.depoDolu = true; });
 const yazdir = () => o.evaluate(() => window.diyarOlay('gizli'));
 let hata = '';
 for (let n = 0; n < 20 && !hata; n++) { await yazdir(); await o.waitForTimeout(1000); hata = await o.evaluate(() => diyarDepo()); }
 bak('motor: depoya inmeyen kayıt duyulur', hata !== '', hata);
 if (process.argv[3]) await o.screenshot({ path: `${process.argv[3]}/depo.png` });
 await o.evaluate(() => { window.depoDolu = false; });
 const duzeldi = await o.waitForFunction(() => diyarDepo() === '', null, { timeout: 90000, polling: 500 }).then(() => true, () => false);
 bak('motor: yer açılınca kendiliğinden yeniden yazar', duzeldi, await o.evaluate(() => diyarDepo()));
}
await tarayici.close(); sunucu.close(); sunucu.closeAllConnections();
process.exit(bozuk ? 1 : 0);
