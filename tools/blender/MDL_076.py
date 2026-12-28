"""MDL_076 Lost Pigeon / Yitik Güvercin (ENM_013): adresi bulamayan posta güvercini. Yıllardır uçuyor: sırtındaki kolide mantar bitmiş,
dökülen tüylerinin yerine taşıdığı mektupları takmış (sol kanat ucu ve kuyruk kâğıttır). Bacağında zarf tüpü, göğsünde "LOST" damgası.
Klipler: idle (asılı uçuş) run attack hit die + circle (ışığın çevresinde yatık süzülüş, döngü). Atlas MDL_078 ile ortak: assets/textures/mektuplu_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *
Z = 1.25

def pigeon():
    BODY = paint("g_govde", "23242f", "5d6474", "a4aebb", scale=2.6, stroke=(2.4, .8, 2.4), bump=.6, edge=.7, moss=.42, moss_color="3f7a56", stain="4a3a6a")
    NECK = paint("g_boyun", "12303a", "2f6a6c", "8a78a8", scale=3.4, stroke=(2, 2, .8), bump=.5, edge=.8, stain="6a3a80")
    FEATH = paint("g_tuy", "191a24", "4c5264", "98a4b4", scale=2.4, stroke=(.5, 3.2, 1), bump=.7, edge=1.0, moss=.16, moss_color="3f7a56")
    TIP = paint("g_uc", "0e0e16", "2a2c3a", "6a7284", scale=2.4, stroke=(.6, 3, 1), bump=.6, edge=1.0)
    PAPER = paint("g_kagit", "7a694c", "c8b68e", "f0e4c0", scale=2.0, edge=.7, bump=.2, stain="6a5a78")
    BEAK = paint("g_gaga", "3a2a2a", "8a6a50", "d8b88a", scale=3, edge=.7); LEG = paint("g_bacak", "3a1c20", "8a4a4a", "c88a7a", scale=4, edge=.5)
    BRASS = paint("g_pirinc", "2a2010", "8a6a30", "e0bc6a", scale=2.4, edge=1.0); DARK = paint("g_kara", "050409", "0c0a14", "191524", edge=.1)
    BOX = paint("g_koli", "3a2818", "80603c", "b48e5c", scale=2.2, stroke=(1, 3, 1), edge=.9, moss=.3, moss_color="3f7a56"); ROPE = paint("g_ip", "3a2c1c", "8a7048", "cdb684", scale=4, edge=.5)
    CAP = sapka(paint("g_mantar", "10203c", "3a5c88", "94bcd4", scale=2.2, edge=.7), kenar=.6, damar=.5, solungac=14); FLESH = paint("g_sap", "5c4a5c", "b7a3a0", "efe0c8", scale=3, edge=.6); EYE = light("goz", "3dff9a")
    damga(BODY, HALKA, (0, -.36, Z + .02), (0, -.9, .35), (0, 0, 1), .3, .3, .2, guc=.8)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, Z)), "boyun": ("govde", (0, -.26, Z + .13)), "kafa": ("boyun", (0, -.38, Z + .36)), "gaga": ("kafa", (0, -.5, Z + .35)), "kuyruk": ("govde", (0, .36, Z + .02)), "bacak": ("govde", (0, .02, Z - .2)), "tup": ("bacak", (-.09, .05, Z - .44)), "mantar": ("govde", (0, .1, Z + .42))}
    for n, s in (("sol", 1), ("sag", -1)): bones["kan_" + n] = ("govde", (s * .16, -.08, Z + .14)); bones["dir_" + n] = ("kan_" + n, (s * .52, -.12, Z + .17)); bones["uc_" + n] = ("dir_" + n, (s * .84, -.04, Z + .15))
    b = Beden("MDL_076", bones)
    b.koy(tube([(V((0, .46, Z + .03)), .06), (V((0, .30, Z + .02)), .17), (V((0, .08, Z)), .255), (V((0, -.14, Z + .01)), .27), (V((0, -.30, Z + .08)), .20), (V((0, -.36, Z + .16)), .13)], BODY, 9, .01), "govde")
    b.koy(tube([(V((0, -.24, Z + .08)), .20), (V((0, -.33, Z + .22)), .14), (V((0, -.37, Z + .34)), .115)], NECK, 8, .006), chain(["govde", "boyun", "kafa"], .08))
    b.koy(put(orb(.135, BODY, 2, .008, scale=(.92, 1.08, .95)), (0, -.41, Z + .41)), "kafa")
    b.koy(tube([(V((0, -.52, Z + .41)), .05), (V((0, -.61, Z + .38)), .028), (V((0, -.67, Z + .32)), .004)], BEAK, 5), "kafa"); b.koy(tube([(V((0, -.51, Z + .355)), .035), (V((0, -.61, Z + .325)), .004)], BEAK, 4), "gaga"); b.koy(put(orb(.045, FLESH, 1, .0), (0, -.545, Z + .445)), "kafa")
    for s in (-1, 1):
        b.koy(put(orb(.068, DARK, 1, 0, scale=(.5, 1, 1)), (s * .103, -.45, Z + .44), (0, 0, -s * .35)), "kafa"); b.isi(put(orb(.046, EYE, 2, 0, scale=(.5, 1, 1)), (s * .124, -.465, Z + .447), (0, 0, -s * .35)), "kafa")
        b.koy(tube([(V((s * .05, -.36, Z + .52)), .02), (V((s * .11, -.29, Z + .57)), .004)], NECK, 3), "kafa") # Dağınık tepe tüyü
    def feather(root, way, l, w, mat, up=V((0, 0, 1))):
        """Tüy ya da mektup: iki yüzlü, uca doğru genişleyip kesilen yaprak."""
        r, d = V(root), V(way).normalized(); q = d.cross(up).normalized()
        if mat is PAPER: pts = [r - q * w * .5, r + q * w * .5, r + d * l * .96 + q * w * .55, r + d * l - q * w * .5]
        else: pts = [r - q * w * .35, r + q * w * .35, r + d * l * .8 + q * w * .55, r + d * l, r + d * l * .86 - q * w * .5]
        return levha(pts, mat, up * .007, up * -.007)
    for n, s in (("sol", 1), ("sag", -1)):
        # Kol: omuzdan uca; ön kenar kalın, arka kenar testere gibi tüylü
        rows = [[V((s * .10, -.20, Z + .13)), V((s * .11, .02, Z + .16)), V((s * .12, .28, Z + .10))], [V((s * .32, -.27, Z + .17)), V((s * .33, .0, Z + .19)), V((s * .30, .34, Z + .11))], [V((s * .52, -.27, Z + .18)), V((s * .54, -.02, Z + .19)), V((s * .50, .30, Z + .12))], [V((s * .72, -.22, Z + .17)), V((s * .73, .0, Z + .17)), V((s * .70, .28, Z + .12))], [V((s * .88, -.13, Z + .15)), V((s * .88, .0, Z + .15)), V((s * .84, .20, Z + .12))]]
        b.koy(yaprak(rows if s > 0 else [r[::-1] for r in rows], FEATH, .014), chain(["govde", "kan_" + n, "dir_" + n, "uc_" + n], .07))
        for k in range(4): # Arka örtü tüyleri
            x = .20 + k * .17; b.koy(feather((s * x, .22, Z + .115), (s * (.10 + k * .05), 1, -.05), .24 - .015 * k, .15, TIP), ("kan_" if x < .5 else "dir_") + n)
        for k in range(5): # El tüyleri; solda üçü mektuptur
            a = -.30 + k * .32; paper = s > 0 and k in (1, 2, 4); b.koy(feather((s * (.84 - .02 * k), -.10 + k * .075, Z + .145 - .004 * k), (s * math.cos(a), math.sin(a), 0), (.50 - .045 * k) * (.92 if paper else 1), .19 if paper else .13, PAPER if paper else TIP), "uc_" + n)
    damga(PAPER, ZARF, (1.12, .06, Z + .14), (0, 0, 1), (0, 1, 0), .5, .5, .2, don=.35); damga(FEATH, IADE, (-.52, .0, Z + .18), (0, 0, 1), (0, 1, 0), .34, .34, .2, guc=.75, don=.2)
    for k in range(5): a = (k - 2) * .24; b.koy(feather((math.sin(a) * .05, .38, Z + .035 - .004 * abs(k - 2)), (math.sin(a), math.cos(a), -.05), .42 - .02 * abs(k - 2), .17 if k in (1, 3) else .13, PAPER if k in (1, 3) else TIP), "kuyruk")
    damga(PAPER, EL_YAZISI, (0, .68, Z + .02), (0, 0, 1), (0, 1, 0), .46, .3, .1, guc=.8)
    for s in (-1, 1):
        b.koy(tube([(V((s * .09, .03, Z - .20)), .045), (V((s * .09, .07, Z - .34)), .018), (V((s * .09, .03, Z - .50)), .018)], LEG, 4), "bacak")
        for q in (-1, 0, 1): b.koy(tube([(V((s * .09, .03, Z - .50)), .015), (V((s * .09 + q * .06, -.06 - .02 * (q == 0), Z - .53)), .003)], LEG, 3), "bacak")
    # Zarf tüpü: kapağı açılmış, mektubun ucu sarkıyor
    b.koy(put(lathe([(.045, -.08), (.05, -.06), (.05, .06), (.045, .08)], BRASS, 7, 0), (-.13, .05, Z - .42), (.25, .15, 0)), "bacak"); b.koy(yaprak([[(-.19, .06, Z - .47), (-.07, .06, Z - .47)], [(-.20, .10, Z - .60), (-.08, .09, Z - .61)], [(-.18, .16, Z - .72), (-.07, .14, Z - .74)]], PAPER, .005), "tup")
    # Sırtındaki koli ve kayışları; kapağından mantar
    b.koy(put(block((.27, .26, .19), BOX, .008, 0, .015), (0, .08, Z + .33), (-.08, 0, .06)), "govde"); damga(BOX, ARMA, (0, .08, Z + .43), (0, 0, 1), (0, 1, 0), .2, .2, .08)
    for x in (-.075, .075): b.koy(tube([(V((x * .6, -.33, Z + .02)), .016), (V((x * 1.4, -.22, Z + .24)), .016), (V((x, -.05, Z + .435)), .014), (V((x, .21, Z + .425)), .014), (V((x, .25, Z + .16)), .016)], ROPE, 3), "govde")
    for x, y, r, h in ((.10, .13, .10, .14), (-.09, .16, .075, .09), (.01, .22, .055, .06)): p = V((x, y, Z + .40)); b.koy(tube([(p, r * .3), (p + V((x * .3, .01, h)), r * .24)], FLESH, 4), "mantar"); b.koy(put(kap(r, r * .7, CAP, 7, .05, halka=(.6,), alt=()), p + V((x * .3, .01, h - .005)), (.1, x * 2, 0)), "mantar")
    def wings(a, lag, tip, sweep=0.0):
        """a: kanat yüksekliği (+ yukarı); dirsek ve uç geriden gelir."""
        p = {}
        for n, s in (("sol", 1), ("sag", -1)): p["kan_" + n] = (0, -s * a, s * sweep); p["dir_" + n] = (0, -s * lag, s * sweep * .6); p["uc_" + n] = (0, -s * tip, s * sweep * .8)
        return p
    def flap(t, n, amp): return wings(.12 + amp * wave(t, n), amp * .55 * wave(t, n, -.14), amp * .75 * wave(t, n, -.24))
    def idle(t):
        """Asılı kalır, başını yana eğip adres arar; sarkan mektup rüzgârda döner."""
        p = flap(t, 4, .62); look = key(t, (0, 0), (.12, 1), (.42, 1), (.52, -1), (.86, -1), (1, 0)); p.update({"govde.p": (0, 0, .05 * wave(t) - .035 * wave(t, 4, .05)), "govde": (-.30, .05 * look, .08 * look), "boyun": (.22, 0, .25 * look), "kafa": (.12, .38 * look, .2 * look), "kuyruk": (.22 + .10 * wave(t, 4, -.2), 0, 0), "bacak": (.35 + .08 * wave(t, 2), 0, 0), "tup": (-.2 + .25 * wave(t, 2, -.2), .2 * wave(t, 1), 0), "mantar": (.08 * wave(t, 4, -.2), 0, 0)}); return p
    def run(t):
        """İleri uçuş: gövde yatık, baş güvercin gibi vuruşla ileri geri gider."""
        p = flap(t, 1, .85); b_ = wave(t, 1, .05); p.update({"govde.p": (0, 0, -.07 * b_), "govde": (.10 + .05 * b_, 0, 0), "boyun": (.30 - .18 * wave(t, 1, .1), 0, 0), "kafa": (-.25 + .16 * wave(t, 1, .1), 0, 0), "kafa.p": (0, -.05 * wave(t, 1, .1), 0), "kuyruk": (.05 + .16 * wave(t, 1, -.2), 0, 0), "bacak": (1.0 + .06 * b_, 0, 0), "tup": (.5 + .25 * wave(t, 1, -.3), 0, 0), "mantar": (.12 * wave(t, 1, -.2), 0, 0)}); return p
    def circle(t):
        """Işığın çevresinde: içe yatar, kanatlar gergin, bir kez çırpıp süzülür; gözü hep ışıkta (sola)."""
        g = key(t, (0, 0), (.1, 1), (.5, 1), (.6, 0)); f = (1 - g) * wave(t, 5); p = wings(.22 + .55 * f, -.10 + .3 * f, .16 + .35 * f); p.update({"govde.p": (0, 0, .06 * wave(t, 1, .2)), "govde": (.05, .52 + .06 * wave(t), 0), "boyun": (.1, -.25, .55), "kafa": (.1, -.15, .45), "kuyruk": (.05, .25, -.2), "bacak": (1.0, 0, 0), "tup": (.45 + .15 * wave(t, 3), .2, 0)}); return p
    def attack(t):
        """0-0.5 sn: dikilir, kanatlarını geriye gerer, göğsü şişer; 0.5 sn'de iki kanadı öne şaklatıp zarfı yollar; geri teper."""
        u = key(t, (0, 0), (.45, 1), (.56, 1.08), (.68, 0)); d = key(t, (.58, 0), (.68, 1), (.8, .7), (1, 0)); q = .06 * u * wave(t, 10); p = wings(.12 + 1.15 * u - .95 * d + q, .45 * u - .5 * d, .4 * u - .75 * d, -.25 * u + .55 * d)
        p.update({"govde.p": (0, .14 * u - .10 * d, .12 * u - .05 * d), "govde": (-.62 * u + .30 * d - .15 * (1 - u) * (1 - d), 0, 0), "govde.s": 1 + .06 * u, "boyun": (-.10 * u + .45 * d + .15, 0, 0), "kafa": (.35 * u - .35 * d, 0, 0), "gaga": (.55 * max(0, d), 0, 0), "kuyruk": (.5 * u - .3 * d, 0, 0), "bacak": (-.35 * u + .5 * d + .3, 0, 0), "tup": (-.5 * u + .8 * d, 0, 0)}); return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); p = wings(.12 + .75 * v, -.5 * v, .7 * v); p["dir_sag"] = (0, -.6 * v, 0); p.update({"govde.p": (0, .20 * v, -.12 * v), "govde": (-.6 * v - .1, .45 * v, .3 * v), "boyun": (-.4 * v, 0, 0), "kafa": (.5 * v, .4 * v, 0), "gaga": (.6 * v, 0, 0), "kuyruk": (.6 * v, 0, 0), "bacak": (-.5 * v, 0, 0), "tup": (.8 * v, .4 * v, 0)}); return p
    def die(t):
        """Son bir kez çırpar, burgu gibi düşer, yere çarpar, kanatlar bir an kalkıp örtü gibi iner; başı koliye yaslanır."""
        u = key(t, (0, 0), (.16, 1), (.3, 0)); f = key(t, (.16, 0), (.56, 1)) ** 1.7; j = key(t, (.56, 0), (.66, 1), (.84, 0)); r = key(t, (.5, 0), (.85, 1)); p = wings(.9 * u + .9 * f * (1 - r) + .35 * j - .20 * r, .5 * f * (1 - r) - .05 * r, .6 * f * (1 - r) - .02 * r, .15 * r)
        p.update({"govde.p": (0, 0, .15 * u - 1.05 * f + .07 * j), "govde": (.5 * f - .5 * r, .35 * f * (1 - r) + .10 * r, 5.6 * f), "boyun": (.5 * r, 0, .5 * r), "kafa": (.5 * r, .4 * r, .7 * r), "gaga": (.3 * r, 0, 0), "kuyruk": (.6 * f * (1 - r) - .05 * r, 0, 0), "bacak": (1.35 * f, 0, 0), "tup": (.0, 0, .5 * r), "mantar": (.4 * j, 0, 0), "mantar.s": 1 - .3 * r}); return p
    for n_, sec, f in (("idle", 2.0, idle), ("run", .433, run), ("attack", .8, attack), ("hit", .3, hit), ("die", 1.1, die), ("circle", 1.8, circle)): b.klip(n_, sec, f)
    return b.kapat()

def uret():
    from MDL_078 import voice
    reset(76); pisir("mektuplu", [pigeon(), voice()])
if __name__ == "__main__": uret()
