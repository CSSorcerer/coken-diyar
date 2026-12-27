// Açılış sayfasının indirme kodunu tarayıcısız dener: node tools/web/dene.mjs build/web
// Kopan bağlantı kaldığı yerden sürüyor mu, ikinci açılış depodan mı geliyor, yeni sürüm eskisini siliyor mu, bozuk dosya saklanıyor mu?
import http from 'node:http';
import fs from 'node:fs';
import vm from 'node:vm';
import crypto from 'node:crypto';

const yer = process.argv[2];
const html = fs.readFileSync(`${yer}/index.html`, 'utf8');
const kod = html.match(/<script>\n'use strict';([\s\S]*?)<\/script>/)[1];
const dosya = { '/index.pck': fs.readFileSync(`${yer}/index.pck`), '/index.wasm.bin': fs.readFileSync(`${yer}/index.wasm.bin`), '/index.wasm': fs.readFileSync(`${yer}/index.wasm`) };
let istek = 0, aralik = 0, kes = 0;
const sunucu = http.createServer((q, r) => {
 const b = dosya[q.url.split('?')[0]];
 istek++;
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
const eski = dosya['/index.pck'];
const yeni = Buffer.concat([eski, Buffer.from('yeni')]);
const oz = (b) => crypto.createHash('sha256').update(b).digest('hex').slice(0, 16);
dosya['/index.pck'] = yeni;
const kod2 = kod.replace(oz(eski), oz(yeni)).replace(`"b": ${eski.length}`, `"b": ${yeni.length}`);
s = sayfa({}, kod2);
bak('yeni sürüm iner', (await al(s, 'index.pck')).equals(yeni));
await bitti();
bak('eski sürüm depodan silinir', [...kasa.keys()].filter((k) => k.startsWith('index.pck')).join() === `index.pck?h=${oz(yeni)}`);
// Sayfa eski, sunucudaki dosya yeni (yayın anı): saklanmaz, sayfa tazelenir.
kasa.clear(); s = sayfa();
s.window.fetch('index.pck').then((r) => r.arrayBuffer()).catch(() => {});
await new Promise((r) => setTimeout(r, 1500));
bak('yayın anında uyuşmayan dosya saklanmaz, sayfa tazelenir', kasa.size === 0 && String(s.yenilendi).startsWith('/?t='));
bak('ilerleme yazısı', /MB|lantern/.test(s.ogeler.sol.textContent));
sunucu.close(); sunucu.closeAllConnections();
process.exit(bozuk ? 1 : 0);
