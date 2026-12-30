// Açılış sayfasının indirme kodunu tarayıcısız dener: node tools/web/dene.mjs build/web
// Kopan bağlantı kaldığı yerden sürüyor mu, ikinci açılış depodan mı geliyor, yeni sürüm eskisini siliyor mu, bozuk dosya saklanıyor mu?
import http from 'node:http';
import fs from 'node:fs';
import vm from 'node:vm';
import crypto from 'node:crypto';
import zlib from 'node:zlib';

const yer = process.argv[2];
const html = fs.readFileSync(`${yer}/index.html`, 'utf8');
const kod = html.match(/<script>\n'use strict';([\s\S]*?)<\/script>/)[1];
const dosya = { '/index.pck': fs.readFileSync(`${yer}/index.pck`), '/index.pck.bin': fs.readFileSync(`${yer}/index.pck.bin`), '/index.wasm.bin': fs.readFileSync(`${yer}/index.wasm.bin`), '/index.wasm': fs.readFileSync(`${yer}/index.wasm`) };
for (const ad of fs.readdirSync(yer)) if (/^paket_\d+\.pck$/.test(ad)) dosya['/' + ad] = fs.readFileSync(`${yer}/${ad}`);
const PERDE = Object.keys(dosya).map((a) => /paket_(\d+)/.exec(a)).filter(Boolean).map((m) => Number(m[1]));
let istek = 0, aralik = 0, kes = 0;
const sunucu = http.createServer((q, r) => {
 const b = dosya[q.url.split('?')[0]];
 istek++;
 if (!b) { r.writeHead(404); r.end(); return; }
 const m = /bytes=(\d+)-/.exec(q.headers.range || '');
 const bas = m ? Number(m[1]) : 0;
 if (m) aralik++;
 r.writeHead(m ? 206 : 200, { ETag: '"a"', 'Content-Length': b.length - bas });
 if (kes > 0) { kes--; r.write(b.subarray(bas, bas + 3e6), () => setTimeout(() => r.destroy(), 50)); } else r.end(b.subarray(bas));
});
await new Promise((t) => sunucu.listen(0, t));
const kok = `http://127.0.0.1:${sunucu.address().port}/`;

const kasa = new Map();
const caches = { open: async () => ({ match: async (u) => kasa.has(u) ? new Response(kasa.get(u)) : undefined, put: async (u, r) => { kasa.set(u, await r.blob()); }, delete: async (u) => kasa.delete(u.url ? u.url.slice(kok.length) : u), keys: async () => [...kasa.keys()].map((u) => ({ url: kok + u })) }) };

function sayfa(ek = {}, metin = kod) {
 const ogeler = {};
 const oge = () => ({ style: {}, classList: { add() {} }, setAttribute() {}, addEventListener() {}, append(...c) { this.alt = (this.alt || []).concat(c); }, remove() {}, focus() {} });
 const s = { document: { getElementById: (i) => ogeler[i] ||= oge(), createElement: oge, querySelector: oge }, console, performance, setTimeout: (f, ms) => setTimeout(f, Math.min(ms, 300000)), clearTimeout, setInterval: () => 0, clearInterval() {}, Response, ReadableStream, DecompressionStream, Blob, Uint8Array, URL, crypto: crypto.webcrypto, caches, location: { pathname: '/', replace(u) { s.yenilendi = u; } }, sessionStorage: { getItem: () => null, setItem() {}, removeItem() {} }, fetch: (u, a) => fetch(kok + u, a), ogeler, ...ek };
 s.window = s;
 vm.createContext(s);
 vm.runInContext(metin, s);
 return s;
}
let bozuk = 0;
const bak = (ad, ok) => { console.log(ok ? 'TAMAM' : 'HATA ', ad); if (!ok) bozuk++; };
const al = async (s, ad) => Buffer.from(await (await s.window.fetch(ad)).arrayBuffer());
const ayni = async (s) => (await al(s, 'index.pck')).equals(dosya['/index.pck']) && (await al(s, 'index.wasm')).equals(dosya['/index.wasm']);
const bitti = () => new Promise((r) => setTimeout(r, 400));

