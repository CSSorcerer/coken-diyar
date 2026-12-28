"""MDL_098 Slag / Cüruf (ENM_034): ocağın dibinde kalan: erimiş vitrin camı, kömür ve yanmayı reddeden mürekkep. Kâğıt gitti, yazı kaldı; kabuğunda hâlâ kor hâlinde dolaşır ama artık
hiçbir dilde okunmaz. Sırtından ağzı mantarlı bir mürekkep hokkası, bir gözlük ve bir mektupluk kapağı çıkar: hepsi birilerinindi. Baştan beri iki yarıdır, her yarının kendi gözü vardır;
ölünce bu yüzden ikiye bölünür (`sol`, `sag`), aralarındaki kor `kor` kemiğidir.
Klipler: idle run attack hit die (çekirdek soğur, cam olur) split (.7 sn; iki yarı ayrılır, arada cam iplikler gerilip kopar). Atlas MDL_099 ile ortak: assets/textures/curuf_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

def slag():
    CRUST = curuf("c_kabuk", olcek=4.2, kalin=.055); GLASS = paint("c_cam", "06100e", "1c4a44", "8ad8c4", scale=2.4, stroke=(2.4, 2.4, .4), edge=1.0, bump=.3, stain="20204a"); HOT = curuf("c_kor", "3a0e06", "8a2c0a", "e08028", olcek=7.0, kalin=.12); INKB = paint("c_hokka", "05060c", "16203a", "6c80b0", scale=3, edge=1.0, bump=.2); BRASS = paint("c_pirinc", "2a1a0c", "8a6028", "ecc070", scale=3, edge=1.0, stain="1c3a34"); CORK = paint("c_mantar", "3a2414", "8c6440", "d0a878", scale=4, edge=.6)
    EYE, FIRE, CORE = light("goz", "3dff9a"), light("alev", "ff7a22"), light("oz", "ffd890")
    damga(CRUST, KOR_YAZI, (0, -.3, .42), (0, -1, .55), (0, 0, 1), .62, .60, .5, guc=.95)
    b = Beden("MDL_098", {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .05, .10)), "sol": ("govde", (.20, .04, .28)), "sag": ("govde", (-.20, .04, .28)), "tepe_sol": ("sol", (.17, .06, .62)), "tepe_sag": ("sag", (-.18, .04, .54)), "goz_sol": ("tepe_sol", (.14, -.22, .66)), "goz_sag": ("tepe_sag", (-.20, -.25, .54)), "kor": ("govde", (0, -.10, .34)), "iplik": ("govde", (0, -.05, .45)),
        "kol_sol": ("sol", (.40, .0, .46)), "on_sol": ("kol_sol", (.66, -.10, .36)), "kol_sag": ("sag", (-.38, .0, .42)), "on_sag": ("kol_sag", (-.66, -.12, .34)), "etek_sol": ("kok", (.22, 0, .04)), "etek_sag": ("kok", (-.22, 0, .04)), "hokka": ("tepe_sol", (.20, .16, .80))}); K = b.koy
    # Taban: hâlâ akan kor etek
    for n, s in (("etek_sol", 1), ("etek_sag", -1)):
        K(put(tube([(V((0, 0, .004)), .44), (V((0, 0, .06)), .37), (V((0, .02, .16)), .24)], HOT, 9, .025), (s * .20, .02, 0), (0, 0, s), (1.0, 1.06, 1)), n)
        for a, l in ((s * .5, .20), (s * 1.6, .24), (s * 2.6, .18)): p = V((s * .20 + math.sin(a) * .34, .02 - math.cos(a) * .36, .02)); K(diken(p, p + V((math.sin(a) * l, -math.cos(a) * l, -.012)), .085, HOT, 5), n)
    # İki kütle ve tepeleri
    K(put(orb(.36, CRUST, 2, .06, 3.2, scale=(.92, .92, .86)), (.19, .05, .32)), "sol"); K(put(orb(.33, CRUST, 1, .05, 3.2, scale=(.95, .95, .82)), (-.21, .04, .28)), "sag")
    K(put(orb(.245, CRUST, 1, .04, 4, scale=(1, .95, 1.05)), (.15, .02, .64)), "tepe_sol"); K(put(orb(.205, CRUST, 1, .035, 4, scale=(1.05, 1, .95)), (-.19, -.02, .53)), "tepe_sag")
    # Kor: iki yarının arasında
    b.isi(put(orb(.17, FIRE, 1, .02, scale=(.75, .9, 1.35)), (-.01, -.12, .38)), "kor"); b.isi(put(orb(.085, CORE, 1, 0, scale=(.7, .7, 1.4)), (-.01, -.245, .38)), "kor")
    for z, y, r in ((.30, -.26, .020), (.44, -.24, .024), (.58, -.14, .018), (.50, .12, .022)): K(tube([(V((-.22, y + .05, z - .02)), r * 1.8), (V((-.02, y - .02, z - .05)), r * .6), (V((.22, y + .05, z + .03)), r * 1.8)], GLASS, 4), "iplik")
    # Gözler: her yarıda bir tane, cam göz çukurunda
    for bn, p, r in (("goz_sol", V((.13, -.215, .665)), .070), ("goz_sag", V((-.20, -.225, .545)), .056)):
        b.isi(put(orb(r, EYE, 1, 0, scale=(1, .6, .8)), p), bn); K(tube([(p + V((math.cos(a) * r * 1.25, .015, math.sin(a) * r * 1.05)), r * .34) for a in [math.tau * k / 6 for k in range(7)]], GLASS, 4), bn.replace("goz", "tepe"))
    # Cam dikenler: düşerken donmuş vitrin; kırıkları geriye ve yana
    for bn, p, d, r in (("tepe_sol", (.24, .08, .78), (.16, .16, .30), .085), ("tepe_sol", (.06, .12, .80), (-.04, .18, .24), .07), ("tepe_sag", (-.28, .06, .64), (-.20, .14, .28), .080), ("tepe_sag", (-.16, .10, .66), (-.02, .16, .20), .06), ("sol", (.40, .20, .42), (.26, .20, .18), .09), ("sag", (-.40, .22, .36), (-.24, .22, .16), .085), ("sol", (.22, .34, .46), (.05, .28, .20), .09)): K(diken(p, V(p) + V(d), r, GLASS, 5, .25), bn)
    # Yanmayanlar: hokka, gözlük, mektupluk kapağı
    m = Matrix.Translation((.20, .02, .84)) @ Euler((.25, .35, 0)).to_matrix().to_4x4(); K(tr(lathe([(.085, -.05), (.105, .02), (.095, .09), (.045, .12), (.045, .165), (.058, .18)], INKB, 8, 0), m), "hokka"); K(tr(lathe([(.040, .17), (.046, .225)], CORK, 6, 0), m), "hokka")
    for s in (-1, 1): K(tube([(V((-.21 + s * .062 + math.cos(a) * .048, -.10 + .03 * s, .735 + math.sin(a) * .044)), .009) for a in [math.tau * k / 7 for k in range(8)]], BRASS, 3), "tepe_sag")
    K(cubuk((-.225, -.10, .74), (-.195, -.10, .74), .012, .012, BRASS), "tepe_sag"); K(put(block((.26, .035, .09), BRASS, 0, 0, .012), (.22, -.285, .30), (-.35, .15, .25)), "sol"); K(put(block((.18, .02, .025), INKB, 0, 0, 0), (.225, -.31, .30), (-.35, .15, .25)), "sol")
    # Kollar: akan cam, ucunda üç kırık
    for n, s, k in (("sol", 1, 1.0), ("sag", -1, .9)):
        S, E = V(iskelet._heads["kol_" + n]), V(iskelet._heads["on_" + n]); W = E + V((s * .02, -.26, -.14)); K(tube([(S + V((-s * .06, 0, 0)), .13 * k), (S.lerp(E, .5) + V((0, 0, .03)), .095 * k), (E, .105 * k), (E.lerp(W, .6), .085 * k), (W, .10 * k)], CRUST, 6, .012), chain([n, "kol_" + n, "on_" + n], .07))
        for q in (-1, 0, 1): K(diken(W + V((q * .05, 0, 0)), W + V((q * .10, -.17 + .03 * abs(q), -.07)), .05, GLASS, 4), "on_" + n)
        K(diken(E + V((0, .0, -.05)), E + V((s * .01, .01, -.26)), .045, HOT, 4), "on_" + n)
    def nab(t, n=2, g=1.0): f = .6 * wave(t, 3 * n) + .4 * wave(t, 5 * n, .3); return {"kor.s": 1 + .08 * f * g, "iplik.s": (1, 1, 1 + .02 * f), "hokka": (0, .05 * wave(t, n), 0)}
    def idle(t):
        """Fokurdar: iki yarı ayrı zamanda şişer, birbirini çekiştirir; hokkanın mantarı oynar."""
        s, c = wave(t, 2), wave(t, 2, .3); g = key(t, (.55, 0), (.68, 1), (.80, 0)); return ekle(nab(t), {"sol.s": (1 - .02 * s, 1 - .02 * s, 1 + .05 * s), "sag.s": (1 - .03 * c, 1 - .03 * c, 1 + .06 * c), "sol": (0, .03 * wave(t) + .10 * g, 0), "sag": (0, .03 * wave(t, 1, .2) - .12 * g, 0), "tepe_sol": (.04 * s, .06 * wave(t), .12 * wave(t, 1, .1)), "tepe_sag": (.05 * c, -.05 * wave(t), .16 * wave(t, 1, .4)), "kor.s": 1 + .22 * g, "iplik.s": (1 + .3 * g, 1, 1 - .2 * g), "kol_sol": (.06 * s, .05 * c, 0), "kol_sag": (.06 * c, -.05 * s, 0), "on_sol": (.1 * c, 0, 0), "on_sag": (.1 * s, 0, 0), "etek_sol.s": (1 + .04 * wave(t, 1, .1), 1 + .04 * wave(t, 1, .1), 1), "etek_sag.s": (1 + .04 * wave(t, 1, .5), 1 + .04 * wave(t, 1, .5), 1), "hokka.p": (0, 0, .02 * max(0, wave(t, 6)) * g), "goz_sol.s": (1, 1, goz_kirp(t, .35)), "goz_sag.s": (1, 1, goz_kirp(t, .42) * goz_kirp(t, .85))})
    def run(t):
        """Sırayla akar: önce bir yarı öne dökülür, sonra ötekini çeker; altında kor iz bırakır."""
        s, c = wave(t), wave(t, 1, .25); return ekle(nab(t, 1), {"govde.p": (.04 * s, 0, .02 * abs(c)), "govde": (.12, .05 * s, .10 * c), "sol.p": (0, -.13 * c, .03 * max(0, -s)), "sag.p": (0, .13 * c, .03 * max(0, s)), "etek_sol.p": (0, -.14 * c, 0), "etek_sag.p": (0, .14 * c, 0), "sol.s": (1, 1 + .08 * s, 1 - .07 * s), "sag.s": (1, 1 - .08 * s, 1 + .07 * s), "tepe_sol": (.15 * wave(t, 1, -.1), .06 * s, 0), "tepe_sag": (-.15 * wave(t, 1, -.1), .06 * s, 0), "kol_sol": (-.55 * c - .2, 0, 0), "on_sol": (-.25 * max(0, c), 0, 0), "kol_sag": (.55 * c - .2, 0, 0), "on_sag": (-.25 * max(0, -c), 0, 0), "iplik": (0, 0, .25 * c), "hokka": (.2 * wave(t, 2, -.2), 0, 0)})
    def attack(t):
        """Çömelip korunu körükler, iki koluyla üstüne yıkılır."""
        u = key(t, (0, 0), (.45, 1), (.60, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.84, .9), (1, 0)); return ekle(nab(t, 1), {"govde.p": (0, .10 * u - .24 * d, .0), "govde": (-.22 * u + .30 * d, 0, 0), "sol.s": (1 - .06 * u + .10 * d, 1 - .04 * u + .1 * d, 1 + .16 * u - .20 * d), "sag.s": (1 - .06 * u + .10 * d, 1 - .04 * u + .1 * d, 1 + .16 * u - .20 * d), "tepe_sol": (-.2 * u + .25 * d, 0, 0), "tepe_sag": (-.2 * u + .25 * d, 0, 0), "kol_sol": (-1.5 * u - .25 * d, -.3 * u, .35 * d), "on_sol": (-.8 * u + .25 * d, 0, 0), "kol_sag": (-1.5 * u - .25 * d, .3 * u, -.35 * d), "on_sag": (-.8 * u + .25 * d, 0, 0), "kor.s": 1 + .45 * u, "goz_sol.s": 1 + .3 * u, "goz_sag.s": 1 + .3 * u, "etek_sol.s": (1 + .12 * d, 1 + .12 * d, 1), "etek_sag.s": (1 + .12 * d, 1 + .12 * d, 1)})
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return ekle(nab(t, 1), {"govde.p": (0, .08 * v, 0), "govde": (-.12 * v, 0, .08 * v), "sol": (0, .16 * v, 0), "sag": (0, -.16 * v, 0), "sol.s": (1 + .08 * v, 1, 1 - .10 * v), "sag.s": (1 + .08 * v, 1, 1 - .10 * v), "kor.s": 1 + .35 * v, "tepe_sol": (-.25 * v, .1 * v, 0), "tepe_sag": (-.25 * v, -.1 * v, 0), "goz_sol.s": (1.1, 1, 1 - .8 * v), "goz_sag.s": (1.1, 1, 1 - .8 * v), "hokka.p": (0, 0, .05 * v), "kol_sol": (-.3 * v, .3 * v, 0), "kol_sag": (-.3 * v, -.3 * v, 0)})
    def die(t):
        """Soğur: kor içine çekilir, kütle yarıda kalmış bir akışla yayılıp sertleşir; gözler ayrı ayrı söner, hokka yuvarlanır ama kırılmaz."""
        g = key(t, (0, 0), (.18, 1), (.34, 0)); f = key(t, (.14, 0), (.60, 1)); k = key(t, (.2, 1), (.72, .02)); fl = 1 + .3 * wave(t, 7) * k; o = key(t, (.45, 0), (.80, 1)); t_ = .012 * wave(t, 18) * key(t, (.55, 0), (.65, 1), (.8, 0))
        return {"kor.s": max(.02, k * fl + .3 * g), "iplik.s": (1 + .25 * f, 1, 1 - .5 * f), "iplik.p": (0, 0, -.16 * f), "sol.s": (1 + .20 * f, 1 + .18 * f, 1 + .12 * g - .48 * f), "sag.s": (1 + .22 * f, 1 + .2 * f, 1 + .12 * g - .52 * f), "sol.p": (.10 * f + t_, 0, -.10 * f), "sag.p": (-.10 * f + t_, 0, -.10 * f), "sol": (0, .22 * f, 0), "sag": (0, -.20 * f, 0), "tepe_sol": (.35 * f - .2 * g, .20 * f, 0), "tepe_sag": (.30 * f - .2 * g, -.25 * f, 0), "kol_sol": (-1.0 * g + .1 * f, .55 * f, 0), "kol_sag": (-1.0 * g + .1 * f, -.55 * f, 0), "on_sol": (0, .2 * f, 0), "on_sag": (0, -.2 * f, 0), "etek_sol.s": (1 + .30 * f, 1 + .30 * f, 1 - .4 * f), "etek_sag.s": (1 + .30 * f, 1 + .30 * f, 1 - .4 * f), "hokka.p": (.16 * o, -.30 * o, -.30 * o), "hokka": (1.3 * o, .5 * o, 0), "goz_sol.s": max(.02, 1 - key(t, (.50, 0), (.74, 1))), "goz_sag.s": max(.02, 1 - key(t, (.30, 0), (.50, 1)))}
    def split(t):
        """.7 sn: içteki yazı yarıyı ister; gövde titrer, ikiye ayrılır, aradaki cam iplik gerilir, incelir, kopar. Son kare iki ayrı yığındır."""
        sh = .02 * wave(t, 8) * key(t, (0, 1), (.3, 1), (.4, 0)); a = key(t, (.28, 0), (.88, 1)); ip = key(t, (.28, 0), (.66, 1)); br = key(t, (.66, 0), (.74, 1)); k = key(t, (.05, 1), (.40, 1.7), (.75, .02)); h = max(0, math.sin(math.pi * min(1, max(0, (t - .3) / .55)))) * .12
        p = {"sol.p": (.40 * a + sh, 0, h), "sag.p": (-.40 * a + sh, 0, h * .8), "sol": (0, .30 * math.sin(math.pi * a), 0), "sag": (0, -.30 * math.sin(math.pi * a), 0), "sol.s": (1 - .14 * a, 1 - .1 * a, 1 - .16 * a), "sag.s": (1 - .05 * a, 1 - .05 * a, 1 - .06 * a), "etek_sol.p": (.42 * a, 0, 0), "etek_sag.p": (-.42 * a, 0, 0), "etek_sol.s": 1 - .15 * a, "etek_sag.s": 1 - .10 * a, "kor.s": max(.02, k), "iplik.s": (1 + 1.5 * ip, max(.02, 1 - .5 * ip - br), max(.02, (1 - .4 * ip) * (1 - br))), "iplik.p": (0, 0, -.12 * ip - .2 * br), "tepe_sol": (-.1 * a, .1 * math.sin(math.pi * a), 0), "tepe_sag": (-.1 * a, -.1 * math.sin(math.pi * a), 0), "kol_sol": (-.9 * math.sin(math.pi * a), -.4 * math.sin(math.pi * a), 0), "kol_sag": (-.9 * math.sin(math.pi * a), .4 * math.sin(math.pi * a), 0), "goz_sol.s": 1 + .4 * math.sin(math.pi * a), "goz_sag.s": 1 + .4 * math.sin(math.pi * a), "hokka": (.3 * a, 0, 0)}; return p
    for n, sec, f in (("idle", 3.6, idle), ("run", 1.1, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.4, die), ("split", .7, split)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_099 import ticker
    reset(98); pisir("curuf", [slag(), ticker()])
if __name__ == "__main__": uret()
