"""MDL_132 Runaway Chair / Kaçak Sandalye (ENM_045): evin (MDL_131) sofrasından kalkan dört sandalyeden biri. Ev giderken o da kalktı; oturacak birini arar, bulunca üstüne devrilir.
Arkalığı yüzüdür: üst tahtanın iki budak deliği yeşil göz, aralarında çakıyla oyulmuş kalp, altındaki yarık tahta ağız. Kulakları arkalık topuzları. Üstünde yamalı minderi, boynunda sofradan kalma
ekose peçete, arkasına sıkışmış tahta kaşık. Ön bacakları köpek gibi kırılır; ara çıtaları koşarken kopmuş, güdük kalmıştır.
Klipler: idle run windup(.7, son karede kalır) rush(döngü) attack(.714; .5'te devrilir) hurt die (yan yatar, bacakları düzelir: yine sıradan bir sandalye). Atlas MDL_131 ile ortak: assets/textures/adressiz_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from adressiz import *

SY = {1: (1, -1), 2: (-1, -1), 3: (1, 1), 4: (-1, 1)}
SK = {n: V((s * .20, (-.19 if f < 0 else .18), .52)) for n, (s, f) in SY.items()}
SD = {n: V((s * .275, (-.29 if f < 0 else .27), .30)) for n, (s, f) in SY.items()}
SA = {n: V((s * .27, (-.25 if f < 0 else .31), .05)) for n, (s, f) in SY.items()}

def sandalye():
    AG = paint("s_agac", "3a2112", "96602f", "dca664", scale=3.0, stroke=(2, 2, .5), edge=1.0, crack=.35, stain="3a5a6a", bump=.6); MIN = paint("s_minder", "4a3a26", "a08050", "d8bc84", scale=3, edge=.6, bump=.5); BEZ = paint("s_bez", "8a7a5c", "d4c49a", "f6ecca", scale=3, edge=.6, bump=.3); KARA = paint("s_kara", "030307", "0b0a12", "181620", edge=.1); KASIK = paint("s_kasik", "5a3c20", "b88a52", "f0d49a", scale=3, edge=1.0)
    GOZ, OZ = light("goz", "2fe88c"), light("goz2", "8dffc4")
    # Arkalık geriye yatık: y = .19 + .22 * (z - .56)
    ar = lambda x, z, d=0.0: V((x, .19 + .24 * (z - .56) + d, z))
    damga(MIN, YAMA, (0, -.01, .66), (0, 0, 1), (0, 1, 0), .40, .38, .2); damga(BEZ, EKOSE, (0, 0, .8), (0, -1, .2), (0, 0, 1), .30, .30, .6, tekrar=1); damga(AG, KALP_, ar(0, 1.155, -.05), (0, -1, .24), (0, 0, 1), .15, .15, .10)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .54)), "sirt": ("govde", (0, .19, .58)), "goz": ("sirt", tuple(ar(0, 1.13, -.02))), "minder": ("govde", (0, .10, .60)), "bez": ("sirt", tuple(ar(-.21, .98, -.05))), "kasik": ("sirt", tuple(ar(.10, .85, .03)))}
    for n in SY: bones |= {f"but{n}": ("govde", tuple(SK[n])), f"diz{n}": (f"but{n}", tuple(SD[n])), f"ayak{n}": (f"diz{n}", tuple(SA[n]))}
    b = Beden("MDL_132", bones); K = b.koy
    # Oturak ve minder
    K(put(block((.50, .46, .065), AG, .004, 0, .014), (0, 0, .555)), "govde"); K(put(block((.42, .39, .095), MIN, .008, 1, .030), (0, -.015, .632)), "minder")
    for s in (-1, 1): K(diken((s * .19, .17, .63), (s * .27, .235, .52), .026, MIN, 4), "minder"); K(put(orb(.028, MIN, 0, 0), (s * .20, -.20, .655)), "minder")
    # Bacaklar: torna işi, dizde boğum; ara çıtaların güdükleri
    for n, (s, f) in SY.items():
        H, Z, A = SK[n], SD[n], SA[n]; K(tube([(H + V((0, 0, .03)), .040), (H.lerp(Z, .45), .056), (Z.lerp(H, .10), .038)], AG, 6), f"but{n}"); K(put(orb(.050, AG, 1, 0), Z), f"diz{n}")
        K(tube([(Z, .036), (Z.lerp(A, .40), .052), (Z.lerp(A, .75), .032), (A, .038)], AG, 6), f"diz{n}"); K(put(orb(.056, AG, 1, 0, scale=(1, 1.15, .75)), A + V((0, -.008, -.008))), f"ayak{n}")
        p = Z.lerp(A, .35); K(diken(p, p + V((-s * .13, 0, .02)), .024, AG, 4), f"diz{n}")
    # Arkalık: iki direk ve topuz kulaklar, iri yüz tahtası, yarık ağız
    for s in (-1, 1):
        K(tube([(ar(s * .205, .55), .036), (ar(s * .215, .80), .046), (ar(s * .22, 1.0), .034), (ar(s * .23, 1.25), .042)], AG, 6), "sirt"); K(tube([(ar(s * .23, 1.25), .030), (ar(s * .238, 1.30), .058), (ar(s * .25, 1.37), .034), (ar(s * .258, 1.42), .008)], AG, 6), "sirt")
    egik = lambda x: -.035 * (1 - (x / .23) ** 2) # Tahtalar öne bombeli
    K(yaprak([[ar(x, z0 + dz * (1 - (x / .23) ** 2), egik(x) * -1) for x in (-.225, -.08, .08, .225)] for z0, dz in ((1.02, -.02), (1.13, .0), (1.225, .055))], AG, .022), "sirt")
    for s in (-1, 1): # Ağız: ortasından çatlamış tahta, iki yarısı aşağı sarkar
        K(yaprak([[ar(s * x, z, -egik(x)) for x in ((.222, .11, .012) if s < 0 else (.012, .11, .222))] for z in (.80 , .90)], AG, .020), "sirt")
        o = b.o[-1]
        for v in o.data.vertices: v.co.z -= .055 * max(0, 1 - abs(abs(v.co.x) - .10) / .12) * (1 if s > 0 else .3)
    K(diken(ar(.02, .885, .0), ar(-.03, .80, -.03), .022, AG, 3), "sirt")
    for s in (-1, 1): # Budak gözler: kederli, dış uçları aşağıda
        q = ar(s * .108, 1.115, -.002); K(put(orb(.060, KARA, 1, 0, scale=(1.15, .35, .90)), q, (0, s * .30, 0)), "sirt"); b.isi(put(orb(.038, GOZ, 1, 0, scale=(1.15, .5, .85)), q + V((0, -.012, 0)), (0, s * .30, 0)), "goz"); b.isi(put(orb(.016, OZ, 0, 0), q + V((-s * .006, -.030, .004))), "goz")
        K(tube([(ar(s * .045, 1.195, -.03), .014), (ar(s * .115, 1.185, -.035), .017), (ar(s * .178, 1.145, -.03), .008)], AG, 4), "sirt") # Kaş gibi kalkan kıymık
    # Peçete: sol direğe bağlı; kaşık arkaya sıkışmış
    c = ar(-.217, .985); K(tube([(c + V((0, 0, .030)), .058), (c + V((0, 0, -.030)), .058)], BEZ, 6), "bez"); K(yaprak([[c + V((-.03, -.05, .02)), c + V((.05, -.05, .02))], [c + V((-.09, -.10, -.10)), c + V((.05, -.09, -.12))], [c + V((-.15, -.09, -.27)), c + V((.01, -.08, -.21))]], BEZ, .007), "bez"); K(yaprak([[c + V((-.04, .02, .02)), c + V((-.03, .06, .01))], [c + V((-.15, .06, .06)), c + V((-.13, .12, .0))]], BEZ, .007), "bez")
    k0, k1 = ar(.06, .70, .055), ar(.13, 1.36, .055); K(tube([(k0, .015), (k1, .018)], KASIK, 4), "kasik"); K(put(orb(.062, KASIK, 1, 0, scale=(.85, .45, 1.25)), k1 + V((.008, .008, .06)), (-.2, .1, 0)), "kasik")
    klip_s(b); return b.kapat()

def basS(p, adim=None, M=None, serbest=0.0):
    """Ayaklar yerde; M: bütün hedefleri taşıyan dönüşüm (devrilirken)."""
    adim = adim or {}
    for n, (s, f) in SY.items():
        h = SA[n] + V(adim.get(n, (0, 0, 0))); uzuv(p, ("kok", "govde"), (f"but{n}", f"diz{n}", f"ayak{n}"), M @ h if M else h, (s * .6, f * 1.0, .1) if not M else M.to_3x3() @ V((s * .6, f, .1)), (0, 0, 0) if not M else tuple(M.to_euler('XYZ')))
    return p

def klip_s(b):
    def can(t, n=1, g=1.0): s = wave(t, n) * g; return {"govde.p": (0, 0, .008 * s), "sirt": (.03 * s, 0, 0), "minder.s": (1, 1, 1 + .05 * wave(t, n, -.1) * g), "bez": (.10 * wave(t, n, -.2) * g, .08 * s, 0), "kasik": (0, .04 * s, 0)}
    def idle(t):
        """3.6 sn: arkalığını iki yana çevirip bakınır; bir ara çöker, oturulmayı bekler gibi minderini kabartır; kimse oturmaz."""
        lk = key(t, (.05, 0), (.14, 1), (.26, 1), (.36, -1), (.48, -1), (.56, 0)); w = key(t, (.58, 0), (.68, 1), (.84, 1), (.92, -.25), (1, 0)); tp = key(t, (.30, 0), (.33, 1), (.36, 0)) + key(t, (.40, 0), (.43, 1), (.46, 0))
        return basS(ekle(can(t, 3), {"govde.p": (.012 * lk, .02 * w, -.075 * w), "govde": (-.05 * w, 0, .10 * lk), "sirt": (.10 * w, .04 * lk, .22 * lk), "minder.s": (1, 1, 1 + .20 * w), "goz.s": (1, 1, goz_kirp(t, .20) * goz_kirp(t, .52) * goz_kirp(t, .76))}), {1: (0, -.02 * tp, .07 * tp)})
    def ad(t, ph, L, H, oran=.55):
        q = (t + ph) % 1
        if q < oran: return (0, -L / 2 + L * q / oran, 0)
        w = (q - oran) / (1 - oran); return (0, L / 2 - L * soft(w), H * math.sin(math.pi * w))
    def run(t):
        """.6 sn: tıkır tıkır tırıs; arkalığı kafa gibi sallanır."""
        s, c = wave(t), wave(t, 1, .25); return basS(ekle(can(t, 2, .5), {"govde.p": (.015 * s, 0, -.02 + .022 * wave(t, 2)), "govde": (.05, .07 * s, .06 * c), "sirt": (.05 + .08 * wave(t, 2, -.15), -.08 * s, -.05 * c), "bez": (.45 + .2 * wave(t, 2, -.2), .2 * s, 0), "kasik": (0, .10 * wave(t, 2), 0)}), {1: ad(t, 0, .27, .12), 4: ad(t, .06, .27, .12), 2: ad(t, .5, .27, .12), 3: ad(t, .56, .27, .12)})
    def windup(t):
        """.7 sn, son karede kalır: ön ayağıyla iki kez yer eşer, boğa gibi alçalıp arkaya yüklenir, kaşları iner."""
        c = key(t, (0, 0), (.55, 1), (1, 1)); e = [max(0, min(1, (t - x) / .22)) for x in (.12, .42)]; k = max(math.sin(math.pi * x) for x in e); dy = sum(math.sin(2 * math.pi * x) for x in e if 0 < x < 1); sh = .008 * wave(t, 12) * c * (t < .98)
        return basS(ekle(can(t, 1, .3), {"govde.p": (sh, .13 * c, -.09 * c), "govde": (.24 * c, 0, 0), "sirt": (.26 * c, 0, 0), "minder.s": (1, 1, 1 - .15 * c), "bez": (-.2 * c, 0, 0), "goz.s": (1 + .1 * c, 1, 1 - .30 * c)}), {1: (0, -.09 * dy, .09 * k)})
    def rush(t):
        """.4 sn döngü: dörtnala, arkalığı önde bir koçbaşı."""
        c = wave(t); return basS(ekle(can(t, 1, .4), {"govde.p": (0, -.03, .035 * c), "govde": (.22 + .12 * wave(t, 1, .2), 0, 0), "sirt": (.34 + .06 * wave(t, 1, -.2), 0, 0), "minder.p": (0, 0, .012 + .012 * c), "bez": (1.0 + .3 * wave(t, 2), .2 * c, 0), "kasik": (0, .12 * wave(t, 2), 0), "goz.s": (1.1, 1, .75)}), {n: ad(t, x, .40, .15, .45) for n, x in ((1, 0), (2, .10), (3, .5), (4, .60))})
    def eksende(a, nokta, kay=(0, 0, 0)): p = V(nokta); return Matrix.Translation(p + V(kay)) @ Matrix.Rotation(a, 4, 'X') @ Matrix.Translation(-p)
    def attack(t):
        """.714 sn, .5'te: arka ayaklarına kalkar, bir an dengede durur, sonra ön ayaklarının üstünden bütün boyuyla devrilir; arkalığı vurur, sekip toparlanır."""
        u = key(t, (0, 0), (.42, 1), (.58, 1.06), (.68, 0)); d = key(t, (.58, 0), (.70, 1), (.78, .90), (.84, .95), (1, 0)); M = eksende(-.62 * u, (0, .31, .02)) @ eksende(1.02 * d, (0, -.27, .02), (0, -.06 * d, 0)); L, Q, _ = M.decompose()
        p = ekle(can(t, 1, .3), {"sirt": (-.22 * u + .42 * d, 0, 0), "minder.p": (0, 0, .03 * u), "bez": (-.4 * u + .9 * d, 0, 0), "kasik": (0, .2 * d, 0), "goz.s": 1 + .30 * u}); h = V((0, 0, .54)); e = Q.to_euler('XYZ'); p["govde"] = tuple(e); p["govde.p"] = tuple(M @ h - h)
        return basS(p, {1: (.0, -.10 * u, .06 * u), 2: (0, -.10 * u, .02 * u), 3: (0, .06 * d, .0), 4: (0, .10 * d, .02)}, M)
    def hurt(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return basS(ekle(can(t, 1, .2), {"govde.p": (0, .07 * v, -.02 * v), "govde": (-.18 * v, .10 * v, .12 * v), "sirt": (-.28 * v, .10 * v, .2 * v), "minder.p": (0, 0, .05 * v), "bez": (.7 * v, 0, 0), "goz.s": (1.1, 1, 1 - .8 * v)}), {1: (.02 * v, -.03 * v, .05 * v), 2: (-.02 * v, -.03 * v, .05 * v)})
    def die(t):
        """1.6 sn: bir bacağı katlanır, topaç gibi yarım döner, yanına devrilir; bacakları düzelir, minderi kayar, gözleri söner. Yine sıradan bir sandalye."""
        k = key(t, (0, 0), (.14, 1), (.30, 0)); f = key(t, (.10, 0), (.46, 1)) ** 1.8; j = yay((t - .46) * 1.6, 2.2, 4) if t > .46 else 0; dn = .9 * key(t, (.05, 0), (.55, 1)); a = 1.50 * f - .10 * abs(j); y = key(t, (.40, 0), (.70, 1)); M = Matrix.Rotation(dn, 4, 'Z') @ Matrix.Translation((.27, 0, .02 + .045 * f)) @ Matrix.Rotation(a, 4, 'Y') @ Matrix.Translation((-.27, 0, -.02)); L, Q, _ = M.decompose(); h = V((0, 0, .54)); q = V((0, .04 * k, -.05 * k)); e = Q.to_euler('XYZ')
        p = ekle(can(t, 1, .2 * (1 - y)), {"sirt": (-.25 * k + .05 * j, 0, 0), "minder": (0, .22 * y, .25 * y), "minder.p": (.05 * y, -.04 * y, .05 * y), "bez": (.3 * k, .4 * f, 0), "kasik": (0, .5 * y, 0), "goz.s": max(.02, 1 - key(t, (.45, 0), (.80, 1)))}); p["govde"] = tuple(e); p["govde.p"] = tuple(M @ (h + q) - h)
        return basS(p, {n: V((s * -.05, f_ * -.06, -.03)) * y + V((0, 0, .10 * k if n == 1 else 0)) for n, (s, f_) in SY.items()}, M)
    for n, sec, f in (("idle", 3.6, idle), ("run", .6, run), ("windup", .7, windup), ("rush", .4, rush), ("attack", .714, attack), ("hurt", .27, hurt), ("die", 1.6, die)): b.klip(n, sec, f)

if __name__ == "__main__":
    from MDL_131 import uret; uret()
