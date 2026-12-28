"""MDL_086 Runaway Tub / Başıboş Vagon (ENM_023): makası atlayıp giden yük. Önünde onu durdurmaya çalışan adamın iki eli kalmış: donmuş, hâlâ bastırıyor; kömürün
altından iki göz bakar. Yan tahtasında tebeşirle gün sayımı ve "HOME BY SUPPER"; önünde "TUB 7 / 9 CWT / ICE ONLY" (yük kömür değildi, buzdu: kömür üstünü örtmek için).
Kömürün içinden sökülen buz bloğunun köşesi çıkar. Fren kolu kırık. Buz saçakları gittiği yönün tersine, arkaya uzar.
Klipler: idle run attack hit die + ready (1.0 sn: geri kurulur, tekerlek kıvılcım atar gibi döner) charge (tam tur, döngü) stunned. Atlas MDL_085 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *

def tub():
    WOOD = kiragi(paint("t_tahta", "170d0a", "5e3a20", "a87444", scale=1.8, stroke=(.5, .5, 4), bump=.9, edge=1.0, crack=.7, stain="28264a"), .6, yon=(-.3, -.4, .9)); IRON = kiragi(paint("t_demir", "111218", "434853", "a2a8b4", scale=2.2, crack=.3, edge=1.0, stain="9a4a1c", bump=.6), .35, yon=(-.3, -.4, .9))
    COAL = kiragi(paint("t_komur", "030306", "14141c", "565a6c", scale=3.0, crack=.8, bump=1.1, edge=1.0), .30); DARK = paint("t_kara", "020204", "05050a", "0c0c14", edge=.1); HAND = kiragi(paint("t_el", "3a5468", "88a6b4", "dceef2", scale=3, edge=.9), .35); CUFF = kiragi(paint("t_kol", "18130f", "54432f", "947854", scale=2.6, edge=.8), .4); ICE = buz("t_buz"); BRASS = paint("t_pirinc", "2a1a0c", "8a6028", "ecc070", scale=3, edge=1.0)
    EYE = light("goz", "3dff9a")
    damga(WOOD, VAGON_NO, (.0, -.66, .60), (0, -1, .1), (0, 0, 1), .56, .38, .16); damga(WOOD, CETELE, (.44, .02, .62), (1, 0, .1), (0, 0, 1), .62, .40, .2, guc=.95); damga(WOOD, KUMPANYA, (-.44, .02, .62), (-1, 0, .1), (0, 0, 1), .40, .40, .2, guc=.8)
    bones = {"kok": (None, (0, 0, 0)), "sasi": ("kok", (0, 0, .30)), "kasa": ("sasi", (0, 0, .36)), "komur": ("kasa", (0, 0, .82)), "buz": ("komur", (.10, .22, .90)), "goz": ("kasa", (0, -.42, .84)), "on_teker": ("sasi", (0, -.38, .20)), "ark_teker": ("sasi", (0, .38, .20)), "fren": ("sasi", (.50, .40, .40)), "zincir": ("sasi", (0, .70, .34)), "zincir2": ("zincir", (0, .92, .22)), "fener": ("kasa", (-.36, -.66, .80))}
    for n, s in (("sol", 1), ("sag", -1)): bones["kol_" + n] = ("kasa", (s * .20, -.46, .86)); bones["on_" + n] = ("kol_" + n, (s * .32, -.80, 1.02)); bones["el_" + n] = ("on_" + n, (s * .30, -.95, .84))
    for k in range(3): bones[f"parca{k}"] = ("komur", [(-.2, -.2, .95), (.22, -.1, .92), (-.1, .3, .95)][k])
    b = Beden("MDL_086", bones)
    # Tekne: aşağı daralan tahta sandık; dört yan ayrı kalas
    X0, X1, Y0, Y1, Za, Zb = .33, .45, .52, .66, .36, .86
    def yan(p, m, n, bone="kasa", k=.03): b.koy(levha(p, m, V(n) * k, V(n) * -k), bone)
    for i in range(3): # Üç sıra tahta, aralıkları görünür
        t0, t1 = i / 3 + .012, (i + 1) / 3 - .012; e = R(-.012, .012); L = lambda t, a, c: a + (c - a) * t; z0, z1 = L(t0, Za, Zb), L(t1, Za, Zb); xa, xb, ya, yb = L(t0, X0, X1), L(t1, X0, X1), L(t0, Y0, Y1), L(t1, Y0, Y1)
        for s in (-1, 1): yan([(s * (xa + e), -ya, z0), (s * (xa + e), ya, z0), (s * (xb + e), yb, z1), (s * (xb + e), -yb, z1)][::s], WOOD, (s, 0, -.2)); yan([(-xa, s * (ya + e), z0), (xa, s * (ya + e), z0), (xb, s * (yb + e), z1), (-xb, s * (yb + e), z1)][::-s], WOOD, (0, s, -.2))
    b.koy(put(block((X0 * 2, Y0 * 2, .06), WOOD, 0, 0, 0), (0, 0, Za)), "kasa")
    for sx in (-1, 1):
        for sy in (-1, 1): b.koy(cubuk((sx * (X0 + .02), sy * (Y0 + .02), Za - .03), (sx * (X1 + .025), sy * (Y1 + .025), Zb + .03), .085, .085, IRON, (0, 1, 0)), "kasa")
        b.koy(cubuk((sx * (X1 + .02), -Y1 - .05, Zb), (sx * (X1 + .02), Y1 + .05, Zb), .06, .07, IRON), "kasa"); b.koy(cubuk((-X1 - .05, sx * (Y1 + .02), Zb), (X1 + .05, sx * (Y1 + .02), Zb), .06, .07, IRON), "kasa"); b.koy(cubuk((sx * (X0 + .05), .0, Za), (sx * (X1 + .045), .0, Zb), .07, .03, IRON, (0, 1, 0)), "kasa")
        b.koy(cubuk((sx * .24, -.60, .30), (sx * .24, .62, .30), .09, .10, IRON), "sasi")
    b.koy(tube([(V((0, -.60, .31)), .06), (V((0, -.76, .31)), .06), (V((0, -.77, .31)), .075), (V((0, -.80, .31)), .07)], IRON, 5), "sasi")
    # Tekerlekler: ispitli, biri çatlak
    for n, y in (("on_teker", -.38), ("ark_teker", .38)):
        b.koy(tube([(V((-.46, y, .20)), .035), (V((.46, y, .20)), .035)], IRON, 5), n)
        for s in (-1, 1):
            c = V((s * .40, y, .20)); m = Matrix.Translation(c) @ Matrix.Rotation(s * math.pi / 2, 4, 'Y')
            b.koy(tr(cember([(.145, -.03), (.228, -.03), (.205, .045), (.145, .045)], IRON, 10), m), n); b.koy(tr(lathe([(.065, .0), (.055, .065)], BRASS, 5, 0), m), n)
            for k in range(4): a = math.tau * k / 4 + .4; d = V((0, math.cos(a), math.sin(a))); b.koy(tube([(c + d * .03 + V((s * .015, 0, 0)), .030), (c + d * .175 + V((s * .015, 0, 0)), .024)], IRON, 3), n)
    # Kömür, altındaki buz bloğu ve gözler
    bm = bmesh.new(); g = [[bm.verts.new((x, y, .80 + .20 * math.exp(-(x * x * 5 + (y - .08) ** 2 * 3.2)) + R(-.04, .05))) for x in (-.43, -.2, .04, .24, .43)] for y in (-.64, -.42, -.18, .08, .32, .64)]
    for a, c in zip(g, g[1:]):
        for k in range(4): bm.faces.new((a[k], a[k + 1], c[k + 1], c[k]))
    b.koy(make(bm, COAL, .02, 6, sharp=20), "komur")
    for k, (x, y, r) in enumerate(((-.20, -.20, .15), (.24, -.12, .13), (-.12, .32, .16), (.30, .36, .10), (.02, -.02, .13))): b.koy(put(orb(r, COAL, 1, .03, 7), (x, y, .97)), f"parca{k}" if k < 3 else "komur")
    b.koy(put(block((.27, .30, .34), ICE, .01, 0, .03), (.12, .20, 1.03), (.35, .28, .4)), "buz")
    b.koy(put(block((.52, .10, .17), DARK, 0, 0, 0), (0, -.60, .945), (-.2, 0, 0)), "goz") # Ağız gibi karanlık yarık: kömürün altından bakan
    b.koy(levha([(-.34, -.70, .985), (.30, -.70, 1.0), (.36, -.48, 1.10), (-.30, -.46, 1.12)], COAL, (0, -.01, .03), (0, .01, -.03)), "goz")
    for s in (-1, 1): b.isi(put(orb(.052, EYE, 1, 0, scale=(1.35, .5, .62)), (s * .115, -.665, .945), (0, s * .22, 0)), "goz")
    # Onu durdurmaya çalışan eller: kenarı kavramış
    for n, s in (("sol", 1), ("sag", -1)):
        ch = chain(["kol_" + n, "on_" + n, "el_" + n], .06); b.koy(tube([(V((s * .22, -.44, .84)), .10), (V((s * .31, -.70, 1.03)), .115), (V((s * .34, -.88, .99)), .10), (V((s * .31, -.96, .86)), .09)], CUFF, 6, .008), ch); b.koy(put(orb(.125, HAND, 1, .006, scale=(1.1, .72, 1.0)), (s * .30, -.98, .78)), "el_" + n)
        for q in range(4): x = s * .30 + (q - 1.5) * .078; b.koy(tube([(V((x, -1.0, .76)), .045), (V((x * 1.06, -1.10, .66)), .040), (V((x * 1.08, -1.03, .52)), .010)], HAND, 4), "el_" + n)
        b.koy(tube([(V((s * .21, -1.02, .79)), .045), (V((s * .11, -1.07, .74)), .035), (V((s * .07, -1.04, .66)), .008)], HAND, 4), "el_" + n)
        b.koy(diken((s * .32, -.86, .94), (s * .33, -.80, .58), .05, ICE, 3), "on_" + n)
    # Sönük fener, kırık fren kolu, kopuk koşum zinciri
    for o in (lathe([(.065, 0), (.07, .03)], BRASS, 6, 0), lathe([(.048, .03), (.048, .13)], DARK, 6, 0), lathe([(.068, .13), (.05, .17), (.012, .20)], BRASS, 6, 0)): b.koy(put(o, (-.36, -.75, .58), (0, .12, 0)), "fener")
    b.koy(tube([(V((-.36, -.75, .77)), .012), (V((-.36, -.67, .85)), .012)], IRON, 3), "fener")
    b.koy(tube([(V((.50, .40, .30)), .032), (V((.53, .52, .72)), .028), (V((.53, .54, .84)), .020)], IRON, 4), "fren"); b.koy(diken((.53, .54, .82), (.56, .52, .93), .025, IRON, 3), "fren")
    pts = [V((0, .64, .34)), V((.03, .78, .30)), V((-.02, .92, .20)), V((.04, 1.06, .09)), V((-.02, 1.18, .04))]
    for k, (p, q) in enumerate(zip(pts, pts[1:])): x = V((.035, 0, 0)) if k % 2 else V((0, 0, .035)); b.koy(tube([(p - (q - p) * .1, .018), ((p + q) / 2 + x, .02), (q + (q - p) * .1, .018)], IRON, 3), "zincir" if k < 2 else "zincir2")
    for x, y, z, l in ((.47, .50, .74, .34), (.47, .30, .60, .24), (-.47, .48, .70, .30), (-.47, .16, .52, .20), (.0, .70, .84, .30), (.24, .70, .80, .36), (-.26, .70, .82, .22)): b.koy(diken((x, y, z), (x * 1.03, y + l, z - .03), .05, ICE, 4), "kasa") # Rüzgârı kendi hızı
    for x, y, l in ((-.42, -.40, .20), (.42, -.20, .17), (.42, .1, .24)): b.koy(diken((x, y, .37), (x, y + .04, .37 - l * .6), .035, ICE, 3), "kasa")
    T = math.tau
    def tek(a): return {"on_teker": (a, 0, 0), "ark_teker": (a, 0, 0)}
    def idle(t):
        """Rayda bir karış ileri geri salınır; sol parmaklar kenara tek tek vurur, gözler kırpılır."""
        s = wave(t); tap = max(0, wave(t, 7)) * key(t, (.50, 0), (.56, 1), (.76, 1), (.82, 0)); return ekle(tek(.35 * s), {"sasi.p": (0, -.07 * s, 0), "kasa": (.015 * wave(t, 1, .2), .010 * wave(t, 2), 0), "komur.p": (0, 0, .004 * wave(t, 9)), "goz.s": (1, 1, key(t, (.30, 1), (.33, .15), (.36, 1))), "kol_sol": (.02 * s, 0, 0), "el_sol": (-.22 * tap, 0, 0), "kol_sag": (.02 * s, 0, 0), "on_sag": (0, 0, .03 * s), "fener": (0, .15 * wave(t, 2, -.1), 0), "zincir": (0, 0, .10 * s), "zincir2": (0, 0, .15 * s)})
    def run(t):
        """Eller yeri tutup vagonu çeker: sırayla uzanır, kancalar, asılır; tekerlek kesik döner."""
        p = ekle(tek(T * t + .15 * wave(t, 2)), {"sasi.p": (0, -.03 * wave(t, 2), .012 * abs(wave(t, 4))), "kasa": (.03 * wave(t, 2, .1), .035 * wave(t), .03 * wave(t)), "komur.p": (0, 0, .012 * wave(t, 6)), "fener": (.2 * wave(t, 2), .3 * wave(t, 1, -.1), 0), "fren": (.06 * wave(t, 4), 0, 0), "zincir": (.1 * wave(t, 2), 0, .25 * wave(t, 1, -.2)), "zincir2": (.12 * wave(t, 2), 0, .3 * wave(t, 1, -.3))})
        for n, q in (("sol", 0), ("sag", .5)): a = wave(t, 1, q); up = max(0, wave(t, 1, q + .25)); p["kol_" + n] = (.35 + .25 * a - .55 * up, 0, 0); p["kol_" + n + ".p"] = (0, -.10 * a, 0); p["on_" + n] = (.15 - .5 * up, 0, 0); p["el_" + n] = (-.35 + .3 * a, 0, 0)
        return p
    def attack(t):
        """Burnunu kaldırır, eller açılır; ön tekerlekleri avının üstüne indirir, kömür zıplar."""
        u = key(t, (0, 0), (.45, 1), (.58, 1.06), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .8), (1, 0)); j = yay((t - .7) * 3, 2, 4) if t > .7 else 0; p = ekle(tek(-.8 * u + .6 * d), {"sasi": (-.42 * u + .06 * d, 0, 0), "sasi.p": (0, .16 * u - .24 * d, .16 * u + .03 * j), "kasa": (.05 * j, 0, 0), "komur.p": (0, 0, .07 * max(0, j)), "goz.s": 1 + .3 * u, "zincir": (.4 * u, 0, 0), "fener": (.8 * u - .8 * d, 0, 0)})
        for k in range(3): p[f"parca{k}.p"] = (0, 0, .16 * max(0, j) * (1 + k * .3))
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.75 * u + .25 * d, -s * .25 * u, 0); p["on_" + n] = (-.55 * u + .25 * d, 0, 0); p["el_" + n] = (-.7 * u + .4 * d, 0, 0)
        return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 3, 2); return ekle(tek(-.4 * v), {"sasi.p": (0, .08 * v, 0), "kasa": (-.05 * v, .06 * j, .03 * v), "komur.p": (0, 0, .03 * v), "kol_sol": (-.25 * v, -.15 * v, 0), "kol_sag": (-.25 * v, .15 * v, 0), "el_sol": (-.4 * v, 0, 0), "el_sag": (-.4 * v, 0, 0), "fener": (.4 * v, .8 * j, 0), "goz.s": (1, 1, 1 - .85 * v), "parca0.p": (0, 0, .08 * v)})
    def ready(t):
        """1.0 sn: geri kurulur, eller kenara kenetlenir, tekerlekler yerinde deli gibi döner, bütün tahta titrer."""
        bk = key(t, (0, 0), (.35, 1)); sp = max(0, (t - .3) / .7); sh = sp * wave(t, 15); p = ekle(tek(-1.0 * bk + (T * 3 + 1.0) * sp ** 2), {"sasi.p": (.012 * sh, .24 * bk, .008 * abs(sh)), "sasi": (.05 * sp, 0, 0), "kasa": (.02 * sh, .015 * sh, 0), "komur.p": (0, 0, .015 * abs(sh)), "goz.s": 1 + .45 * sp, "fener": (-.3 * sp + .1 * sh, .4 * sh, 0), "fren": (.12 * sh, 0, 0), "zincir": (-.2 * bk, 0, .1 * sh)})
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (.10 * bk, s * .05 * bk, 0); p["on_" + n] = (.10 * bk + .02 * sh, 0, 0); p["el_" + n] = (.25 * bk, 0, 0)
        for k in range(3): p[f"parca{k}.p"] = (0, 0, .03 * sp * abs(wave(t, 13, k * .3)))
        return p
    def charge(t):
        """Tam tur, döngü: burun aşağı, eller öne uzanmış avını arar; zincir arkada havalanır."""
        s = wave(t, 2); p = ekle(tek(T * t), {"sasi": (.07 + .02 * s, .02 * wave(t), 0), "sasi.p": (0, 0, .02 + .02 * s), "kasa": (.02 * wave(t, 2, .2), .02 * wave(t, 1, .3), 0), "komur.p": (0, 0, .02 + .02 * wave(t, 3)), "goz.s": 1.3, "fener": (1.1 + .2 * s, .3 * wave(t), 0), "zincir": (.55 + .15 * s, 0, .2 * wave(t)), "zincir2": (.45 + .25 * wave(t, 2, -.2), 0, .3 * wave(t, 1, -.2)), "fren": (-.15, 0, 0)})
        for n, q, sg in (("sol", 0, 1), ("sag", .5, -1)): p["kol_" + n] = (-.35 + .08 * wave(t, 2, q), -sg * .12, 0); p["on_" + n] = (-.55 + .10 * wave(t, 2, q), 0, 0); p["el_" + n] = (-.55 + .2 * wave(t, 2, q + .2), 0, 0)
        for k in range(3): p[f"parca{k}.p"] = (0, 0, .05 * max(0, wave(t, 1, k * .33)))
        return p
    def stunned(t):
        """Duvara çarptı: arkası kalkar iner, tekerlek boşa döner, eller kenardan sarkar, gözler şaşı."""
        k = key(t, (0, 0), (.08, 1), (.26, 0)); e = 1 - key(t, (.65, 0), (1, 1)); w = wave(t, 3) * e; v = key(t, (0, 0), (.15, 1)) * (1 - key(t, (.85, 0), (1, 1)))
        p = ekle(tek(2.5 * T * t * (1 - t * .5)), {"sasi": (.34 * k, .06 * w, .10 * wave(t, 1.5) * e), "sasi.p": (.02 * w, .20 * v, .16 * k), "kasa": (0, .06 * wave(t, 3, .2) * e, 0), "komur.p": (0, 0, .10 * k), "goz.s": (1, 1, 1 - .7 * v), "goz": (0, .12 * w, 0), "fener": (.3 * w, .6 * w, 0), "fren": (.3 * k, 0, 0), "zincir": (.2 * w, 0, .3 * w)})
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (.35 * v, s * .15 * v, 0); p["on_" + n] = (.45 * v + .1 * w, 0, 0); p["el_" + n] = (-.6 * v + .2 * w, 0, 0)
        for q in range(3): p[f"parca{q}.p"] = (0, -.05 * k, .22 * k)
        return p
    def die(t):
        """Devrilir: yana yıkılır, kömür dökülür, buz bloğu öne kayıp açıkta kalır; eller sonunda bırakır, tekerlek dönmeyi sürdürür."""
        u = key(t, (0, 0), (.20, 1), (.36, 0)); f = key(t, (.16, 0), (.50, 1)); j = yay((t - .5) * 2, 2, 4) if t > .5 else 0; o = key(t, (.36, 0), (.75, 1)); sp = 1 - (1 - t) ** 2
        p = ekle(tek(T * 2.2 * sp), {"sasi": (.12 * u, 1.42 * f + .07 * j, .22 * f), "sasi.p": (-.25 * f, 0, .14 * u + .22 * f), "kasa": (0, .05 * j, 0), "komur": (0, .12 * o, 0), "komur.p": (0, 0, .24 * o), "buz.p": (-.10 * o, -.10 * o, .42 * o), "buz": (.2 * o, .9 * o, .4 * o), "goz.s": max(.02, 1 - 1.6 * f), "fener": (0, -1.2 * f, 0), "fren": (.4 * f, 0, 0), "zincir": (0, -1.1 * f, 0)})
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.35 * u - .10 * f, -.45 * o, 0); p["on_" + n] = (.2 * f, -.6 * o, 0); p["el_" + n] = (-.7 * o, -.3 * o, 0)
        for k, (x, y, z) in enumerate(((-.10, -.30, .34), (.30, -.22, .40), (-.25, .28, .30))): p[f"parca{k}.p"] = (x * o, y * o, z * o + .12 * max(0, j)); p[f"parca{k}"] = (1.4 * o, 1.0 * o, 0)
        return p
    for n, sec, f in (("idle", 3.0, idle), ("run", 1.3, run), ("attack", .75, attack), ("hit", .3, hit), ("die", 1.4, die), ("ready", 1.0, ready), ("charge", .40, charge), ("stunned", 1.5, stunned)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_085 import uret; uret()
