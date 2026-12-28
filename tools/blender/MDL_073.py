"""MDL_073 Capling / Şapkacık (ENM_010, küçük boyu ENM_016): dağıtılmamış bir çocuk mektubunun üstünde biten mantar.
Alnında mektubun pulu, göğsünde önlük gibi mektubun kendisi (ev, güneş, el ele iki kişi, "Dear Papa"). Yatınca sıradan mantardır; pulu onu ele verir.
Klipler: idle run attack hit die + hide (yere çömelir, şapka yere oturur) rise (fırlayıp kalkar). Atlas MDL_074 ile ortak: assets/textures/sapkali_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *

def capling():
    CAP = sapka(paint("c_sapka", "1c0c26", "4a2452", "94607c", scale=1.9, edge=.7, bump=.5, crack=.25, stain="2a3a5a"), benek=.5, benek_renk="cdbd98", kenar=.16, ust_iz=.8, solungac=26)
    BABY = sapka(paint("c_bebek", "2a1434", "6a3a68", "b27e96", scale=2.4, edge=.7), kenar=.35, solungac=16)
    FLESH = paint("c_govde", "5c4a5c", "b7a3a0", "efe0c8", scale=2.4, stroke=(2.4, 2.4, .4), bump=.5, edge=.6, stain="7a5a80")
    ROOT = paint("c_kok", "231a26", "5c4a52", "a08c86", scale=3.4, stroke=(1.6, 1.6, .5), bump=.7, edge=.7)
    PAPER = paint("c_mektup", "7a694c", "c4b088", "efe2bc", scale=2.0, edge=.7, bump=.2, stain="6a5a78")
    DARK = paint("c_kara", "050409", "0c0a14", "191524", edge=.1)
    ROPE = paint("c_ip", "3a2c1c", "7d6442", "bda678", scale=4, edge=.5)
    EYE = light("goz", "3dff9a")
    T = .46 # Şapkanın geriye yatışı: yüz oyun kamerasından görünür.
    n = V((0, -math.sin(.95), math.cos(.95))); damga(CAP, PUL, (0, -.33, .985), n, (0, 0, 1), .25, .27, .2, don=.12)
    damga(PAPER, COCUK, (0, -.28, .245), (0, -1, 0), (0, 0, 1), .33, .25, .2)
    b = Beden("MDL_073", {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .13)), "bas": ("govde", (0, 0, .36)), "sapka": ("bas", (0, 0, .6)), "bebek": ("sapka", (.2, .12, .92)), "onluk": ("govde", (0, -.24, .36)),
        "kol_sol": ("govde", (.2, -.02, .38)), "el_sol": ("kol_sol", (.36, -.08, .27)), "kol_sag": ("govde", (-.2, -.02, .38)), "el_sag": ("kol_sag", (-.36, -.08, .27)), "ayak_sol": ("kok", (.12, 0, .16)), "ayak_sag": ("kok", (-.12, 0, .16)), "goz": ("bas", (0, -.2, .47))})
    b.koy(lathe([(.1, .07), (.2, .1), (.255, .2), (.235, .33), (.2, .46), (.17, .62)], FLESH, 11, .012), chain(["govde", "bas"], .1))
    cap = put(kap(.53, .37, CAP, 17, .05, sark=.05, halka=(.95, .72, .4), alt=(.62,)), (0, .03, .59), (-T, 0, 0)); b.koy(cap, "sapka")
    for x, y, z, r, a in ((.23, .16, .83, .14, .3), (.05, .29, .81, .09, -.1)): # Tepesinde büyüyen iki kardeşi
        b.koy(tube([(V((x, y, z - .1)), .035), (V((x + a * .1, y + .02, z + .03)), .026)], FLESH, 5), "bebek"); b.koy(put(kap(r, r * .8, BABY, 8, .04, halka=(.8, .4), alt=()), (x + a * .1, y + .02, z + .02), (-.15, a, 0)), "bebek")
    for s in (-1, 1): # İri, meraklı çocuk gözleri; biri azıcık büyük
        k = 1.0 if s < 0 else 1.14
        b.koy(put(orb(.075 * k, DARK, 2, 0, scale=(.95, .5, 1.2)), (s * .088, -.175, .475), (0, s * .1, s * .35)), "bas"); b.isi(put(orb(.05 * k, EYE, 2, 0, scale=(.9, .5, 1.25)), (s * .086, -.212, .478), (0, s * .1, s * .35)), "goz")
    b.koy(tube([(V((-.05, -.216, .375)), .008), (V((-.01, -.232, .362)), .014), (V((.05, -.218, .384)), .008)], DARK, 4), "bas") # Yarım gülümseme
    # Önlük: katlanmış mektup, boynundan iple bağlı
    rows = [[V((math.sin(a) * (.262 + .03 * i), -math.cos(a) * (.262 + .03 * i) - .01, .36 - i * .125 + .012 * math.cos(a * 9 + i))) for a in (-.66, -.22, .22, .66)] for i in range(3)]
    b.koy(yaprak(rows, PAPER, .006), chain(["govde", "onluk"], .06) if False else (lambda co: {"govde": 1 - soft((.35 - co.z) / .22), "onluk": soft((.35 - co.z) / .22)}))
    b.koy(tube([(V((math.sin(a) * .235, -math.cos(a) * .235, .375)), .011) for a in [math.tau * k / 9 for k in range(10)]], ROPE, 3), "govde")
    for s, m in ((1, "sol"), (-1, "sag")):
        b.koy(tube([(V((s * .18, -.01, .39)), .05), (V((s * .3, -.05, .31)), .038), (V((s * .38, -.1, .24)), .034)], ROOT, 5), chain(["kol_" + m, "el_" + m], .05))
        for q in (-.5, .1, .7): b.koy(tube([(V((s * .375, -.095, .245)), .022), (V((s * (.4 + .06 * math.cos(q)), -.13 - .05 * math.sin(q + .5), .19 - .02 * q)), .004)], ROOT, 3), "el_" + m)
        b.koy(tube([(V((s * .11, 0, .17)), .085), (V((s * .13, -.01, .07)), .075), (V((s * .13, -.03, .015)), .085)], ROOT, 6), "ayak_" + m)
        for q in (-1, 0, 1): b.koy(tube([(V((s * .13 + q * .045, -.07, .035)), .03), (V((s * .13 + q * .085, -.185, .008)), .005)], ROOT, 3), "ayak_" + m)
    def idle(t):
        """Etrafına bakınır, şapkası bir vuruş geriden gelir; bir kez göz kırpar."""
        s = wave(t); k = key(t, (.60, 1), (.64, .08), (.67, .08), (.72, 1)); look = key(t, (.05, 0), (.18, 1), (.42, 1), (.55, -1), (.85, -1), (.97, 0))
        return {"govde.p": (.012 * look, 0, .012 * s), "govde.s": (1 - .025 * s, 1 - .025 * s, 1 + .035 * s), "govde": (0, .05 * look, 0), "bas": (0, 0, .28 * look), "sapka": (.05 * wave(t, 1, -.18), -.05 * look, .06 * look), "bebek": (.12 * wave(t, 2, -.1), .1 * wave(t, 1, .3), 0), "onluk": (-.05 + .06 * wave(t, 1, -.2), 0, 0),
            "kol_sol": (-.1 * s, -.08 * s, 0), "kol_sag": (.08 * s, .08 * s, 0), "el_sol": (0, -.2 * max(0, look), 0), "goz.s": (1, 1, k)}
    def run(t):
        """Paytak sekme: iki ayak arasında yuvarlanır, şapka her basışta çöker."""
        s, h = wave(t), abs(wave(t, 1, .25)); q = 1 - h
        return {"govde.p": (.03 * s, 0, .10 * h - .03), "govde": (.20, .17 * s, .12 * s), "govde.s": (1 + .08 * q, 1 + .08 * q, 1 - .12 * q), "bas": (-.05, -.08 * s, -.1 * s), "sapka": (-.14 + .2 * abs(wave(t, 1, .12)), -.16 * wave(t, 1, -.1), 0), "bebek": (.3 * wave(t, 2, -.2), .2 * s, 0), "onluk": (-.25 - .2 * wave(t, 2, .1), 0, 0),
            "kol_sol": (.5 * s, -.55, 0), "kol_sag": (-.5 * s, .55, 0), "el_sol": (-.2, -.3, 0), "el_sag": (-.2, .3, 0), "ayak_sol": (-.85 * wave(t, 1, .02), 0, 0), "ayak_sag": (.85 * wave(t, 1, .02), 0, 0), "ayak_sol.p": (0, 0, .11 * max(0, wave(t, 1, .27))), "ayak_sag.p": (0, 0, .11 * max(0, wave(t, 1, .77)))}
    def attack(t):
        """Büzülür, şapkasıyla koç gibi sıçrar, çarpınca şapka titrer, sersemleyip doğrulur."""
        c = key(t, (0, 0), (.3, 1), (.4, 0)); f = key(t, (.3, 0), (.46, 1), (.62, .75), (1, 0)); u = key(t, (.32, 0), (.42, 1), (.52, 0)); j = yay(max(0, (t - .48) / .52), 3) if t > .48 else 0
        return {"govde.p": (0, .10 * c - .34 * f, -.09 * c + .16 * u), "govde": (-.25 * c + .75 * f, 0, 0), "govde.s": (1 + .22 * c - .1 * u, 1 + .22 * c - .1 * u, 1 - .3 * c + .22 * u), "bas": (-.1 * c, 0, 0), "sapka": (-.25 * c + .55 * f + .3 * j, 0, .12 * j), "bebek": (.5 * j, .4 * j, 0), "onluk": (-.6 * f, 0, 0),
            "kol_sol": (.9 * f - .4 * c, -.5 * c - .9 * f, 0), "kol_sag": (.9 * f - .4 * c, .5 * c + .9 * f, 0), "ayak_sol": (.6 * f, 0, 0), "ayak_sag": (.8 * f, 0, 0), "ayak_sol.p": (0, -.2 * f, .12 * u), "ayak_sag.p": (0, -.2 * f, .12 * u), "goz.s": (1, 1, 1 - .55 * max(c, f))}
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return {"govde.p": (0, .15 * v, .05 * v), "govde": (-.45 * v, .2 * v, .15 * v), "govde.s": (1 + .15 * v, 1 + .15 * v, 1 - .2 * v), "sapka": (.5 * v, .15 * v, .25 * v), "bebek": (.6 * v, 0, 0), "onluk": (-.7 * v, 0, 0), "kol_sol": (-.9 * v, -1.0 * v, 0), "kol_sag": (-.9 * v, 1.0 * v, 0), "goz.s": (1.25, 1, 1 - .8 * v), "ayak_sol": (-.3 * v, 0, 0)}
    def die(t):
        """Şişer, puf diye söner: gövde içine çöker, şapka kenarı yere değer, ezilir; önlük (mektup) en üstte açılıp kalır."""
        b_ = key(t, (0, 0), (.22, 1), (.34, 0)); f = key(t, (.26, 0), (.55, 1)); j = yay(max(0, t - .5) * 2, 2, 5) if t > .5 else 0; tip = key(t, (.5, 0), (.9, 1))
        return {"govde.p": (0, .04 * f, .05 * b_ - .06 * f), "govde.s": (1 + .3 * b_ - .25 * f, 1 + .3 * b_ - .25 * f, 1 + .12 * b_ - .84 * f), "sapka.p": (0, 0, .0), "sapka.s": (1 + .12 * b_ + .5 * f, 1 + .12 * b_ + .5 * f, 1 + .1 * b_ + 1.9 * f * (1 - .55 * tip)), "sapka": (T * f + .1 * j, .14 * tip, .3 * f), "bebek": (.4 * j, .9 * tip, 0), "bebek.s": 1 - .35 * tip,
            "onluk": (-1.5 * f, 0, 0), "kol_sol": (0, -.7 * b_ + .5 * f, 0), "kol_sag": (0, .7 * b_ - .5 * f, 0), "goz.s": (1, 1, max(.02, 1 - 1.2 * f)), "ayak_sol": (0, 0, -.5 * f), "ayak_sag": (0, 0, .5 * f), "ayak_sol.p": (.10 * f, -.12 * f, -.05 * f), "ayak_sag.p": (-.10 * f, -.12 * f, -.05 * f)}
    def low(v, j=0.0):
        """v=1: gövde toprağın içinde, şapka yerde düz durur."""
        return {"govde.p": (0, 0, -.52 * v), "sapka": (T * v + .12 * j, .08 * j, .35 * v), "bebek": (.3 * j, .3 * j, 0), "kol_sol": (0, 1.1 * v, 0), "kol_sag": (0, -1.1 * v, 0), "ayak_sol.p": (0, 0, -.25 * v), "ayak_sag.p": (0, 0, -.25 * v), "onluk": (.1 * v, 0, 0), "goz.s": (1, 1, max(.05, 1 - v))}
    def hide(t):
        up = key(t, (0, 0), (.2, 1), (.38, 0)); v = key(t, (.22, 0), (.6, 1)); p = low(v, yay(max(0, t - .58) * 2, 2, 5) if t > .58 else 0); p["govde.p"] = (0, 0, .07 * up - .52 * v); p["govde"] = (0, 0, 1.2 * v); return p
    def rise(t):
        """Önce şapka titrer (uyarı), sonra tapa gibi fırlar."""
        sh = key(t, (0, 0), (.1, 1), (.4, 1), (.48, 0)) * wave(t, 9); v = 1 - key(t, (.42, 0), (.62, 1)); up = key(t, (.42, 0), (.64, 1), (.82, 0)); q = key(t, (.78, 0), (.86, 1), (1, 0))
        p = low(v, .7 * sh); p["govde.p"] = (0, 0, -.52 * v + .24 * up); p["ayak_sol.p"] = p["ayak_sag.p"] = (0, 0, -.25 * v + .26 * up); p["govde.s"] = (1 - .12 * up + .16 * q, 1 - .12 * up + .16 * q, 1 + .2 * up - .22 * q); p["kol_sol"] = (0, 1.1 * v - 1.5 * up, 0); p["kol_sag"] = (0, -1.1 * v + 1.5 * up, 0); p["sapka"] = (T * v + .1 * sh + .35 * q - .2 * up, .06 * sh, .35 * v); return p
    for n_, sec, f in (("idle", 2.6, idle), ("run", .5, run), ("attack", .55, attack), ("hit", .27, hit), ("die", .8, die), ("hide", .6, hide), ("rise", .8, rise)): b.klip(n_, sec, f)
    return b.kapat()

def uret():
    from MDL_074 import bellcap
    reset(73); pisir("sapkali", [capling(), bellcap()])
if __name__ == "__main__": uret()
