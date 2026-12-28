"""MDL_099 Ticker / Tıkırdak (ENM_035): kulenin bekçi tazısı, yedi numara. Künyesinde "GOOD BOY" yazar; bunu yazan artık yok, onu kuran da. Sırtındaki anahtara ağzı yetişmez:
saat durduğundan beri aynı yayın son turlarını yaşar, onun için yalnız tıkla yürür, tıkla durur ve bütün sürü aynı anda. Kulakları birer yelkovandır, on ikiye bir kalayı gösterir.
Klipler: idle run (.7 sn = bir tık adımı; diş diş ilerler) pause (.7 sn; ayağı havada donar, yalnız başı tıklayıp sana döner) attack hit die (yayı boşalır, kendi çevresinde döner). Atlas MDL_098 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

def ticker():
    BRASS = cizgili(paint("t_pirinc", "2a180a", "9a6a2a", "f8d48a", scale=3.0, edge=1.0, bump=.6, crack=.5, stain="1c4a40"), "24140a", adim=.105, eksen=1, oran=.10, guc=.8); DARKB = paint("t_koyu", "0e0a0a", "3e2c1c", "a07c48", scale=2.6, edge=1.0, bump=.5); STEEL = paint("t_celik", "0a0e18", "3c4860", "b8cce4", scale=3, edge=1.0, bump=.3); LEATH = paint("t_tasma", "1a0a0a", "5a241c", "a8543c", scale=3, edge=.8); BLACK = paint("t_kara", "020203", "08080c", "1c1a20", edge=.2); TAG = paint("t_kunye", "3a2410", "a47430", "f4d088", scale=3, edge=.6)
    EYE = light("goz", "3dff9a"); T0 = V((0, -.485, .55)); damga(TAG, BEKCI, T0, (0, -1, .35), (0, 0, 1), .21, .21, .08); damga(STEEL, SANIYE, (.17, .02, .60), (1, 0, .25), (0, 0, 1), .24, .24, .09); damga(STEEL, SANIYE, (-.17, .02, .60), (-1, 0, .25), (0, 0, 1), .24, .24, .09)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .10, .58)), "gogus": ("govde", (0, -.14, .60)), "boyun": ("gogus", (0, -.34, .70)), "kafa": ("boyun", (0, -.50, .90)), "cene": ("kafa", (0, -.54, .86)), "goz": ("kafa", (0, -.60, .95)), "kunye": ("gogus", (0, -.42, .63)), "anahtar": ("govde", (0, .06, .76)), "kuyruk": ("govde", (0, .40, .64)), "kuyruk2": ("kuyruk", (0, .58, .76)), "kulak_sol": ("kafa", (.06, -.48, .99)), "kulak_sag": ("kafa", (-.06, -.48, .99)), "carkli": ("govde", (0, .02, .60))}
    L = {}
    for n, s in (("sol", 1), ("sag", -1)):
        L["on_" + n] = (V((s * .12, -.20, .56)), V((s * .15, -.13, .30)), V((s * .15, -.20, .06))); L["ar_" + n] = (V((s * .11, .34, .56)), V((s * .15, .24, .33)), V((s * .15, .40, .16)))
        for k, up in (("on_", "gogus"), ("ar_", "govde")): q = L[k + n]; bones |= {"u" + k + n: (up, tuple(q[0])), "a" + k + n: ("u" + k + n, tuple(q[1])), "p" + k + n: ("a" + k + n, tuple(q[2]))}
    b = Beden("MDL_099", bones); K = b.koy
    # Gövde: derin göğüs, incecik bel; ortası açık, içinde çark ve yay
    K(put(tube([(V((0, -.40, .66)), .085), (V((0, -.30, .60)), .155), (V((0, -.14, .585)), .165), (V((0, -.06, .59)), .150)], BRASS, 9), scale=(.92, 1, 1)), "gogus"); K(tube([(V((0, .17, .61)), .115), (V((0, .30, .60)), .125), (V((0, .42, .62)), .07)], BRASS, 8), "govde")
    K(tube([(V((0, -.08, .72)), .035), (V((0, .18, .71)), .035)], DARKB, 5), "govde"); K(tube([(V((0, -.08, .50)), .025), (V((0, .18, .53)), .025)], DARKB, 4), "govde"); K(tube([(V((0, -.08, .60)), .070), (V((0, .18, .60)), .070)], BLACK, 6), "govde")
    M = Matrix.Translation((0, .05, .60)) @ Matrix.Rotation(math.pi / 2, 4, 'Y') # Yan kadranlar: dişli çark (elli dokuzdan sonrası kazınmış)
    pts = [(.150 if k % 2 else .125) for k in range(20)]
    for s in (-1, 1):
        bm = bmesh.new(); A = [[bm.verts.new(M @ V((math.cos(math.tau * k / 20) * r, math.sin(math.tau * k / 20) * r, s * z))) for k, r in enumerate(pts)] for z in (.10, .145)]; bm.faces.new(A[1] if s > 0 else A[1][::-1])
        for k in range(20): j = (k + 1) % 20; q = (A[0][k], A[0][j], A[1][j], A[1][k]); bm.faces.new(q if s > 0 else q[::-1])
        bm.normal_update(); K(kabuk(bm, STEEL, 30), "carkli")
    # Kurma anahtarı: kelebek; silüeti
    AK = V((0, .06, .76)); K(tube([(AK + V((0, 0, -.05)), .030), (AK + V((0, 0, .12)), .024)], DARKB, 6), "anahtar")
    for s in (-1, 1): K(tube([(AK + V((s * (.09 + math.cos(a) * .078), 0, .20 + math.sin(a) * .070)), .021) for a in [math.tau * k / 8 for k in range(9)]], BRASS, 4), "anahtar")
    K(put(orb(.040, BRASS, 1, 0), AK + V((0, 0, .15))), "anahtar")
    # Boyun, baş, çene
    K(tube([(V((0, -.30, .66)), .10), (V((0, -.42, .78)), .072), (V((0, -.50, .90)), .068)], DARKB, 7), chain(["gogus", "boyun", "kafa"], .05)); K(tube([(p, .024) for p in [V((math.cos(a) * .105, -.355 + math.sin(a) * .075, .72 + math.sin(a) * -.055)) for a in [math.tau * k / 8 for k in range(9)]]], LEATH, 4), "boyun")
    K(put(tube([(V((0, -.42, .93)), .055), (V((0, -.50, .945)), .098), (V((0, -.62, .925)), .080), (V((0, -.80, .885)), .042), (V((0, -.865, .875)), .030)], BRASS, 8), scale=(.92, 1, 1)), "kafa"); K(put(orb(.034, BLACK, 1, 0, scale=(1.1, .8, .9)), (0, -.875, .892)), "kafa")
    K(tube([(V((0, -.52, .865)), .055), (V((0, -.66, .845)), .044), (V((0, -.82, .838)), .024)], DARKB, 5), "cene")
    for k in range(5): # Dişler: çark dişleri
        y = -.64 - k * .045
        for s in (-1, 1): x = s * (.058 - .006 * k); K(diken((x, y, .885), (x * .96, y - .006, .832), .014, STEEL, 3), "kafa")
    for s in (-1, 1): # Kulaklar yelkovan: biri kısa biri uzun
        b.isi(put(orb(.030, EYE, 1, 0, scale=(.6, 1.2, .8)), (s * .070, -.615, .965)), "goz"); K(put(orb(.044, DARKB, 1, 0, scale=(.45, 1.2, .9)), (s * .068, -.595, .965)), "kafa")
        n = "kulak_sol" if s > 0 else "kulak_sag"; l = .25 if s > 0 else .17; p = V((s * .055, -.47, .99)); d = V((s * .10, .22, 1)).normalized(); w = V((0, -1, .22)).normalized(); K(levha([p - w * .014, p + d * l * .55 - w * .014, p + d * l * .62 - w * .050, p + d * l, p + d * l * .62 + w * .050, p + d * l * .55 + w * .014, p + w * .014], STEEL, (.008, 0, 0), (-.008, 0, 0)), n)
    K(tr(lathe([(.105, 0), (.100, .016)], TAG, 11, 0), yonel(T0 + V((0, .010, 0)), (0, -1, .35))), "kunye"); K(tube([(V((0, -.42, .68)), .012), (T0 + V((0, .015, .09)), .012)], STEEL, 3), "kunye")
    # Kuyruk: açık yay
    c = [V((0, .42 + .30 * u, .64 + .26 * u + .10 * u * u)) for u in [k / 26 for k in range(27)]]; K(tube([(p + V((math.cos(k * math.tau / 6.5) * (.062 - .001 * k), 0, math.sin(k * math.tau / 6.5) * (.062 - .001 * k))), .012) for k, p in enumerate(c)], STEEL, 3), chain(["kuyruk", "kuyruk2"], .06)); K(put(orb(.036, BRASS, 1, 0), c[-1] + V((0, .02, .02))), "kuyruk2")
    # Bacaklar: mil ve bilye
    for q, (H, E, P) in L.items():
        r = .055 if q[:2] == "on" else .068; K(tube([(H + V((0, 0, .03)), r), (H.lerp(E, .55), r * .60), (E, .030)], BRASS, 6), "u" + q); K(put(orb(.040, STEEL, 1, 0), E), "a" + q); K(tube([(E, .024), (P, .020)], DARKB, 5), "a" + q)
        if q[:2] == "ar": K(tube([(P, .026), (V((P.x, P.y - .05, .04)), .022)], DARKB, 5), "p" + q)
        T = V((P.x, P.y - (.05 if q[:2] == "ar" else 0), 0)); K(put(block((.085, .13, .055), BRASS, 0, 0, .014, taper=.25), T + V((0, -.03, .028))), "p" + q)
    N = 6
    def dis(t, n=N):
        """Diş diş zaman: her dişte kısa bir fırlama, sonra duruş."""
        x = t * n; k = math.floor(x + 1e-6); return (k + soft(min(1, (x - k) * 2.4))) / n
    ALL = [a + n for a in ("on_", "ar_") for n in ("sol", "sag")]
    def bacak(p, q, y, z):
        """y: öne (-) arkaya (+) adım (m), z: kaldırma payı."""
        on = q[:2] == "on"; l = .52; a = math.asin(max(-.9, min(.9, y / l))); p["u" + q] = (a + (-.55 if on else -.35) * z, 0, 0); p["a" + q] = ((1.15 if on else .75) * z, 0, 0); p["p" + q] = (-a * .8 - .4 * z, 0, 0); return p
    def idle(t):
        """Saniyede bir tıklar: başı bir yana, bir öteye; sonra dönüp sırtındaki anahtara uzanır, yetişemez, vazgeçer. Kuyruğu yine de sallanır."""
        x = dis(t, 8); tk = yay((t * 8) % 1, 1.5, 5); r = key(x, (.50, 0), (.63, 1), (.80, 1), (.90, 0)); lk = key(x, (.0, 0), (.13, 1), (.25, 1), (.38, -1), (.50, 0)); w = wave(t, 8); sn = key(t, (.66, 0), (.69, 1), (.72, 0), (.75, 1), (.78, 0))
        return {"govde": (0, 0, .10 * r), "govde.p": (0, 0, -.004 * tk), "gogus": (0, .10 * r, .30 * r), "boyun": (-.10 * r, .10 * lk, .25 * lk + .75 * r), "kafa": (.02 * tk + .30 * r, .20 * lk + .25 * r, .20 * lk + .85 * r), "cene": (.35 * sn + .04 * max(0, tk), 0, 0), "anahtar": (0, 0, -.10 * math.tau * x * 0 + .12 * tk), "carkli": (math.tau * x * .15 * 0 + .10 * tk, 0, 0), "kuyruk": (0, .28 * w * (1 - .6 * r), .30 * w), "kuyruk2": (0, .35 * wave(t, 8, -.12), .3 * wave(t, 8, -.12)), "kulak_sol": (.06 * tk, 0, 0), "kulak_sag": (-.08 * tk, 0, 0), "kunye": (.12 * tk, .1 * tk, 0), "goz.s": (1, 1, goz_kirp(t, .06) * goz_kirp(t, .55)), "uon_sag": (-.10 * r, 0, 0)}
    def run(t):
        """.7 sn'lik tek tık: altı dişte bir tam adım; gövde kasılır ama kafa dümdüz kalır (bekçi hep nişan alır)."""
        x = dis(t); tk = yay((t * N) % 1, 1.2, 5); s, c = wave(x), wave(x, 1, .25); p = {"govde.p": (0, 0, .025 * abs(c) + .010 * tk - .03), "govde": (.06 * wave(x, 2), 0, .06 * c), "gogus": (-.06 * wave(x, 2, .1), 0, -.10 * c), "boyun": (.30 - .05 * wave(x, 2), 0, .04 * c), "kafa": (-.22 + .05 * tk, 0, 0), "cene": (.10 + .06 * tk, 0, 0), "anahtar": (0, 0, -math.tau * .5 * x), "carkli": (-math.tau * .2 * x * 5 / 1, 0, 0), "kuyruk": (.35 + .10 * wave(x, 2), 0, .2 * s), "kuyruk2": (.25 + .15 * tk, 0, .25 * s), "kulak_sol": (-.45 + .1 * tk, 0, 0), "kulak_sag": (-.45 + .1 * tk, 0, 0), "kunye": (.35 * wave(x, 2) + .1 * tk, 0, 0)}
        for q, ph in (("on_sol", 0), ("ar_sag", .10), ("on_sag", .5), ("ar_sol", .60)): a = x + ph; bacak(p, q, .22 * math.cos(math.tau * a), max(0, math.sin(math.tau * a)))
        return p
    def pause(t):
        """.7 sn: ön ayağı havada donar. Yalnız başı kıpırdar: iki tık, sana dönük. Titreyen kuyruk yayı ötekilerle aynı anda durur."""
        x = dis(t, 4); j = yay(t, 5, 5); hd = key(x, (0, 0), (.25, .5), (.5, .5), (.75, 1)); e = key(t, (.92, 0), (1, 1)); p = {"govde.p": (0, 0, -.03 - .012 * j), "govde": (.02 * j, 0, 0), "boyun": (.12, 0, .16 * hd - .08), "kafa": (-.08 + .04 * j, .30 * hd - .15, .20 * hd - .10), "cene": (.06 * max(0, j), 0, 0), "kuyruk": (.12 + .25 * j, 0, .3 * j), "kuyruk2": (.4 * j, 0, .4 * j), "kulak_sol": (-.10 + .25 * j, 0, 0), "kulak_sag": (-.10 - .25 * j, 0, 0), "kunye": (.4 * yay(t, 3, 3), 0, 0), "anahtar": (0, 0, .12 * j), "goz.s": 1 + .15 * hd}
        bacak(p, "on_sol", -.16, .75); bacak(p, "ar_sag", .12, .1); bacak(p, "on_sag", .06, 0); bacak(p, "ar_sol", -.08, 0); return p
    def attack(t):
        """Yayı bir diş geri kurulur (arka ayaklarına çöker), sonra boğaza fırlar; çenesi bir kez, saat gibi kapanır."""
        u = key(t, (0, 0), (.42, 1), (.60, 1.06), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.82, .9), (1, 0)); sn = key(t, (.0, 0), (.45, .6), (.64, 1), (.70, 0)); p = {"govde.p": (0, .16 * u - .36 * d, -.08 * u + .16 * d), "govde": (.16 * u - .30 * d, 0, 0), "gogus": (-.10 * u + .05 * d, 0, 0), "boyun": (-.25 * u + .45 * d, 0, 0), "kafa": (.10 * u - .05 * d, 0, 0), "cene": (.85 * sn, 0, 0), "anahtar": (0, 0, 2.2 * u), "carkli": (.8 * u - 1.6 * d, 0, 0), "kuyruk": (-.3 * u + .6 * d, 0, 0), "kuyruk2": (-.4 * u + .6 * d, 0, 0), "kulak_sol": (-.7 * u - .3 * d, 0, 0), "kulak_sag": (-.7 * u - .3 * d, 0, 0), "kunye": (-.5 * d, 0, 0), "goz.s": 1 + .3 * u}
        for q in ALL: bacak(p, q, (-.16 * u - .30 * d) if q[:2] == "on" else (-.14 * u + .34 * d), .25 * u + (.45 * d if q[:2] == "on" else 0))
        return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 3, 3); p = {"govde.p": (0, .10 * v, -.03 * v), "govde": (0, .16 * v, .18 * v), "boyun": (-.20 * v, .2 * v, .3 * v), "kafa": (-.2 * v, .35 * v, .2 * v), "cene": (.5 * v, 0, 0), "anahtar": (0, 0, 1.0 * j), "kuyruk": (.5 * j, 0, .5 * j), "kuyruk2": (.6 * j, 0, .5 * j), "kulak_sol": (-.6 * v, 0, 0), "kulak_sag": (-.6 * v, 0, 0), "kunye": (.6 * j, 0, 0), "goz.s": (1, 1.1, 1 - .85 * v), "carkli": (.5 * j, 0, 0)}
        for q in ALL: bacak(p, q, .10 * v, .2 * v if q.endswith("sol") else 0)
        return p
    def die(t):
        """Yay boşalır: anahtar deli gibi geri döner, tazı kendi çevresinde üç tur savrulur, yan yatar. Kuyruğu düzleşir. Son bir tık; künyesi yukarıda kalır."""
        a = key(t, (0, 0), (.55, 1)); a = 1 - (1 - a) ** 1.6; f = key(t, (.42, 0), (.62, 1)); j = yay((t - .62) * 3, 2, 5) if t > .62 else 0; g = key(t, (0, 0), (.12, 1), (.5, 1), (.62, 0)); lt = key(t, (.86, 0), (.89, 1), (.94, 0)); sp = wave(t, 14) * g
        p = {"govde": (0, 1.42 * f + .06 * j, -math.tau * 2.5 * a), "govde.p": (0, -.05 * f, .05 * g - .40 * f + .02 * abs(j)), "gogus": (.05 * sp, .04 * f, 0), "boyun": (.05 * f, .20 * f - .1 * g, .10 * sp), "kafa": (.10 * f, .15 * f, .15 * sp + .06 * lt), "cene": (.45 * g + .30 * f, 0, 0), "anahtar": (0, 0, math.tau * 6 * key(t, (0, 0), (.80, 1)) - .3 * lt), "carkli": (math.tau * 2 * a, 0, 0), "kuyruk": (.5 * f + .4 * sp, 0, 0), "kuyruk2": (.6 * f + .5 * sp, 0, 0), "kuyruk2.s": (1, 1 + .5 * f, 1), "kulak_sol": (-.3 * g, 0, 0), "kulak_sag": (-.3 * g + .4 * f, 0, 0), "kunye": (.5 * sp, .5 * j, 0), "goz.s": (1, 1, max(.02, 1 - key(t, (.60, 0), (.90, 1))))}
        for k, q in enumerate(ALL): bacak(p, q, .20 * wave(t, 5, k * .25) * g + (-.16 if q[:2] == "on" else .12) * f - .10 * lt * (k == 0), .5 * g * max(0, wave(t, 5, k * .25)) + .35 * f)
        return p
    for n, sec, f in (("idle", 4.0, idle), ("run", .7, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.4, die), ("pause", .7, pause)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_098 import uret; uret()
