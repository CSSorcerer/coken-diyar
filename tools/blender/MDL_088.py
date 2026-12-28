"""MDL_088 Hanging Sister / Sarkıt (ENM_025): ocağın tavanında, madenciler için dua eden rahibenin buzu. Baş aşağıdır: etekleri tavandan kopan kayaya kök salmış, peçesi
bütün buzların aktığı tek uzun sivridir. Kavuşuk ellerinden tespih yerine lamba plakaları sarkar: her numara için bir dua. Bedeni boydan boya bir damarla ikiye ayrılır;
içinde kazınmış söz: "BRING THEM UP". Düşünce ucuyla zemine saplanır, orada kalıp dua eder gibi üç buz yollar.
Klipler: idle fall (1.43 sn: ilk kare 5.5 m yukarıda asılı, titrer, 1.0 sn'de saplanır) attack (.5 sn'de atar) hit die run (yerinde sallanır: zemini çökerse). Atlas MDL_087 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *

def sister():
    ICE = buz("r_buz", crack=.5); HABIT = buz("r_cuppe", "070d24", "223e70", "8fc6e4", scale=1.5, stroke=(3.2, 3.2, .22), crack=.15, stain="3a2a7a", damar=.22, bump=.7); FACE = buz("r_yuz", "5f86a4", "cfe6ee", "ffffff", crack=.25, scale=2.2, bump=.25, damar=.25); WHITE = buz("r_alin", "5a7f9c", "c2e0ec", "ffffff", crack=.1, scale=2.4, bump=.3, damar=.2)
    ROCK = kiragi(paint("r_kaya", "0a0a12", "2e2c3a", "6e6a80", scale=1.8, crack=.8, bump=1.0, edge=.9), .28, yon=(-.3, -.2, 1)); IN = golgesiz(paint("r_ic", "1a4a7a", "5aa6d0", "e6faff", scale=1.4, stroke=(1, 1, .3), bump=.4, edge=.4)); DARK = paint("r_kara", "030612", "0a1226", "16223c", edge=.1); BRASS = paint("r_pirinc", "2a1a0c", "9a6c2e", "f0c878", scale=3, edge=1.0); ROPE = paint("r_ip", "1a1a24", "4a4a5c", "8a8a9c", scale=4, edge=.5)
    EYE = light("goz", "3dff9a")
    for s in (-1, 1): damga(IN, ILAHI, (0, 0, 1.36), (s, 0, 0), (0, 1, 0), 1.05, .52, .12)
    damga(BRASS, PLAKA, (.175, -.50, .56), (0, -1, .2), (0, 0, 1), .13, .13, .2)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .05)), "yari_sol": ("govde", (.05, 0, .20)), "yari_sag": ("govde", (-.05, 0, .20)), "kafa": ("govde", (0, 0, .76)), "goz": ("kafa", (0, -.24, .53)), "tesbih": ("govde", (.08, -.48, .95)), "tesbih2": ("tesbih", (.165, -.49, .76)), "el_sol": ("yari_sol", (.24, -.10, 1.02)), "el_sag": ("yari_sag", (-.24, -.10, 1.02)), "tac_sol": ("yari_sol", (.2, 0, 1.84)), "tac_sag": ("yari_sag", (-.2, 0, 1.84)), "saplama": ("kok", (0, 0, -.12)), "tac_ark": ("yari_sol", (0, .3, 1.84))}
    b = Beden("MDL_088", bones)
    prof = ((.17, .70, 0), (.285, .82, .02), (.265, .98, .03), (.185, 1.16, .05), (.235, 1.36, .13), (.32, 1.60, .17), (.42, 1.90, .18))
    N = 8 # Yarım başına sütun
    def P(k, i, s): r, z, w = prof[i]; a = math.pi * k / N; return V((s * math.sin(a) * r * (1 + w * (1 if k % 2 else -1)), -math.cos(a) * r * .92 * (1 + w * (1 if k % 2 else -1)), z)) # k=0 ön, k=N arka
    for n, s in (("yari_sol", 1), ("yari_sag", -1)):
        bm = bmesh.new(); g = [[bm.verts.new(P(k, i, s)) for k in range(N + 1)] for i in range(len(prof))]
        for a, c in zip(g, g[1:]):
            for k in range(N): bm.faces.new((a[k], a[k + 1], c[k + 1], c[k])[::s])
        top = bm.verts.new((0, 0, 1.88)); [bm.faces.new((g[-1][k], g[-1][k + 1], top)[::s]) for k in range(N)]
        bm.normal_update(); o = kabuk(bm, HABIT, 34)
        for v in o.data.vertices: v.co += V((R(-.008, .008) if abs(v.co.x) > .02 else 0, R(-.008, .008), 0))
        b.koy(o, n)
        bm = bmesh.new(); f = [bm.verts.new((s * .003, P(0, i, s).y, prof[i][1])) for i in range(len(prof))] + [bm.verts.new((s * .003, P(N, i, s).y, prof[i][1])) for i in range(len(prof) - 1, -1, -1)]; q = bm.faces.new(f); bm.normal_update()
        if q.normal.x * s > 0: bmesh.ops.reverse_faces(bm, faces=[q])
        b.koy(kabuk(bm, IN), n)
    # Baş ve peçe: tek uzun sivri; yüz baş aşağı, gözler yarı kapalı
    G = Matrix.Scale(1.32, 4); bas = lambda o, bn: b.koy(tr(o, G), bn); bas_i = lambda o, bn: b.isi(tr(o, G), bn)
    bas(lathe([(.012, .0), (.055, .12), (.125, .25), (.195, .38), (.205, .50), (.165, .60)], HABIT, 10, .008), "kafa")
    bas(put(orb(.150, WHITE, 2, .003, scale=(1.0, .72, 1.12)), (0, -.105, .425)), "kafa"); bas(put(orb(.118, FACE, 2, .002, scale=(.96, .80, 1.12)), (0, -.150, .432)), "kafa")
    for s in (-1, 1): bas(put(orb(.034, DARK, 1, 0, scale=(1.25, .5, .62)), (s * .046, -.232, .405), (0, s * .30, 0)), "kafa"); bas_i(put(orb(.023, EYE, 1, 0, scale=(1.45, .6, .42)), (s * .046, -.250, .403), (0, s * .30, 0)), "goz")
    bas(diken((0, -.235, .455), (0, -.272, .43), .020, FACE, 3), "kafa"); bas(put(block((.046, .02, .010), DARK, 0, 0, 0), (0, -.237, .488)), "kafa")
    for s in (-1, 1): bas(diken((s * .052, -.225, .392), (s * .058, -.215, .235), .015, ICE, 3), "kafa") # Gözyaşı aşağı, yani alnına akmış
    # Beyaz önlük ve yaka: rahibeyi rahibe yapan açık-koyu ayrımı; önlük iki yarıya bölünür
    F = lambda x, z: (lambda r: V((x, -r * .92 - .035, z)))(next(a[0] + (c[0] - a[0]) * (z - a[1]) / (c[1] - a[1]) for a, c in zip(prof, prof[1:]) if a[1] <= z <= c[1]) * (.90 if abs(x) > .05 else 1.0))
    for n, s in (("sol", 1), ("sag", -1)): b.koy(yaprak([[F(s * x * w, z) for x in (0.02, .5, 1)] for w, z in ((.15, .86), (.13, 1.02), (.10, 1.18), (.13, 1.40), (.17, 1.66), (.20, 1.88))], WHITE, .012), "yari_" + n)
    b.koy(lathe([(.20, .72), (.30, .79), (.27, .85), (.16, .86)], WHITE, 10, .004), "kafa")
    # Kollar ve kavuşuk eller: parmak uçları yere, yani göğe değil madene bakar
    for n, s in (("sol", 1), ("sag", -1)):
        b.koy(tube([(V((s * .25, -.03, .88)), .09), (V((s * .36, -.16, 1.08)), .11), (V((s * .21, -.38, 1.06)), .10), (V((s * .10, -.45, 1.00)), .12)], HABIT, 7, .006), "el_" + n); b.koy(levha([(s * .37, -.18, 1.10), (s * .12, -.45, 1.08), (s * .16, -.44, 1.36), (s * .32, -.28, 1.44)][::s], HABIT, (0, -.012, 0), (0, .012, 0)), "el_" + n)
        b.koy(tube([(V((s * .055, -.455, 1.01)), .062), (V((s * .034, -.480, .88)), .056), (V((s * .014, -.485, .70)), .014)], FACE, 5), "el_" + n); b.koy(tube([(V((s * .06, -.51, .95)), .028), (V((s * .025, -.545, .83)), .010)], FACE, 3), "el_" + n)
    b.koy(tube([(V((.06, -.50, .97)), .012), (V((.16, -.50, .84)), .012), (V((.165, -.50, .68)), .012), (V((.18, -.49, .48)), .010)], ROPE, 3), chain(["tesbih", "tesbih2"], .05))
    for x, z, r, bn in ((.165, .82, .052, "tesbih"), (.165, .70, .056, "tesbih2"), (.175, .56, .080, "tesbih2")): b.koy(tr(lathe([(r, 0), (r * .95, .012)], BRASS, 8, 0), yonel((x, -.515, z), (.25, -1, .3))), bn)
    # Taç: tavandan kopmuş kaya; kıyısından küçük sarkıtlar perde gibi iner
    for k in range(7): a = math.tau * k / 7 + R(-.15, .15); r = R(.27, .34); x = math.cos(a) * r; bn = "tac_ark" if math.sin(a) > .75 else "tac_sol" if x > 0 else "tac_sag"; b.koy(put(orb(R(.11, .16), ROCK, 1, .03, 4, scale=(1, 1, .9)), (x, math.sin(a) * r * .92, 1.93 + R(-.02, .06)), (R(0, 1), R(0, 1), R(0, 3))), bn)
    b.koy(put(orb(.20, ROCK, 1, .05, 4, scale=(1, 1, .8)), (0, .04, 2.0)), "tac_ark")
    for k in range(11): a = math.tau * k / 11 + .35 + R(-.1, .1); r = R(.38, .44); x = math.cos(a) * r; l = R(.24, .46) * (1.5 if math.sin(a) > -.2 else .55); p = V((x, math.sin(a) * r * .92, 1.89)); b.koy(diken(p, p + V((.05, 0, -l)), .062, ICE, 4), "tac_ark" if math.sin(a) > .75 else "tac_sol" if x > 0 else "tac_sag")
    # Saplandığı yerde kalkan buz (asılıyken yerin altında saklı)
    for k in range(7): a = math.tau * k / 7 + R(-.2, .2); p = V((math.cos(a) * .10, math.sin(a) * .10, -.06)); b.koy(diken(p, V((math.cos(a) * R(.26, .40), math.sin(a) * R(.26, .40), R(.10, .26))), .085, ICE, 4), "saplama")
    YAT = -.30 # Zemine eğik saplanır: baş aşağı yüzü ve elleri yukarıdan görünür
    def idle(t):
        """Saplandığı yerde dua eder: plakalar tek tek kayar, gövde ağır ağır döner, gözler satır okur gibi gezinir."""
        s = wave(t); c = wave(t, 1, .25); d = wave(t, 3, -.1)
        return {"govde": (YAT + .022 * s, .028 * c, .05 * wave(t, 1, .1)), "kafa": (0, 0, .10 * wave(t, 1, -.1)), "goz.p": (.010 * wave(t, 3), 0, 0), "goz.s": (1, 1, key(t, (.44, 1), (.47, .1), (.50, 1))), "tesbih": (-.06 + .05 * d, .10 * s, 0), "tesbih2": (.08 * wave(t, 3, -.25), .12 * wave(t, 1, -.15), 0), "el_sol": (.015 * wave(t, 6), 0, 0), "el_sag": (.015 * wave(t, 6), 0, 0), "tac_sol": (0, .008 * c, 0), "tac_sag": (0, .008 * c, 0)}
    def run(t): s, c = wave(t), wave(t, 1, .25); return {"govde": (YAT + .10 * s, .12 * c, 0), "tesbih": (.2 * wave(t, 1, -.2), .3 * wave(t, 1, .1), 0), "tesbih2": (.2 * s, .3 * wave(t, 1, -.1), 0), "kafa": (0, 0, .1 * s)}
    def fall(t):
        """1.43 sn: .55'e dek yukarıda çatırdar (gölge büyürken), sonra düşer; 1.0'da saplanır, gövde kamçı gibi titrer, buz çiçeği açar."""
        q = t * 1.43; H = 5.5; sh = key(q, (.10, 0), (.50, 1), (.60, 0)) * wave(q, 13); y = H if q < .60 else H * max(0, 1 - ((q - .60) / .40) ** 2); j = yay((q - 1.0) / .43, 2.5, 3.5) if q > 1.0 else 0; im = key(q, (.97, 0), (1.02, 1), (1.2, 0)); ay = key(q, (.98, .02), (1.06, 1.25), (1.2, 1)); fa = key(q, (.62, 0), (.9, 1), (1.0, 0))
        return {"govde.p": (.04 * sh * (q < 1), 0, y - .08 * im), "govde": (YAT * key(q, (.98, 0), (1.10, 1)) + .10 * j, .03 * sh + .05 * j, 0), "govde.s": (1 + .05 * im - .05 * fa, 1 + .05 * im - .05 * fa, 1 - .07 * im + .08 * fa), "saplama.s": ay, "tesbih": (-1.9 * fa - .5 * max(0, j), .2 * sh, 0), "tesbih2": (-.5 * fa + .4 * j, .2 * j, 0), "goz.s": (1, 1, key(q, (.35, .05), (.50, 1.2), (1.3, 1))), "tac_sol": (0, .12 * im, 0), "tac_sag": (0, -.12 * im, 0), "tac_ark": (-.10 * im, 0, 0)}
    def attack(t):
        """.714 sn; .5'te atar: eller duayı bozmak istemez gibi titrer, sonra iki yana açılıp üç buzu yollar; plakalar savrulur, eller geri kavuşur."""
        u = key(t, (0, 0), (.40, 1), (.58, 1.1), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .8), (1, 0)); sh = u * wave(t, 12) * .02
        return {"govde": (YAT - .13 * u + .20 * d, sh, 0), "kafa": (.10 * u - .12 * d, 0, 0), "el_sol": (-.25 * u - .15 * d, 0, .10 * u + .85 * d + sh), "el_sag": (-.25 * u - .15 * d, 0, -.10 * u - .85 * d - sh), "el_sol.p": (0, .03 * u - .05 * d, 0), "el_sag.p": (0, .03 * u - .05 * d, 0), "tesbih": (.15 * u - 1.0 * d, 0, 0), "tesbih2": (-.5 * d, 0, 0), "goz.s": 1 + .35 * u + .2 * d, "saplama.s": 1 + .08 * d, "tac_sol": (0, .04 * d, 0), "tac_sag": (0, -.04 * d, 0)}
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); return {"govde": (YAT - .16 * v, .08 * j, .08 * v), "kafa": (.12 * v, 0, .2 * v), "tesbih": (.4 * v, .4 * j, 0), "tesbih2": (.3 * j, .3 * j, 0), "yari_sol": (0, .03 * v, 0), "yari_sag": (0, -.03 * v, 0), "tac_sol": (0, .06 * v, 0), "tac_sag": (0, -.06 * v, 0), "goz.s": (1.15, 1, 1 - .75 * v)}
    def die(t):
        """Damar boydan çatlar, iki yarı kitap gibi açılıp yanlara düşer, içindeki söz görünür; baş en son, usulca oturur; plakalar üstüne yığılır."""
        c = key(t, (0, 0), (.22, 1)); o = key(t, (.22, 0), (.62, 1)); o = o * o; j = yay((t - .62) * 2.6, 2, 5) if t > .62 else 0; sh = c * (1 - o) * wave(t, 17) * .015; h = key(t, (.52, 0), (.86, 1))
        return {"govde": (YAT * (1 - o), 0, 0), "govde.p": (sh, 0, -.04 * c), "yari_sol": (.10 * o, .06 * c + 1.38 * o + .06 * j, -.55 * o), "yari_sag": (.12 * o, -.06 * c - 1.42 * o - .06 * j, .60 * o), "yari_sol.p": (.03 * c, 0, .10 * o), "yari_sag.p": (-.03 * c, 0, .10 * o), "kafa": (.95 * h, .25 * h, .3 * h), "kafa.p": (0, .06 * h, -.24 * h), "goz.s": (1, 1, max(.02, 1 - 1.25 * h)), "tesbih.p": (0, -.05 * o, -.62 * o * o), "tesbih": (-1.2 * o, 0, 0), "tesbih2": (.7 * o, 0, .8 * o), "tac_sol.p": (.16 * o, 0, .10 * o), "tac_sag.p": (-.16 * o, 0, .10 * o), "tac_ark": (0, 0, .6 * o), "tac_ark.p": (0, .1 * o, .15 * o), "saplama.s": 1 + .12 * c - .25 * o}
    for n, sec, f in (("idle", 4.0, idle), ("run", .5, run), ("fall", 1.43, fall), ("attack", .714, attack), ("hit", .3, hit), ("die", 1.4, die)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_087 import uret; uret()