kes = 2;
let s = sayfa();
bak('kopan indirme kaldığı yerden sürer, dosyalar birebir', await ayni(s) && aralik === 2);
await bitti();
bak('iki dosya depoda', kasa.size === 2);
istek = 0; s = sayfa();
bak('ikinci açılış ağa çıkmaz', await ayni(s) && istek === 0);
s = sayfa({ DecompressionStream: undefined });
bak('gzip açamayan tarayıcı ham motoru alır', await ayni(s));
await bitti();
// Yeni sürüm: içerik ve özet değişir.
const eski = dosya['/index.pck.bin'];
const yeniHam = Buffer.concat([dosya['/index.pck'], Buffer.from('yeni')]), yeni = zlib.gzipSync(yeniHam);
const oz = (b) => crypto.createHash('sha256').update(b).digest('hex').slice(0, 16);
dosya['/index.pck.bin'] = yeni;
kasa.set('index.pck?h=0123', new Blob(['0.19 sıkışmamış paketi'])); // Eski adla duran da silinmeli.
const kod2 = kod.replace(oz(eski), oz(yeni)).replace(`"b": ${eski.length}`, `"b": ${yeni.length}`);
s = sayfa({}, kod2);
bak('yeni sürüm iner', (await al(s, 'index.pck')).equals(yeniHam));
await bitti();
bak('eski sürüm depodan silinir', [...kasa.keys()].filter((k) => k.startsWith('index.pck')).join() === `index.pck.bin?h=${oz(yeni)}`);
// Sayfa eski, sunucudaki dosya yeni (yayın anı): saklanmaz, sayfa tazelenir.
kasa.clear(); s = sayfa();
s.window.fetch('index.pck').then((r) => r.arrayBuffer()).catch(() => {});
await new Promise((r) => setTimeout(r, 1500));
bak('yayın anında uyuşmayan dosya saklanmaz, sayfa tazelenir', kasa.size === 0 && String(s.yenilendi).startsWith('/?t='));
bak('ilerleme yazısı', /MB|lantern/.test(s.ogeler.sol.textContent));
// Perde paketleri: açılışta istenmez; oyundan istenince iner, kopunca sürer, depodan gelir, sayfa kapansa da çubuğa dokunmaz.
const bekleDurum = async (s, no) => { const g = []; for (let k = 0; k < 400; k++) { const d = s.window.diyarPaketDurum(no); g.push(d); if (d === 2 || d < 0) break; await new Promise((r) => setTimeout(r, 25)); } return g; };
dosya['/index.pck.bin'] = eski;
for (const no of PERDE) {
 const ad = `paket_${no}.pck`;
 kasa.clear(); istek = 0;
 const fs2 = {}, yaz = (y, b) => { fs2[y] = Buffer.from(b); };
 s = sayfa(); s.window.diyarYaz = yaz;
 await ayni(s); await bitti();
 bak(`${ad} açılışta inmez`, istek === 2 && s.window.diyarPaketDurum(no) === -1);
 const sahte = s.document.getElementById; s.document.getElementById = () => null; // Açılış ekranı çoktan silinmiştir.
 kes = 1; aralik = 0;
 s.window.diyarPaket(no); s.window.diyarPaket(no);
 const g = await bekleDurum(s, no);
 s.document.getElementById = sahte;
 bak(`${ad} oyundan istenince iner, birebir`, g.at(-1) === 2 && fs2['/' + ad]?.equals(dosya['/' + ad]) && (dosya['/' + ad].length <= 3e6 || aralik === 1));
 await bitti();
 istek = 0; s = sayfa(); s.window.diyarYaz = yaz; delete fs2['/' + ad];
 s.window.diyarPaket(no); await bekleDurum(s, no);
 bak(`${ad} ikinci kez depodan gelir`, istek === 0 && fs2['/' + ad]?.equals(dosya['/' + ad]));
 // Oyun sürerken yayın yenilendi: sayfa kendiliğinden tazelenmez, oyuna -2 döner.
 const asil = dosya['/' + ad]; dosya['/' + ad] = Buffer.concat([asil.subarray(0, asil.length - 4), Buffer.from('yeni')]);
 kasa.clear(); s = sayfa(); s.window.diyarYaz = yaz;
 s.window.diyarPaket(no);
 bak(`${ad} yayın yenilenince -2`, (await bekleDurum(s, no)).at(-1) === -2 && !s.yenilendi && kasa.size === 0);
 dosya['/' + ad] = asil;
 // Dosya yayında yok: -1; geri gelince yeniden istenebilir.
 delete dosya['/' + ad];
 s = sayfa(); s.window.diyarYaz = yaz; s.window.diyarPaket(no);
 const yokken = (await bekleDurum(s, no)).at(-1); dosya['/' + ad] = asil; s.window.diyarPaket(no);
 bak(`${ad} bulunamazsa -1, yeniden istenir`, yokken === -1 && (await bekleDurum(s, no)).at(-1) === 2);
}
// Kahraman paketleri (100 + sıra): ikisi de yayında, ana paketten ayrı, birlikte istenince karışmaz.
const KAHRAMAN = PERDE.filter((n) => n > 100);
bak('kahraman paketleri yayında (102, 103)', KAHRAMAN.includes(102) && KAHRAMAN.includes(103));
{
 kasa.clear(); const fs3 = {};
 s = sayfa(); s.window.diyarYaz = (y, b) => { fs3[y] = Buffer.from(b); };
 for (const no of KAHRAMAN) s.window.diyarPaket(no);
 const son = []; for (const no of KAHRAMAN) son.push((await bekleDurum(s, no)).at(-1));
 bak('iki kahraman birlikte istenince ikisi de birebir iner', son.every((d) => d === 2) && KAHRAMAN.every((no) => fs3[`/paket_${no}.pck`]?.equals(dosya[`/paket_${no}.pck`])));
}
bak('listede olmayan perde -1', (s.window.diyarPaket(9), s.window.diyarPaketDurum(9)) === -1);
sunucu.close(); sunucu.closeAllConnections();
process.exit(bozuk ? 1 : 0);
