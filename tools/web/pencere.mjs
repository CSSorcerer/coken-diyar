// İki sekme (T5), gerçek tarayıcı ve gerçek oyunla: NODE_PATH=$(npm root -g) node tools/web/pencere.mjs build/web devir|donmus [resim klasörü]
// Yeni sekme eskisinin kaydını görür mü, eski sekme durur ve depoya bir daha yazamaz mı, kapanan ve uyuyan sekme kilitli bırakır mı?
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');

const [yer, pay, resim] = process.argv.slice(2);
const TUR = { '.html': 'text/html', '.js': 'text/javascript', '.png': 'image/png' };
const sunucu = http.createServer((q, r) => {
 const ad = path.join(yer, path.normalize(decodeURIComponent(q.url.split('?')[0])).replace(/\/$/, '/index.html'));
 if (!fs.existsSync(ad)) { r.writeHead(404); r.end(); return; }
 r.writeHead(200, { 'Content-Type': TUR[path.extname(ad)] || 'application/octet-stream', 'Content-Length': fs.statSync(ad).size });
 fs.createReadStream(ad).pipe(r);
});
await new Promise((t) => sunucu.listen(0, '127.0.0.1', t));
const adres = `http://127.0.0.1:${sunucu.address().port}/`;
let bozuk = 0;
const bak = (ad, ok, ek = '') => { console.log(ok ? 'TAMAM' : 'HATA ', ad, ok ? '' : ek); if (!ok) bozuk++; };
const tarayici = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const pencere = await tarayici.newContext({ viewport: { width: 640, height: 360 } });
const ac = async () => { const s = await pencere.newPage(); s.hata = []; s.on('pageerror', (e) => { if (!/belongs to another window/.test(e.message)) s.hata.push(e.message); }); await s.goto(adres); return s; };
const hazir = (s) => s.waitForFunction(() => window.diyarOlay && !document.getElementById('acilis'), null, { timeout: 120000, polling: 250 });
const durdu = (s, sure = 20000) => s.waitForFunction(() => document.getElementById('tek').style.display === 'flex', null, { timeout: sure, polling: 100 }).then(() => true, () => false);
// Depodaki kayıt dosyası: [yol, metin].
const depo = (s, yeni) => s.evaluate((yeni) => new Promise((tamam, olmadi) => {
 const i = indexedDB.open('/userfs');
 i.onerror = () => olmadi(i.error);
 i.onsuccess = () => {
  const d = i.result.transaction('FILE_DATA', yeni ? 'readwrite' : 'readonly').objectStore('FILE_DATA'), k = d.openCursor();
  let yol = '', metin = '';
  k.onsuccess = () => {
   const c = k.result;
   if (!c) { i.result.close(); tamam([yol, metin]); return; }
   if (c.key.endsWith('/save.json')) {
    yol = c.key; metin = new TextDecoder().decode(c.value.contents);
    if (yeni) c.update({ ...c.value, contents: new TextEncoder().encode(yeni), timestamp: new Date() });
   }
   c.continue();
  };
 };
}), yeni);

// Kayıt: bir kahraman, 777 altın. İlk sekme açılır, kapanır, depoya kayıt konur.
const bos = JSON.parse(fs.readFileSync(new URL('../../tests/kayitlar/v3.json', import.meta.url), 'utf8'));
const kur = await pencere.newPage();
await kur.route('**/index.js*', (r) => r.abort()); // Motorsuz sayfa: depo elle kurulur.
await kur.goto(adres);
const ilkYol = '/userfs/godot/app_userdata/Çöken Diyar';
await kur.evaluate(([kok, metin]) => new Promise((tamam, olmadi) => {
 const i = indexedDB.open('/userfs', 21);
 i.onupgradeneeded = () => i.result.createObjectStore('FILE_DATA').createIndex('timestamp', 'timestamp', { unique: false });
 i.onerror = () => olmadi(i.error);
 i.onsuccess = () => {
  const t = i.result.transaction('FILE_DATA', 'readwrite'), d = t.objectStore('FILE_DATA');
  let yol = '/userfs';
  for (const ad of kok.split('/').slice(2)) { yol += '/' + ad; d.put({ timestamp: new Date(), mode: 16895 }, yol); }
  d.put({ timestamp: new Date(), mode: 33206, contents: new TextEncoder().encode(metin) }, yol + '/save.json');
  t.oncomplete = () => { i.result.close(); tamam(); };
 };
}), [ilkYol, JSON.stringify(bos)]);
await kur.close();
const oynama = (metin) => { const k = JSON.parse(metin); return k.kahramanlar.find((h) => h.no === k.secili).son || 0; };

const bir = await ac(); await hazir(bir);
const once = oynama((await depo(bir))[1]);
const acik = [bir];
if (pay === 'devir') {
 await bir.waitForTimeout(1500);
 const iki = await ac();
 bak('eski sekme durur ve söyler', await durdu(bir));
 if (resim) await bir.screenshot({ path: `${resim}/web_durdu.png` });
 const devir = oynama((await depo(iki))[1]);
 bak('eski sekme durmadan önce depoya kaydetti', devir > once && devir > Date.now() / 1000 - 30, `${once} -> ${devir}`);
 await hazir(iki);
 bak('yeni sekme açıldı, ondan kilit alınmadı', !(await durdu(iki, 500)));
 bak('arkaya giden sekmenin kaydı depoya iner', await iki.evaluate(() => { window.diyarOlay('gizli'); return window.diyarTek.bosalt(); }));
 const yeni = (await depo(iki))[1];
 bak('yeni sekme kaydını yazar', oynama(yeni) > devir);
 const reddetti = await bir.evaluate(() => new Promise((t) => { const i = indexedDB.open('/userfs'); i.onsuccess = () => { try { i.result.transaction('FILE_DATA', 'readwrite'); t(false); } catch (e) { t(true); } i.result.close(); }; }));
 bak('duran sekme depoya yazamaz', reddetti);
 await bir.bringToFront(); await bir.waitForTimeout(1500);
 bak('öne gelen duran sekme kaydı geri almaz', oynama((await depo(iki))[1]) >= oynama(yeni));
 await iki.close();
 const t0 = Date.now();
 await bir.locator('#tek button').click(); await hazir(bir);
 bak('sekme kapanınca "Play here" beklemeden açar', !(await durdu(bir, 300)));
 console.log(`  açılış ${((Date.now() - t0) / 1000).toFixed(1)} sn`);
} else {
 // Uyuyan sekme: cevap vermez, kilit elinden alınır, uyanınca yazamadan durur.
 bir.evaluate(() => { const son = Date.now() + 16000; while (Date.now() < son); }).catch(() => {});
 const uc = await ac(); await hazir(uc);
 bak('donmuş sekme yeni sekmeyi kilitlemez', !(await durdu(uc, 300)));
 bak('uyanan sekme durur', await durdu(bir));
 acik.push(uc);
}
bak('sayfa hatası yok', acik.every((s) => s.hata.length === 0), JSON.stringify(acik.map((s) => s.hata)));
await tarayici.close(); sunucu.close();
process.exit(bozuk ? 1 : 0);
