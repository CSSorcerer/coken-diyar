"""MDL_100 Second Hand / Saniye Kolu (ENM_036): Büyük Saat durunca kaybolan saniyelerin kolu; her birini elle saydı, elli dokuzuncudan sonrası kazınmış. Göğsü o kadrandır: ibresi elli dokuza
yaslanır, altmışa geçemez, titrer. Bacakları iki yelkovan, kılıcı saniye ibresidir; dengesini kuran halka topuzu eline siperdir. Başı bir ay evresi: yarısı hep karanlık. Eskrimci gibi durur, çünkü
bir saniye ya vaktindedir ya değildir. Altında kendi sarkacı sallanır; tek kıpırdayanı odur.
Klipler: idle run attack hit die (ibre yere saplanır, titrer) + lunge (.857 sn; .6'da saplar) parry (.6 sn; ilk karelerde bıçak kadranın önünde) blink (.4 sn; yana dönüp incecik bir çizgi olur, kaybolur).
Atlas MDL_101 ile ortak: assets/textures/saniye_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

DC, DN = V((0, -.02, 1.02)), V((0, -1, .22)).normalized()
BOY = .18 # Bacaklar bu kadar uzundur: model yerin altına iner, her klip `kok` ile kaldırır
def second():
    STEEL = paint("a_celik", "0a0e1a", "44506e", "ccdcf4", scale=2.4, stroke=(3, 3, .4), edge=1.0, bump=.3); BLUE = paint("a_mavi", "03040c", "121a3c", "4c60a0", scale=2.4, stroke=(3, 3, .4), edge=1.0, bump=.4); BRASS = paint("a_pirinc", "2a180a", "946628", "f4cc80", scale=2.6, edge=1.0, bump=.4, crack=.2); FACE = paint("a_kadran", "0c0e1a", "1e2030", "3c4058", scale=2, edge=.4, bump=.2); MOON = paint("a_ay", "6c6c78", "c8c8c4", "fafaf0", scale=2.4, edge=.8, bump=.5); NIGHT = paint("a_gece", "030308", "0a0c1c", "20284c", scale=2.4, edge=.6); CAPE = paint("a_pelerin", "04040a", "181a34", "50588c", scale=1.8, stroke=(3, 3, .4), edge=.9, bump=.5)
    EYE = light("goz", "3dff9a"); damga(FACE, SANIYE, DC + DN * .06, DN, (0, 0, 1), .56, .56, .10)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .03, .74)), "gogus": ("govde", tuple(DC)), "ibre": ("gogus", tuple(DC + DN * .07)), "kafa": ("gogus", (0, -.02, 1.36)), "goz": ("kafa", (0, -.10, 1.50)), "sarkac": ("govde", (0, .02, .76)), "pelerin": ("gogus", (0, .12, 1.24)), "pelerin2": ("pelerin", (0, .30, .90))}
    G = {"kol_sag": V((-.27, -.02, 1.18)), "on_sag": V((-.52, -.10, 1.02)), "el_sag": V((-.46, -.42, 1.04)), "kol_sol": V((.27, .0, 1.18)), "on_sol": V((.52, .14, 1.16)), "el_sol": V((.56, .20, 1.46))}
    for n in ("sag", "sol"): bones |= {"kol_" + n: ("gogus", tuple(G["kol_" + n])), "on_" + n: ("kol_" + n, tuple(G["on_" + n])), "el_" + n: ("on_" + n, tuple(G["el_" + n]))}
    for n, s in (("sol", 1), ("sag", -1)): bones |= {"but_" + n: ("govde", (s * .07, .02, .74)), "diz_" + n: ("but_" + n, (s * .16, -.06, .32)), "ayak_" + n: ("diz_" + n, (s * .19, .02, -BOY))}
    bones["kilic"] = ("el_sag", tuple(G["el_sag"])); b = Beden("MDL_100", bones); K = b.koy
    def ibre(a, c, w, mat, kalin=.012, bas=.62, up=(0, 1, 0), kuy=0.0):
        """Saat ibresi biçimli bıçak: dar sap, geniş omuz, sivri uç."""
        a, c = V(a), V(c); d = (c - a); u = d.normalized(); s = u.cross(V(up)).normalized(); n = s.cross(u) * kalin; return levha([a - s * w * .30, a + d * bas * .78 - s * w * .30, a + d * bas - s * w, c, a + d * bas + s * w, a + d * bas * .78 + s * w * .30, a + s * w * .30][::-1], mat, n, -n)
    # Göğüs: saniye kadranı, dişli arka
    m = yonel(DC, DN); K(tr(lathe([(.22, -.10), (.27, -.05), (.265, .045)], BLUE, 16, 0), m), "gogus"); K(tr(lathe([(.262, .040), (.255, .058)], FACE, 16, 0), m), "gogus"); K(tr(cember([(.258, .03), (.305, .035), (.305, .075), (.262, .085), (.255, .055)], BRASS, 16), m), "gogus")
    K(tr(ibre((-.0, -.05, .072), (-.024, .215, .072), .026, STEEL, .005, .60, (0, 0, 1)), m), "ibre"); K(tr(lathe([(.030, .06), (.026, .09)], BRASS, 7, 0), m), "ibre")
    for k in range(6): a = math.tau * k / 6; K(tr(diken((math.cos(a) * .20, math.sin(a) * .20, -.07), (math.cos(a) * .30, math.sin(a) * .30, -.16), .045, BRASS, 4), m), "gogus") # Sırttaki çark dişleri
    K(tube([(V((0, .02, .86)), .045), (V((0, .03, .76)), .075), (V((0, .03, .68)), .045)], BRASS, 7), "govde"); K(tube([(V((0, -.0, 1.28)), .040), (V((0, -.02, 1.40)), .030)], STEEL, 5), chain(["gogus", "kafa"], .04))
    # Baş: ay evresi; bir yanı gece
    H = V((0, -.02, 1.51)); K(put(orb(.145, NIGHT, 2, 0, scale=(1, .55, 1.12)), H), "kafa")
    A = [math.pi * .5 + math.pi * k / 7 for k in range(8)]; K(yaprak([[H + V((math.cos(a) * .155, -.045, math.sin(a) * .175)) for a in A], [H + V((math.cos(a) * .115 + .02, -.098, math.sin(a) * .155)) for a in A], [H + V((math.cos(a) * .045 + .035, -.105, math.sin(a) * .165)) for a in A]], MOON, .010), "kafa")
    for x, z, r in ((-.052, .005, .026), (.045, .010, .026)): b.isi(put(orb(r, EYE, 1, 0, scale=(1.5, .55, .55)), H + V((x, -.108 if x < 0 else -.088, z)), (0, .22 if x < 0 else -.22, 0)), "goz")
    K(ibre(H + V((0, .0, .14)), H + V((.03, .16, .44)), .035, STEEL, .008, .5, (0, 1, 0)), "kafa") # Sorguç: kısa akrep
    # Kollar: ince mil, pirinç eklem
    for n, s in (("sag", -1), ("sol", 1)):
        S, E, W = G["kol_" + n], G["on_" + n], G["el_" + n]; K(put(orb(.068, BRASS, 1, 0), S), "kol_" + n); K(tube([(S, .034), (S.lerp(E, .5), .042), (E, .026)], BLUE, 5), "kol_" + n); K(put(orb(.040, BRASS, 1, 0), E), "on_" + n); K(tube([(E, .026), (E.lerp(W, .4), .036), (W, .022)], STEEL, 5), "on_" + n); K(put(orb(.042, BLUE, 1, 0, scale=(1, 1.2, 1)), W), "el_" + n)
    W = G["el_sol"]
    for q in range(3): K(diken(W + V((0, 0, .02)), W + V(((q - 1) * .05, -.05 - .02 * q, .10)), .016, STEEL, 3), "el_sol")
    # Kılıç: saniye ibresi; halka topuz siper, arkada denge ağırlığı
    W = G["el_sag"]; D = V((.10, -1, .06)).normalized(); tip = W + D * 1.12; K(tube([(W + D * -.16, .020), (W + D * .12, .018)], BRASS, 5), "kilic"); K(tr(cember([(.055, -.012), (.085, -.014), (.085, .014), (.055, .012)], BRASS, 9), yonel(W + D * .10, D)), "kilic"); K(put(orb(.045, BRASS, 1, 0), W - D * .19), "kilic")
    K(ibre(W + D * .10, tip, .036, STEEL, .010, .40, (0, 0, 1)), "kilic"); b.isi(levha([W + D * .55 + V((-.006, 0, .013)), W + D * .55 + V((.006, 0, .013)), W + D * 1.02 + V((.002, 0, .005)), W + D * 1.02 + V((-.002, 0, .005))], light("agiz", "e8f4ff"), (0, 0, .004), (0, 0, -.001)), "kilic")
    # Bacaklar: yelkovan ve akrep
    for n, s in (("sol", 1), ("sag", -1)):
        A_, B_, C_ = (V(bones[q + n][1]) for q in ("but_", "diz_", "ayak_")); K(put(orb(.050, BRASS, 1, 0), A_), "but_" + n); K(ibre(A_, B_ + (B_ - A_) * .06, .082, STEEL, .018, .45, (0, 1, 0)), "but_" + n); K(put(orb(.036, BRASS, 1, 0), B_), "diz_" + n); K(ibre(B_, C_ + V((0, 0, .0)), .078, BLUE, .017, .35, (0, 1, 0)), "diz_" + n); K(ibre(B_ + V((0, .01, .0)), B_ + V((s * .03, -.03, .14)), .03, BRASS, .008, .4, (0, 1, 0)), "diz_" + n)
    # Sarkaç ve pelerin
    K(tube([(V((0, .02, .74)), .010), (V((0, .02, .47)), .010)], BRASS, 3), "sarkac"); K(put(lathe([(.075, -.018), (.082, 0), (.075, .018)], BRASS, 10, 0), (0, .02, .43), (math.pi / 2, 0, 0)), "sarkac")
    K(yaprak([[V((x * .26, .10 + .05 * (1 - abs(x)), 1.27)) for x in (-1, -.5, 0, .5, 1)], [V((x * .34 + .03, .24 + .05 * (1 - abs(x)), 1.06)) for x in (-1, -.5, 0, .5, 1)], [V((x * .37 + .08, .36, .84 - .03 * (k % 2))) for k, x in enumerate((-1, -.5, 0, .5, 1))], [V((x * .34 + .14, .48, .60 - .12 * (k % 2))) for k, x in enumerate((-1, -.5, 0, .5, 1))]], CAPE, .008), chain(["pelerin", "pelerin2"], .10))
    UST = ("kok", "govde", "gogus"); SAG, SOL = ("kol_sag", "on_sag", "el_sag"), ("kol_sol", "on_sol", "el_sol")
    def tut(p, el=None, uc=None, sol=None, al=(0, 0, 0), ar=(0, 0, 0), burk=0.0):
        """el: kılıç elinin dünya noktası; uc: bıçağın baktığı dünya yönü; al, ar: ayak kayması."""
        p["kok.p"] = tuple(V(p.get("kok.p", (0, 0, 0))) + V((0, 0, BOY))); yk = V((0, 0, BOY))
        for n, s, d in (("sol", 1, al), ("sag", -1, ar)): uzuv(p, ("kok", "govde"), ("but_" + n, "diz_" + n, "ayak_" + n), V((s * .19, .02, .0)) + V(d), (s * .5, -1, .2), (0, 0, 0))
        el = G["el_sag"] if el is None else V(el); el = el + yk; uc = D if uc is None else V(uc).normalized(); q = D.rotation_difference(uc); q = (Matrix.Rotation(burk, 3, uc) @ q.to_matrix()).to_euler('XYZ'); uzuv(p, UST, SAG, el, (-1, .3, -.4), (q.x, q.y, q.z)); uzuv(p, UST, SOL, (G["el_sol"] if sol is None else V(sol)) + yk, (.8, .6, -.2)); return p
    E0 = G["el_sag"]
    def tik(t, n): x = (t * n) % 1; return math.exp(-x * 9) * math.cos(x * 26) # Ruhsuz saniye tıkı
    def dur(t, n=4): return {"ibre": tuple(DN * .10 * tik(t, n)), "sarkac": (0, .42 * wave(t, n / 2), 0)}
    def idle(t):
        """Eskrim selamı: bıçağı kadranın önüne kaldırır, bekler, "hazır mısın" gibi iner. İbresi altmışa çarpar, geri düşer."""
        s = wave(t, 2); sl = key(t, (.28, 0), (.36, 1), (.52, 1), (.60, 0)); p = ekle(dur(t, 4), {"govde.p": (.02 * wave(t), 0, -.05 + .012 * s), "govde": (.02, 0, -.35), "gogus": (.02 * s, .02 * wave(t), .10), "kafa": (.04 * s, .10 * wave(t), .25 + .1 * wave(t, 1, .2)), "pelerin": (.05 * wave(t, 2, -.1), .05 * wave(t), 0), "pelerin2": (.08 * wave(t, 2, -.25), .08 * wave(t, 1, -.15), 0), "goz.s": (1, 1, goz_kirp(t, .22) * goz_kirp(t, .78))})
        return tut(p, E0 + V((.16, -.06, .02 + .02 * s)) * (1 - sl) + V((.40, .02, .14)) * sl, V((.12, -1, .10 + .03 * s)) * (1 - sl) + V((.05, -.12, 1)) * sl, G["el_sol"] + V((.0, .06, -.02 * s)), al=(.02, .20, 0), ar=(.02, -.20, 0), burk=.25 * sl)
    def run(t):
        """İbre gibi adımlar: bacaklar bir makas; gövde dimdik, bıçak hep hedefte."""
        s, c = wave(t), wave(t, 1, .25); p = ekle(dur(t, 2), {"govde.p": (0, 0, -.06 + .05 * abs(s)), "govde": (.14, .04 * s, -.20 + .06 * c), "gogus": (-.04, 0, .06), "kafa": (-.06, .06 * s, .12), "pelerin": (.40 + .06 * wave(t, 2), .05 * s, 0), "pelerin2": (.35 + .12 * wave(t, 2, -.2), .08 * wave(t, 1, -.1), 0)})
        return tut(p, E0 + V((.12, -.08, .03 * wave(t, 2))), (.10, -1, .04), G["el_sol"] + V((.05, .10 + .06 * s, -.10)), al=(-.06, -.38 * c, .26 * max(0, -s)), ar=(.06, .38 * c, .26 * max(0, s)))
    def attack(t):
        """Tek çizgi: bıçak omzun arkasından kadran yönünde (soldan sağa) döner, on ikide durur."""
        u = key(t, (0, 0), (.42, 1), (.60, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.84, .95), (1, 0)); p = ekle(dur(t, 1), {"govde.p": (0, .06 * u - .18 * d, -.04 - .06 * d), "govde": (-.05 * u + .14 * d, 0, -.30 - .45 * u + .60 * d), "gogus": (0, 0, -.30 * u + .35 * d), "kafa": (0, 0, .55 * u - .55 * d + .2), "pelerin": (.1 * d, .2 * u, .3 * d), "pelerin2": (.2 * d, .2 * u, .4 * d), "goz.s": 1 + .3 * u})
        return tut(p, yol(t, (0, E0 + V((.16, -.06, .02))), (.42, (-.50, .20, 1.40)), (.60, (-.52, .22, 1.42)), (.66, (-.42, -.42, 1.24)), (.70, (.02, -.58, 1.12)), (.84, (.10, -.56, 1.10)), (1, E0 + V((.16, -.06, .02)))), yol(t, (0, (.12, -1, .1)), (.42, (-.55, .75, .55)), (.60, (-.55, .75, .55)), (.655, (-1, -.35, .15)), (.70, (.25, -1, -.05)), (.84, (.75, -.8, -.1)), (1, (.12, -1, .1))), al=(.02, .20 + .06 * d, 0), ar=(.02, -.20 - .22 * d, .05 * u), burk=1.3 * (u + d) * .6)
    def lunge(t):
        """.857 sn, .6'da saplar: önce yana döner, ibre inceliğine iner (kaybolur, .15-.4), karşında yeniden açılır; bütün boyu tek düz çizgi: arka ayaktan bıçağın ucuna."""
        w = key(t, (.05, 1), (.20, .06), (.42, .06), (.52, 1)); u = key(t, (0, 0), (.20, .6), (.55, 1), (.64, 1), (.70, 0)); d = key(t, (.63, 0), (.70, 1), (.85, 1), (1, 0)); p = ekle(dur(t, 1), {"kok.s": (w, 1, 1 + .10 * (1 - w)), "govde.p": (0, .14 * u - .34 * d, -.05 - .08 * u - .20 * d), "govde": (-.08 * u + .26 * d, 0, -.35 - .25 * u + .10 * d), "gogus": (.05 * d, 0, .10 - .20 * d), "kafa": (-.20 * d, 0, .30 + .20 * u), "pelerin": (.15 * u + .5 * d, 0, 0), "pelerin2": (.15 * u + .5 * d, 0, 0), "goz.s": 1 + .35 * u})
        return tut(p, yol(t, (0, E0 + V((.16, -.06, .02))), (.30, (-.44, .10, 1.24)), (.64, (-.40, .14, 1.26)), (.70, (-.10, -.92, 1.10)), (.85, (-.10, -.92, 1.10)), (1, E0 + V((.16, -.06, .02)))), V((.12, -1, .06 - .05 * d)), G["el_sol"] + V((-.04, .34, -.24)) * d, al=(.0, .20 + .46 * d, 0), ar=(.02, -.20 - .50 * d + .1 * u, .10 * key(t, (.60, 0), (.66, 1), (.70, 0))))
    def parry(t):
        """.6 sn: durduğu an. Daha ikinci karede bıçak kadranın önündedir; çarpar, titrer, bileği döner ve ucu yine sana bakar."""
        c = key(t, (0, .55), (.08, 1), (.50, 1), (.85, 0)); j = yay(t, 4, 6); fl = key(t, (.45, 0), (.66, 1), (1, 0)); p = ekle(dur(t, 1), {"govde.p": (0, .07 * c, -.06 * c - .03), "govde": (-.06 * c, 0, -.35 + .25 * c + .04 * j), "gogus": (.03 * j, 0, .10), "kafa": (.06 * c, 0, .25 - .20 * c), "pelerin": (-.20 * c + .1 * j, 0, 0), "pelerin2": (-.25 * c + .2 * j, 0, 0), "goz.s": (1 + .3 * c, 1, 1 + .5 * c), "ibre": tuple(DN * .4 * j)})
        return tut(p, E0 + V((.16, -.06, .02)) * (1 - c) + V((.10, .02, -.12 + .02 * j)) * c, V((.12, -1, .10)) * (1 - c) + V((.92, -.22 + .1 * j, .55 + .06 * j)) * c + V((-.4, 0, .9)) * fl * (1 - c), G["el_sol"] + V((-.02, .08, .06)) * c, al=(.02, .24, 0), ar=(.02, -.16, 0), burk=.6 * c)
    def blink(t):
        """.4 sn: topuğunda döner, kenarına gelir, bir çizgi kalır; çizgi de bir sonraki saniyeye geçer. Son karesi yoktur."""
        w = key(t, (0, 1), (.60, .05)); h = key(t, (.62, 1), (1, .02)); p = ekle(dur(t, 1), {"kok.s": (w * h if t > .62 else w, max(.02, h), max(.02, h) * (1 + .18 * (1 - w))), "govde": (0, 0, -.35), "govde.p": (0, 0, .10 * (1 - w)), "kafa": (-.1, 0, .3), "gogus": (0, 0, .10), "pelerin": (-.2 * (1 - w), 0, .5 * (1 - w))}); p["kok.p"] = (0, 0, .75 * (1 - h)); v = 1 - w
        return tut(p, E0 + V((.30 * v + .16, .10 * v - .06, .22 * v)), V((.05, -1 + .9 * v, 1.0 * v + .1)), al=(.02 - .12 * v, .2 - .2 * v, 0), ar=(.02 + .12 * v, -.2 + .2 * v, 0))
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); p = ekle(dur(t, 1), {"govde.p": (0, .11 * v, -.05), "govde": (-.12 * v, .08 * v, -.35 + .25 * v), "gogus": (-.16 * v, .06 * v, .1 + .18 * v), "kafa": (-.25 * v, .3 * v, .25), "ibre": tuple(DN * -1.2 * v), "pelerin": (-.2 * v, 0, 0), "pelerin2": (-.3 * v, 0, 0), "goz.s": (1.1, 1, 1 - .85 * v)}); return tut(p, E0 + V((.02, .10, .10)) * v + V((.16, -.06, .02)) * (1 - v), V((-.5 * v + .12, -1, .5 * v + .1)), al=(.02, .26, 0), ar=(.02, -.16, .06 * v))
    def die(t):
        """Son saniyeyi harcar: kılıcını iki adım önüne saplar, dayanmak ister; ibresi altmışa geçer ve bütün eklemleri boşalır. Kadran öne kapanır, ay kararır. Dikili ibre titremeye devam eder."""
        a = key(t, (0, 0), (.20, 1)); f = key(t, (.34, 0), (.62, 1)); j = yay((t - .20) * 2.2, 5, 2.2) if t > .20 else 0; jj = yay((t - .62) * 3, 2, 5) if t > .62 else 0; p = ekle({"sarkac": (0, .42 * wave(t, 2) * (1 - f), 0)}, {"ibre": tuple(DN * -(2.4 * key(t, (.26, 0), (.36, 1)))), "govde.p": (.0, -.10 * a + .10 * f, -.10 * a - .70 * f), "govde": (.18 * a + .10 * f, .12 * f, -.35 + .3 * a), "gogus": (.10 * a + .85 * f + .05 * jj, .10 * f, 0), "gogus.p": (0, -.02 * f, -.12 * f), "kafa": (.15 * a + .35 * f, .9 * f, .25), "kafa.p": (.04 * f, .02 * f, -.05 * f), "pelerin": (.1 * a - .55 * f, 0, 0), "pelerin2": (-.1 * a - .35 * f, .1 * f, 0), "goz.s": (1, 1, max(.02, 1 - key(t, (.36, 0), (.60, 1))))})
        SW = V((-.16, -.62, .92)); tut(p, yol(t, (0, E0 + V((.16, -.06, .02))), (.12, (-.30, -.40, 1.35)), (.20, SW), (.40, SW), (.62, (-.40, -.36, .20)), (1, (-.40, -.36, .16))), yol(t, (0, (.12, -1, .1)), (.12, (.0, -.3, -1)), (.20, (0, -.06, -1)), (1, (0, -.06, -1))), G["el_sol"] + V((-.02, -.30, -.60)) * a * (1 - f) + V((-.06, -.42, -1.26)) * f, al=(.05 + .10 * f, .12 + .22 * f, 0), ar=(-.02 - .12 * f, -.10 - .10 * f, 0))
        if t >= .20: q = D.rotation_difference(V((.0, -.06, -1)).normalized()).to_matrix().to_4x4(); SW = SW + V((0, 0, BOY)); piv = SW + V((0, -.06, -1)).normalized() * 1.08; Mw = Matrix.Translation(piv) @ Euler((.10 * j, .16 * j, 0)).to_matrix().to_4x4() @ Matrix.Translation(SW - piv) @ q @ Matrix.Translation(-E0); dunyada(p, UST + SAG, "kilic", Mw)
        return p
    for n, sec, f in (("idle", 4.0, idle), ("run", .8, run), ("attack", .65, attack), ("hit", .27, hit), ("die", 1.8, die), ("lunge", .857, lunge), ("parry", .6, parry), ("blink", .4, blink)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_101 import unsigned
    reset(100); pisir("saniye", [second(), unsigned()])
if __name__ == "__main__": uret()
