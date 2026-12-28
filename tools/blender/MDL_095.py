"""MDL_095 False Lantern / Sahte Fener (ENM_031): sokaklar batınca lambacı gelmedi; ışığı bir balık yaktı. Gövdesi bir sokak lambasının taş kaidesidir, direk alnından çıkan
oltası. Direğe yapıştırılmış ilan bir sokağı arar: "LOST one street, last seen under sea". Gerçek fenerden farkı: alevi rüzgâra ters eğilir (bölgede her şey +x'e, bu -x'e).
Klipler: idle run attack hit die + hide (.6 sn; son karesi sıradan bir sokak lambasıdır, davranış orada durur) rise (.714 sn; .5'te çenesi ardına kadar açık). Atlas MDL_094 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

HNG = V((0, .32, .40)) # Çene menteşesi
AC = .72 # Üst çenenin modelde açık durduğu açı

def lantern():
    STONE = midyeli(paint("f_tas", "0e1318", "3c4a50", "8ca09c", scale=1.7, crack=.8, bump=.9, edge=1.0, moss=.25, moss_color="2f6b56"), .35); FLESH = paint("f_et", "0a0510", "3a1430", "8a3c56", scale=2.4, bump=.7, edge=.5); FIN = paint("f_yuzgec", "06161a", "1c4e52", "6fb4a4", scale=2.4, stroke=(4, 4, .5), bump=.6, edge=1.0, stain="5a2a4a")
    IRON = paint("f_demir", "070a0c", "1f2c2e", "5f7f78", scale=2.4, edge=1.0, stain="8a4a22", bump=.5); TOOTH = paint("f_dis", "6c7c70", "c8d0b8", "fbfbe8", scale=3, edge=.6, bump=.2); PAPER = paint("f_ilan", "8a7c5e", "d8caa0", "f6ecd0", scale=2, edge=.6, bump=.2); WARM = paint("f_cam", "5a2c08", "d88a2c", "ffe08c", scale=2, edge=.4, bump=.1)
    EYE, FIRE, CORE = light("goz", "3dff9a"), light("alev", "ffc04a"), light("oz", "fff0c0")
    A = Matrix.Translation(HNG) @ Matrix.Rotation(-AC, 4, 'X') @ Matrix.Translation(-HNG) # Kapalıyken ölçülen üst çeneyi açar
    off = A @ V((0, -.04, .78)) - V((0, -.04, .78)); P = lambda x, y, z: V((x, y, z)) + off # Direk modelde dik durur, kaide açıkken geriye yatmaz (dir1 çevirir)
    damga(PAPER, ILAN, P(0, -.10, 1.24), (0, -1, 0), (0, 0, 1), .25, .30, .12)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .10, .24)), "ust": ("govde", tuple(HNG)), "goz": ("ust", tuple(A @ V((0, -.16, .60)))), "dil": ("govde", (0, .16, .27)), "dis": ("ust", tuple(A @ V((0, -.04, .52)))), "dis_alt": ("govde", (0, -.04, .30)), "dir1": ("ust", tuple(P(0, -.04, .92))), "dir2": ("dir1", tuple(P(0, -.04, 1.22))), "dir3": ("dir2", tuple(P(0, -.04, 1.52))), "dir4": ("dir3", tuple(P(0, -.04, 1.80))), "fener": ("dir4", tuple(P(0, -.36, 1.97))), "alev": ("fener", tuple(P(0, -.36, 1.62))), "kuyruk": ("govde", (0, .44, .32)), "kuyruk2": ("kuyruk", (0, .70, .36)), "yuz_sol": ("govde", (.36, .02, .28)), "uc_sol": ("yuz_sol", (.60, -.04, .20)), "yuz_sag": ("govde", (-.36, .02, .28)), "uc_sag": ("yuz_sag", (-.60, -.04, .20)), "karin_sol": ("govde", (.22, .34, .18)), "karin_sag": ("govde", (-.22, .34, .18))}
    b = Beden("MDL_095", bones); K = b.koy
    def icbos(prof, mat, icmat, n=11, kalin=.055): # Çanak: dışı taş, içi et
        ters = prof[0][1] < prof[-1][1]; dis = prof; ic = [(max(.0, r - kalin), z + (kalin if prof[0][1] < prof[-1][1] else -kalin) * (.0 if k == len(prof) - 1 else .8)) for k, (r, z) in enumerate(prof)][::-1]; out = []
        for pr, m, cap in ((dis, mat, False), ([prof[-1]] + ic, icmat, True)):
            bm = bmesh.new(); S = [[bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in [math.tau * (k + .5) / n for k in range(n)]] for r, z in (pr if ters else pr[::-1])]
            for p, q in zip(S, S[1:]):
                for k in range(n): bm.faces.new((p[k], p[(k + 1) % n], q[(k + 1) % n], q[k]))
            if cap: bm.faces.new(S[-1] if ters else S[0][::-1])
            bm.normal_update(); out.append(kabuk(bm, m, 42))
        return out
    # Alt çene: kaldırımın altındaki yarısı. Üst çene: kaide
    for o in icbos([(.16, .03), (.33, .10), (.40, .24), (.41, .36)], STONE, FLESH): K(put(o, (0, -.04, 0)), "govde")
    for o in icbos([(.075, .80), (.105, .74), (.17, .72), (.19, .64), (.30, .60), (.33, .50), (.42, .47), (.43, .38)], STONE, FLESH, 11, .05): K(tr(put(o, (0, -.04, 0)), A), "ust")
    for k in range(11): # Dişler: içe kıvrık cam iğneler; ortadakiler en uzun
        a = -1.75 + 3.5 * k / 10; l = (.16 + .12 * math.cos(a * .8)) * (1 if k % 2 else .72); p = V((math.sin(a) * .36, -.04 - math.cos(a) * .36, .34)); K(diken(p, p + V((-math.sin(a) * .09, math.cos(a) * .08, l)), .034, TOOTH, 3), "dis_alt")
        if k < 10: a += .175; l = (.20 + .14 * math.cos(a * .8)) * (.72 if k % 2 else 1); p = V((math.sin(a) * .385, -.04 - math.cos(a) * .385, .41)); K(tr(diken(p, p + V((-math.sin(a) * .10, math.cos(a) * .09, -l)), .036, TOOTH, 3), A), "dis")
    K(tube([(V((0, .20, .25)), .09), (V((0, .02, .29)), .085), (V((.02, -.16, .33)), .06), (V((.03, -.30, .42)), .018)], FLESH, 5), "dil")
    # Gözler: taşın iki yanında, kapak altında; kılıktayken içeri çekilir
    for s in (-1, 1): c = V((s * .235, -.245, .62)); K(tr(put(orb(.088, STONE, 1, .008), c + V((s * .0, .035, .025))), A), "goz"); b.isi(tr(put(orb(.070, EYE, 1, 0, scale=(1, .8, 1)), c + V((s * .02, -.035, -.005))), A), "goz"); K(tr(put(orb(.030, FLESH, 0, 0, scale=(.45, .5, 1.5)), c + V((s * .03, -.095, -.005))), A), "goz")
    # Direk: olta. Yivli demir, bilezikler, ilan
    K(tube([(P(0, -.04, .74), .075), (P(0, -.04, .80), .060), (P(0, -.04, 1.22), .046), (P(0, -.04, 1.52), .042), (P(0, -.04, 1.86), .036), (P(0, -.06, 2.02), .030), (P(0, -.18, 2.10), .028), (P(0, -.32, 2.05), .026), (P(0, -.36, 1.97), .018)], IRON, 6), chain(["ust", "dir1", "dir2", "dir3", "dir4"], .12))
    for z, r in ((1.08, .072), (1.42, .064), (1.80, .056)): K(tube([(P(0, -.04, z - .025), r), (P(0, -.04, z + .025), r)], IRON, 6), chain(["ust", "dir1", "dir2", "dir3", "dir4"], .12))
    K(cubuk(P(-.19, -.04, 1.70), P(.19, -.04, 1.70), .035, .035, IRON), "dir3") # Lambacının merdiven dayadığı kol: yıllardır kimse dayamadı
    K(levha([P(-.125, -.096, 1.09), P(.120, -.090, 1.095), P(.128, -.096, 1.39), P(-.120, -.090, 1.385)], PAPER, (0, -.004, 0), (0, .004, 0)), chain(["dir1", "dir2"], .10))
    # Fener başı: camsız kafes; alevi rüzgâra ters (-x) eğilir
    L = P(0, -.36, 1.97); K(tr(lathe([(.150, -.115), (.158, -.095), (.075, -.02), (.02, .03)], IRON, 6, 0), Matrix.Translation(L)), "fener"); K(tr(lathe([(.045, -.44), (.095, -.405), (.095, -.385)], IRON, 6, 0), Matrix.Translation(L)), "fener"); K(tr(lathe([(.080, -.380), (.055, -.365)], WARM, 6, 0), Matrix.Translation(L)), "fener"); K(tr(lathe([(.125, -.122), (.13, -.118)], WARM, 6, 0), Matrix.Translation(L)), "fener")
    for k in range(4): a = math.tau * k / 4 + .78; K(tube([(L + V((math.cos(a) * .088, math.sin(a) * .088, -.39)), .011), (L + V((math.cos(a) * .138, math.sin(a) * .138, -.11)), .011)], IRON, 3), "fener")
    F = L + V((0, 0, -.35)); b.isi(tube([(F + V((.01, 0, -.01)), .030), (F + V((0, 0, .06)), .068), (F + V((-.03, 0, .13)), .045), (F + V((-.085, 0, .22)), .004)], FIRE, 6), "alev"); b.isi(tube([(F + V((.012, -.045, .01)), .014), (F + V((.004, -.060, .06)), .028), (F + V((-.02, -.045, .12)), .004)], CORE, 4), "alev")
    # Yüzgeçler kaldırım taşı gibi eklemli; kuyruk kaidenin arkasından çıkar. Kılıktayken içeride saklı
    for n, s in (("sol", 1), ("sag", -1)):
        K(yaprak([[V((s * .34, .12, .30)), V((s * .36, -.02, .33)), V((s * .33, -.16, .28))], [V((s * .56, .16, .27)), V((s * .60, -.05, .30)), V((s * .54, -.24, .24))], [V((s * .70, .20, .05)), V((s * .82, -.10, .03)), V((s * .66, -.36, .04))]], FIN, .012), chain(["yuz_" + n, "uc_" + n], .08))
        for y0, x1, y1 in ((.0, .84, .06), (-.06, .80, -.22), (-.12, .70, -.40)): K(diken((s * .36, y0, .31), (s * x1, y1, .02), .030, FIN, 3), chain(["yuz_" + n, "uc_" + n], .08))
        K(diken((s * .20, .30, .16), (s * .34, .52, .03), .06, FIN, 4), "karin_" + n)
    K(tube([(V((0, .28, .24)), .16), (V((0, .48, .30)), .10), (V((0, .68, .33)), .055), (V((0, .76, .34)), .03)], FLESH, 6), chain(["kuyruk", "kuyruk2"], .08))
    K(yaprak([[V((0, .70, .37)), V((0, .72, .33)), V((0, .70, .29))], [V((.03, .88, .58)), V((0, .84, .34)), V((-.03, .88, .12))], [V((.05, 1.02, .74)), V((0, .90, .35)), V((-.05, 1.0, .02))]], FIN, .010), "kuyruk2")
    for y, z in ((.42, .44), (.56, .40)): K(diken((0, y, z - .06), (0, y + .10, z + .10), .04, FIN, 3), "kuyruk")
    KON = ("yuz_sol", "yuz_sag", "uc_sol", "uc_sag", "kuyruk", "kuyruk2", "karin_sol", "karin_sag")
    def cene(k, ek=0.0):
        """k: 0 = ardına kadar açık, 1 = kapalı kaide. Direk her durumda dik kalır; ek ile öne eğilir."""
        q = max(.02, 1 - 1.0 * max(0, k - .35) ** 2 / .42); return {"dis.s": (q ** .4, q ** .4, q), "dis_alt.s": (q ** .4, q ** .4, q), "ust": (AC * k, 0, 0), "dir1": (-AC * k + ek, 0, 0)}
    def alevi(t, n=2, g=1.0): f = .5 * wave(t, 5 * n) + .5 * wave(t, 7 * n, .3); return {"alev": (.05 * f, -.10 * g + .06 * wave(t, n), 0), "alev.s": (1, 1, 1 + .10 * f), "fener": (.06 * wave(t, n, .1), .05 * wave(t, n, .3), 0)}
    def idle(t):
        """Avını tartar: feneri sana doğru sallar, davet eder; çenesi istekle iki kez kapanır."""
        s = wave(t, 2); lure = key(t, (.10, 0), (.30, 1), (.55, 1), (.72, 0)); ch = key(t, (.74, 0), (.78, 1), (.82, 0), (.86, 1), (.92, 0))
        return ekle(cene(.42 + .04 * s + .45 * ch), alevi(t, 2), {"govde.p": (0, 0, .012 * s + .02 * ch), "govde": (0, .03 * wave(t), 0), "dil": (.10 * wave(t, 3), 0, .25 * wave(t, 1)), "dir1": (.10 * lure, .03 * wave(t), 0), "dir2": (.14 * lure, .03 * wave(t, 1, -.1), 0), "dir3": (.20 * lure, .04 * wave(t, 1, -.2), 0), "dir4": (.16 * lure, .05 * wave(t, 1, -.3), 0), "fener": (-.55 * lure + .12 * wave(t, 4) * lure, 0, .5 * wave(t, 3) * lure), "alev.s": 1 + .18 * lure, "kuyruk": (0, 0, .25 * wave(t, 2, .1)), "kuyruk2": (0, 0, .35 * wave(t, 2, -.1)), "yuz_sol": (0, .10 * s, 0), "yuz_sag": (0, -.10 * s, 0), "uc_sol": (0, .10 * wave(t, 2, -.15), 0), "uc_sag": (0, -.10 * wave(t, 2, -.15), 0), "goz.s": (1, 1, goz_kirp(t, .64) * goz_kirp(t, .96))})
    def run(t):
        """Yüzgeçleriyle kendini iter, taş kaidesi yere vura vura sıçrar; direk bir adım geriden kamçılanır."""
        h = max(0, wave(t)); g = max(0, -wave(t)); w = wave(t, 1, -.12); w2 = wave(t, 1, -.25); return ekle(cene(.55 - .30 * h + .25 * g), alevi(t, 1, 1.5), {"govde.p": (0, 0, .20 * h - .03 * g), "govde": (-.16 * h + .14 * g, 0, .06 * wave(t)), "dil": (-.3 * h, 0, 0), "dir1": (-.10 * w, 0, 0), "dir2": (-.16 * w, 0, 0), "dir3": (-.22 * w2, 0, 0), "dir4": (-.22 * w2, 0, 0), "fener": (.45 * w2, .2 * w, 0), "yuz_sol": (.35 * wave(t, 1, .1), .45 * h - .30 * g, .30 * wave(t, 1, .1)), "yuz_sag": (.35 * wave(t, 1, .1), -.45 * h + .30 * g, -.30 * wave(t, 1, .1)), "uc_sol": (0, .5 * h - .2 * g, 0), "uc_sag": (0, -.5 * h + .2 * g, 0), "kuyruk": (.30 * w, 0, .15 * wave(t)), "kuyruk2": (.40 * w2, 0, .25 * w), "karin_sol": (.4 * h, 0, 0), "karin_sag": (.4 * h, 0, 0)})
    def attack(t):
        """Feneri yüzüne yaklaştırır, gözün ışıktayken kaide üstüne kapanır."""
        u = key(t, (0, 0), (.45, 1), (.60, 1.06), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .9), (1, 0)); return ekle(cene(max(0, .42 * (1 - u)) + .56 * d), alevi(t, 1), {"govde.p": (0, .10 * u - .30 * d, .05 * u + .04 * d), "govde": (-.22 * u + .24 * d, 0, 0), "dil": (.3 * u - .3 * d, 0, 0), "dir1": (.18 * u, 0, 0), "dir2": (.25 * u - .15 * d, 0, 0), "dir3": (.30 * u - .20 * d, 0, 0), "dir4": (.25 * u - .30 * d, 0, 0), "fener": (-.7 * u + .8 * d, 0, 0), "alev.s": 1 + .35 * u, "yuz_sol": (0, -.35 * u + .4 * d, 0), "yuz_sag": (0, .35 * u - .4 * d, 0), "kuyruk": (.35 * u - .4 * d, 0, 0), "kuyruk2": (.4 * u - .5 * d, 0, 0), "goz.s": 1 + .25 * u})
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return ekle(cene(.42 + .3 * v), alevi(t, 1), {"govde.p": (0, .10 * v, 0), "govde": (-.14 * v, .10 * v, .12 * v), "dir1": (-.12 * v, .12 * v, 0), "dir2": (-.18 * v, .14 * v, 0), "dir3": (-.22 * v, .15 * v, 0), "dir4": (-.25 * v, .15 * v, 0), "fener": (.8 * v, .6 * v, 0), "alev.s": 1 - .55 * v, "goz.s": (1.1, 1, 1 - .85 * v), "kuyruk": (0, 0, .4 * v), "yuz_sol": (0, .4 * v, 0), "yuz_sag": (0, -.4 * v, 0)})
    def die(t):
        """Yana devrilir. Yerde yatarken ışığı son bir kez parlar, "gel" der; sonra söner."""
        f = key(t, (.06, 0), (.40, 1)); f = f * f; j = yay((t - .40) * 2.2, 2, 5) if t > .40 else 0; fl = key(t, (0, 1), (.30, .35), (.52, .35), (.66, 1.45), (.78, 1.35), (.92, .02)); o = key(t, (.45, 0), (.70, 1)); w = key(t, (0, 0), (.06, 1), (.2, 0))
        return ekle(cene(.42 - .30 * w + .30 * o), {"govde": (-.10 * w, 1.38 * f + .06 * j, 0), "govde.p": (.16 * f, 0, .22 * f), "dil": (.2 * f, .5 * f, .5 * o), "dir1": (0, -.08 * f + .06 * j, 0), "dir2": (0, .05 * f + .08 * j, 0), "dir3": (0, .06 * f + .10 * j, 0), "dir4": (0, .05 * f + .10 * j, 0), "fener": (.2 * j, -1.0 * f + .4 * j, 0), "alev": (0, -.35 * f, 0), "alev.s": fl, "goz.s": (1, 1, max(.02, 1 - key(t, (.30, 0), (.62, 1)))), "kuyruk": (.2 * f, 0, .5 * j), "kuyruk2": (0, 0, .8 * j), "yuz_sol": (0, .5 * f, 0), "yuz_sag": (0, .9 * f + .3 * j, 0), "uc_sag": (0, .5 * f, 0)})
    def kilik(v):
        """v=1: sıradan bir sokak lambası. Yüzgeçler, kuyruk, gözler içeride."""
        p = ekle(cene(v), {"govde.p": (0, 0, -.34 * v), "goz.p": (0, .20 * v, -.02 * v), "dil.s": 1 - .6 * v}); p.update({k + ".s": max(.02, 1 - v) for k in KON if "uc_" not in k and k != "kuyruk2"}); p["goz.s"] = max(.02, 1 - 1.2 * v); return p
    def hide(t):
        """Yüzgeçlerini toplar, çenesini sessizce kapatır, direğini dikleştirir. Son kare: bir sokak lambası. Alevi yine ters eğilir."""
        v = key(t, (0, .25), (.75, 1)); s = key(t, (.0, 0), (.35, 1), (.8, 0)); return ekle(kilik(v), {"dir2": (.05 * s, .04 * s, 0), "dir3": (-.06 * s, 0, 0), "fener": (.10 * s, 0, 0), "alev": (0, -.10, 0)})
    def rise(t):
        """.714 sn, .5'te vurur: ışık parlar ve sana eğilir (uyarı), kaide ortasından yarılır, dişler ışığın altında."""
        gl = key(t, (0, 0), (.30, 1), (.72, .5), (1, 0)); v = 1 - key(t, (.34, 0), (.66, 1)); u = key(t, (.40, 0), (.70, 1), (1, 0)); sh = .02 * wave(t, 9) * key(t, (.1, 0), (.35, 1), (.5, 0)); q = key(t, (.72, 0), (1, 1))
        p = ekle(kilik(v), {"ust": (.42 * AC * q, 0, 0), "dir1": (.10 * gl - .42 * AC * q, sh, 0), "dir2": (.16 * gl, 0, 0), "dir3": (.22 * gl, 0, 0), "dir4": (.20 * gl, 0, 0), "fener": (-.6 * gl, 0, 0), "alev": (0, -.10, 0), "alev.s": 1 + .45 * gl, "govde": (sh - .20 * u, 0, 0), "govde.p": (0, -.22 * u, .20 * u), "dil": (-.35 * u, 0, 0), "yuz_sol": (0, .5 * u, 0), "yuz_sag": (0, -.5 * u, 0), "kuyruk": (-.3 * u, 0, 0)}); p["goz.s"] = max(p["goz.s"] if not hasattr(p["goz.s"], "__len__") else p["goz.s"][0], .02) * (1 + .3 * u); return p
    for n, sec, f in (("idle", 4.0, idle), ("run", .667, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.5, die), ("hide", .6, hide), ("rise", .714, rise)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_094 import uret; uret()
