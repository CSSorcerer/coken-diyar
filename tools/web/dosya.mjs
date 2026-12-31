// Sayfanın dosya seçme kutusunu gerçek tarayıcıda dener: NODE_PATH=$(npm root -g) node tools/web/dosya.mjs — seçme, vazgeçme, boy sınırı, okuma hatası, geri tuşu, telefon boyu.
import fs from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
const { chromium, devices } = createRequire(import.meta.url)('playwright');

// Motor ve paket satırları dışında sayfanın kendisi.
const html = fs.readFileSync(new URL('kabuk.html', import.meta.url), 'utf8').replace(/<script src="\$GODOT_URL">[\s\S]*?<\/script>\s*<script>[\s\S]*?<\/script>/, '').replace('$GODOT_HEAD_INCLUDE', '');
const sunucu = http.createServer((q, r) => { r.setHeader('Content-Type', 'text/html'); r.end(html); });
await new Promise((t) => sunucu.listen(0, '127.0.0.1', t));
let bozuk = 0;
const bak = (ad, ok) => { console.log(ok ? 'TAMAM' : 'HATA ', ad); if (!ok) bozuk++; };
const tarayici = await chromium.launch();
for (const [ad, ayar] of [['masaüstü', { viewport: { width: 1280, height: 720 } }], ['telefon', devices['Pixel 7 landscape']]]) {
 const sayfa = await (await tarayici.newContext(ayar)).newPage();
 const hatalar = [], disari = [];
 sayfa.on('pageerror', (e) => hatalar.push(e.message));
 sayfa.on('request', (q) => { if (!q.url().startsWith('http://127.0.0.1')) disari.push(q.url()); });
 await sayfa.goto(`http://127.0.0.1:${sunucu.address().port}/`);
 await sayfa.evaluate(() => { window.gelen = []; window.olaylar = []; window.diyarOlay = (o) => olaylar.push(o); window.diyarHazir(); window.diyarGeri(); });
 await sayfa.waitForTimeout(1100);
 const ac = (sinir = 1000) => sayfa.evaluate((n) => window.diyarDosya('Load from a file', 'Choose a file', 'Cancel', n, (...a) => gelen.push(a)), sinir);
 const al = () => sayfa.evaluate(() => gelen.splice(0));
 const dugme = (yazi) => { const b = sayfa.getByRole('button', { name: yazi }); return ayar.hasTouch ? b.tap() : b.click(); };
 const secilen = async (dosya) => { const p = sayfa.waitForEvent('filechooser'); await dugme('Choose a file'); await (await p).setFiles(dosya); await sayfa.waitForTimeout(150); };
 const metin = '{"ad":"Ğış é 日本"}';
 const dosya = (icerik, name = 'kayit.json') => ({ name, mimeType: 'application/octet-stream', buffer: Buffer.from(icerik) });
 await ac();
 if (process.argv[2]) await sayfa.screenshot({ path: `${process.argv[2]}/dosya_${ayar.hasTouch ? 'telefon' : 'masa'}.png` });
 const boy = await sayfa.getByRole('button', { name: 'Choose a file' }).boundingBox();
 bak(`${ad}: düğme parmak boyunda`, boy.height >= 44 && boy.y + boy.height < sayfa.viewportSize().height);
 await secilen(dosya(metin));
 bak(`${ad}: dosyanın metni birebir gelir`, JSON.stringify(await al()) === JSON.stringify([['tamam', metin]]));
 await ac(); await secilen(dosya(metin));
 bak(`${ad}: aynı dosya ikinci kez seçilebilir`, (await al())[0]?.[0] === 'tamam');
 await ac(10); await secilen(dosya('x'.repeat(11)));
 bak(`${ad}: büyük dosya okunmadan döner`, JSON.stringify(await al()) === '[["buyuk",""]]');
 await ac(); await dugme('Cancel');
 bak(`${ad}: vazgeçme`, JSON.stringify(await al()) === '[["vazgecti",""]]' && !(await sayfa.locator('#dosya').isVisible()));
 await ac(); await secilen([]);
 bak(`${ad}: pencere boş kapanınca kutu durur`, (await al()).length === 0 && await sayfa.locator('#dosya').isVisible());
 await sayfa.keyboard.press('Escape');
 bak(`${ad}: Esc kapatır`, (await al())[0]?.[0] === 'vazgecti');
 await ac(); await sayfa.evaluate(() => history.back()); await sayfa.waitForTimeout(150);
 bak(`${ad}: geri tuşu yalnız kutuyu kapatır`, (await al())[0]?.[0] === 'vazgecti' && (await sayfa.evaluate(() => olaylar.join())) === '');
 await sayfa.evaluate(() => { window.asil = FileReader.prototype.readAsText; FileReader.prototype.readAsText = function () { setTimeout(() => this.onerror(), 5); }; });
 await ac(); await secilen(dosya(metin));
 bak(`${ad}: okuma hatası`, (await al())[0]?.[0] === 'okunmadi');
 await sayfa.evaluate(() => { FileReader.prototype.readAsText = function (d) { setTimeout(() => asil.call(this, d), 400); }; });
 await ac(); await secilen(dosya(metin)); await dugme('Cancel'); await sayfa.waitForTimeout(600);
 bak(`${ad}: geç okunan dosya vazgeçmeden sonra gelmez`, JSON.stringify(await al()) === '[["vazgecti",""]]');
 bak(`${ad}: sayfa hatası ve dışarı istek yok`, hatalar.length === 0 && disari.length === 0);
}
await tarayici.close();
sunucu.close();
process.exit(bozuk ? 1 : 0);
