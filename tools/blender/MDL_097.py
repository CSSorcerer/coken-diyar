"""MDL_097 Ash Scribe / Kül Kâtibi (ENM_033): ocağa atılan her mektubu yakılmadan önce bir kez okumak onun işiydi; hepsini ezbere bilir. Cübbesi onların yanık yaprakları, kat kat;
yazıları yanmaz, kor hâlinde satır satır parlar. Yüzü elinde kalan son mektuptur: "My dearest" okunur, gerisi okunmaktan silinmiş; üst kenarı hâlâ yanar ve dakika durduğu için bitmez.
Yakasındaki yelpaze atacağı beş mektuptur. Sağ elinde mürekkebi kor olan tüy kalem, sırtında yanmış defterler.
Klipler: idle run attack (.714 sn; .5'te yelpaze) hit die (satır satır yanar: etekten başa). Kemik `kat1-4` cübbenin katları. Atlas MDL_096 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

def scribe():
    PAGE = yanik(paint("y_cubbe", "7a684c", "ccb890", "f4e8c6", scale=1.6, edge=.8, bump=.5), .02, olcek=1.2); FACE = yanik(paint("y_yuz", "8a7650", "d8c698", "fbf2d6", scale=1.8, edge=.8, bump=.3), .12, olcek=.8); COAL = paint("y_komur", "040304", "141014", "4a3c3c", scale=3, stroke=(3, 3, .5), edge=1.0, crack=.5, stain="8a3a14", bump=.8)
    BOOK = yanik(paint("y_defter", "1a0c0a", "4c201a", "94503c", scale=2.4, edge=1.0), .5); ENV = yanik(paint("y_zarf", "6c5c40", "c0a878", "f0e2bc", scale=2, edge=.9, bump=.3), .12); QUILL = yanik(paint("y_tuy", "2a2a30", "76747c", "d6d2cc", scale=3, stroke=(1, 1, 3), edge=.9), .25); ASH = paint("y_kul", "1c1a1e", "4c4a50", "9a969a", scale=3, edge=.3, bump=.4); STR = paint("y_ip", "1c0c0a", "7a2c20", "c86044", scale=5, edge=.7)
    EYE, FIRE, CORE = light("goz", "3dff9a"), light("alev", "ff9a2e"), light("oz", "ffe2a0")
    FN = V((0, -1, .42)).normalized(); FC = V((0, -.17, 1.30)); damga(FACE, YUZ, FC, FN, (0, 0, 1), .36, .40, .14); damga(PAGE, KOR_YAZI, (0, -.3, .55), (0, -1, .05), (0, 0, 1), .86, .92, .6, tekrar=2, guc=.9); damga(PAGE, KOR_YAZI, (0, .3, .6), (0, 1, .25), (0, 0, 1), .86, .92, .5, tekrar=2, guc=.9); damga(ENV, KOR_YAZI, (0, 0, 1.3), (0, -1, .3), (0, 0, 1), .30, .26, .5, tekrar=1, guc=.6)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .04, .42)), "gogus": ("govde", (0, .04, .86)), "kafa": ("gogus", (0, -.06, 1.12)), "goz": ("kafa", tuple(FC)), "alev": ("kafa", (0, -.10, 1.48)), "kat1": ("kok", (0, .04, .02)), "kat2": ("govde", (0, .04, .30)), "kat3": ("govde", (0, .04, .52)), "kat4": ("gogus", (0, .04, .74)), "yaka": ("gogus", (0, .10, 1.10)), "ucus": ("kok", (0, 0, .6)), "kul": ("kok", (0, .03, 0)), "kalem": (None, (0, 0, 0)), "deste": (None, (0, 0, 0)), "defter": ("gogus", (0, .20, .90))}
    for n, s in (("sol", 1), ("sag", -1)): bones |= {"kol_" + n: ("gogus", (s * .17, .03, 1.02)), "on_" + n: ("kol_" + n, (s * .36, .02, .80)), "el_" + n: ("on_" + n, (s * .33, -.27, .82))}
    del bones["kalem"], bones["deste"]; WL, WR = V(bones["el_sol"][1]), V(bones["el_sag"][1]); bones["kalem"] = ("el_sag", tuple(WR)); bones["deste"] = ("el_sol", tuple(WL))
    b = Beden("MDL_097", bones); K = b.koy
    # Cübbe: dört kat yanık yaprak, kiremit gibi; altı kömür bir direk
    K(tube([(V((0, .05, .05)), .10), (V((0, .05, .5)), .085), (V((0, .05, .9)), .10), (V((0, .0, 1.12)), .05), (V((0, -.05, 1.20)), .045)], COAL, 6, .006), chain(["govde", "gogus", "kafa"], .08))
    for i, (z0, z1, r0, r1, n, kn) in enumerate(((.40, .015, .255, .40, 12, "kat1"), (.62, .27, .21, .33, 11, "kat2"), (.84, .50, .165, .275, 10, "kat3"), (1.08, .74, .09, .235, 9, "kat4"))):
        rows = [[V((math.sin(a) * r * 1.05, .04 - math.cos(a) * r, z + (.055 * (1 if (j + i) % 2 else -1) if q else 0))) for j, a in enumerate([math.tau * k / n + i * .3 for k in range(n + 1)])] for q, (r, z) in enumerate(((r0, z0), (r1, z1)))]; o = yaprak(rows, PAGE, .008); yer_ver(o, [(0, 0, soft((z0 - .06 - v.co.z) / (z0 - z1 - .06))) for v in o.data.vertices]); K(o, kn)
    K(tube([(p, .016) for p in halka_yol(.19, .80, 8, .18, y=.04)], STR, 3), "gogus") # Mektup destesinin kırmızı ipi: kuşağı
    # Yaka: yelpaze gibi açılmış beş yanık zarf (silüeti)
    for k in range(5):
        a = -1.05 + .525 * k; m = Matrix.Translation((0, .10 - .02 * abs(k - 2), 1.10)) @ Matrix.Rotation(a, 4, 'Y') @ Matrix.Rotation(-.22, 4, 'X'); l = .46 - .05 * abs(k - 2); K(tr(levha([(-.085, 0, .10), (.085, 0, .10), (.105, 0, l - .05), (.03, 0, l), (-.105, 0, l - .02)], ENV, (0, -.007, 0), (0, .007, 0)), m), "yaka"); yer_ver(b.o[-1], [(0, 0, 1 if i % 5 in (2, 3, 4) else 0) for i in range(len(b.o[-1].data.vertices))])
    # Yüz: üçe katlanıp açılmış mektup; gözler yanık deliklerde
    r_ = V((1, 0, 0)); u_ = FN.cross(r_); u_ = u_ if u_.z > 0 else -u_; Y = lambda x, z, d=0.0: FC + r_ * x + u_ * z + FN * d
    K(yaprak([[Y(-.185, -.21, .03), Y(0, -.225, .045), Y(.18, -.20, .03)], [Y(-.19, -.07, -.01), Y(0, -.07, .01), Y(.19, -.07, -.01)], [Y(-.19, .07, .03), Y(0, .07, .05), Y(.185, .07, .03)], [Y(-.17, .19, -.01), Y(.01, .215, .01), Y(.18, .17, -.01)]], FACE, .007), "kafa")
    for s in (-1, 1): K(put(orb(.050, COAL, 1, 0, scale=(1.1, .4, .8)), Y(s * .075, .035, .050), (-.4, 0, 0)), "kafa"); b.isi(put(orb(.030, EYE, 1, 0, scale=(1.2, .6, .8)), Y(s * .075, .035, .070)), "goz")
    for x, h, w in ((-.13, .10, .035), (-.05, .20, .055), (.05, .27, .065), (.14, .14, .045)): p = Y(x, .175, .0); b.isi(tube([(p + V((0, 0, -.02)), w * .5), (p + V((.0, 0, h * .30)), w), (p + V((.02, 0, h * .65)), w * .55), (p + V((.055, 0, h)), .003)], FIRE, 5), "alev")
    b.isi(tube([(Y(.045, .18, .055), .012), (Y(.05, .24, .07), .026), (Y(.07, .33, .05), .003)], CORE, 4), "alev")
    # Kollar: kömür kol, yanık yaprak yen
    for n, s in (("sol", 1), ("sag", -1)):
        S, E, W = (V(bones[q + n][1]) for q in ("kol_", "on_", "el_")); ch = chain(["gogus", "kol_" + n, "on_" + n], .05); K(tube([(S, .055), (S.lerp(E, .5), .042), (E, .044), (E.lerp(W, .5), .034), (W, .030)], COAL, 5, .003), ch)
        up = V((0, 0, 1)); K(yaprak([[S + V((0, y, .05)) for y in (-.06, .06)], [E + V((s * .02, -.05, .06)), E + V((s * .05, .07, .06))], [E.lerp(W, .75) + V((s * .06, 0, .05)), E.lerp(W, .3) + V((s * .10, .06, -.20))], [E.lerp(W, .80) + V((-s * .02, 0, -.06)), E.lerp(W, .55) + V((s * .02, .02, -.30))]], PAGE, .008), chain(["kol_" + n, "on_" + n], .06))
        for q in range(3): p = W + V(((q - 1) * .025, -.01, 0)); K(tube([(p, .016), (p + V(((q - 1) * .03, -.08, .015)), .014), (p + V(((q - 1) * .035, -.13, -.05)), .003)], COAL, 3), "el_" + n)
    q0 = WR + V((0, -.08, .02)); K(yaprak([[q0 + V((-.01, 0, .02)), q0 + V((.01, .01, .02))], [q0 + V((-.06, .06, .22)), q0 + V((.05, .05, .20))], [q0 + V((-.05, .16, .44)), q0 + V((.04, .16, .42))]], QUILL, .005), "kalem"); K(diken(q0 + V((0, 0, .03)), q0 + V((.0, -.03, -.13)), .012, COAL, 3), "kalem"); b.isi(put(orb(.016, FIRE, 0, 0), q0 + V((0, -.03, -.13))), "kalem")
    for k in range(5): m = Matrix.Translation(WL + V((0, -.06, .0))) @ Matrix.Rotation(-.7 + .35 * k, 4, 'Y') @ Matrix.Rotation(-.12, 4, 'X'); K(tr(ikiyuz([(-.035, -.004 * k, .02), (.035, -.004 * k, .02), (.055, -.004 * k, .25), (-.055, -.004 * k, .25)], ENV), m), "deste")
    for k, (z, w) in enumerate(((.80, .26), (.875, .30), (.955, .24))): K(put(block((w, .19, .065), BOOK, .004, 0, .006), (0, .245, z), (.15, 0, .12 * (k - 1))), "defter")
    for k in range(9): # Havada duran yanık parçacıklar
        a = R(0, 6.28); r = R(.34, .52); c = V((math.cos(a) * r, math.sin(a) * r, R(.25, 1.45))); u = V((R(-1, 1), R(-1, 1), R(-1, 1))).normalized() * R(.025, .04); w = u.orthogonal().normalized() * .025; K(ikiyuz([c - u, c + w, c + u, c - w], ENV), "ucus")
    K(yigin(ASH, .36, .09, 8), "kul")
    def yan(t, n=2, g=1.0): f = .5 * wave(t, 5 * n) + .5 * wave(t, 8 * n, .3); return {"alev.s": (1 + .05 * f, 1, 1 + .14 * f * g), "alev": (.05 * f, .06 * wave(t, 3 * n), 0), "ucus.p": (.01 * wave(t, n), 0, .02 * wave(t, n, .2)), "ucus": (0, 0, .10 * wave(t, n, .1)), "yaka": (.03 * wave(t, n, -.1), 0, 0), "kul.s": .02}
    def idle(t):
        """Havaya yazar: bir satırı ezberden okur, kalem elinde kelimeleri izler; sonuna gelince başını eğer, baştan başlar."""
        s = wave(t, 2); w = key(t, (.10, 0), (.18, 1), (.58, 1), (.66, 0)); x = key(t, (.16, 0), (.56, 1), (.70, 0)); b_ = key(t, (.64, 0), (.76, 1), (.86, 1), (.97, 0)); z = wave(t, 14) * w
        return ekle(yan(t), {"govde.p": (0, 0, .015 * s), "govde": (.02 * s, .02 * wave(t), 0), "gogus": (.05 + .02 * s + .12 * b_, 0, .10 * (x - .5) * w), "kafa": (-.04 * w + .30 * b_, .03 * z, (.26 - .52 * x) * w), "kol_sag": (-.65 * w, 0, .40 * w - .60 * x * w), "on_sag": (-.30 * w + .06 * z, 0, .1 * z), "el_sag": (.15 * z, .2 * z, 0), "kol_sol": (.04 * s, 0, 0), "deste": (0, .08 * s, 0), "deste.s": (1 + .06 * s, 1, 1), "kat1": (0, 0, .03 * wave(t)), "kat2": (.02 * wave(t, 2, -.1), 0, -.03 * wave(t)), "kat3": (.02 * wave(t, 2, -.2), 0, 0), "kat4": (.02 * s, 0, 0), "goz.s": (1, 1, goz_kirp(t, .62) * goz_kirp(t, .90))})
    def run(t):
        """Yürümez, dumanı çekilen bir yaprak gibi süzülür; katları geriye dalgalanır."""
        s, c = wave(t), wave(t, 1, .25); return ekle(yan(t, 1), {"govde.p": (.03 * s, 0, .05 + .03 * wave(t, 2)), "govde": (.16, .04 * s, 0), "gogus": (.10, -.03 * s, .05 * c), "kafa": (-.20, .04 * s, 0), "alev": (-.35, .1 * c, 0), "kat1": (.10 + .05 * wave(t, 2, -.3), .06 * s, .06 * c), "kat1.p": (0, .05, .03), "kat2": (.14 + .06 * wave(t, 2, -.2), .04 * s, 0), "kat3": (.10 + .05 * wave(t, 2, -.1), 0, 0), "kat4": (.05, 0, 0), "yaka": (.12 + .05 * wave(t, 2), 0, 0), "kol_sol": (.35 + .08 * c, .1, 0), "kol_sag": (.35 - .08 * c, -.1, 0), "kalem": (.3, 0, 0)})
    def attack(t):
        """.714 sn, .5'te: beş mektubu omzuna çeker, korları parlar (uyarı), geniş bir yayla savurur; destesi yeniden dolar (yakacak hep vardır)."""
        u = key(t, (0, 0), (.42, 1), (.58, 1.06), (.70, 0)); d = key(t, (.58, 0), (.70, 1), (.84, .8), (1, 0)); v = 1 if t < .66 else key(t, (.66, 1), (.71, .02), (.88, .02), (1, 1)); return ekle(yan(t, 1, 1.5), {"govde.p": (0, .06 * u - .10 * d, .03 * u), "govde": (-.10 * u + .16 * d, 0, -.30 * u + .30 * d), "gogus": (-.16 * u + .20 * d, 0, -.40 * u + .42 * d), "kafa": (.05 * u - .10 * d, 0, .55 * u - .50 * d), "alev.s": (1 + .2 * u, 1, 1 + .55 * u), "kol_sol": (-1.0 * u - 1.25 * d, .35 * u - .1 * d, -1.35 * u + .75 * d), "on_sol": (-.55 * u + .15 * d, 0, -.45 * u + .4 * d), "deste": (0, .3 * u - .3 * d, 0), "deste.s": (v * (1 + .35 * u), v, v * (1 + .1 * u)), "kol_sag": (.35 * u + .5 * d, -.25 * u, 0), "yaka": (-.20 * u + .30 * d, 0, 0), "yaka.s": 1 + .12 * u, "kat4": (.08 * d, 0, 0), "kat2": (0, 0, .2 * u - .25 * d), "kat1": (0, 0, .1 * u - .15 * d), "ucus": (0, 0, -.5 * d), "goz.s": 1 + .35 * u})
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return ekle(yan(t, 1), {"govde.p": (0, .11 * v, 0), "govde": (-.12 * v, .10 * v, 0), "gogus": (-.22 * v, .08 * v, .15 * v), "kafa": (-.30 * v, .20 * v, .2 * v), "alev.s": 1 - .5 * v, "yaka": (-.3 * v, 0, .1 * v), "ucus.p": (0, .1 * v, .1 * v), "ucus.s": 1 + .3 * v, "kat1": (-.1 * v, 0, 0), "kat2": (-.14 * v, .1 * v, 0), "kat3": (-.1 * v, -.1 * v, 0), "kol_sol": (-.4 * v, .4 * v, 0), "kol_sag": (-.4 * v, -.4 * v, 0), "goz.s": (1.1, 1, 1 - .8 * v)})
    def die(t):
        """Satır satır yanar: etekten yukarı, kat kat. Her kat kapanırken bir alttan başlar gibi iner; yüz en son kalır, alev son kelimeyi okur ve söner."""
        T0 = (.08, .22, .36, .50); L = [key(t, (a, 0), (a + .20, 1)) for a in T0]; alc = .18 * L[0] + .20 * L[1] + .18 * L[2] + .16 * L[3]; f = key(t, (.70, 0), (.90, 1)); q = key(t, (.55, 0), (.75, 1)); w = key(t, (0, 0), (.1, 1), (.25, 0)); fl = 1 + .5 * key(t, (.1, 0), (.6, 1)); p = yan(t, 2, 1.5)
        for k in range(4): p["kat%d.s" % (k + 1)] = (max(.02, 1 - .35 * L[k] if L[k] < .97 else .02), max(.02, 1 - .35 * L[k] if L[k] < .97 else .02), max(.02, 1 - L[k])); p["kat%d.p" % (k + 1)] = (0, 0, 0)
        p |= {"govde.p": (0, .05 * w, -alc * .62), "govde": (-.10 * w + .10 * q, 0, .1 * wave(t, 2) * (1 - q)), "gogus": (-.2 * w + .35 * q, 0, 0), "kafa": (-.45 * w - .25 * q + .1 * f, .05 * wave(t, 5), 0), "kafa.p": (0, -.03 * q, -.34 * f), "kafa.s": (1 - .3 * f, 1, max(.02, 1 - f)), "alev.s": (fl, fl, fl * max(.02, 1 - key(t, (.88, 0), (1, 1)))) if f < .97 else (2.2, 2.2, max(.02, 10 * (1 - t) * 3)), "goz.s": max(.02, 1 - key(t, (.62, 0), (.80, 1))), "yaka.s": max(.02, 1 - key(t, (.44, 0), (.66, 1))), "defter.p": (0, .06 * q, -.25 * q), "defter.s": max(.02, 1 - q), "ucus.p": (0, 0, .35 * t), "ucus.s": 1 + .35 * t if t < .9 else max(.02, 13.5 * (1 - t)), "kul.s": (max(.02, t), max(.02, t), max(.02, 1.15 * t)), "kol_sol.s": max(.02, 1 - key(t, (.40, 0), (.62, 1))), "kol_sag.s": max(.02, 1 - key(t, (.46, 0), (.68, 1))), "kol_sag": (-.9 * key(t, (.1, 0), (.35, 1)), 0, .3)}
        return p
    for n, sec, f in (("idle", 4.6, idle), ("run", .9, run), ("attack", .714, attack), ("hit", .27, hit), ("die", 1.6, die)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_096 import uret; uret()
