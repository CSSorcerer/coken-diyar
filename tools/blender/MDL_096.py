"""MDL_096 Barnacle Porter / Midyeli Hamal (ENM_032): Talih İskelesi'nden tek bir sandık taşıyordu. Yukarı oku "SEA THIS WAY" der: deniz artık yukarıda. İndirilecek yer battı,
sandığı bırakmasını söyleyen de kalmadı; durduğu yerde midye tuttu. Kapı kadar geniş önü onun gövdesi değil, yüküdür. Altındaki adam incecik: çizgili fanilalı, kasketli, sıradan.
Kabuk iki yarı (`k_sol`, `k_sag`), sırt ve iki kol kabuğu ayrı kemiktedir; ortadaki çatlak baştan beri oradadır.
Klipler: idle run attack hit die + slam (1.143 sn; .8'de sandığı yere çalar) guard (.5 sn, son karede kalır) break (.9 sn, kabuk saçılır, kabuksuz biter)
bare / bare_run (kabuğu kırıldıktan sonraki duruş ve koşu, döngü). Atlas MDL_097 ile ortak: assets/textures/iskele_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

KAB = ("k_sol", "k_sag", "sirt", "z_sol", "z_sag")

def porter():
    WOOD = midyeli(paint("h_sandik", "16100c", "64482e", "a88a62", scale=1.8, stroke=(.5, .5, 3), bump=.9, crack=.6, edge=1.0, stain="1c5a54", moss=.2, moss_color="1f6a5c"), .12); SHELL = midyeli(paint("h_kabuk", "0c1618", "3e5452", "94aaa0", scale=1.8, bump=1.0, crack=.5, edge=1.0, moss=.35, moss_color="1f6a5c"), .75); BARN = paint("h_midye", "4c5650", "a8b0a0", "f2f0de", scale=5, stroke=(1, 1, .3), bump=.7, edge=1.0); HOLE = paint("h_agiz", "020406", "0a1416", "1c3036", edge=.1)
    IRON = paint("h_demir", "0c0a0a", "3c2c26", "8a5c40", scale=2.4, edge=1.0, stain="b05a24", bump=.7); SKIN = paint("h_deri", "5a4438", "a8846a", "e0c2a0", scale=2.6, edge=.5, bump=.3); VEST = cizgili(paint("h_fanila", "8a8674", "cfc8b0", "f2ecd8", scale=2.4, edge=.6), "2a3a66"); PANTS = islak(paint("h_pantolon", "0c0e14", "34384a", "6c7086", scale=2.4, stroke=(2, 2, .4), edge=.8), .12, .34); CAP_ = paint("h_kasket", "140e0c", "4e3828", "94724e", scale=3, edge=.9); HAIR = paint("h_biyik", "141010", "3c3028", "7a6450", scale=3, edge=.6)
    WEED = paint("h_yosun", "04140e", "1c5038", "58a070", scale=3, stroke=(3, 3, .4), edge=.8); ASH = paint("h_kul", "2a2a30", "6a6a72", "b4b2b4", scale=3, edge=.3, bump=.4); ROPE = paint("h_ip", "1c160e", "6e5a3a", "b89c68", scale=5, edge=.7); EYE = light("goz", "3dff9a")
    damga(WOOD, SANDIK, (0, -.50, .635), (0, -1, .16), (0, 0, 1), .92, .76, .3)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .10, .50)), "gogus": ("govde", (0, .10, .70)), "kafa": ("gogus", (0, .0, 1.06)), "goz": ("kafa", (0, -.14, 1.17)), "k_sol": ("gogus", (.34, -.40, .66)), "k_sag": ("gogus", (-.34, -.40, .66)), "sirt": ("gogus", (0, .30, .95)), "kul": ("kok", (0, .05, .0))}
    for n, s in (("sol", 1), ("sag", -1)): bones |= {"kol_" + n: ("gogus", (s * .19, .06, 1.0)), "on_" + n: ("kol_" + n, (s * .52, .02, .84)), "el_" + n: ("on_" + n, (s * .66, -.32, .66)), "z_" + n: ("on_" + n, (s * .62, -.12, .76)), "but_" + n: ("govde", (s * .12, .10, .48)), "diz_" + n: ("but_" + n, (s * .19, .02, .26))}
    b = Beden("MDL_096", bones); K = b.koy
    # Sandığın önü: iki yarı; ortası dişli bir çatlak
    def on(x, z): return V((x, -.47 + .26 * (abs(x) / .68) ** 2 + .16 * (z - .15), z))
    for n, s in (("k_sol", 1), ("k_sag", -1)):
        cat = (.03, -.035, .045, -.02, .03); K(yaprak([[on((cat[i] if j == 0 else s * (.68 * j / 3)), .13 + 1.04 * i / 4 + (.03 * ((i + j) % 2) if i == 4 else 0)) for j in range(4)][::s] for i in range(5)], WOOD, .038), n)
        for z in (.20, 1.06): K(cubuk(on(s * .10, z) + V((0, -.05, 0)), on(s * .66, z) + V((0, -.055, 0)), .05, .085, IRON), n)
        K(cubuk(on(s * .635, .14) + V((0, -.04, 0)), on(s * .635, 1.18) + V((0, -.04, 0)), .06, .10, IRON, (0, 1, 0)), n)
    for x, z, r in ((.50, .92, .13), (.36, 1.05, .09), (.57, .72, .085), (-.55, .34, .13), (-.42, .20, .09), (.12, .22, .10), (-.50, 1.08, .10), (.30, .30, .07)): [K(o, "k_sol" if x > 0 else "k_sag") for o in midye(on(x, z) + V((0, -.03, 0)), (x * .5, -1, .3), r, r * .95, BARN, HOLE)]
    for x, l in ((-.30, .34), (.22, .42), (.44, .30))[:2]: p = on(x, 1.17); K(ikiyuz([p + V((-.05, -.05, .02)), p + V((-.02, -.08, -l * .5)), p + V((-.01, -.07, -l)), p + V((.05, -.08, -l * .45)), p + V((.05, -.05, .02))][::-1], WEED), "k_sol" if x > 0 else "k_sag")
    # Sırt: yıllarca kımıldamamış bir kaya
    K(put(orb(.36, SHELL, 1, .035, 3, scale=(1.35, .80, .95)), (0, .27, .92)), "sirt")
    for p, n, r in (((-.26, .20, 1.20), (-.4, 0, 1), .13), ((.05, .28, 1.26), (.1, .1, 1), .10), ((.32, .22, 1.14), (.6, 0, 1), .11), ((.12, .54, 1.02), (.2, 1, .4), .12)): [K(o, "sirt") for o in midye(p, n, r, r * .9, BARN, HOLE)]
    # Kollar: ince kol, üstünde kabuk
    for n, s in (("sol", 1), ("sag", -1)):
        S, E, W = (V(bones[q + n][1]) for q in ("kol_", "on_", "el_")); ch = chain(["gogus", "kol_" + n, "on_" + n], .05); K(tube([(S + V((-s * .04, 0, 0)), .070), (S.lerp(E, .5), .056), (E, .050), (W, .040)], SKIN, 5), ch); K(tube([(S + V((-s * .06, 0, .01)), .085), (S.lerp(E, .42), .078)], VEST, 6), ch)
        K(put(orb(.055, SKIN, 1, .003, scale=(1, 1.15, .9)), W + V((0, -.02, 0))), "el_" + n)
        K(put(orb(.185, SHELL, 1, .02, 4, scale=(1.0, 1.35, 1.05)), E.lerp(W, .45), (.35, 0, -s * .3)), "z_" + n); K(diken(E + V((s * .06, .08, .06)), E + V((s * .22, .24, .20)), .10, SHELL, 5), "z_" + n)
        [K(o, "z_" + n) for o in midye(E.lerp(W, .35) + V((s * .10, -.02, .14)), (s * .7, 0, .8), .095, .09, BARN, HOLE)]
    # Adam: ince gövde, kasket, bıyık
    K(tube([(V((0, .11, .46)), .125), (V((0, .12, .62)), .115), (V((0, .11, .84)), .150), (V((0, .06, 1.00)), .135), (V((0, .02, 1.07)), .05)], VEST, 8, .004), chain(["govde", "gogus"], .08))
    for x in (-1, 1): K(tube([(V((x * .07, -.03, .52)), .016), (V((x * .085, -.06, .84)), .016), (V((x * .10, .05, 1.045)), .016)], CAP_, 3), chain(["govde", "gogus"], .08)) # Askı
    H = V((0, -.03, 1.17)); K(put(orb(.112, SKIN, 1, .003, scale=(.92, 1, 1.12)), H), "kafa"); K(put(orb(.032, SKIN, 0, 0), H + V((0, -.12, -.015))), "kafa"); K(tube([(H + V((-.075, -.085, -.065)), .010), (H + V((0, -.118, -.040)), .026), (H + V((.075, -.085, -.065)), .010)], HAIR, 4), "kafa")
    K(put(lathe([(.128, 0), (.150, .035), (.10, .085)], CAP_, 9, .003), H + V((0, .01, .055)), (-.05, 0, 0)), "kafa"); K(levha([H + V(q) for q in ((-.085, -.085, .065), (-.05, -.185, .050), (.05, -.185, .050), (.085, -.085, .065))], CAP_, (0, 0, .008), (0, 0, -.008)), "kafa")
    for s in (-1, 1): b.isi(put(orb(.024, EYE, 1, 0, scale=(1.2, .6, .85)), H + V((s * .042, -.098, .018))), "goz"); K(put(orb(.012, HOLE, 0, 0), H + V((s * .042, -.096, .018))), "kafa")
    for n, s in (("sol", 1), ("sag", -1)): K(tube([(V((s * .08, .10, .50)), .088), (V((s * .19, .02, .27)), .072), (V((s * .18, .06, .13)), .068)], PANTS, 6), chain(["but_" + n, "diz_" + n], .05)); K(tube([(V((s * .18, .05, .15)), .042), (V((s * .18, .04, .04)), .040)], SKIN, 5), "diz_" + n); K(put(block((.10, .22, .06), CAP_, 0, 0, .015), (s * .19, -.02, .03)), "diz_" + n)
    K(yigin(ASH), "kul")
    TAM = {"kul.s": .02}; SOY = TAM | {k + ".s": .02 for k in KAB}
    # Kabuksuz duruş: kollar iner, sırt yine de kambur
    INIK = {"kol_sol": (.12, .75, -.15), "kol_sag": (.12, -.75, .15), "on_sol": (.55, .15, .5), "on_sag": (.55, -.15, -.5), "gogus": (.06, 0, 0)}
    def yuk(p, lift, ileri=0.0, egim=0.0): # Sandık ve onu tutan kollar birlikte kalkar
        return ekle(p, {"k_sol.p": (0, -ileri, lift), "k_sag.p": (0, -ileri, lift), "k_sol": (egim, 0, 0), "k_sag": (egim, 0, 0), "kol_sol": (-lift * 1.5 - ileri * .5, 0, 0), "kol_sag": (-lift * 1.5 - ileri * .5, 0, 0)})
    def idle(t):
        """Yükü bir omzundan ötekine kaydırır, üstünden bakar; sandığı bir kez hoplatıp daha iyi kavrar. Aralıktan bir midye açılır gibi göz kırpar."""
        s = wave(t, 2); w = wave(t); h = key(t, (.52, 0), (.57, 1), (.62, 0)); h2 = key(t, (.50, 0), (.54, 1), (.60, 0)); l = key(t, (.08, 0), (.18, 1), (.40, 1), (.50, 0))
        return yuk(ekle(TAM, {"govde.p": (.03 * w, 0, -.03 + .012 * s - .04 * h2 + .02 * h), "govde": (.08, .05 * w, 0), "gogus": (.05 + .02 * s, .02 * w, 0), "kafa": (-.26 - .10 * l, 0, .30 * wave(t, 2, .1) * l), "sirt": (.02 * s, 0, 0), "but_sol": (0, -.05 * w, 0), "but_sag": (0, -.05 * w, 0), "goz.s": (1, 1, goz_kirp(t, .30) * goz_kirp(t, .70))}), .012 * wave(t, 2, -.1) + .10 * h, 0, -.05 * h)
    def run(t):
        """Sandıkla yürümek: önünü görmez, dizleriyle iter; her adımda yük öbür yana ağar."""
        s, c = wave(t), wave(t, 1, .25); return yuk(ekle(TAM, {"govde.p": (.05 * s, 0, .03 * abs(c) - .05), "govde": (.13, .08 * s, .08 * c), "gogus": (.08, -.03 * s, -.04 * c), "kafa": (-.42 + .05 * wave(t, 2), 0, -.05 * c), "sirt": (.04 * wave(t, 2, -.2), 0, 0), "but_sol": (.55 * c, 0, 0), "diz_sol": (.5 * max(0, -s), 0, 0), "but_sag": (-.55 * c, 0, 0), "diz_sag": (.5 * max(0, s), 0, 0)}), .02 * wave(t, 2, -.1), 0, .03 * wave(t, 2))
    def attack(t):
        """Yükünü üstüne iter: "Yol ver.\""""
        u = key(t, (0, 0), (.45, 1), (.60, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .9), (1, 0)); return yuk(ekle(TAM, {"govde.p": (0, .12 * u - .26 * d, -.05 * u), "govde": (-.12 * u + .24 * d, 0, .28 * u - .22 * d), "gogus": (-.05 * u + .08 * d, 0, .18 * u - .16 * d), "kafa": (-.22 - .15 * d, 0, -.35 * u + .25 * d), "but_sol": (-.45 * d + .15 * u, 0, 0), "diz_sol": (.3 * d, 0, 0), "but_sag": (.40 * d - .15 * u, 0, 0), "goz.s": 1 + .3 * u}), .03 * u + .05 * d, -.05 * u + .16 * d, -.10 * d)
    def slam(t):
        """1.143 sn, .8'de: dizlerini kırar, sandığı başının üstüne kaldırır (altından incecik adam görünür), bütün yılların ağırlığıyla yere çalar."""
        q = key(t, (0, 0), (.16, 1), (.34, 0)); u = key(t, (.14, 0), (.46, 1), (.60, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.86, .95), (1, 0)); j = yay((t - .7) * 2.5, 2.5, 4) if t > .7 else 0; sh = .015 * wave(t, 14) * u
        return ekle(yuk(ekle(TAM, {"govde.p": (sh, .10 * u - .12 * d, -.08 * q + .06 * u - .14 * d), "govde": (.10 * q - .16 * u + .22 * d, 0, 0), "gogus": (.08 * q - .16 * u + .20 * d, 0, 0), "kafa": (-.15 * u - .18 * d, 0, 0), "but_sol": (-.25 * q - .30 * d, -.10 * d, 0), "but_sag": (-.25 * q - .30 * d, .10 * d, 0), "diz_sol": (.45 * q + .5 * d, 0, 0), "diz_sag": (.45 * q + .5 * d, 0, 0), "sirt": (.10 * j, 0, 0), "goz.s": 1 + .35 * u}), .62 * u - .16 * d, -.04 * u + .20 * d, -.55 * u + .28 * d + .05 * j), {"kol_sol": (-.35 * u, 0, 0), "kol_sag": (-.35 * u, 0, 0)})
    def siper(v): return yuk(ekle(TAM, {"govde.p": (0, .04 * v, -.13 * v), "govde": (.16 * v, 0, 0), "gogus": (.14 * v, 0, 0), "kafa": (-.40 * v, 0, 0), "kafa.p": (0, .02 * v, -.09 * v), "but_sol": (-.55 * v, -.12 * v, 0), "but_sag": (-.55 * v, .12 * v, 0), "diz_sol": (.95 * v, 0, 0), "diz_sag": (.95 * v, 0, 0), "goz.s": (1, 1, 1 - .35 * v)}), .02 * v, .0, -.22 * v)
    def guard(t): v = key(t, (0, 0), (.55, 1.12), (1, 1)); return siper(v)
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return yuk(ekle(TAM, {"govde.p": (0, .08 * v, 0), "govde": (-.10 * v, .05 * v, .08 * v), "gogus": (-.10 * v, 0, .06 * v), "kafa": (-.15 * v, .1 * v, .15 * v), "k_sol": (0, .05 * v, .06 * v), "k_sag": (0, -.03 * v, -.05 * v), "goz.s": (1.1, 1, 1 - .8 * v)}), .02 * v, -.05 * v, -.10 * v)
    def dagil(a, e):
        """Kabuk saçılır: a uçuş payı (0-1), e: küçülme."""
        z = .42 * math.sin(math.pi * min(1, a * 1.15)) - .62 * a * a; k = max(.02, 1 - e)
        return {"k_sol.p": (.75 * a, -.55 * a, z), "k_sag.p": (-.80 * a, -.42 * a, z * 1.1), "k_sol": (-.9 * a, 1.5 * a, .8 * a), "k_sag": (-.5 * a, -1.7 * a, -.9 * a), "sirt.p": (0, .70 * a, z * .9), "sirt": (-1.6 * a, .3 * a, 0), "z_sol.p": (.45 * a, .25 * a, z * .8 - .1 * a), "z_sag.p": (-.45 * a, .3 * a, z * .8 - .1 * a), "z_sol": (.8 * a, 1.2 * a, 0), "z_sag": (.8 * a, -1.2 * a, 0)} | {n + ".s": k for n in KAB}
    def brk(t):
        """Çatlak boydan boya açılır; kabuk saçılır. Kucağı boş kalan kollar bir an sandığı hâlâ tutar, sonra iner."""
        sh = .03 * wave(t, 10) * key(t, (0, 1), (.2, 1), (.25, 0)); a = key(t, (.16, 0), (.62, 1)); e = key(t, (.55, 0), (.80, 1)); m = key(t, (.40, 0), (.85, 1)); r = key(t, (.16, 0), (.30, 1), (.60, 0)); return ekle(TAM, dagil(a, e), kat(INIK, m), {"govde.p": (sh, .14 * r, 0), "govde": (-.18 * r + sh, 0, 0), "gogus": (-.12 * r, 0, 0), "kafa": (-.20 * r + .35 * m * (1 - key(t, (.85, 0), (1, 1))), 0, 0), "k_sol": (0, .10 * abs(sh) * 20, 0), "k_sag": (0, -.10 * abs(sh) * 20, 0), "goz.s": 1 + .4 * r})
    def bare(t):
        """Kabuksuz: avuçlarına bakar, sandığın yerini kollarıyla tartar."""
        s = wave(t, 2); l = key(t, (.15, 0), (.32, 1), (.60, 1), (.78, 0)); return ekle(SOY, INIK, {"govde.p": (.015 * wave(t), 0, .006 * s), "gogus": (.03 * s, 0, 0), "kafa": (-.22 + .62 * l, 0, .20 * wave(t, 2) * (1 - l) + .12 * wave(t, 3) * l), "kol_sol": (-.50 * l, 0, 0), "kol_sag": (-.50 * l, 0, 0), "on_sol": (-.55 * l, 0, .1 * l), "on_sag": (-.55 * l, 0, -.1 * l), "goz.s": (1, 1, goz_kirp(t, .10) * goz_kirp(t, .66))})
    def bare_run(t):
        s, c = wave(t), wave(t, 1, .25); return ekle(SOY, INIK, {"govde.p": (0, 0, .05 * abs(c) - .03), "govde": (.16, .03 * s, .12 * c), "gogus": (.06, 0, -.16 * c), "kafa": (-.34, 0, .06 * c), "but_sol": (.75 * c, 0, 0), "diz_sol": (.8 * max(0, -s), 0, 0), "but_sag": (-.75 * c, 0, 0), "diz_sag": (.8 * max(0, s), 0, 0), "kol_sol": (-.6 * c, 0, 0), "kol_sag": (.6 * c, 0, 0), "on_sol": (-.35, 0, 0), "on_sag": (-.35, 0, 0)})
    def die(t):
        """Kabuk düşer. Altından sıradan bir adam çıkar: ilk kez dik durur, boş ellerine bakar, omzunu silker gibi bırakır; sonra ayaklarından başlayarak kül olur."""
        a = key(t, (.02, 0), (.24, 1)); e = key(t, (.20, 0), (.32, 1)); m = key(t, (.12, 0), (.34, 1)); l = key(t, (.30, 0), (.42, 1), (.58, 1), (.70, .3)); f = key(t, (.58, 0), (.95, 1)); up = key(t, (.22, 0), (.40, 1)); z = max(.03, 1 - f); w = 1 + .20 * f
        p = ekle(dagil(a, e), kat(INIK, m), {"gogus": (-.16 * up + .20 * f, 0, 0), "govde": (-.04 * up, 0, 0), "kafa": (.42 * l - .10 * up, 0, .06 * wave(t, 6) * f), "kol_sol": (-.70 * l, 0, 0), "kol_sag": (-.70 * l, 0, 0), "on_sol": (-.55 * l, 0, 0), "on_sag": (-.55 * l, 0, 0), "goz.s": max(.02, 1 - key(t, (.16, 0), (.34, 1)))}); p |= {"kok.s": 1.0, "govde.p": (0, 0, -.47 * f), "govde.s": (w * (1 - .55 * f), w * (1 - .55 * f), z), "kul.s": (max(.02, f), max(.02, f), max(.02, 1.4 * f - .4 * f * f))}; return p
    for n, sec, f in (("idle", 4.4, idle), ("run", 1.0, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 2.0, die), ("slam", 1.143, slam), ("guard", .5, guard), ("break", .9, brk), ("bare", 3.6, bare), ("bare_run", .7, bare_run)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_097 import scribe
    reset(96); pisir("iskele", [porter(), scribe()])
if __name__ == "__main__": uret()
