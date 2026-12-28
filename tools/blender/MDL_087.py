"""MDL_087 Pit Pony / Ocak Atı (ENM_024): yeraltında doğmuş, güneşi hiç görmemiş kısa bacaklı at. Seyisi gözbağına altın iplikle bir güneş işlemiş ki nasıl bir şey
olduğunu bilsin. Yeşil, bezin altından sızar. Koşum hamudunun iki boynuzu ve kopuk çeki zinciri hâlâ üstünde (çektiği vagon ENM_023'tür); sağrısında kumpanya damgası.
Yelesi ve kuyruğu donma yönüne yatık buz. Toynakları bastığı yeri dondurur: her ayağı kendi buz çizmesinin içinde.
Klipler: idle run attack hit die + leap (1.0 sn: çöker, sıçrar, .7'de yere değer) land (değdiği andan başlar). Atlas MDL_088 ile ortak: assets/textures/donuk_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *

def pony():
    COAT = kiragi(paint("a_post", "120d10", "46332f", "8c6b58", scale=2.2, stroke=(2.4, .8, 2.4), bump=.6, edge=.8, stain="24243e"), .7, yon=(-.5, .1, 1)); DARKC = kiragi(paint("a_burun", "0a080c", "241c20", "564648", scale=2.6, edge=.8), .5)
    LEATHER = paint("a_kosum", "150c0a", "57341f", "a87448", scale=2.4, edge=1.0, crack=.4); BRASS = paint("a_pirinc", "2a1a0c", "8a6028", "ecc070", scale=3, edge=1.0); IRON = paint("a_demir", "14161c", "4a505c", "aeb6c0", scale=2.6, edge=1.0, stain="8a4a22")
    BIND = paint("a_bez", "1a1a34", "3a3c68", "7c80ac", scale=2.4, stroke=(3, 3, .8), bump=.5, edge=.8); ICE = buz("a_buz"); MANE = buz("a_yele", "12305a", "6aa4c8", "f2fbff", crack=.3, scale=2.6)
    EYE = light("goz", "3dff9a")
    S = lambda p, n, w, g=1.0: damga(BIND, GUNES, p, n, (0, .7, .7), w, w, .14, guc=g)
    S((0, -.745, 1.175), (0, -.62, .78), .235); damga(COAT, KUMPANYA, (.21, .36, .70), (1, .1, .25), (0, 0, 1), .22, .22, .12, guc=.8); damga(COAT, KUMPANYA, (-.21, .36, .70), (-1, .1, .25), (0, 0, 1), .22, .22, .12, guc=.8)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .30, .62)), "gogus": ("govde", (0, -.12, .66)), "boyun": ("gogus", (0, -.32, .78)), "kafa": ("boyun", (0, -.58, 1.12)), "cene": ("kafa", (0, -.68, 1.00)), "goz": ("kafa", (0, -.74, 1.09)), "yele": ("boyun", (0, -.42, 1.02)), "kuyruk": ("govde", (0, .52, .74)), "kuyruk2": ("kuyruk", (.16, .74, .66)), "bez": ("kafa", (-.10, -.60, 1.10))}
    for n, s in (("sol", 1), ("sag", -1)):
        bones["zin_" + n] = ("gogus", (s * .24, -.22, .62)); bones["zuc_" + n] = ("zin_" + n, (s * .30, .30, .48))
        for f, y in (("o", -.25), ("a", .38)): bones[f"but_{f}{n}"] = ("gogus" if f == "o" else "govde", (s * .13, y, .56)); bones[f"diz_{f}{n}"] = (f"but_{f}{n}", (s * .15, y - (.03 if f == "o" else -.05), .30)); bones[f"ayak_{f}{n}"] = (f"diz_{f}{n}", (s * .15, y, .13))
    b = Beden("MDL_087", bones)
    b.koy(put(tube([(V((0, .53, .68)), .10), (V((0, .43, .67)), .205), (V((0, .20, .635)), .225), (V((0, -.05, .625)), .235), (V((0, -.26, .67)), .215), (V((0, -.40, .74)), .13)], COAT, 9, .008), scale=(1.06, 1, 1)), chain(["govde", "gogus"], .16))
    b.koy(tube([(V((0, -.24, .74)), .185), (V((0, -.42, .92)), .15), (V((0, -.56, 1.08)), .115), (V((0, -.60, 1.17)), .07)], COAT, 8, .006), chain(["gogus", "boyun", "kafa"], .09))
    # Baş: uzun, uysal; burnu koyu, dudağı buz
    b.koy(tube([(V((0, -.52, 1.12)), .07), (V((0, -.64, 1.10)), .118), (V((0, -.80, .98)), .092), (V((0, -.93, .86)), .072)], COAT, 7, .004), "kafa"); b.koy(put(orb(.088, DARKC, 2, .004, scale=(.98, 1.0, .85)), (0, -.955, .835)), "kafa")
    b.koy(tube([(V((0, -.66, .985)), .062), (V((0, -.82, .865)), .048), (V((0, -.92, .775)), .042)], DARKC, 5), "cene")
    for s in (-1, 1): b.koy(diken((s * .062, -.57, 1.19), (s * .10, -.56, 1.36), .045, COAT, 4, .4), "kafa"); b.koy(put(orb(.018, IRON, 1, 0), (s * .042, -1.022, .86)), "kafa")
    for x, l in ((-.02, .12), (.03, .17)): b.koy(diken((x, -.90, .775), (x + l * .6, -.90, .775 - l), .024, ICE, 3), "cene")
    # Gözbağı: alnın üstünden geçen geniş bez, güneş işlemesi kameraya bakar; altından yeşil sızar
    R0 = lambda a, y, z, r: V((math.sin(a) * r * 1.04, y, z + math.cos(a) * r)); rows = []
    for y, z, r in ((-.655, 1.095, .135), (-.735, 1.035, .130), (-.80, .985, .112)): rows.append([R0(a, y, z, r) + V((0, -.03 * math.cos(a), 0)) for a in (-2.1, -1.35, -.65, 0, .65, 1.35, 2.1)])
    b.koy(yaprak(rows, BIND, .008), "kafa")
    for s in (-1, 1): b.isi(put(orb(.030, EYE, 1, 0, scale=(.5, 1.5, .8)), (s * .108, -.800, .985), (.6, 0, s * .15)), "goz")
    for l, dz in ((.26, .05), (.20, -.07)): p = V((.125, -.60, 1.07)); q = V((l, .07, dz)); b.koy(ikiyuz([p + V((0, 0, .035)), p + q + V((0, 0, .055)), p + q * 1.08 - V((0, 0, .02)), p - V((0, 0, .03))], BIND), "bez")
    # Yele: buz; hepsi aynı yöne
    for k, t in enumerate((0, .16, .32, .48, .64, .80, .96)): p = V((0, -.22, .92)).lerp(V((0, -.56, 1.19)), t); l = .30 - .08 * abs(t - .45) + R(-.03, .03); b.koy(diken(p, p + V((l * .72, .10, l * (.55 - .5 * (k % 2)))), .062, MANE, 4), "yele")
    b.koy(diken((0, -.60, 1.19), (.09, -.74, 1.21), .045, MANE, 4), "yele")
    tl = [(V((0, .50, .75)), .055), (V((.06, .64, .76)), .075), (V((.17, .77, .66)), .07), (V((.31, .86, .56)), .05)]; b.koy(tube(tl, MANE, 5, .01), chain(["kuyruk", "kuyruk2"], .06))
    for a, z in ((.0, .10), (.06, -.02), (.10, -.12)): b.koy(diken((.28, .84, .57 + z * .4), (.44 + a, .90, .53 + z), .035, MANE, 3), "kuyruk2")
    # Hamut: koca deri simit, iki pirinç boynuz
    n = V((0, -.80, .60)); m = yonel((0, -.30, .77), n); b.koy(tr(tube([(V((math.cos(a) * .215, math.sin(a) * .245, 0)), .060) for a in [math.tau * k / 9 for k in range(10)]], LEATHER, 5), m), "gogus")
    for s in (-1, 1): b.koy(tr(tube([(V((s * .20, -.10, -.045)), .026), (V((s * .17, .17, -.055)), .028), (V((s * .11, .33, -.05)), .024), (V((s * .15, .42, -.03)), .008)], BRASS, 4), m), "gogus")
    b.koy(tube([(V((math.sin(a) * .247, .02, .625 + math.cos(a) * .240)), .024) for a in [math.tau * k / 9 for k in range(10)]], LEATHER, 4), "gogus"); b.koy(put(block((.20, .16, .07), LEATHER, 0, 0, 0), (0, .02, .875)), "gogus"); b.koy(tube([(V((-.07, .02, .90)), .014), (V((0, .02, .97)), .014), (V((.07, .02, .90)), .014)], BRASS, 3), "gogus")
    for nm, s in (("sol", 1), ("sag", -1)): # Çeki zinciri: arkada kopuk
        pts = [V((s * .24, -.22, .62)), V((s * .275, -.06, .56)), V((s * .285, .12, .53)), V((s * .295, .30, .48)), V((s * .31, .48, .34)), V((s * (.34 if s > 0 else .30), .62, .16))][:6 if s > 0 else 5]
        for k, (p, q) in enumerate(zip(pts, pts[1:])): x = V((0, 0, .030)) if k % 2 else V((s * .020, 0, 0)); b.koy(tube([(p - (q - p) * .08, .015), ((p + q) / 2 + x, .019), (q + (q - p) * .08, .015)], IRON, 3), "zin_" + nm if k < 3 else "zuc_" + nm)
    for nm, s in (("sol", 1), ("sag", -1)):
        for f, y in (("o", -.25), ("a", .38)):
            K, A_ = V(bones[f"diz_{f}{nm}"][1]), V(bones[f"ayak_{f}{nm}"][1]); H = V((s * .12, y, .60)); b.koy(tube([(H, .125 if f == "a" else .105), (K, .070), (A_, .055), (A_ + V((0, 0, -.06)), .07)], COAT, 6, .004), chain([f"but_{f}{nm}", f"diz_{f}{nm}", f"ayak_{f}{nm}"], .06))
            b.koy(put(lathe([(.090, 0), (.062, .10)], DARKC, 6, 0), A_ - V((0, .01, .13))), f"ayak_{f}{nm}")
            for k in range(4): a = math.tau * k / 4 + .5; p = A_ + V((math.cos(a) * .075, math.sin(a) * .075 - .01, -.13)); b.koy(diken(p, p + V((math.cos(a) * .05 + .03, math.sin(a) * .05, R(.09, .20))), .050, ICE, 3), f"ayak_{f}{nm}")
    L4 = ("osol", "asag", "osag", "asol")
    def bacak(p, k, but, diz, ayak): p["but_" + k] = (but, 0, 0); p["diz_" + k] = (diz, 0, 0); p["ayak_" + k] = (ayak, 0, 0)
    def idle(t):
        """Kör baş ışığı arar gibi kalkar, sola sağa koklar; ön ayağıyla buzu eşeler, kulaklı baş düşer."""
        s = wave(t, 2); up = key(t, (.05, 0), (.20, 1), (.45, 1), (.55, 0)); lk = wave(t, 1.0, 0) * up; pw = max(0, wave(t, 5)) * key(t, (.60, 0), (.66, 1), (.88, 1), (.94, 0))
        p = {"govde.p": (0, 0, .008 * s), "gogus": (.015 * s, 0, 0), "gogus.s": (1 + .02 * s, 1, 1 + .015 * s), "boyun": (.18 - .42 * up + .03 * s, 0, .20 * lk), "kafa": (.10 - .22 * up + .05 * wave(t, 6) * up, .10 * lk, .30 * lk), "cene": (.10 * max(0, wave(t, 6)) * up, 0, 0), "yele": (0, .03 * s, 0), "bez": (0, .12 * wave(t, 2, -.2), .1 * s), "kuyruk": (0, .10 * wave(t, 1, .2), .16 * wave(t)), "kuyruk2": (0, 0, .18 * wave(t, 1, -.15)), "zin_sol": (.02 * s, 0, 0), "zuc_sol": (.10 * wave(t, 2, -.2), 0, .05 * s), "zuc_sag": (.10 * wave(t, 2, -.3), 0, 0)}
        bacak(p, "osag", -.45 * pw, .75 * pw, .35 * pw); return p
    def run(t):
        """Kısa bacaklı, ağır tırıs: karşı ayaklar birlikte; zincirler gövdeyi döver."""
        h = abs(wave(t)); p = {"govde.p": (0, 0, .07 * h - .03), "govde": (.05 * wave(t, 2, .1), .04 * wave(t), 0), "gogus": (-.06 * wave(t, 2, .1), 0, .05 * wave(t)), "boyun": (.10 + .10 * wave(t, 2, .05), 0, 0), "kafa": (.05 + .10 * wave(t, 2, -.1), 0, .05 * wave(t)), "yele": (0, .10 * wave(t, 2, -.2), 0), "bez": (.0, .3 * wave(t, 2, -.2), .25), "kuyruk": (.35, .1 * wave(t), .15 * wave(t, 1, -.1)), "kuyruk2": (.15 * wave(t, 2, -.2), 0, .2 * wave(t, 1, -.2))}
        for n in ("sol", "sag"): p["zin_" + n] = (.10 * wave(t, 2, -.15), 0, 0); p["zuc_" + n] = (.35 + .30 * wave(t, 2, -.3), 0, .15 * wave(t))
        for k, q in zip(L4, (0, 0, .5, .5)): s = wave(t, 1, q); up = max(0, wave(t, 1, q + .25)); bacak(p, k, -.62 * s, (.95 if k[0] == "o" else -.75 + 1.4) * up, .5 * up)
        return p
    def saha(u):
        p = {"govde": (-.62 * u, 0, 0), "govde.p": (0, .06 * u, .02 * u), "boyun": (.30 * u, 0, 0), "kafa": (.45 * u, 0, 0), "cene": (.3 * u, 0, 0), "kuyruk": (.5 * u, 0, 0)}; bacak(p, "asol", .62 * u, 0, 0); bacak(p, "asag", .62 * u, 0, 0); bacak(p, "osol", -.55 * u, 1.25 * u, .3 * u); bacak(p, "osag", -.30 * u, 1.35 * u, .3 * u); return p
    def attack(t):
        """Şahlanır, iki buz toynağı birden iner; başı darbeyle düşer."""
        u = key(t, (0, 0), (.45, 1), (.58, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .8), (1, 0)); j = yay((t - .7) * 3, 2, 4) if t > .7 else 0
        p = saha(u); return ekle(p, {"govde.p": (0, -.10 * d, -.06 * d), "govde": (.10 * d, 0, 0), "boyun": (.35 * d + .08 * j, 0, 0), "kafa": (.15 * d, 0, 0), "but_osol": (-.15 * d, 0, 0), "but_osag": (-.05 * d, 0, 0), "yele": (0, .3 * j, 0), "zuc_sol": (.5 * u - .5 * d, 0, 0), "zuc_sag": (.5 * u - .5 * d, 0, 0), "bez": (0, .5 * j, .2 * u)})
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); p = {"govde.p": (0, .11 * v, -.02 * v), "govde": (-.08 * v, .08 * v, .10 * v), "boyun": (-.35 * v, .1 * v, .30 * v), "kafa": (-.30 * v, .2 * v, .2 * v), "cene": (.4 * v, 0, 0), "yele": (0, .3 * v, 0), "bez": (0, .6 * v, 0), "kuyruk": (.3 * v, 0, .3 * v), "goz.s": (1, 1.1, 1 - .7 * v)}; bacak(p, "osol", -.30 * v, .3 * v, 0); bacak(p, "asag", -.20 * v, .2 * v, 0); return p
    def comel(c):
        p = {"govde.p": (0, .10 * c, -.17 * c), "boyun": (.25 * c, 0, 0), "kafa": (-.10 * c, 0, 0)}
        for k in L4: o = k[0] == "o"; bacak(p, k, (-.70 if o else -.75) * c, (1.25 if o else 1.35) * c, (-.55 if o else -.60) * c)
        return p
    def leap(t):
        """1.0 sn; .7'de toynaklar buza değer: çömelir, titrer (uyarı), arka ayaklarla patlar, havada ön ayaklarını toplar, dört ayak birden iner. Yükseklik kliptedir; ileri yol koddadır."""
        c = key(t, (0, 0), (.30, 1), (.38, 1.08), (.46, 0)); a = key(t, (.40, 0), (.50, 1), (.60, 1), (.70, 0)); hgt = max(0, math.sin(math.pi * min(1, max(0, (t - .42) / .28)))); d = key(t, (.63, 0), (.72, 1), (1, .55)); sh = .012 * wave(t, 20) * c
        p = ekle(comel(c), comel(.75 * d), {"govde.p": (sh, 0, .62 * hgt), "govde": (-.30 * a * (1 - key(t, (.52, 0), (.68, 1.5))), 0, 0), "boyun": (-.25 * a + .30 * d, 0, 0), "kafa": (-.15 * a, 0, 0), "yele": (0, -.15 * a + .2 * d, 0), "bez": (0, 0, .4 * a), "kuyruk": (.6 * a - .3 * d, 0, 0), "zuc_sol": (.7 * a, 0, 0), "zuc_sag": (.7 * a, 0, 0)})
        for k in L4: o = k[0] == "o"; p = ekle(p, {"but_" + k: ((-1.0 if o else .75) * a, 0, 0), "diz_" + k: ((1.0 if o else .25) * a, 0, 0), "ayak_" + k: ((.3 if o else .5) * a, 0, 0)})
        return p
    def land(t):
        """Leap'in bittiği yerden: ayakları iki yana kayar, buz çatırdar, silkinip doğrulur."""
        d = .55 * (1 - key(t, (.15, 0), (1, 1))) / .55; j = yay(t, 2.5, 4); sk = wave(t, 5) * key(t, (.45, 0), (.6, 1), (.9, 0))
        return ekle(comel(.55 * .75 * d), {"govde": (0, .05 * j, 0), "govde.p": (0, 0, -.04 * abs(j)), "boyun": (.165 * d + .12 * j, .12 * sk, .15 * sk), "kafa": (.1 * j, .2 * sk, .2 * sk), "yele": (0, .11 * d + .3 * sk, 0), "bez": (0, .4 * sk, 0), "kuyruk": (-.16 * d, 0, .3 * sk), "zuc_sol": (.4 * j, 0, 0), "zuc_sag": (-.4 * j, 0, 0), "but_osol": (0, -.10 * d, 0), "but_osag": (0, .10 * d, 0), "but_asol": (0, -.10 * d, 0), "but_asag": (0, .10 * d, 0)})
    def die(t):
        """Acele etmez: ön dizlerinin üstüne çöker, başını bir kez ışığa kaldırır, sonra yavaşça yan yatar; zincirler susar."""
        k = key(t, (0, 0), (.25, 1)); up = key(t, (.22, 0), (.36, 1), (.46, 1), (.62, 0)); f = key(t, (.46, 0), (.80, 1)); j = yay((t - .8) * 3, 1.5, 4) if t > .8 else 0; k2 = key(t, (.40, 0), (.62, 1))
        p = {"govde.p": (-.10 * f, 0, -.13 * k - .14 * k2 - .10 * f + .015 * abs(j)), "govde": (.26 * k * (1 - k2), 1.28 * f, 0), "gogus": (0, .10 * f, 0), "boyun": (.25 * k - .75 * up + .15 * f, .05 * f, .10 * f), "kafa": (-.35 * up + .1 * f, .10 * f, 0), "cene": (.12 * f, 0, 0), "kuyruk": (-.1 * f, 0, .3 * f), "goz.s": max(.02, 1 - 1.3 * f), "zuc_sol": (.0, -.8 * f, 0), "zuc_sag": (0, -.6 * f, 0), "bez": (0, -.8 * f, 0)}
        bacak(p, "osol", -.85 * k + .55 * f, 1.9 * k - 1.2 * f, .4 * k); bacak(p, "osag", -.70 * k + .30 * f, 1.8 * k - .9 * f, .4 * k); bacak(p, "asol", -.75 * k2 + .55 * f, 1.4 * k2 - 1.1 * f, -.4 * k2); bacak(p, "asag", -.70 * k2 + .30 * f, 1.4 * k2 - .8 * f, -.4 * k2); return p
    for n, sec, f in (("idle", 4.0, idle), ("run", .6, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 2.0, die), ("leap", 1.0, leap), ("land", .6, land)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_088 import sister
    reset(87); pisir("donuk", [pony(), sister()])
if __name__ == "__main__": uret()
