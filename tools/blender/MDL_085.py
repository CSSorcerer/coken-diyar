"""MDL_085 Canary / Kanarya (ENM_022): insan boyu kuş kafesi. Kuş öldü, şarkısı kaldı: içinde tüylerin arasında kuş biçimli bir boşluk var, gözler o boşlukta.
Boynundaki etikette kurtarıcının işi yazar: "IF I STOP, RUN". Kimse şarkıyı bitirtmedi, o yüzden hâlâ ötüyor. Kafesin telleri çözülüp bacak olmuş; sırtında gece
örtüsü (uyusun diye örterlerdi) yırtık bir pelerin gibi durur. Tepsisinde yem yerine buz, kapısı bir menteşede.
Klipler: idle run attack (koni: .8 sn'de haykırır) hit die (kapı açılır, içi boşalır) sing (1.4 sn'de şarkı biter, uyandırır). Atlas MDL_086 ile ortak: assets/textures/kafesli_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *

def canary():
    WIRE = kiragi(paint("k_tel", "2a1c0e", "8c6a34", "e6c684", scale=3, edge=1.0, stain="4a6a58", crack=.2), .45); IRON = kiragi(paint("k_tepsi", "1a1410", "5c4226", "ac8248", scale=2.2, edge=1.0, crack=.3), .5)
    YEL = paint("k_tuy", "6a3c08", "d49a1c", "ffe07a", scale=3.0, stroke=(3, 3, .5), bump=.6, edge=.8, stain="8a4a10"); PALE = paint("k_tuy2", "8a6424", "e6c050", "fff2b8", scale=3, stroke=(3, 3, .5), edge=.8); DARK = paint("k_bosluk", "010103", "05050c", "0c0c1a", edge=.1)
    BEAK = paint("k_gaga", "3a2010", "a0683a", "eabf90", scale=3, edge=.9); CLOTH = golgesiz(kiragi(paint("k_ortu", "100c1e", "3a3056", "76669a", scale=2.0, stroke=(2.4, 2.4, .4), bump=.7, edge=.9, stain="203050"), .45)); PAPER = paint("k_etiket", "7a6644", "ccb684", "f0e2b8", scale=2, edge=.7, bump=.2); ROPE = paint("k_ip", "3a2c1c", "8a7048", "cdb684", scale=4, edge=.5); ICE = buz("k_buz")
    EYE = light("goz", "3dff9a")
    damga(PAPER, KUS_ETIKET, (.10, -.40, .56), (.1, -1, .25), (0, 0, 1), .25, .25, .1, don=-.1)
    Z0, Z1, RC = .66, 1.22, .345
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .62)), "kafes": ("govde", (0, 0, .70)), "halka": ("kafes", (0, 0, 1.62)), "kapi": ("kafes", (-.16, -.31, .95)), "kus": ("kafes", (0, .02, .82)), "bas": ("kus", (0, -.03, 1.12)), "gaga": ("bas", (0, -.16, 1.10)), "goz": ("bas", (0, -.10, 1.16)), "kan_sol": ("kus", (.20, .02, 1.02)), "uc_sol": ("kan_sol", (.44, .06, 1.02)), "kan_sag": ("kus", (-.20, .02, 1.02)), "uc_sag": ("kan_sag", (-.44, .06, 1.02)), "kuyruk": ("kus", (0, .22, .84)), "ortu": ("kafes", (0, .16, 1.50)), "ortu2": ("ortu", (0, .42, 1.00)), "etiket": ("govde", (.10, -.36, .66))}
    for n, s in (("sol", 1), ("sag", -1)): bones["but_" + n] = ("govde", (s * .14, .02, .60)); bones["diz_" + n] = ("but_" + n, (s * .19, .16, .36)); bones["ayak_" + n] = ("diz_" + n, (s * .17, -.02, .07))
    b = Beden("MDL_085", bones)
    # Kafes: ağır tepsi, on bir tel, soğan kubbe
    b.koy(lathe([(.20, .575), (.37, .61), (.395, .655), (.385, .70), (.33, .705)], IRON, 12, .003), "kafes")
    ang = [a for a in (math.tau * k / 12 - math.pi / 2 for k in range(12))]
    for k, a in enumerate(ang):
        if k == 11: continue # Bu tel çekilip bükülmüş
        q = lambda r, z: V((math.cos(a) * r, math.sin(a) * r, z)); b.koy(tube([(q(RC, Z0), .0135), (q(RC + .012, (Z0 + Z1) / 2), .0125), (q(RC, Z1), .0125), (q(RC * .74, Z1 + .18), .012), (q(.05, Z1 + .32), .011)], WIRE, 3), "kafes")
    for z, r in ((.99, RC + .012), (Z1, RC + .004)): b.koy(tube([(V((math.cos(t) * r, math.sin(t) * r, z)), .017) for t in [math.tau * k / 12 for k in range(13)]], WIRE, 3), "kafes")
    b.koy(tube([(V((-.17, -.32, .67)), .013), (V((-.26, -.44, .86)), .013), (V((-.20, -.52, 1.05)), .011), (V((-.29, -.50, 1.18)), .006)], WIRE, 3), "kafes")
    b.koy(lathe([(.085, 1.50), (.075, 1.555), (.02, 1.60)], IRON, 8, 0), "kafes"); b.koy(tube([(V((math.cos(t) * .075, 0, 1.665 + math.sin(t) * .075)), .017) for t in [math.tau * k / 8 for k in range(9)]], WIRE, 4), "halka")
    # Kapı: bir menteşede asılı
    D = lambda x, z: V((-.16 + x, -.325 - abs(x) * .55, z)); b.koy(tube([(D(0, .74), .013), (D(0, 1.12), .013), (D(.24, 1.10), .013), (D(.24, .75), .013), (D(0, .74), .013)], WIRE, 3), "kapi"); b.koy(tube([(D(.12, .75), .011), (D(.12, 1.11), .011)], WIRE, 3), "kapi")
    # Kuş: tüyden kabuk, önü kuş biçimli boşluk
    b.koy(put(orb(.20, YEL, 2, .018, 6, scale=(1, .92, 1.18)), (0, .05, .90)), "kus"); b.koy(put(orb(.135, YEL, 1, .012, 6, scale=(1, 1, 1)), (0, .0, 1.16)), "bas")
    b.koy(put(orb(.165, DARK, 1, 0, scale=(.86, .50, 1.12)), (0, -.105, .90)), "kus"); b.koy(put(orb(.105, DARK, 1, 0, scale=(.98, .5, .85)), (0, -.095, 1.155)), "bas")
    for s in (-1, 1): b.isi(put(orb(.030, EYE, 1, 0, scale=(1, .6, 1.1)), (s * .052, -.150, 1.175)), "goz")
    for up, z in ((1, 1.125), (-1, 1.095)): b.koy(tr(diken((0, 0, 0), (0, -.155, -.02 if up > 0 else -.01), .040, BEAK, 4), Matrix.Translation(V((0, -.13, z)))), "bas" if up > 0 else "gaga")
    def tuy(p, q, w, m, bone, n=(0, 0, 1)):
        p, q = V(p), V(q); d = (q - p); x = d.cross(V(n)).normalized() * w; b.koy(ikiyuz([p - x * .4, p.lerp(q, .55) - x, q, p.lerp(q, .5) + x * .8, p + x * .4], m), bone)
    for k in range(9): # Boşluğun çevresinde kabarık tüyler
        a = math.tau * k / 9 + .3; tuy((math.cos(a) * .13, -.11, .90 + math.sin(a) * .17), (math.cos(a) * .23, -.20 - .03 * (k % 2), .88 + math.sin(a) * .27), .040, PALE if k % 2 else YEL, "kus", (0, -1, .2))
    for x, a in ((-.05, -.3), (.02, .0), (.07, .35)): tuy((x, -.02, 1.27), (x + a * .16 + .04, .06, 1.42), .03, PALE, "bas", (0, -1, .3)) # Tepelik
    for n, s in (("sol", 1), ("sag", -1)): # Kanatlar tellerin arasından taşar
        for k, (z, l, dz) in enumerate(((1.10, .44, .20), (1.05, .54, .05), (.99, .52, -.11), (.93, .42, -.24))):
            p = V((s * .15, .02, z)); q = p + V((s * l, .08, dz)); tuy(p, q, .062, YEL if k % 2 else PALE, (lambda co, n=n, s=s: {"kan_" + n: 1 - soft((s * co.x - .38) / .14), "uc_" + n: soft((s * co.x - .38) / .14)}), (0, -1, .35))
    for x in (-.09, 0, .09): tuy((x * .5, .20, .86), (x * 1.8, .56, .70 - abs(x)), .05, YEL if x else PALE, "kuyruk", (0, .3, 1))
    # Gece örtüsü
    cols = 6; rows = []
    for i, (r, z) in enumerate(((.10, 1.565), (.31, 1.42), (.415, 1.18), (.46, .92), (.53, .60 ))): rows.append([V((math.cos(a) * r * (1 + .05 * (j % 2)), math.sin(a) * r * (1 + .06 * ((j + i) % 2)), z + ((.12 if j % 2 else -.05) if i == 4 else 0))) for j, a in enumerate([-.25 + (math.pi + .5) * k / cols for k in range(cols + 1)])])
    b.koy(yaprak(rows, CLOTH, .010), lambda co: {"kafes": 1 - soft((1.52 - co.z) / .12), "ortu": soft((1.52 - co.z) / .12)} if co.z > 1.25 else {"ortu": 1 - soft((1.15 - co.z) / .4), "ortu2": soft((1.15 - co.z) / .4)})
    # Etiket ve tepsideki buz
    b.koy(levha([(-.02, -.395, .45), (.22, -.38, .435), (.235, -.355, .675), (.10, -.36, .72), (-.03, -.365, .685)], PAPER, (0, -.006, 0), (0, .006, 0)), "etiket"); b.koy(tube([(V((.10, -.375, .69)), .009), (V((.09, -.39, .76)), .009)], ROPE, 3), "etiket")
    for x, y, z, l in ((.36, .02, .70, .24), (.33, -.16, .64, .17), (.30, .18, .74, .30), (.05, .02, .69, .0)): b.koy(diken((x, y, z), V((x, y, z)) + (RUZGAR * l + V((0, 0, -.05)) if l else V((.02, 0, .10))), .045 if l else .13, ICE, 4), "kafes")
    for x, l in ((-.16, .13), (-.05, .20), (.25, .16)): b.koy(diken((x, -.30, .60), (x + .05, -.31, .60 - l), .03, ICE, 3), "govde")
    # Tel bacaklar: iki tel birbirine burulmuş, uçları kuş ayağı
    for n, s in (("sol", 1), ("sag", -1)):
        ch = chain(["but_" + n, "diz_" + n, "ayak_" + n], .05); H, K, A_ = (V(bones[q + n][1]) for q in ("but_", "diz_", "ayak_"))
        for ph in (0, math.pi): b.koy(tube([(p + V((math.cos(i * 1.9 + ph) * .022, math.sin(i * 1.9 + ph) * .022, 0)), .021) for i, p in enumerate((H + V((0, 0, .03)), H.lerp(K, .5), K, K.lerp(A_, .4), K.lerp(A_, .8), A_))], WIRE, 3), ch)
        for a, l in ((-2.1, .20), (-1.57, .25), (-1.0, .20), (1.57, .14)): e = A_ + V((math.cos(a) * l, math.sin(a) * l, -.055)); b.koy(tube([(A_, .028), (A_.lerp(e, .5) + V((0, 0, .035)), .022), (e, .004)], WIRE, 4), "ayak_" + n)
    def idle(t):
        """Kafes salınır, kuş başını kuş gibi kesik kesik çevirir, bir kez teli gagalar; kapı gıcırdar."""
        s = wave(t); q = wave(t, 2); n = key(t, (.08, 0), (.11, 1), (.30, 1), (.33, -1), (.52, -1), (.55, .2), (.62, .2), (.65, 0)); pk = sum(max(0, 1 - abs(t - c) / .025) for c in (.72, .78, .84))
        return {"govde.p": (.02 * s, 0, .012 * q), "kafes": (.03 * wave(t, 1, .1), .045 * s, 0), "halka": (0, .4 * wave(t, 2, -.1), 0), "kapi": (0, 0, -.35 + .22 * wave(t, 1, -.15)), "kus": (.05 * q + .2 * pk, 0, .12 * n), "kus.p": (0, -.05 * pk, 0), "bas": (.06 * q + .3 * pk, .15 * n, .55 * n), "gaga": (.12 * pk, 0, 0), "kan_sol": (0, .05 * q, 0), "kan_sag": (0, -.05 * q, 0), "kuyruk": (.1 * q, 0, 0), "ortu": (.02 * s, .03 * s, 0), "ortu2": (.05 * wave(t, 1, -.2), .05 * wave(t, 1, -.2), 0), "etiket": (.06 * s, .14 * wave(t, 1, -.2), 0), "goz.s": (1, 1, key(t, (.44, 1), (.46, .1), (.48, 1)))}
    def run(t):
        """Leylek gibi büyük, dikkatli adımlar; kafes her adımda öteki yana yatar, kuş içeride dengesini arar."""
        s, c = wave(t), wave(t, 1, .25); a, d = max(0, wave(t, 1, .27)), max(0, wave(t, 1, .77))
        return {"govde.p": (-.04 * c, 0, .04 * abs(s) - .03), "govde": (.10, .11 * c, .08 * s), "kafes": (.05 * wave(t, 2), .10 * wave(t, 1, .15), 0), "halka": (.3 * wave(t, 2), .5 * wave(t, 1, .1), 0), "kapi": (0, 0, -.55 + .45 * wave(t, 1, -.1)), "kus": (.05, -.20 * c, 0), "bas": (-.10 * wave(t, 2, .2), 0, -.1 * s), "bas.p": (0, .035 * wave(t, 2, .25), 0), "kan_sol": (0, -.35 - .25 * c, 0), "uc_sol": (0, -.2 - .2 * c, 0), "kan_sag": (0, .35 - .25 * c, 0), "uc_sag": (0, .2 - .2 * c, 0), "kuyruk": (.2 * c, 0, 0), "ortu": (-.05, 0, 0), "ortu2": (.30 + .15 * wave(t, 2, -.2), 0, .06 * s), "etiket": (-.35 + .2 * wave(t, 2, -.1), .2 * s, 0),
            "but_sol": (-.50 * s - .25 * a, 0, 0), "diz_sol": (.75 * a, 0, 0), "ayak_sol": (.45 * s - .5 * a + .2, 0, 0), "but_sag": (.50 * s - .25 * d, 0, 0), "diz_sag": (.75 * d, 0, 0), "ayak_sag": (-.45 * s - .5 * d + .2, 0, 0)}
    def ot(u, d, sh, w=0.0):
        p = {"govde.p": (sh * .3, .10 * u - .10 * d, -.09 * u + .07 * d), "kafes": (-.22 * u + .32 * d, sh, 0), "halka": (.5 * d, sh * 4, 0), "kapi": (0, 0, -.2 - .3 * u - 1.5 * d + sh * 3), "kus": (-.20 * u + .22 * d, 0, 0), "kus.s": (1 + .14 * u, 1 + .14 * u, 1 + .05 * u + .05 * d), "bas": (-.35 * u + .15 * d, sh * 2, 0), "gaga": (.18 * u + .95 * d + w, 0, 0), "goz.s": 1 - .4 * u + .5 * d, "kan_sol": (0, .25 * u - .60 * d, 0), "uc_sol": (0, .2 * u - .45 * d, 0), "kan_sag": (0, -.25 * u + .60 * d, 0), "uc_sag": (0, -.2 * u + .45 * d, 0), "kuyruk": (-.3 * u + .4 * d, 0, 0), "ortu": (-.05 * u + .22 * d, sh, 0), "ortu2": (.5 * d + sh * 2, 0, 0), "etiket": (-.9 * d, sh * 4, 0)}
        for n in ("sol", "sag"): p["but_" + n] = (-.28 * u + .10 * d, 0, 0); p["diz_" + n] = (.45 * u, 0, 0); p["ayak_" + n] = (-.17 * u - .1 * d, 0, 0)
        return p
    def attack(t):
        """1.143 sn; .8'de haykırır: soluğu içine çeker, tüyleri kabarır, teller titrer; sonra bütün kafes öne haykırır."""
        q = t * 1.143; u = key(q, (0, 0), (.6, 1), (.72, 1.1), (.80, 0)); d = key(q, (.72, 0), (.80, 1), (.98, .85), (1.143, 0)); return ot(u, d, wave(q, 18) * .02 * (key(q, (.4, 0), (.75, 1), (.8, 0)) + d * 1.5), .1 * wave(q, 22) * d)
    def sing(t):
        """2.0 sn; 1.4'te biter: başı gökte, üç nota (gaga üç kez açılır, her birinde kanat biraz daha açılır), sonuncusu uzundur; örtü kalkar."""
        q = t * 2; n1 = [max(0, 1 - abs(q - c) / .16) for c in (.35, .68, .98)]; tr_ = wave(q, 13) * .10; k = sum(soft(x) * w for x, w in zip(n1, (.5, .7, .9))); up = key(q, (0, 0), (.25, 1), (1.4, 1), (1.75, 0)); big = key(q, (1.1, 0), (1.38, 1), (1.55, .8), (1.85, 0)); g = up * (.25 + .20 * q) * (q < 1.4) + (q >= 1.4) * .53 * up; sh = .012 * wave(q, 15) * (k + 2 * big)
        return {"govde.p": (sh, 0, .04 * up + .05 * big), "kafes": (-.13 * up, .05 * wave(q, 1.5) * up + sh, 0), "halka": (0, .4 * wave(q, 3), 0), "kapi": (0, 0, -.3 - .5 * k - .9 * big), "kus": (-.12 * up, 0, 0), "kus.s": 1 + .06 * k + .12 * big, "bas": (-.60 * up - .15 * k, 0, .15 * wave(q, 1.5) * up), "bas.p": (0, 0, .03 * k + .04 * big), "gaga": ((.55 + tr_) * k + (.95 + tr_) * big, 0, 0), "goz.s": (1, 1, 1 - .55 * up + .8 * big), "kan_sol": (0, -g - .35 * big + .1 * k, 0), "uc_sol": (0, -g * .8 - .3 * big, 0), "kan_sag": (0, g + .35 * big - .1 * k, 0), "uc_sag": (0, g * .8 + .3 * big, 0), "kuyruk": (.3 * k + .3 * big, 0, 0), "ortu": (.10 * k + .20 * big, 0, 0), "ortu2": (.2 * k + .55 * big, 0, 0), "etiket": (-.2 * k - .6 * big, sh * 5, 0)}
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); return {"govde.p": (0, .12 * v, 0), "kafes": (-.28 * v, .16 * v, .25 * v), "kapi": (0, 0, -1.2 * v), "halka": (0, 1.0 * j, 0), "kus": (-.25 * v, 0, .3 * v), "bas": (.5 * v, .3 * v, 0), "kan_sol": (0, -.7 * v, 0), "kan_sag": (0, .7 * v, 0), "ortu2": (.4 * v, 0, 0), "etiket": (-.6 * v, .4 * j, 0), "goz.s": (1.2, 1, 1 - .8 * v), "but_sol": (.25 * v, 0, 0), "but_sag": (-.3 * v, 0, 0), "diz_sag": (.3 * v, 0, 0)}
    def die(t):
        """Son nota yarım kalır; bacaklar tel gibi açılır, kafes tepsisine oturur, kapı ardına dek açılır ve içindeki çıkıp gider: tüyler çöker, boşluk kapanır."""
        c = key(t, (0, 0), (.22, 1)); f = key(t, (.18, 0), (.48, 1)); j = yay((t - .48) * 2, 2, 4) if t > .48 else 0; o = key(t, (.42, 0), (.62, 1.1), (.72, 1)); g = key(t, (.55, 0), (.92, 1))
        return {"govde.p": (0, 0, .05 * c - .60 * f + .05 * abs(j)), "govde": (.0, .05 * f, 0), "kafes": (-.12 * c * (1 - f), .16 * f + .06 * j, .3 * f), "halka": (1.3 * f, 0, 0), "kapi": (0, 0, -.3 - 2.1 * o + .15 * j), "kus.p": (0, -.40 * soft(g * 1.6) * (1 - g), .02 * g), "kus.s": tuple(max(.02, x) for x in (1 + .2 * c - 1.2 * g, 1 + .2 * c - 1.2 * g, 1 + .1 * c - 1.1 * g)), "bas": (-.4 * c + .5 * g, 0, 0), "gaga": (.6 * c * (1 - f), 0, 0), "goz.s": max(.02, 1 - 1.4 * o), "kan_sol": (0, -.7 * c + 1.0 * g, 0), "kan_sag": (0, .7 * c - 1.0 * g, 0), "ortu": (.05 * j, .1 * f, 0), "ortu2": (.35 * f, 0, 0), "etiket": (-1.15 * f, 0, 0), "etiket.p": (0, -.03 * f, .06 * f),
            "but_sol": (-1.0 * f, -.95 * f, 0), "diz_sol": (1.9 * f, 0, 0), "ayak_sol": (-.9 * f, .9 * f, 0), "but_sag": (-1.1 * f, .95 * f, 0), "diz_sag": (1.9 * f, 0, 0), "ayak_sag": (-.8 * f, -.9 * f, 0), "but_sol.p": (0, 0, .06 * f), "but_sag.p": (0, 0, .06 * f)}
    for n, sec, f in (("idle", 3.4, idle), ("run", .9, run), ("attack", 1.143, attack), ("hit", .27, hit), ("die", 1.3, die), ("sing", 2.0, sing)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_086 import tub
    reset(85); pisir("kafesli", [canary(), tub()])
if __name__ == "__main__": uret()
