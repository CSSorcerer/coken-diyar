"""MDL_102 The Last Postmaster / Son Posta Müdürü (BOS_004): Halim, Elif'in babası. Haber kapıya geldiğinde "yarın gel" dedi ve bir daha yarın olmadı. Canavardan çok bir baba:
boynunda ona kısa gelen çocuk atkısı (Elif ördü), göğsünde "PAPA WORKS LATE" resmi (bir lambası var, ama resimde kız kapıda bekler), burnunun ucunda okuma gözlüğü. Sırtında, dönüp
bakmadığı yerde, siyah kenarlı on iki zarf iğnelidir: on iki ulağın getirdiği haber. Çantası boş, kapağı açık. Sağ elinde baston gibi dayandığı damga ("COME BACK TOMORROW 11:59"), solunda
Büyük Saat'ten söktüğü yelkovan: o elindeyken saat vuramaz. Köstekli saati on ikiye bir kalada. Yüzü çok katlanıp açılmış bir mektup kâğıdı kadar beyaz. Koliye bakamaz: başı hep yana kaçar.
Klipler ve darbe anı (%70 = uyarı sonu): idle run throw(.7) stamp(.9) lunge(.7) cast(1.0) sweep(1.1) stop(1.4; .9-1.4 arası hiç kıpırdamaz) rewind(1.2 sn, hareketi tersinden) stage(1.6) hurt
Son: kneel(2.4; yelkovanı bırakır, diz çöker) -> wait(döngü; avuçları açık, bekler) -> receive(3.2; koli eline gelir, .45'te ilk kez bakar, içinden fener çıkar, gözü yeşilden altına döner)
-> die(3.6; kasketini çıkarır, sırtını döner, zarflar uçar, fenerin ışığında incelir). receive'den sonra `stay`(döngü) fener elinde durur; Hell seçiminde beklerken kullanılır.
Kemik `goz` yeşil, `altin` altın göz; `koli`, `fener`, `deste` yalnız kendi kliplerinde görünür. Atlas tek başına: assets/textures/mudur_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

HR, HL = V((-.47, -.32, 1.22)), V((.50, -.28, 1.32)); ZD = V((0, 0, 1)); YD = V((.07, .02, 1)).normalized()
PROF = [(1.18, .150, .05), (1.32, .142, .06), (1.52, .165, .07), (1.76, .212, .055), (1.98, .232, .0), (2.09, .185, -.04), (2.16, .10, -.07)]
def govde_y(x, z):
    """Göğsün ön yüzü (x, z) noktasında."""
    for (a, r, y), (b, r2, y2) in zip(PROF, PROF[1:]):
        if z <= b: t = max(0, (z - a) / (b - a)); r, y = r + (r2 - r) * t, y + (y2 - y) * t; break
    return y - r * .92 * math.sqrt(max(.05, 1 - (x / (r * 1.25)) ** 2))

def master():
    COAT = paint("p_ceket", "060814", "202a50", "6a78ac", scale=1.5, stroke=(2.4, 2.4, .35), bump=.6, edge=.9, stain="3a2438", crack=.12); LAP = paint("p_yaka", "06060e", "181c3a", "525a90", scale=1.8, edge=1.0, bump=.4); VEST = paint("p_yelek", "1a1812", "4e4a40", "98907c", scale=2.2, stroke=(2, 2, .4), edge=.8, bump=.4); LINEN = paint("p_gomlek", "8a8474", "d8d2be", "faf6e6", scale=2.2, edge=.6, bump=.3); TROU = paint("p_pantolon", "080a14", "28304a", "68728e", scale=1.8, stroke=(2.4, 2.4, .35), bump=.5, edge=.8); BOOT = paint("p_cizme", "030305", "141016", "544a54", scale=2, edge=1.0, bump=.5)
    GOLD = paint("p_sirma", "2e1e0a", "9a7430", "f0cc80", scale=3.4, edge=1.0, bump=.5); BRASS = paint("p_pirinc", "2a1a0a", "8e6428", "f2c876", scale=2.4, edge=1.0, crack=.2, bump=.4); SKIN = paint("p_yuz", "84847e", "d6d4c8", "fbfaf0", scale=2.4, edge=.5, bump=.35, crack=.35, stain="7a8a9a"); GLOVE = paint("p_eldiven", "4a4c5c", "b8b8b4", "f2f0e4", scale=2.4, edge=.6, bump=.4, stain="2a2a5a"); HAIR = paint("p_sac", "5a5e6a", "a8aab0", "ecebe6", scale=3, stroke=(3, 3, .4), edge=.8, bump=.6); DARK = paint("p_kara", "030306", "0a0a12", "181824", edge=.1)
    SCARF = cizgili(paint("p_atki", "5a4010", "c89c3c", "f4d684", scale=4, stroke=(1, 1, 4), edge=.7, bump=.9), "7a5a3a", .052, 2, .30, .8); PAPER = paint("p_kagit", "8a7c5e", "e0d4b0", "faf2d8", scale=2, edge=.6, bump=.2); ENV = paint("p_zarf", "a89e88", "e8e0cc", "fbf6e8", scale=2, edge=.4, bump=.2); BLACK = paint("p_yas", "040306", "0c0a10", "1e1a24", edge=.2); LEATH = paint("p_canta", "120a06", "4c301e", "9c6a40", scale=2, edge=1.0, bump=.6, crack=.4); LIN = paint("p_astar", "1a0e14", "4a2230", "8a4a58", scale=2.4, edge=.5)
    WOOD = paint("p_sap", "160c06", "5a3820", "ac7848", scale=2.2, stroke=(2, 2, .3), edge=1.0, bump=.6); STAMP = paint("p_damga", "1c0f08", "7a4c2a", "cc9458", scale=1.6, stroke=(2.4, 2.4, .5), edge=1.0, bump=.7, crack=.4); INK = aydinlik(paint("p_murekkep", "3a1218", "a04a48", "e09a88", scale=2.4, edge=.8, bump=.3), "c46a5e"); STEEL = paint("p_celik", "080b16", "38425e", "bccce6", scale=1.8, stroke=(2.4, 2.4, .3), edge=1.0, bump=.4, stain="1a2a6a"); DIAL = paint("p_kadran", "b0a88e", "e6dcbc", "fff8e2", scale=2, edge=.4, bump=.1); BOX = paint("p_koli", "3a2412", "a87a48", "dcb078", scale=2.4, edge=.9, bump=.4); ROPE = paint("p_ip", "2e2010", "8c6c40", "d8b884", scale=6, edge=.8)
    EYE, ALTIN, SEAL, FIRE, CORE = light("goz", "3dff9a"), light("altin", "ffce5a"), light("muhur", "ff7a2e"), light("alev", "ffb03c"), light("oz", "fff0c0")
    SC = V((.02, -.265, 1.36)); SN = V((0, -1, .25)).normalized(); damga(DIAL, KADRAN, SC, SN, (0, 0, 1), .20, .20, .08)
    RC = V((-.185, govde_y(-.185, 1.69) - .045, 1.69)); RN = V((-.32, -1, .10)).normalized(); damga(PAPER, RESIM, RC, RN, (0, 0, 1), .25, .25, .08, don=.06); damga(INK, YARIN, (HR.x, HR.y, .0), (0, 0, -1), (0, -1, 0), .38, .38, .08); damga(LEATH, FENER_ARMA, (.36, .24, 1.13), (.75, .65, 0), (0, 0, 1), .24, .24, .2)
    BC = V((0, .275, 1.80)); damga(ENV, KARA_ZARF, BC, (0, 1, 0), (0, 0, 1), .54, .51, .3, tekrar=3, yuz=.5)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .05, 1.20)), "gogus": ("govde", (0, .06, 1.56)), "kafa": ("gogus", (0, -.08, 2.20)), "sapka": ("kafa", (0, -.12, 2.54)), "goz": ("kafa", (0, -.29, 2.44)), "altin": ("kafa", (0, -.29, 2.44)),
        "kol_sag": ("gogus", (-.30, .0, 2.06)), "on_sag": ("kol_sag", (-.47, .10, 1.62)), "el_sag": ("on_sag", tuple(HR)), "cekic": ("el_sag", tuple(HR)), "kol_sol": ("gogus", (.30, .0, 2.06)), "on_sol": ("kol_sol", (.49, .10, 1.66)), "el_sol": ("on_sol", tuple(HL)), "yelkovan": ("el_sol", tuple(HL))}
    for n, s in (("sol", 1), ("sag", -1)): bones |= {"but_" + n: ("govde", (s * .10, .05, 1.20)), "diz_" + n: ("but_" + n, (s * .15, .0, .66)), "ayak_" + n: ("diz_" + n, (s * .17, .05, .12)), "kuy_" + n: ("govde", (s * .11, .20, 1.24)), "kuy2_" + n: ("kuy_" + n, (s * .15, .30, .80))}
    bones |= {"canta": ("gogus", (-.10, .10, 2.05)), "saat": ("govde", (.02, -.17, 1.46)), "zarf": ("gogus", (0, .24, 2.08)), "atki": ("gogus", (.08, -.17, 2.13)), "koli": ("kok", (0, -.62, 1.10)), "fener": ("kok", (0, -.62, 1.10)), "deste": ("gogus", (0, -.40, 1.72))}
    b = Beden("MDL_102", bones); K = b.koy; gv = chain(["govde", "gogus"], .16)
    # ---- Gövde: öne eğik, ince uzun kuyruklu ceket
    K(put(tube([(V((0, y, z)), r) for z, r, y in PROF], COAT, 14, .006), scale=(1.25, .92, 1)), gv)
    on = lambda x, z, d=.014: V((x, govde_y(x, z) - d, z))
    K(yaprak([[on(w * k, z) for k in (-1, -.35, .35, 1)] for z, w in ((1.17, .125), (1.36, .115), (1.58, .115), (1.80, .085), (1.96, .05))], VEST, .006), gv); K(yaprak([[on(w * k, z, .022) for k in (-1, 1)] for z, w in ((1.80, .03), (1.93, .072), (2.06, .085))], LINEN, .006), "gogus")
    K(diken(on(0, 2.05, .035), on(0, 1.74, .035), .030, BLACK, 4), "gogus") # Kara kravat: ne olduğunu biliyor
    for s in (-1, 1): # Yakalar ve sırma
        K(yaprak([[on(s * a, z, .024), on(s * c, z, .030)][::-s] for z, a, c in ((1.20, .125, .165), (1.45, .110, .165), (1.68, .100, .185), (1.86, .070, .190), (2.03, .072, .135))], LAP, .007), gv); K(tube([(on(s * c, z, .034), .009) for z, c in ((1.20, .165), (1.45, .165), (1.68, .185), (1.86, .190), (2.03, .135))], GOLD, 3), gv)
        for z in (1.30, 1.46, 1.62): K(tr(lathe([(.022, 0), (.018, .014)], BRASS, 7, 0), yonel(on(s * .19, z, .012), (s * .6, -1, 0))), gv)
    K(yaprak([[V((math.sin(a) * r * 1.15, -.065 - math.cos(a) * r, z)) for a in [.42 + (math.tau - .84) * k / 9 for k in range(10)]] for r, z in ((.115, 2.10), (.130, 2.245))], COAT, .010), "gogus"); K(tube([(V((math.sin(a) * .133 * 1.15, -.065 - math.cos(a) * .133, 2.25)), .009) for a in [.42 + (math.tau - .84) * k / 9 for k in range(10)]], GOLD, 3), "gogus")
    # Çocuk atkısı: boynuna ancak bir kez dolanır
    K(tube([(V((math.sin(a) * .140, -.085 - math.cos(a) * .135, 2.165 + .012 * math.cos(a * 2))), .036) for a in [math.tau * k / 10 for k in range(11)]], SCARF, 6), "gogus"); K(yaprak([[V((x, y, z)) for x in (.045, .125)] for y, z in ((-.215, 2.15), (-.270, 2.03), (-.285, 1.92))], SCARF, .011), "atki")
    for k in range(4): K(diken((.052 + k * .022, -.285, 1.925), (.050 + k * .024, -.292, 1.87), .011, SCARF, 3), "atki")
    # Elif'in resmi, iğnesiyle
    m = yonel(RC, RN); K(tr(yaprak([[(x, z, .010 * (abs(x) > .1)) for x in (-.125, 0, .125)] for z in (-.125, .0, .125)], PAPER, .003), m @ Matrix.Rotation(.06, 4, 'Z')), "gogus"); K(tr(put(orb(.013, BRASS, 0, 0), (0, .11, .012)), m), "gogus")
    # Köstekli saat
    K(tube([(on(-.10, 1.50, .02), .007), (on(-.04, 1.445, .035), .007), (V((.02, -.225, 1.455)), .007)], BRASS, 3), "govde"); K(tr(lathe([(.080, -.014), (.092, .0), (.086, .014)], BRASS, 12, 0), yonel(SC, SN)), "saat"); K(tr(lathe([(.078, .010), (.076, .018)], DIAL, 12, 0), yonel(SC, SN)), "saat"); K(tube([(SC + V((0, -.0, .085)), .016), (V((.02, -.225, 1.46)), .010)], BRASS, 4), "saat")
    # Apoletler: saçakları dökülmüş
    for s in (-1, 1):
        K(put(orb(.115, COAT, 1, .004, scale=(1.05, 1.05, .8)), (s * .285, .0, 2.065)), "kol_sol" if s > 0 else "kol_sag"); K(cubuk((s * .15, -.03, 2.135), (s * .33, .0, 2.125), .125, .022, GOLD), "gogus")
        for k in range(5 if s < 0 else 3): a = -1.0 + .5 * k; p = V((s * (.33 + .03 * math.cos(a)), math.sin(a) * .075, 2.12)); K(diken(p, p + V((s * .035, 0, -.10)), .017, GOLD, 3), "gogus")
    # ---- Sırt: on iki siyah kenarlı zarf (kendisi göremez); alttakiler daha eski, daha eğri
    for i in range(4):
        for j in range(3):
            c = BC + V(((j - 1) * .18, 0, (i - 1) * .17 - .0)); r = (R(-.10, .10)); y = .30 - .030 * abs(j - 1) - (.10 * max(0, i - 1.5) if i > 1 else 0) - .02 * (i == 0); M_ = Matrix.Translation((c.x, y, c.z)) @ Matrix.Rotation(r, 4, 'Y') @ Matrix.Rotation(-.18, 4, 'X') @ Matrix.Rotation(-(j - 1) * .25, 4, 'Z'); K(tr(levha([(-.086, 0, -.064), (-.086, 0, .064), (.086, 0, .064), (.086, 0, -.064)], ENV, (0, .003, 0), (0, -.003, 0)), M_), "zarf"); K(tr(put(orb(.012, BRASS, 0, 0), (0, .008, .055)), M_), "zarf")
    # Kuyruklar
    for n, s in (("sol", 1), ("sag", -1)):
        rows = []
        for q, (z, rx, ry) in enumerate(((1.31, .200, .150), (1.10, .255, .225), (.82, .325, .315), (.50, .395, .400), (.22, .435, .460))): rows.append([V((s * (.012 + math.sin(u * 1.62) * rx), .055 + math.cos(u * 1.62) * ry, z + .62 * (q / 4) ** 2 * u ** 3 * .8 + (.05 * (k % 2) if q == 4 else 0))) for k, u in enumerate((0, .25, .5, .76, 1.0))][::s])
        f = chain(["kuy_" + n, "kuy2_" + n], .12); K(yaprak(rows, COAT, .010), lambda co, f=f, bn="kuy_" + n: {"govde": 1 - soft((1.31 - co.z) / .10), bn: soft((1.31 - co.z) / .10)} if co.z > 1.2 else f(co)); K(tube([(rw[0 if s > 0 else -1] + V((0, .012, 0)), .010) for rw in rows], GOLD, 3), f); K(tube([(rw[-1 if s > 0 else 0] + V((0, 0, 0)), .010) for rw in rows], GOLD, 3), f)
        K(tr(lathe([(.026, 0), (.020, .015)], BRASS, 7, 0), yonel((s * .075, .215, 1.27), (0, 1, 0))), "govde")
    # Boş çanta: kayışı sağ omuzdan sol kalçaya
    K(tube([(V((-.20, -.13, 2.09)), .020), (V((-.24, .06, 2.14)), .022), (V((-.05, .27, 1.90)), .022), (V((.20, .27, 1.48)), .022), (V((.30, .20, 1.26)), .020)], LEATH, 4), "canta"); m = Matrix.Translation((.33, .20, 1.10)) @ Matrix.Rotation(-.85, 4, 'Z')
    K(tr(block((.36, .11, .30), LEATH, .006, 0, .02), m), "canta"); K(tr(put(block((.31, .070, .02), DARK, 0, 0, 0), (0, 0, .148)), m), "canta"); K(tr(yaprak([[(x, .055, .15) for x in (-.18, 0, .18)], [(x, .16, .21) for x in (-.185, 0, .185)], [(x, .25, .10) for x in (-.17, 0, .17)]], LEATH, .010), m), "canta"); K(tr(yaprak([[(x, -.045, .14) for x in (-.13, .02)], [(x - .01, -.10, .10) for x in (-.12, .04)], [(x, -.115, -.03) for x in (-.10, .0)]], LIN, .006), m), "canta")
    # ---- Baş
    H = V((0, -.155, 2.42)); K(tube([(V((0, -.045, 2.12)), .072), (V((0, -.09, 2.26)), .062), (V((0, -.12, 2.34)), .07)], SKIN, 7), chain(["gogus", "kafa"], .06)); f = put(orb(.158, SKIN, 2, .0035, 5, scale=(.80, .96, 1.22)), H); K(f, "kafa")
    for v in f.data.vertices: # Çökük yanaklar, ince çene
        q = v.co - H
        if q.y < 0 and q.z < 0: k = max(0, 1 - abs(q.z + .07) / .09); v.co.x = H.x + q.x * (1 - .24 * k - .25 * max(0, -q.z - .10) / .09); v.co.y += .02 * k
    K(tube([(H + V((0, -.135, .045)), .016), (H + V((0, -.180, -.015)), .024), (H + V((0, -.158, -.040)), .012)], SKIN, 5), "kafa")
    for s in (-1, 1):
        c = H + V((s * .052, -.122, .014)); K(put(orb(.042, DARK, 1, 0, scale=(1.0, .65, .85)), c), "kafa")
        for bn, mt, r in (("goz", EYE, .028), ("altin", ALTIN, .031)): b.isi(put(orb(r, mt, 1, 0, scale=(1.2, .6, .72)), c + V((0, -.030, 0)), (0, s * .16, 0)), bn)
        K(tube([(H + V((s * .016, -.152, .062)), .009), (H + V((s * .060, -.152, .066)), .015), (H + V((s * .112, -.108, .030)), .005)], HAIR, 4), "kafa") # Dışa düşen kaş: kızgın değil, yorgun
        K(tube([(H + V((s * .006, -.168, -.058)), .018), (H + V((s * .050, -.155, -.078)), .024), (H + V((s * .092, -.120, -.135)), .015), (H + V((s * .100, -.105, -.205)), .003)], HAIR, 5), "kafa")
        K(tube([(H + V((s * .122, -.03, .07)), .020), (H + V((s * .126, -.045, -.02)), .028), (H + V((s * .102, -.070, -.10)), .010)], HAIR, 4), "kafa"); K(put(orb(.030, SKIN, 1, 0, scale=(.5, .9, 1.4)), H + V((s * .128, .01, .0))), "kafa")
        a_ = [math.pi + math.pi * k / 5 for k in range(6)]; K(tube([(H + V((s * .048 + math.cos(a) * .032, -.178, -.022 + math.sin(a) * .026)), .0045) for a in a_], BRASS, 3), "kafa") # Yarım gözlük
    K(cubuk(H + V((-.018, -.186, -.018)), H + V((.018, -.186, -.018)), .007, .007, BRASS), "kafa"); K(put(orb(.150, HAIR, 1, .008, scale=(.82, .8, .95)), H + V((0, .045, -.015))), "kafa")
    HT = Matrix.Translation(H + V((0, .020, .118))) @ Matrix.Rotation(-.16, 4, 'X'); K(tr(lathe([(.140, -.02), (.146, .055), (.205, .115), (.190, .145), (.03, .160)], COAT, 14, .002), HT), "sapka"); K(tr(lathe([(.150, -.005), (.152, .040)], GOLD, 14, 0), HT), "sapka")
    K(tr(levha([(-.128, -.070, .000), (-.095, -.170, -.018), (0, -.205, -.024), (.095, -.170, -.018), (.128, -.070, .000)], BLACK, (0, 0, .007), (0, 0, -.007)), HT), "sapka"); K(tr(lathe([(.044, 0), (.040, .018)], BRASS, 9, 0), HT @ yonel((0, -.168, .080), (0, -1, .5))), "sapka"); K(tr(put(orb(.016, FIRE and GOLD, 0, 0), (0, 0, .02)), HT @ yonel((0, -.168, .080), (0, -1, .5))), "sapka")
    # ---- Kollar ve eldivenler
    for n, s, P, D in (("sag", -1, HR, ZD), ("sol", 1, HL, YD)):
        S, E = V(bones["kol_" + n][1]), V(bones["on_" + n][1]); W = V(bones["el_" + n][1]); d = (W - E).normalized(); K(tube([(S + V((-s * .05, 0, -.01)), .100), (S.lerp(E, .35), .092), (S.lerp(E, .75), .078), (E, .076), (E.lerp(W, .35), .078), (E.lerp(W, .70), .070)], COAT, 9, .005), chain(["gogus", "kol_" + n, "on_" + n], .08))
        q = E.lerp(W, .66); K(tr(lathe([(.082, -.07), (.092, .05), (.080, .055)], LAP, 9, 0), yonel(q, d)), "on_" + n); K(tr(cember([(.090, .030), (.098, .035), (.099, .052), (.091, .055)], GOLD, 9), yonel(q, d)), "on_" + n); K(tube([(q, .052), (W - d * .05, .046)], LINEN, 7), "on_" + n)
        side = D.cross(d).normalized(); K(put(orb(.062, GLOVE, 1, .003, scale=(1.0, 1.05, 1.15)), W - d * .035), "el_" + n)
        for k in range(4): o = W + D * (.052 - .035 * k); K(tube([(o - side * .050 - d * .02, .020), (o - side * .038 + d * .050, .019), (o + side * .030 + d * .050, .017), (o + side * .044 + d * .010, .012)], GLOVE, 4), "el_" + n)
        K(tube([(W + side * .045 - d * .03 + D * .03, .022), (W + side * .050 + d * .03 + D * .065, .018), (W + side * .01 + d * .055 + D * .07, .010)], GLOVE, 4), "el_" + n)
    # Damga: adam boyu sap, dibinde kapı tokmağı kadar ağır baş
    p = V((HR.x, HR.y, 0)); K(tube([(p + V((0, 0, .36)), .030), (p + V((0, 0, .80)), .024), (p + V((0, 0, 1.50)), .026)], WOOD, 7, .002), "cekic"); K(put(orb(.050, BRASS, 1, 0), p + V((0, 0, 1.53))), "cekic")
    K(put(lathe([(.200, .045), (.215, .075), (.210, .150), (.150, .190), (.085, .255), (.075, .330), (.110, .395), (.095, .440), (.045, .480)], STAMP, 14, .003), p), "cekic"); K(put(lathe([(.205, .0), (.205, .042)], INK, 14, 0), p), "cekic")
    for z, r in ((.112, .222), (.330, .088)): K(put(cember([(r - .012, -.014), (r, -.014), (r, .014), (r - .012, .014)], BRASS, 14), p + V((0, 0, z))), "cekic")
    K(tube([(p + V((0, 0, .90)), .034), (p + V((0, 0, .98)), .034)], BRASS, 7), "cekic")
    for k in range(3): a = 1.0 + k * 1.9; q = p + V((math.cos(a) * .196, math.sin(a) * .196, .03)); K(diken(q, q + V((math.cos(a) * .02, math.sin(a) * .02, -.028)), .020, INK, 4), "cekic")
    # Yelkovan: Büyük Saat'ten sökülme; dibinde kırık mil göbeği
    L = lambda u: HL + YD * u; X_ = V((0, 1, 0)).cross(YD).normalized() # Bıçağın eni
    K(tube([(L(-1.08), .030), (L(-.4), .024), (L(.62), .022)], STEEL, 6), "yelkovan"); K(tr(cember([(.058, -.022), (.105, -.026), (.105, .026), (.058, .022)], BRASS, 11), yonel(L(-1.14), (0, -1, 0))), "yelkovan")
    for k in range(4): a = math.tau * k / 4 + .5; q = L(-1.14); K(diken(q + X_ * math.cos(a) * .10 + YD * math.sin(a) * .10, q + X_ * math.cos(a) * .155 + YD * math.sin(a) * .155, .022, BRASS, 4), "yelkovan")
    leaf = lambda uw, mt, kl: levha([L(u) + X_ * w for u, w in uw], mt, V((0, -kl, 0)), V((0, kl, 0))); K(leaf([(.60, -.022), (.60, .022), (.82, .040), (1.02, .135), (1.20, .075), (1.62, .0), (1.20, -.075), (1.02, -.135), (.82, -.040)], STEEL, .015), "yelkovan")
    for s in (-1, 1): K(tube([(L(.66) + X_ * s * .02, .016), (L(.72) + X_ * s * .13, .018), (L(.86) + X_ * s * .165, .015), (L(.90) + X_ * s * .095, .008)], BRASS, 5), "yelkovan") # Ferforje kıvrım
    K(tr(cember([(.034, -.022), (.058, -.024), (.058, .024), (.034, .022)], BRASS, 9), yonel(L(1.02), (0, -1, 0))), "yelkovan"); K(tube([(L(.10), .032), (L(.16), .032)], BRASS, 6), "yelkovan"); K(tube([(L(-.20), .032), (L(-.14), .032)], BRASS, 6), "yelkovan")
    # ---- Bacaklar
    for n, s in (("sol", 1), ("sag", -1)):
        A_, B_, C_ = (V(bones[q + n][1]) for q in ("but_", "diz_", "ayak_")); K(tube([(A_ + V((0, 0, .04)), .112), (A_.lerp(B_, .5), .096), (B_, .078), (B_.lerp(C_, .35), .080)], TROU, 9, .004), chain(["but_" + n, "diz_" + n], .08)); K(tube([(A_.lerp(B_, t) + V((s * (.112 - .034 * t), 0, 0)), .008) for t in (0, .5, 1)], GOLD, 3), "but_" + n)
        K(tube([(B_.lerp(C_, .22), .098), (B_.lerp(C_, .55), .090), (C_ + V((0, 0, .04)), .070), (C_ + V((0, 0, -.04)), .072)], BOOT, 9), "diz_" + n); K(put(block((.125, .30, .10), BOOT, 0, 0, .030, taper=.22), C_ + V((s * .01, -.085, -.065))), "ayak_" + n); K(put(block((.10, .09, .05), BLACK, 0, 0, 0), C_ + V((0, .045, -.092))), "ayak_" + n)
    # ---- Saklılar: koli (dikişinden ışık sızar), Elif'in feneri, dokuz mektup
    C = V((0, -.62, 1.10)); K(put(block((.36, .27, .24), BOX, .002, 0, .012), C), "koli"); K(cubuk(C + V((-.19, 0, .0)), C + V((.19, 0, .0)), .285, .012, ROPE), "koli"); K(put(block((.022, .285, .255), ROPE, 0, 0, 0), C), "koli"); K(put(block((.375, .020, .255), ROPE, 0, 0, 0), C), "koli")
    b.isi(put(block((.31, .018, .008), FIRE, 0, 0, 0), C + V((0, -.137, .075))), "koli"); b.isi(put(block((.31, .018, .008), FIRE, 0, 0, 0), C + V((0, .137, .075))), "koli")
    for s in (-1, 1): K(tube([(C + V((0, 0, .125)), .010), (C + V((s * .06, -.02, .165)), .010), (C + V((s * .075, 0, .13)), .010), (C + V((0, 0, .125)), .008)], ROPE, 3), "koli")
    F = C; K(put(lathe([(.085, -.13), (.090, -.105), (.060, -.095)], BRASS, 8, 0), F), "fener"); K(put(lathe([(.090, .085), (.075, .11), (.030, .15), (.020, .165)], BRASS, 8, 0), F), "fener"); K(tube([(F + V((math.cos(a) * .055, 0, .165 + math.sin(a) * .060)), .007) for a in [math.pi * k / 6 for k in range(7)]], BRASS, 3), "fener")
    for k in range(4): a = math.tau * k / 4 + .78; K(tube([(F + V((math.cos(a) * .078, math.sin(a) * .078, -.10)), .008), (F + V((math.cos(a) * .078, math.sin(a) * .078, .09)), .008)], BRASS, 3), "fener")
    b.isi(tube([(F + V((0, 0, -.095)), .030), (F + V((0, 0, -.04)), .056), (F + V((0, 0, .02)), .036), (F + V((0, 0, .085)), .003)], FIRE, 7), "fener"); b.isi(tube([(F + V((0, -.040, -.075)), .014), (F + V((0, -.050, -.040)), .026), (F + V((0, -.030, .02)), .003)], CORE, 5), "fener")
    for k in range(9): a = -1.05 + 2.1 * k / 8; q = V((0, -.18, 1.55)) + V((math.sin(a) * .85, -.30 * math.cos(a) - .10, -.30 + .85 * math.cos(a) + .03 * (k % 2))); m = yonel(q, (math.sin(a) * .9, -1, .5)); m = m @ Matrix.Rotation(-a * .8, 4, "Z"); K(tr(levha([(-.115, -.078, 0), (.115, -.078, 0), (.115, .078, 0), (-.115, .078, 0)], ENV, (0, 0, .003), (0, 0, -.003)), m), "deste"); b.isi(tr(lathe([(.036, .003), (.026, .014)], SEAL, 6, 0), m), "deste")
    klipler(b); return b.kapat()

UST = ("kok", "govde", "gogus"); SAG, SOL = ("kol_sag", "on_sag", "el_sag"), ("kol_sol", "on_sol", "el_sol"); GIZ = {"altin.s": .02, "koli.s": .02, "koli.p": (0, .62, .5), "fener.s": .02, "fener.p": (0, .62, .5), "deste.s": .02, "deste.p": (0, .42, 0)}
def cevir(D, d, burk=0.0): d = V(d).normalized(); q = Matrix.Rotation(burk, 3, d) @ D.rotation_difference(d).to_matrix(); e = q.to_euler('XYZ'); return (e.x, e.y, e.z)
def tut(p, sag=None, sd=None, sol=None, ld=None, al=(0, 0, 0), ar=(0, 0, 0), rl=(0, 0, 0), rr=(0, 0, 0), dr=(-.8, .7, -.3), dl=(.8, .7, -.3), bs=0.0, bl=0.0):
    """Ayaklar yerde, eller hedefte: sag/sol elin noktası, sd/ld damganın ve yelkovanın baktığı (yukarı) dünya yönü, al/ar ayak kayması, rl/rr ayak dönüşü, bs/bl sap çevresinde dönüş."""
    for k, v in (GIZ | {"kafa.s": 1.16}).items(): p.setdefault(k, v) # Başı bir parmak iri: yüzü uzaktan okunsun
    uzuv(p, UST, SAG, HR if sag is None else sag, dr, cevir(ZD, ZD if sd is None else sd, bs)); uzuv(p, UST, SOL, HL if sol is None else sol, dl, cevir(YD, YD if ld is None else ld, bl))
    for n, s, d, r in (("sol", 1, al, rl), ("sag", -1, ar, rr)): uzuv(p, ("kok", "govde"), ("but_" + n, "diz_" + n, "ayak_" + n), V((s * .17, .05, .12)) + V(d), (s * .2, -1, 0), r)
    return p
KAC = .42 # Başın koliden kaçtığı yan
def birak(p, kemik, uc, M): return dunyada(p, UST + uc, kemik, M)
def yatik_cekic(j=0.0): return Matrix.Translation(HR + V((-.52, -.10, .20 - HR.z))) @ Euler((0, -math.pi / 2 + .035 + .03 * j, .35)).to_matrix().to_4x4() @ Matrix.Translation(-V((HR.x, HR.y, .75)))

def klipler(b):
    T = math.tau
    def sol_(t, n=1, g=1.0):
        s = wave(t, n) * g; l = wave(t, n, -.18) * g; return {"gogus": (.018 * s, 0, 0), "kafa": (.02 * l, 0, 0), "atki": (.05 * l, .06 * wave(t, n, -.1) * g, 0), "saat": (.03 * l, .16 * wave(t, 2 * n) * g, 0), "canta": (.015 * l, .02 * s, 0), "zarf": (.05 * wave(t, 2 * n, -.2) * g, 0, 0), "kuy_sol": (.02 * l, 0, .02 * s), "kuy_sag": (.02 * l, 0, -.02 * s), "kuy2_sol": (.04 * wave(t, n, -.3) * g, .03 * s, 0), "kuy2_sag": (.04 * wave(t, n, -.35) * g, .03 * s, 0)}
    BAK = {"kafa": (-.12, 0, KAC)} # Duruşun kendisi: başı hep yana
    def idle(t):
        """Damgasına yaslanır, başı koliden yana çevrili. Bir ara gözü kayar: bakar gibi olur, bakamaz, hızla döner. Sonra saatine eğilir: hâlâ bir kala. Rahatlar mı, üzülür mü belli değil."""
        s = wave(t, 2); w = wave(t); g = key(t, (.20, 0), (.30, 1), (.35, 1), (.38, 0)); k = key(t, (.38, 0), (.41, 1), (.50, 0)); h = key(t, (.56, 0), (.66, 1), (.84, 1), (.94, 0)); ic = key(t, (.70, 0), (.75, 1), (.80, 0))
        p = ekle(sol_(t, 2), BAK, {"govde.p": (-.04 + .015 * w, 0, -.015 + .010 * s), "govde": (.03, -.02 + .01 * w, 0), "gogus": (.05 * h + .03 * ic, 0, .05 * wave(t, 1, .1)), "kafa": (.30 * h - .06 * g, .04 * g, -(KAC - .06) * g + .22 * k - (KAC - .04) * h), "saat": (-.55 * h, 0, 0), "saat.p": (0, -.03 * h, .02 * h), "goz.s": (1 + .15 * g, 1, (1 + .35 * g) * goz_kirp(t, .14) * goz_kirp(t, .385) * goz_kirp(t, .62) * (1 - .4 * h)), "kol_sag": (0, 0, 0)})
        return tut(p, sag=HR + V((0, 0, .008 * s)), sol=HL + V((0, .02 * h, .010 * wave(t, 2, -.1))), ld=(.07 + .02 * w, .02, 1))
    def run(t):
        """Uzun, ağır adımlar; her iki adımda damgası bir kez yere vurur (tok). Kuyrukları arkasında açılır, zarflar sırtında çırpınır. Başı yana bakar: nereye yürüdüğünü değil, neden yürüdüğünü saklar."""
        s, c = wave(t), wave(t, 1, .25); ul, ur = max(0, -s), max(0, s); hop = key(t, (0, 0), (.22, 1), (.46, 0), (1, 0)); hy = key(t, (0, .16), (.46, -.30), (1, .16))
        p = ekle(sol_(t, 1, 1.4), BAK, {"govde.p": (.03 * s, 0, -.06 + .045 * abs(c)), "govde": (.10, .03 * s, .10 * c), "gogus": (.04 + .02 * wave(t, 2), -.02 * s, -.12 * c), "kafa": (-.10 + .02 * wave(t, 2, -.1), 0, .02 * c), "atki": (.30 + .10 * wave(t, 2, -.2), 0, 0), "saat": (.10 * wave(t, 2), .30 * s, 0), "canta": (.05 * wave(t, 2, -.1), .06 * s, 0), "zarf": (-.16 + .10 * wave(t, 2, -.1), 0, 0), "kuy_sol": (.30 + .10 * wave(t, 2, .1), 0, .06 * c), "kuy_sag": (.30 + .10 * wave(t, 2, -.1), 0, .06 * c), "kuy2_sol": (.22 + .12 * wave(t, 2, -.1), 0, 0), "kuy2_sag": (.22 + .12 * wave(t, 2, -.3), 0, 0)})
        return tut(p, sag=HR + V((-.02, hy, .13 * hop)), sd=(-.03, -.10 + .30 * hop * (1 if t < .3 else .4), 1), sol=HL + V((.02, -.10 - .10 * c, .06 + .02 * wave(t, 2))), ld=(.12, .10 + .05 * c, 1), al=(0, -.36 * c, .16 * ul), ar=(0, .36 * c, .16 * ur), rl=(.55 * max(0, s) * (c < 0) - .25 * ul, 0, 0), rr=(.55 * max(0, -s) * (c > 0) - .25 * ur, 0, 0))
    def throw(t):
        """1.0 sn, .7'de: damgasıyla yere iki kez vurur; boş çantasından dokuz mektup kalkıp önünde yelpaze olur, mühürleri yanar (uyarı). Kolunu "götürün" der gibi savurur; yelpaze gider."""
        u = key(t, (.06, 0), (.46, 1), (.62, 1.08), (.70, 1)); on_ = key(t, (.62, 0), (.70, 1)); d = key(t, (.62, 0), (.70, 1), (.86, .9), (1, 0)); tk = key(t, (0, 0), (.08, 1), (.14, 0), (.22, 1), (.28, 0)); r = key(t, (.30, 0), (.56, 1), (.62, 1), (.70, 0))
        p = ekle(sol_(t, 1, .4), BAK, {"govde.p": (0, .06 * r - .10 * d, -.03 - .04 * d), "govde": (-.06 * r + .10 * d, 0, -.30 * r + .30 * d), "gogus": (-.06 * r + .08 * d, 0, -.22 * r + .26 * d), "kafa": (-.06 * r, 0, .40 * r - .45 * d), "canta": (-.12 * u * (1 - on_), 0, 0), "zarf": (.15 * d, 0, 0), "kuy_sol": (.20 * d, 0, 0), "kuy_sag": (.20 * d, 0, 0), "atki": (.35 * d, 0, 0), "goz.s": 1 + .25 * u * (1 - on_)})
        v = max(.02, u) if t < .69 else max(.02, 1 - key(t, (.69, 0), (.75, 1))); p["deste.s"] = v; p["deste.p"] = (0, .42 * (1 - min(1, u)) - 1.3 * key(t, (.68, 0), (.76, 1)) if t < .78 else .42, .05 * wave(t, 3) * u + .02); p["deste"] = (0, 0, .25 * r - .2 * d)
        return tut(p, sag=HR + V((0, 0, .14 * tk)), sol=yol(t, (0, HL), (.30, (.62, -.10, 1.60)), (.56, (.72, .16, 2.02)), (.62, (.70, .16, 2.05)), (.70, (.22, -.74, 1.86)), (.86, (.16, -.74, 1.80)), (1, HL)), ld=yol(t, (0, YD), (.56, (.45, .55, .9)), (.62, (.45, .55, .9)), (.70, (-.35, -.55, .75)), (.86, (-.45, -.55, .7)), (1, YD)), al=(0, .05 * r, 0), ar=(0, .10 * d, 0))
    def stamp(t):
        """1.286 sn, .9'da: damgayı iki eliyle başının üstüne kaldırır (yüzü okunur: COME BACK TOMORROW), bir an havada tutar, başını çevirip bakmadan vurur. Kalkarken mürekkep uzar."""
        u = key(t, (0, 0), (.40, 1), (.60, 1.04), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.86, .95), (1, 0)); j = yay((t - .7) * 2.6, 2.5, 4) if t > .7 else 0; sh = .010 * wave(t, 15) * u
        p = ekle(sol_(t, 1, .3), BAK, {"govde.p": (sh, .10 * u - .22 * d, .03 * u - .20 * d + .02 * j), "govde": (-.10 * u + .26 * d, 0, 0), "gogus": (-.14 * u + .24 * d, 0, 0), "kafa": (-.10 * u - .10 * d, 0, .20 * u + .25 * d), "atki": (.4 * j, 0, 0), "saat": (.3 * j, .3 * j, 0), "canta": (-.06 * d + .06 * j, 0, 0), "zarf": (.35 * max(0, j) + .2 * d, 0, 0), "kuy_sol": (-.05 * u + .30 * d, -.1 * d, 0), "kuy_sag": (-.05 * u + .30 * d, .1 * d, 0), "kuy2_sol": (.2 * d + .2 * j, 0, 0), "kuy2_sag": (.2 * d + .2 * j, 0, 0), "goz.s": (1, 1, 1 + .3 * u - .75 * d)})
        return tut(p, sag=yol(t, (0, HR), (.18, (-.42, -.62, 1.75)), (.40, (-.20, -.26, 2.44)), (.60, (-.18, -.16, 2.48)), (.655, (-.18, -.70, 2.10)), (.70, (-.18, -.86, 1.22)), (.86, (-.18, -.86, 1.23)), (1, HR)), sd=yol(t, (0, ZD), (.16, (.0, 1, .5)), (.40, (.05, .62, -.8)), (.60, (.05, .45, -.9)), (.655, (0, 1, .1)), (.70, (0, .0, 1)), (.86, (0, .0, 1)), (1, ZD)), sol=yol(t, (0, HL), (.40, (.66, .12, 1.72)), (.60, (.68, .14, 1.74)), (.70, (.60, .22, 1.30)), (.86, (.58, .20, 1.28)), (1, HL)), ld=yol(t, (0, YD), (.40, (.35, .35, 1)), (.60, (.35, .35, 1)), (.70, (.55, .5, .8)), (1, YD)), al=(0, .12 * d, 0), ar=(0, -.20 * d, .10 * key(t, (.56, 0), (.63, 1), (.70, 0))))
    def lunge(t):
        """1.0 sn, .7'de: bir mektup gibi katlanır (kaybolur, .15-.42), varacağı yerde açılır; açılırken yelkovanı tek eliyle çekip boydan boya saplar. Gözü kapalı."""
        w = key(t, (.02, 1), (.18, .05), (.40, .05), (.52, 1.04), (.58, 1)); u = key(t, (.0, 0), (.18, .6), (.50, 1), (.63, 1), (.70, 0)); d = key(t, (.63, 0), (.70, 1), (.86, 1), (1, 0)); tw = key(t, (.02, 0), (.20, 1), (.40, 1), (.54, 0))
        p = ekle(sol_(t, 1, .4), BAK, {"kok.s": (1 + .10 * tw, max(.10, 1 - .85 * tw), max(.05, w)), "govde.p": (0, .16 * u - .34 * d, -.04 * u - .22 * d), "govde": (-.10 * u + .30 * d, 0, .35 * u - .30 * d), "gogus": (-.05 * u + .14 * d, 0, .30 * u - .32 * d), "kafa": (-.10 * d, 0, -.35 * u + .45 * d), "zarf": (.4 * d, 0, 0), "kuy_sol": (.55 * d, 0, 0), "kuy_sag": (.55 * d, 0, 0), "kuy2_sol": (.35 * d, 0, 0), "kuy2_sag": (.35 * d, 0, 0), "atki": (.7 * d, 0, 0), "saat": (.6 * d, 0, 0), "goz.s": (1, 1, 1 + .4 * u - .9 * d)})
        return tut(p, sag=yol(t, (0, HR), (.55, (-.55, .10, 1.30)), (.63, (-.56, .12, 1.30)), (.70, (-.66, .35, 1.35)), (.86, (-.66, .35, 1.34)), (1, HR)), sd=yol(t, (0, ZD), (.60, (-.15, -.25, 1)), (.70, (-.35, -.6, .8)), (.86, (-.35, -.6, .8)), (1, ZD)), sol=yol(t, (0, HL), (.52, (.55, .30, 1.70)), (.63, (.55, .36, 1.72)), (.70, (.16, -1.02, 1.62)), (.86, (.16, -1.02, 1.60)), (1, HL)), ld=yol(t, (0, YD), (.52, (.05, -1, .35)), (.63, (.05, -1, .30)), (.70, (-.05, -1, -.16)), (.86, (-.05, -1, -.18)), (1, YD)), al=(0, -.50 * d, .12 * key(t, (.60, 0), (.66, 1), (.70, 0))), ar=(0, .42 * d + .08 * u, 0), rr=(.45 * d, 0, 0))
    def cast(t):
        """1.43 sn, 1.0'da: yelkovanı üç kez yere vurur (mesai zili), sonra ucunu havaya diker; boş üniformalar kalkar. Başı bu kez dolaba döner: utanır."""
        st = [max(0, math.sin(math.pi * max(0, min(1, (t - a) / .15)))) for a in (.02, .20, .38)]; up = sum(st); im = sum(max(0, 1 - abs(t - a - .155) / .045) for a in (.02, .20, .38)); d = key(t, (.54, 0), (.70, 1), (.88, .95), (1, 0)); sh = .008 * wave(t, 16) * d
        p = ekle(sol_(t, 1, .4), BAK, {"govde.p": (sh, .05 * d, -.02 - .03 * im + .05 * d), "govde": (.03 * im - .06 * d, 0, .10 * d), "gogus": (.03 * im - .14 * d, 0, .14 * d), "kafa": (.06 * im - .22 * d, 0, .30 * d), "saat": (.3 * im, .1 * up, 0), "canta": (-.08 * im, 0, 0), "zarf": (.25 * im + .10 * wave(t, 12) * d, 0, 0), "atki": (.2 * im - .1 * d, 0, 0), "kuy_sol": (.05 * im + .16 * d, -.10 * d, 0), "kuy_sag": (.05 * im + .16 * d, .10 * d, 0), "kuy2_sol": (.15 * d + .06 * wave(t, 9) * d, 0, 0), "kuy2_sag": (.15 * d + .06 * wave(t, 9, .3) * d, 0, 0), "goz.s": 1 + .4 * d})
        return tut(p, sol=HL + V((-.02, -.08, .24)) * up * (1 - d) + V((.18, -.02, 1.08)) * d, ld=V((.07, .02, 1)) + V((.10, -.10, 0)) * d, sag=HR + V((-.10, .06, .02)) * d, sd=(-.10 * d, .05 * d, 1), al=(.03 * d, 0, 0), ar=(-.05 * d, .04 * d, 0))
    def sweep(t):
        """1.571 sn, 1.1'de: yelkovanı ortasından yatay tutar, ağır bir kapı kolu gibi geriye kurar; bütün gövdesiyle çevirir. Kadranın akrebi onu izler."""
        u = key(t, (0, 0), (.44, 1), (.60, 1.05), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.88, 1.02), (1, 0)); sh = .008 * wave(t, 18) * u
        p = ekle(sol_(t, 1, .4), BAK, {"govde.p": (.10 * u - .10 * d + sh, .05 * u - .06 * d, -.08 * u - .12 * d), "govde": (.05 * u + .08 * d, 0, .55 * u - .55 * d), "gogus": (.02 * u + .06 * d, 0, .45 * u - .50 * d), "kafa": (0, 0, -.55 * u + .55 * d), "canta": (0, .10 * u - .25 * d, 0), "zarf": (.25 * d, 0, -.1 * d), "kuy_sol": (.10 * d, 0, .20 * u - .45 * d), "kuy_sag": (.10 * d, 0, .20 * u - .45 * d), "kuy2_sol": (.12 * d, .15 * d, .15 * u - .35 * d), "kuy2_sag": (.12 * d, .15 * d, .15 * u - .35 * d), "atki": (.1 * d, .5 * d, 0), "saat": (0, -.5 * d + .3 * u, 0), "goz.s": 1 + .3 * u})
        return tut(p, sol=yol(t, (0, HL), (.44, (.72, .14, 1.50)), (.60, (.73, .18, 1.52)), (.65, (.62, -.62, 1.36)), (.70, (-.12, -.80, 1.24)), (.88, (-.20, -.74, 1.22)), (1, HL)), ld=yol(t, (0, YD), (.24, (.9, .1, .75)), (.44, (.85, .75, .10)), (.60, (.75, .90, .10)), (.65, (1, -.45, .0)), (.70, (-.45, -1, -.06)), (.88, (-.8, -.75, -.04)), (1, YD)), sag=yol(t, (0, HR), (.44, (-.42, -.42, 1.24)), (.70, (-.60, .16, 1.28)), (.88, (-.60, .16, 1.28)), (1, HR)), sd=yol(t, (0, ZD), (.70, (-.22, -.22, 1)), (.88, (-.22, -.22, 1)), (1, ZD)), al=(.08, -.08 * u + .10 * d, 0), ar=(-.08, .10 * u - .14 * d, 0))
    def stop(t):
        """2.0 sn, 1.4'te: damga akrep, yelkovan yelkovan olur; başının üstünde on ikiye bir kalayı kurar. .45-.70: hiçbir şey kıpırdamaz, atkı bile. Sonra indirir ve kalan her şey iner."""
        a = key(t, (0, 0), (.40, 1), (.70, 1), (.76, 0)); d = key(t, (.70, 0), (.76, 1), (.90, .9), (1, 0)); fz = t < .45 or t > .70; q = t if fz else .45; g = key(q, (0, 1), (.40, .4), (.45, 0)) if t < .70 else key(t, (.70, 0), (.80, 1))
        p = ekle(kat(sol_(q, 2, 1), g), BAK, {"govde.p": (0, .06 * a - .08 * d, .03 * a - .10 * d), "govde": (-.05 * a + .12 * d, 0, 0), "gogus": (-.16 * a + .14 * d, 0, 0), "kafa": (-.42 * a + .16 * d, 0, -KAC * a), "goz.s": (1 + .4 * a, 1, 1 + .5 * a - .5 * d), "atki": (-.25 * a + .3 * d, 0, 0), "zarf": (-.10 * a + .5 * d, 0, 0), "kuy_sol": (.12 * a + .1 * d, -.18 * a, 0), "kuy_sag": (.12 * a + .1 * d, .18 * a, 0), "kuy2_sol": (.30 * a, 0, 0), "kuy2_sag": (.30 * a, 0, 0), "saat": (-.9 * a, .0, 0), "saat.p": (0, -.03 * a, .02 * a)})
        return tut(p, sag=yol(t, (0, HR), (.20, (-.62, -.42, 1.75)), (.40, (-.26, -.22, 2.76)), (.70, (-.26, -.22, 2.76)), (.76, (-.42, -.62, 1.28)), (.90, (-.42, -.60, 1.26)), (1, HR)), sd=yol(t, (0, ZD), (.20, (.3, .5, .9)), (.40, (.62, .05, -.8)), (.70, (.62, .05, -.8)), (.73, (.7, .7, .3)), (.76, (0, .05, 1)), (1, ZD)), sol=yol(t, (0, HL), (.20, (.62, -.35, 1.90)), (.40, (.10, -.20, 2.80)), (.70, (.10, -.20, 2.80)), (.76, (.56, -.56, 1.46)), (.90, (.56, -.52, 1.42)), (1, HL)), ld=yol(t, (0, YD), (.40, (-.10, 0, 1)), (.70, (-.10, 0, 1)), (.76, (.2, -.2, 1)), (1, YD)), al=(.02, 0, 0), ar=(-.02, 0, 0), dr=(-1, .2, 0), dl=(1, .2, 0))
    def hurt_(v, j): return {"govde.p": (0, .10 * v, -.03 * v), "govde": (-.08 * v, .03 * v, .08 * v), "gogus": (-.14 * v, 0, .10 * v), "kafa": (-.12 * v, .14 * v, .20 * v), "atki": (.4 * j, .3 * j, 0), "saat": (.3 * j, .6 * j, 0), "canta": (.1 * j, .08 * j, 0), "zarf": (.4 * v, 0, .08 * j), "goz.s": (1.05, 1, 1 - .75 * v), "kuy_sol": (-.12 * v, 0, .1 * j), "kuy_sag": (-.12 * v, 0, .1 * j)}
    def hurt(t):
        v = key(t, (0, .4), (.2, 1), (1, 0)); p = ekle(sol_(t, 1, .2), BAK, hurt_(v, yay(t, 2, 3))); return tut(p, sag=HR + V((.02, .02, .02)) * v, sol=V((-.08, -.38, 1.66)) * v + HL * (1 - v), ld=V((.35, .1, 1)) * v + YD * (1 - v), ar=(0, .05 * v, 0)) # Eli göğsündeki resme gider: kendini değil onu korur
    def rewind(t):
        """1.2 sn, uyarısız: aynı hareket tersinden oynar. Kapanan yara, yerden ele dönen damga, geriye atılan adım; saati ters döner. Her şeyi geri alabilir, yalnız o geceyi alamaz."""
        q = 1 - t; v = key(q, (0, 0), (.18, 1), (.55, .25), (1, 0)); r = key(t, (0, 0), (.30, 1), (.80, 1), (1, 0)); x = key(t, (.05, 0), (.90, 1)); st = wave(x, 2); c = wave(x, 2, .25); jr = .010 * wave(t, 20) * r
        p = ekle(kat(sol_(q, 2, 1), -1.5), BAK, hurt_(v, 0), {"govde.p": (jr, .10 * r, -.02 * r), "govde": (-.10 * r, 0, 0), "saat": (-1.2 * r, -T * 2 * x, 0), "saat.p": (0, -.06 * r, .05 * r), "atki": (-.6 * r, 0, 0), "zarf": (-.12 * r, 0, 0), "kuy_sol": (-.30 * r, 0, 0), "kuy_sag": (-.30 * r, 0, 0), "kuy2_sol": (-.35 * r, 0, 0), "kuy2_sag": (-.35 * r, 0, 0), "kafa": (-.12 * r, 0, -.7 * r * key(t, (.3, 0), (.6, 1))), "goz.s": 1 + .4 * r})
        return tut(p, sag=HR + V((.02, .10 * r, .34 * r)), sd=(.15 * r * c, .25 * r, 1), sol=HL + V((.12 * r, .12 * r, .24 * r + .04 * st * r)), ld=yol(t, (0, YD), (.30, (.3, .3, 1)), (.80, (.3, .3, 1)), (1, YD)), bl=-T * x, al=(0, .22 * r * c, .10 * r * max(0, st)), ar=(0, -.22 * r * c, .10 * r * max(0, -st)))
    def stage(t):
        """1.6 sn: göğsündeki resim yerinden oynar; damgayı koltuğuna sıkıştırıp eliyle bastırır. Başını kaldırır, ilk kez sana dönük: "Haber gelmezse, olmamıştır." Yelkovanı yere saplar, kadran çınlar."""
        c = key(t, (.02, 0), (.20, 1), (.56, 1), (.74, 0)); r = key(t, (.36, 0), (.50, 1), (.74, 1), (.92, 0)); d = key(t, (.62, 0), (.70, 1), (.86, 1), (1, 0)); sh = r * wave(t, 18) * .010
        p = ekle(sol_(t, 1, .5), BAK, {"govde.p": (sh, .05 * c - .05 * d, -.08 * c - .06 * d), "govde": (.08 * c - .10 * r, 0, 0), "gogus": (.16 * c - .22 * r, sh, 0), "kafa": (.40 * c - .60 * r, 0, -KAC * max(c, r) + .10 * wave(t, 6) * r), "atki": (.1 * wave(t, 8) * r, 0, 0), "zarf": (.30 * r + .14 * wave(t, 11) * r, 0, 0), "saat": (.2 * wave(t, 6) * r, .5 * wave(t, 5) * r, 0), "canta": (-.10 * r, 0, 0), "kuy_sol": (.24 * r, -.22 * r, 0), "kuy_sag": (.24 * r, .22 * r, 0), "kuy2_sol": (.20 * r + .1 * wave(t, 9) * r, 0, 0), "kuy2_sag": (.20 * r + .1 * wave(t, 9, .4) * r, 0, 0), "goz.s": (1 + .3 * r, 1, 1 - .5 * c * (1 - r) + .5 * r)})
        return tut(p, sag=HR.lerp(V((-.13, -.37, 1.66)), c), sd=ZD * (1 - c) + V((-.75, .15, .75)) * c, dr=(-1, -.1, -.3), sol=HL + V((.10, .02, .48)) * r * (1 - d) + V((.06, -.20, -.10)) * d, ld=V((.07 + .1 * r, .02 - .12 * d, 1)), al=(.05 * r, 0, 0), ar=(-.05 * r, .04 * r, 0))
    # ---- Son
    def diz(k): return {"govde.p": (0, .05 * k, -.585 * k), "govde": (.05 * k, 0, 0)}
    DZ = dict(al=(.03, .50, -.02), ar=(-.03, .50, -.02), rl=(1.25, 0, 0), rr=(1.25, 0, 0)); AVL, AVR = V((.21, -.40, .84)), V((-.21, -.40, .84))
    def yat(p, j=0.0): birak(p, "cekic", SAG, yatik_cekic(j)); p["yelkovan.s"] = .02; return p
    def cok(t, x=1.0):
        s = wave(t); l = wave(t, 1, -.2); return ekle(sol_(t, 1, .8), diz(1.0), {"govde.p": (0, 0, .006 * s), "gogus": (.14 + .02 * s, 0, 0), "kuy_sol": (.55, -.20, 0), "kuy_sag": (.55, .20, 0), "kuy2_sol": (.75, 0, 0), "kuy2_sag": (.75, 0, 0), "canta": (-.10, 0, 0), "canta.p": (0, 0, .05), "zarf": (.02 * l, 0, 0)})
    def kneel(t):
        """2.4 sn: vuruşla sendeler, damgasına tutunur. Yelkovan elinden kayar, düşerken incelip kadrandaki yerine döner. Önce bir dizi, sonra öteki; damga yana devrilir. Avuçları açık kalır."""
        q = t * 2.4; h = key(q, (0, .3), (.15, 1), (.6, 0)); k1 = key(q, (.55, 0), (1.15, 1)); k2 = key(q, (1.05, 0), (1.60, 1)); m = max(k1 * .55, k1 * .55 + k2 * .45); dr = key(q, (.35, 0), (.95, 1)); fall = key(q, (1.45, 0), (1.95, 1)); fj = yay((q - 1.95) * 1.2, 2, 4) if q > 1.95 else 0; e = key(q, (1.5, 0), (2.4, 1)); C = cok(0)
        p = ekle(sol_(t, 2, .4), hurt_(h, 0), kat({k: v for k, v in C.items() if not k.startswith("govde")}, k2), diz(m), {"kafa": (-.12 + .34 * k1 - .24 * e, .06 * k1 * (1 - e), KAC * (1 - e * .1)), "govde": (.10 * k1 * (1 - k2), .05 * (k1 - k2), 0), "govde.p": (-.10 * (k1 - k2), 0, 0), "goz.s": (1, 1, 1 - .45 * k1)})
        R_ = yol(q, (0, HR), (.5, HR + V((.02, -.06, .10))), (1.15, (-.44, -.42, 1.12)), (1.55, (-.42, -.44, .98)), (2.05, AVR), (2.4, AVR)); L_ = yol(q, (0, HL), (.3, HL + V((.08, 0, .10))), (.95, (.50, -.30, 1.05)), (1.6, (.36, -.42, .90)), (2.2, AVL), (2.4, AVL))
        tut(p, sag=R_, sd=(-.10 * k1 * (1 - fall), .05, 1), sol=L_, ld=YD, al=(.03 * k2, .50 * k2 - .16 * (k1 - k2), .10 * math.sin(math.pi * k2) - .02 * k2), ar=(-.03 * k1, .50 * k1, -.02 * k1), rl=(1.25 * k2, 0, 0), rr=(1.25 * k1, 0, 0), dr=(-.8, .5, -.2), dl=(.8, .5, -.2))
        if q > .35: birak(p, "yelkovan", SOL, Matrix.Translation(HL + V((.10 + .45 * dr, .0, .10 - 1.05 * dr * dr))) @ Matrix.Rotation(1.35 * dr * dr, 4, 'Y') @ Matrix.Translation(-HL)); s = max(.02, 1 - key(q, (.80, 0), (1.10, 1))); p["yelkovan.s"] = (s, s, s)
        if q > 1.45:
            G = V((-.44, -.42, 0)); A0 = Matrix.Translation(G + V((0, 0, .0))) @ Matrix.Translation(-V((HR.x, HR.y, 0))); B0 = yatik_cekic(fj); lo, ro, _ = A0.decompose(); l1, r1, _ = B0.decompose(); f = fall * fall; M = Matrix.LocRotScale(lo.lerp(l1, f), ro.slerp(r1, f), None); birak(p, "cekic", SAG, M)
        for n in ("sag", "sol"): pass
        return avuc(p, e)
    def avuc(p, e):
        """Eller sapı bırakınca avuçlar yukarı döner."""
        for n, s in (("sag", -1), ("sol", 1)): x = p["el_" + n]; p["el_" + n] = tuple(V(x) + V((-.55, 0, -s * .35)) * e)
        return p
    def koyul(p, e=1.0): tut(p, sag=AVR + V((0, 0, .0)), sol=AVL, dr=(-.8, .5, -.2), dl=(.8, .5, -.2), **DZ); return p
    def bekle(t):
        """Döngü: diz üstü, avuçları açık. Uzatılacak şeyin ne olduğunu biliyor; gözünü kapayıp açar, başı hâlâ yana dönük."""
        s = wave(t); p = ekle(cok(t), {"kafa": (-.02 + .03 * wave(t, 1, -.2), 0, KAC * .9 + .04 * wave(t, 2)), "goz.s": (1, 1, .55 * goz_kirp(t, .3) * goz_kirp(t, .72))}); tr_ = .006 * wave(t, 9)
        tut(p, sag=AVR + V((tr_, 0, .008 * s)), sol=AVL + V((-tr_, 0, .008 * s)), dr=(-.8, .5, -.2), dl=(.8, .5, -.2), **DZ); yat(p); return avuc(p, 1.0)
    KN, FN_ = V((0, -.62, 1.10)), V((0, -.62, 1.10)); ELDE = V((0, -.46, .98))
    def receive(t):
        """3.2 sn: koli avuçlarına iner; sıcaktır, elleri irkilir ve sarılır. Yavaşça başını çevirir, ilk kez bakar. İp çözülür, Elif'in feneri yükselir, yüzünü aydınlatır. Gözünün yeşili söner,
        altın yanar: haber vardı. Başı öne düşer, feneri göğsüne, resmin üstüne çeker."""
        q = t * 3.2; gel = key(q, (0, 0), (.55, 1)); ir = key(q, (.50, 0), (.60, 1), (.85, 0)); bk = key(q, (.85, 0), (1.45, 1)); ac = key(q, (1.45, 0), (2.05, 1)); ka = key(q, (1.75, 0), (2.25, 1)); yes = key(q, (1.65, 1), (1.95, .02)); alt = key(q, (1.90, .02), (2.30, 1.1), (2.6, 1)); sar = key(q, (2.35, 0), (3.0, 1)); fl = 1 + .05 * wave(q, 3) + .04 * wave(q, 4.7)
        p = ekle(cok(t), {"kafa": (-.02 + .30 * bk - .26 * ac - .22 * sar, .06 * bk - .04 * ac + .10 * sar, KAC * .9 * (1 - bk)), "gogus": (.05 * bk + .06 * sar, 0, 0), "govde.p": (0, 0, .02 * ac)}); p["goz.s"] = (yes, yes, yes * (.55 + .6 * bk)) if yes > .03 else .02; p["altin.s"] = (alt, alt, alt * (1 - .12 * sar)) if alt > .03 else .02
        KP = ELDE + V((0, -.16 * (1 - gel), .55 * (1 - gel) + .015 * ir)); ks = max(.02, 1.2 * gel * (1 - ka)); p["koli.s"] = (ks, ks, max(.02, ks * (1 - .5 * ac))); p["koli.p"] = tuple(KP - KN - V((0, 0, .06 * ac)))
        f0 = ELDE + V((0, 0, .02)); f1 = ELDE + V((0, -.02, .34)); f2 = V((.02, -.50, 1.10)); FP = f0.lerp(f1, ac).lerp(f2, sar); fs = max(.02, key(q, (1.40, .02), (1.95, 1.45))) ; p["fener.s"] = (fs, fs, fs * fl); p["fener.p"] = tuple(FP - KN); p["fener"] = (0, .05 * wave(q, 1) * ac, 0)
        ge = .10 * ir; a1, a2 = V((.215, -.45, .93)), V((.12, -.44, 1.00)); up = V((0, 0, .26)) * ac * (1 - sar); LL = AVL.lerp(a1 + V((ge * .6, 0, -ge * .3)), gel).lerp(V((.105, -.44, 1.0)), ka) + up * .9 + V((0, 0, .06)) * sar; RR = V((-LL.x, LL.y, LL.z)).lerp(V((-.075, -.42, 1.12)), sar)
        tut(p, sag=RR, sol=LL.lerp(V((.12, -.46, .99)), sar), dr=(-.8, .5, -.2), dl=(.8, .5, -.2), **DZ); yat(p); return avuc(p, 1.0 - .4 * sar)
    def son_poz(t): return receive(1.0)
    def stay(t):
        """Döngü: diz üstünde, fener kucağında, gözü altın. Nefesi ilk kez düzenli."""
        p = receive(1.0); s = wave(t); add = {"gogus": (.018 * s, 0, 0), "kafa": (.02 * wave(t, 1, -.15), .02 * wave(t, 1, .2), 0), "saat": (0, .3 * wave(t, 2), 0), "atki": (.04 * s, 0, 0)}
        p = ekle(p, add); fl = 1 + .05 * wave(t, 5) + .04 * wave(t, 8, .3); f = p["fener.s"]; p["fener.s"] = (f[0], f[1], fs_(f) * fl); a = p["altin.s"]; k = goz_kirp(t, .35) * goz_kirp(t, .8); p["altin.s"] = (a[0], a[1], a[2] * k); return p
    def fs_(f): return 1.45
    def die(t):
        """3.6 sn: mesai biter. Feneriyle ayağa kalkar, kasketini çıkarır, başıyla teşekkür eder. Sonra sırtını döner: on iki zarf birer birer kalkıp uçar. Feneri yolu görecek kadar kaldırır ve ışığın içinde
        incelir. Yerde kasketi ve damgası kalır (şapka son karede yerdedir)."""
        q = t * 3.6; k = 1 - key(q, (0, 0), (.95, 1)); kn = key(q, (.85, 0), (1.15, 1)); bow = key(q, (1.10, 0), (1.35, 1), (1.65, 0)); tu = key(q, (1.60, 0), (2.35, 1)); uc_ = key(q, (2.15, 0), (3.10, 1)); in_ = key(q, (2.75, 0), (3.55, 1)); s = wave(q, .5); fl = 1 + .05 * wave(q, 3) + .04 * wave(q, 4.7); C = cok(0); sm = key(q, (.0, 0), (.8, 1))
        p = ekle(sol_(t, 3, .6), kat({a: b_ for a, b_ in C.items() if not a.startswith("govde")}, k), diz(k), {"kafa": (-.20 * k + .34 * bow - .16 * tu, .10 * k, .06 * k), "gogus": (.10 * k + .14 * bow, 0, 0), "govde": (.10 * math.sin(math.pi * (1 - k)) + .06 * bow, 0, 0), "zarf": (.5 * uc_, 0, 0), "zarf.p": (0, .55 * uc_, .95 * uc_), "zarf.s": max(.02, 1 + .25 * uc_ - 1.25 * key(q, (2.8, 0), (3.2, 1)))})
        p["goz.s"] = .02; p["altin.s"] = (1, 1, goz_kirp(t, .37) * (1 - .4 * bow)); w = max(.02, 1 - in_); p["kok"] = (0, 0, math.pi * .92 * tu); p["kok.s"] = (w, w, 1 + .10 * in_ if in_ < .98 else .02)
        RZ = Matrix.Rotation(math.pi * .92 * tu, 3, 'Z'); W_ = lambda v: RZ @ V((v[0] * w, v[1] * w, v[2]))
        fe = V((.02, -.50, 1.10)).lerp(V((.30, -.46, 1.52)), sm).lerp(V((.34, -.52, 2.02)), tu); hl = fe + V((0, .0, .26)); hl = V((.12, -.46, .99)).lerp(hl, sm); cap = key(q, (.80, 0), (1.12, 1)); hr = yol(q, (0, (-.075, -.42, 1.12)), (.55, (-.42, -.30, 1.55)), (.95, (-.17, -.36, 2.50)), (1.35, (-.30, -.42, 1.60)), (1.75, (-.42, -.34, 1.15)), (2.4, (-.40, -.10, 1.12)))
        up1, up2 = 1 - key(q, (0, 0), (.55, 1)), 1 - key(q, (.40, 0), (.95, 1)); fr = lambda s_, u, v: W_((s_ * .17 + v[0], .05 + v[1], .12 + v[2])) - V((s_ * .17, .05, .12))
        for a, b_ in GIZ.items(): p.setdefault(a, b_)
        tut(p, sag=W_(hr), sol=W_(hl), dr=RZ @ V((-.8, .6, -.2)), dl=RZ @ V((.8, .5, -.3)), al=fr(1, 0, (.03 * up1, .50 * up1 - .10 * math.sin(math.pi * up1), .16 * math.sin(math.pi * up1))), ar=fr(-1, 0, (-.03 * up2, .50 * up2, .06 * math.sin(math.pi * up2))), rl=(1.25 * up1, 0, math.pi * .92 * tu) if tu == 0 else (0, 0, math.pi * .92 * tu), rr=(1.25 * up2, 0, 0) if tu == 0 else (0, 0, math.pi * .92 * tu)); yat(p); avuc(p, .6 * k)
        p["fener.s"] = (1.45, 1.45, 1.45 * fl); p["fener.p"] = tuple(fe - KN); p["koli.s"] = .02
        if q > .98: # Kasket önce elinde, sonra yerde
            HC = V((0, -.15, 2.52)); M1 = dunya(p, UST + ("kafa",)); Hd = V(W_(hr)); a = key(q, (.98, 0), (1.15, 1)); dn = key(q, (1.70, 0), (2.05, 1)); gr = V((-.42, -.44, .035)); tgt = (Hd + V((.10, -.02, .0))).lerp(gr, dn * dn if q < 2.05 else 1); c0 = M1 @ HC; pos = c0.lerp(tgt, a) if q < 1.7 else tgt; M = Matrix.Translation(pos) @ Euler((.9 * a * (1 - dn), .5 * a * (1 - dn), .4 * dn)).to_matrix().to_4x4() @ Matrix.Translation(-HC); dunyada(p, UST + ("kafa",), "sapka", M)
        return p
    for n, sec, f in (("idle", 6.0, idle), ("run", 1.4, run), ("throw", 1.0, throw), ("stamp", 1.286, stamp), ("lunge", 1.0, lunge), ("cast", 1.43, cast), ("sweep", 1.571, sweep), ("stop", 2.0, stop), ("rewind", 1.2, rewind), ("hurt", .4, hurt), ("stage", 1.6, stage), ("kneel", 2.4, kneel), ("wait", 3.2, bekle), ("receive", 3.2, receive), ("stay", 3.2, stay), ("die", 3.6, die)): b.klip(n, sec, f)

if __name__ == "__main__":
    reset(102); pisir("mudur", [master()], budget=6000, yogun={"p_kagit": 2.6, "p_kadran": 2.2, "p_zarf": 1.5, "p_yuz": 1.4, "p_murekkep": 1.6})
