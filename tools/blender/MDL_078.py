"""MDL_078 Borrowed Voice / Ödünç Ses (ENM_015): arkadan bakınca bir meslektaş: lonca armalı pelerin, çanta, sıcak kehribar fener. Önü boştur;
pelerinin içinde mantar büyümüş, elindeki mektubu okuyup sahibinin sesini takınır. Kehribar normalde yaşayanın ışığıdır: bu fener de ödünçtür.
Klipler: idle run attack hit die + call (kollarını açar, fenerini kaldırıp çağırır, içi şişer). Atlas MDL_076 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *

def voice():
    CLOAK = paint("v_pelerin", "20180f", "5c4a30", "a68c5a", scale=1.5, stroke=(2.4, 2.4, .3), bump=.55, edge=.9, stain="3a2a50", moss=.0)
    IN = paint("v_ic", "07060c", "15121e", "2c2638", scale=1.6, stroke=(2, 2, .4), edge=.25)
    FLESH = paint("v_govde", "4c4056", "a08e9a", "e8d8c4", scale=2.4, stroke=(2.4, 2.4, .35), bump=.7, edge=.6)
    HEAD = sapka(paint("v_bas", "1a2444", "41608e", "a0c4d8", scale=2, edge=.7), kenar=.7, damar=.8, solungac=20); CAP = sapka(paint("v_mantar", "2a1434", "66386c", "b27e96", scale=2.2, edge=.7), kenar=.5, solungac=16)
    ROOT = paint("v_kok", "2a1c20", "6e5248", "b4957c", scale=3.2, stroke=(2, 2, .5), bump=.7, edge=.7); LEATHER = paint("v_canta", "1a100c", "5a3a24", "9e7448", scale=2.2, edge=.9, crack=.3)
    PAPER = paint("v_mektup", "7a694c", "c8b68e", "f0e4c0", scale=2.0, edge=.7, bump=.2); IRON = paint("v_demir", "15161d", "474c5a", "a9b0bd", scale=2.4, edge=1.0); ROPE = paint("v_ip", "3a2c1c", "8a7048", "cdb684", scale=4, edge=.5)
    EYE, FIRE = light("goz", "3dff9a"), light("alev", "ffa02e")
    damga(CLOAK, ARMA, (0, .44, 1.0), (0, 1, .1), (0, 0, 1), .42, .42, .2, guc=.85); damga(LEATHER, MUHUR, (-.50, .02, .66), (-1, 0, .1), (0, 0, 1), .16, .16, .1)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .02, .72)), "gogus": ("govde", (0, .03, 1.08)), "kafa": ("gogus", (0, .04, 1.40)), "uc": ("kafa", (0, .26, 1.86)), "etek_ark": ("govde", (0, .4, .66)), "etek_sol": ("govde", (.38, 0, .66)), "etek_sag": ("govde", (-.38, 0, .66)), "canta": ("govde", (-.40, .02, .86)),
        "ic": ("govde", (0, .06, .72)), "ic2": ("ic", (0, .0, 1.12)), "goz": ("kafa", (0, -.12, 1.56)), "kol_sol": ("gogus", (.32, -.02, 1.24)), "el_sol": ("kol_sol", (.50, -.24, .98)), "mektup": ("el_sol", (.36, -.52, 1.04)), "kol_sag": ("gogus", (-.32, -.02, 1.24)), "el_sag": ("kol_sag", (-.52, -.20, .98)), "fener": ("el_sag", (-.52, -.48, 1.0))}
    b = Beden("MDL_078", bones)
    # Tek parça kabuk: etekten kukuletanın ucuna; önü açık. (yarıçap, z, açıklık yarı açısı, arkaya kayma)
    prof = [(.60, .05, .50, .06), (.54, .34, .52, .04), (.46, .68, .60, .03), (.41, 1.0, .66, .03), (.43, 1.24, .62, .03), (.27, 1.38, .50, .05), (.29, 1.54, .92, .04), (.27, 1.72, .95, .07), (.17, 1.86, 1.0, .15), (.012, 1.95, .3, .27)]
    cols = 12; rows = []
    for i, (r, z, op, back) in enumerate(prof):
        row = []
        for j in range(cols):
            a = op + (math.tau - 2 * op) * j / (cols - 1); fold = 1 + (.10 * math.sin(j * 2.1 + .6) if i < 3 else .03 * math.sin(j * 2.1)) * (1 - i / 9); tear = R(-.05, .09) if i == 0 else 0
            row.append(V((math.sin(a) * r * fold, -math.cos(a) * r * fold * .9 + back, z + tear + (.05 * max(0, math.cos(a)) if i in (6, 7) else 0))))
        rows.append(row)
    shell = yaprak(rows, CLOAK, .013); me = shell.data; me.materials.append(IN)
    for p in me.polygons:
        c = p.center; axis = V((0, .06 + (.12 if c.z > 1.75 else 0), c.z))
        if (c - axis).dot(p.normal) < 0: p.material_index = 1
    def drape(co):
        if co.z > 1.22: w = soft((co.z - 1.30) / .14); return {"gogus": 1 - w, "kafa": w} if co.z < 1.75 else {"kafa": 1 - soft((co.z - 1.78) / .12), "uc": soft((co.z - 1.78) / .12)}
        if co.z > .74: w = soft((co.z - .8) / .3); return {"govde": 1 - w, "gogus": w}
        d = soft((.74 - co.z) / .55); side = "etek_ark" if co.y > .16 and abs(co.x) < .42 else ("etek_sol" if co.x > 0 else "etek_sag"); return {"govde": 1 - d, side: d}
    b.koy(shell, drape)
    b.koy(tube([(V((math.sin(a) * .285, -math.cos(a) * .26 + .05, 1.375 + .02 * math.cos(a))), .024) for a in [.45 + (math.tau - .9) * k / 8 for k in range(9)]], ROPE, 3), "gogus") # Yaka ipi, ucunda lonca düğmesi
    b.koy(put(orb(.05, IRON, 1, 0, scale=(1, .5, 1)), (.13, -.21, 1.37)), "gogus")
    # İçi: ayak yerine kökler, gövde yerine sap, yüz yerine şapka
    b.koy(tube([(V((0, .06, .10)), .13), (V((.03, .05, .42)), .10), (V((-.03, .07, .78)), .10), (V((.02, .06, 1.12)), .085), (V((0, .05, 1.45)), .065)], FLESH, 6, .015), lambda co: {"govde": 1 - soft((co.z - .6) / .3), "ic": soft((co.z - .6) / .3)} if co.z < 1.0 else {"ic": 1 - soft((co.z - 1.0) / .25), "ic2": soft((co.z - 1.0) / .25)})
    for k in range(6): a = -1.9 + k * .76; b.koy(tube([(V((0, .05, .13)), .055), (V((math.sin(a) * .22, -math.cos(a) * .24, .05)), .03), (V((math.sin(a) * .40, -math.cos(a) * .46, .01)), .004)], ROOT, 3), "kok")
    b.koy(put(kap(.205, .15, HEAD, 10, .05, sark=.03, halka=(.8, .4), alt=(.55,)), (0, .0, 1.61), (-.22, 0, 0)), "goz")
    for s in (-1, 1): b.isi(put(lathe([(.038, 0), (.026, .024)], EYE, 8, 0), (s * .08, -.195, 1.475), (math.pi / 2, 0, 0), (1, 1, 1.25)), "goz")
    for x, y, z, r, a, bone in ((.15, -.17, 1.13, .13, .5, "ic2"), (-.14, -.19, 1.0, .115, -.5, "ic2"), (.10, -.23, .76, .12, .4, "ic")):
        b.koy(tube([(V((0, .02, z - .12)), .035), (V((x * .8, y * .8, z - .06)), .03), (V((x, y, z + .01)), .025)], FLESH, 4), bone); b.koy(put(kap(r, r * .7, CAP if z < 1.1 else HEAD, 7, .05, halka=(.6,), alt=()), (x, y, z), (.25, a * .5, 0)), bone)
    for n, s in (("sol", 1), ("sag", -1)): # Boş kollar: yen ağzından kök çıkar
        w = V((s * .50, -.26, .98)); h = V((.38, -.50, 1.02)) if s > 0 else V((-.52, -.47, 1.0))
        b.koy(tube([(V((s * .27, .02, 1.25)), .13), (V((s * .43, -.06, 1.12)), .13), (w, .13), (w + (h - w) * .45, .165)], CLOAK, 6, .008), chain(["gogus", "kol_" + n, "el_" + n], .09)); d = (h - w).normalized(); b.koy(tube([(w + (h - w) * .455, .15), (w + (h - w) * .47, .15)], IN, 6), "el_" + n)
        for q in (-1, 0, 1): b.koy(tube([(w + (h - w) * .4, .035), (h + V((0, 0, q * .05)), .026), (h + V((-s * .10, -.04, q * .06)), .005)], ROOT, 4), "el_" + n)
    b.koy(put(yaprak([[(-.17, .0, .2), (0, .03, .21), (.17, .0, .2)], [(-.17, .015, .0), (0, .035, 0), (.17, .015, .0)], [(-.16, .0, -.2), (0, .02, -.21), (.17, -.01, -.19)]], PAPER, .007), (.30, -.55, 1.06), (-.55, 0, .25)), "mektup")
    n = V((0, -math.cos(.55), math.sin(.55))); damga(PAPER, EL_YAZISI, (.30, -.55, 1.06), n, (0, 0, 1), .30, .34, .12, don=0); damga(PAPER, ZARF_ARKA, (.30, -.55, 1.06), -n, (0, 0, 1), .32, .34, .12)
    # Ödünç fener
    F = V((-.52, -.50, .74)); b.koy(tube([(F + V((0, 0, .29)), .012), (F + V((0, 0, .15)), .012)], IRON, 3), "fener"); b.koy(put(lathe([(.10, 0), (.07, .05), (.015, .1)], IRON, 6, 0), F + V((0, 0, .08))), "fener"); b.koy(put(lathe([(.075, 0), (.09, .03)], IRON, 6, 0), F + V((0, 0, -.13))), "fener")
    for k in range(4): a = math.tau * k / 4 + .4; p = F + V((math.cos(a) * .07, math.sin(a) * .07, -.11)); b.koy(tube([(p, .010), (p + V((0, 0, .2)), .010)], IRON, 3), "fener")
    b.isi(put(orb(.056, FIRE, 1, 0, scale=(1, 1, 1.5)), F + V((0, 0, -.02))), "fener")
    # Ulak çantası: ağzından taşan mektuplar, çapraz kayış
    b.koy(put(block((.13, .30, .26), LEATHER, .008, 0, .025), (-.50, .02, .66), (0, -.08, 0)), "canta"); b.koy(put(block((.16, .32, .07), LEATHER, .005, 0, .02), (-.50, .02, .80), (0, -.08, 0)), "canta")
    for y, r in ((-.07, .2), (.05, -.12)): b.koy(put(levha([(0, -.08, -.1), (0, .08, -.1), (0, .08, .1), (0, -.08, .1)], PAPER, (.005, 0, 0), (-.005, 0, 0)), (-.505, y, .88), (r, 0, 0)), "canta")
    b.koy(tube([(V((-.47, .10, .80)), .02), (V((-.30, .40, 1.02)), .02), (V((.05, .455, 1.20)), .02), (V((.27, .30, 1.33)), .02), (V((.28, .06, 1.38)), .02), (V((.20, -.16, 1.36)), .015)], LEATHER, 3), lambda co: {"govde": 1 - soft((co.z - .8) / .3), "gogus": soft((co.z - .8) / .3)})
    def idle(t):
        """Mektubu okur: başı satırla birlikte sağa sola gider, satır sonunda duraklar; içindeki mantarlar başka bir ritimle soluk alır."""
        s = wave(t); line = key(t, (0, -1), (.30, 1), (.36, -1), (.68, 1), (.74, -1), (.94, .3), (1, -1))
        return {"govde.p": (0, 0, .015 * s), "gogus": (.03 * s, 0, .02 * line), "kafa": (.14, 0, .16 * line), "uc": (.06 * wave(t, 1, -.2), .05 * s, 0), "ic.s": 1 + .05 * wave(t, 3), "ic2.s": 1 + .07 * wave(t, 3, -.2), "goz": (0, 0, .10 * line), "goz.p": (.012 * line, 0, 0), "kol_sol": (-.05 * s, 0, 0), "mektup": (.05 * s, 0, .04 * wave(t, 2)), "kol_sag": (.03 * s, 0, 0), "fener": (.07 * wave(t, 1, .2), .09 * wave(t, 1, -.1), 0), "canta": (0, .03 * s, 0), "etek_ark": (.04 * wave(t, 1, -.1), 0, 0), "etek_sol": (0, -.03 * wave(t, 1, .1), 0), "etek_sag": (0, .03 * wave(t, 1, .3), 0)}
    def run(t):
        """Adım atmaz; insan yürüyüşünü taklit eden, bir vuruş yanlış sallanan süzülüş."""
        s = wave(t); return {"govde.p": (.04 * s, 0, .05 + .03 * wave(t, 2)), "govde": (.20, .07 * s, .06 * s), "gogus": (.05, -.10 * wave(t, 1, -.1), -.08 * s), "kafa": (-.20, .12 * wave(t, 1, -.2), 0), "uc": (-.25 + .12 * wave(t, 2, -.2), 0, .15 * s), "etek_ark": (.42 + .10 * wave(t, 2, -.15), 0, .1 * s), "etek_sol": (.24, -.12 - .08 * wave(t, 2), 0), "etek_sag": (.24, .12 + .08 * wave(t, 2, .5), 0), "kol_sol": (-.12 + .10 * s, 0, 0), "mektup": (.25 + .1 * wave(t, 2), 0, 0), "kol_sag": (-.25 - .12 * s, 0, 0), "fener": (.35 + .18 * wave(t, 2, .2), .15 * s, 0), "canta": (.2 + .08 * wave(t, 2, .3), .10 * abs(s), 0), "ic2": (0, .08 * wave(t, 1, -.25), 0)}
    def attack(t):
        """0-0.5 sn: mektubu yüzüne çeker, son satırı okur, gerilir; 0.5 sn'de sayfayı savurur, pelerin arkadan gelir."""
        u = key(t, (0, 0), (.40, 1), (.50, 1.05), (.60, 0)); d = key(t, (.50, 0), (.60, 1), (.74, .85), (1, 0)); tr = u * wave(t, 12) * .03
        return {"govde.p": (0, .08 * u - .16 * d, .03 * u - .05 * d), "govde": (-.10 * u + .20 * d, 0, 0), "gogus": (-.14 * u + .16 * d, 0, -.40 * u + .50 * d), "kafa": (.22 * u - .22 * d, 0, .30 * u - .35 * d), "uc": (.3 * u - .5 * d, 0, 0), "ic2.s": 1 + .30 * u - .10 * d, "ic.s": 1 + .12 * u, "goz.s": 1 + .15 * u, "kol_sol": (-.85 * u - 1.0 * d + tr, .25 * u - .55 * d, -.35 * u + .25 * d), "el_sol": (-.55 * u + .30 * d, 0, 0), "mektup": (.6 * u - 1.1 * d, 0, .4 * d), "kol_sag": (.40 * u - .15 * d, .25 * u, 0), "fener": (-.35 * u + .7 * d, .2 * d, 0), "etek_ark": (-.10 * u + .40 * d, 0, 0), "etek_sol": (0, -.22 * d, 0), "etek_sag": (0, .22 * d, 0), "canta": (-.1 * u + .3 * d, 0, 0)}
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); return {"govde.p": (0, .14 * v, -.02 * v), "govde": (-.20 * v, .08 * v, .1 * v), "gogus": (-.20 * v, 0, .2 * v), "kafa": (-.35 * v, .25 * v, 0), "uc": (.6 * v, 0, 0), "ic2.s": 1 - .25 * v, "goz.s": (1, 1, 1 - .5 * v), "kol_sol": (-.5 * v, -.6 * v, 0), "kol_sag": (-.5 * v, .6 * v, 0), "mektup": (-.5 * v, 0, 0), "fener": (.8 * j, .5 * j, 0), "etek_ark": (-.25 * v, 0, 0), "canta": (0, .3 * v, 0)}
    def call(t):
        """Sevdiğinin sesiyle çağırır: feneri kaldırır, kollarını açar, başını yana eğer; çekiş anında (0.6) içi parlayarak şişer, iki kez kendine çeker."""
        o = key(t, (0, 0), (.32, 1), (.86, 1), (1, 0)); pull = max(0, wave(t, 5, .0)) * key(t, (.56, 0), (.62, 1), (.86, 1), (.92, 0)); w = wave(t, 4) * o
        return {"govde.p": (0, .05 * o, .10 * o), "gogus": (-.18 * o + .10 * pull, 0, 0), "kafa": (-.05 * o, .34 * o, .10 * o), "uc": (.15 * o, 0, .1 * w), "ic.s": 1 + .22 * o + .10 * pull, "ic2.s": 1 + .32 * o + .14 * pull, "goz.s": 1 + .22 * o, "kol_sol": (-.45 * o + .35 * pull, -.75 * o + .25 * pull, .3 * o), "el_sol": (-.25 * o - .45 * pull, 0, 0), "mektup": (.35 * o, 0, .2 * w), "kol_sag": (-1.15 * o + .2 * pull, .35 * o, 0), "el_sag": (-.35 * o, 0, 0), "fener": (1.45 * o + .15 * w, .12 * w, 0), "etek_sol": (0, -.22 * o - .05 * w, 0), "etek_sag": (0, .22 * o + .05 * w, 0), "etek_ark": (.12 * o, 0, 0)}
    def die(t):
        """Ses kesilir: önce içi söner, pelerin bir nefeslik ayakta kalır, sonra kat kat kendi üstüne iner; en son kukuleta. Fener yanında kalır."""
        g = key(t, (0, 0), (.34, 1)); f = key(t, (.34, 0), (.70, 1)) ** 1.3; h = key(t, (.46, 0), (.84, 1)) ** 1.3; puff = key(t, (.66, 0), (.76, 1), (1, .55)); sm = max(.03, 1 - g)
        return {"govde.p": (0, .02 * g, -.50 * f), "govde": (.05 * f, .06 * f, .10 * f), "govde.s": (1 + .16 * f + .10 * puff, 1 + .16 * f + .10 * puff, 1 - .30 * f), "gogus.p": (.02 * f, 0, -.34 * f), "gogus": (.10 * g + .10 * f, -.10 * f, 0), "gogus.s": (1, 1, 1 - .30 * f), "kafa.p": (.05 * h, -.10 * h, -.30 * h), "kafa": (.30 * g + .55 * h, .35 * h, .2 * h), "uc": (-.4 * h, 0, .3 * h), "ic.s": sm, "ic2.s": sm, "ic.p": (0, 0, -.35 * g), "goz.s": sm, "goz.p": (0, .1 * g, -.05 * g),
            "kol_sol": (.35 * g + .25 * f, -.35 * f, 0), "kol_sag": (.35 * g + .25 * f, .35 * f, 0), "el_sol": (.35 * f, 0, 0), "el_sag": (.30 * f, 0, 0), "mektup": (-.5 * f, 0, .4 * f), "fener": (-.7 * f, .25 * f, 0), "fener.p": (-.06 * f, -.02, .16 * f), "etek_ark": (.65 * f, 0, 0), "etek_sol": (0, -.65 * f, 0), "etek_sag": (0, .65 * f, 0), "canta": (0, .4 * f, 0), "canta.p": (-.05 * f, 0, -.12 * f)}
    for n_, sec, f in (("idle", 3.2, idle), ("run", 1.0, run), ("attack", .9, attack), ("hit", .3, hit), ("die", 1.4, die), ("call", 1.7, call)): b.klip(n_, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_076 import uret; uret()
