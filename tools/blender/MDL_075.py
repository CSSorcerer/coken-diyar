"""MDL_075 Rootwalker / Kökayak (ENM_012): adresi arayan kök. Düğümünün içinde teslim edilmemiş bir mektup tutmuş (mavi ışık); sırtında söküp götürdüğü yön levhası:
"LAST POST" ve kazınıp yeniden yazılmış "HOME?". Bir ayağına son taşıyıcısının çizmesi dolanmış, elinde "RETURN TO SENDER" zarfı.
Klipler: idle run attack hit die + dive (burgu gibi yere girer) burst (altından fırlar). Atlas MDL_077 ile ortak: assets/textures/koklu_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *

def rootwalker():
    ROOT = paint("r_kok", "181116", "5e4644", "ac8c78", scale=2.4, stroke=(1.6, 1.6, .6), bump=.85, edge=.85, moss=.26, moss_color="3a7458", stain="2a2050")
    THIN = paint("r_ince", "2a1c20", "6e5248", "b4957c", scale=3.2, stroke=(2, 2, .5), bump=.7, edge=.7)
    WOOD = paint("r_levha", "2a1f1a", "7a5c42", "bb966c", scale=1.8, stroke=(.35, 3, 3), bump=.6, edge=.9, crack=.4, moss=.15, moss_color="3a7458")
    POST = paint("r_direk", "1c1512", "54402f", "94765a", scale=2, stroke=(3, 3, .35), bump=.7, edge=.8)
    PAPER = paint("r_zarf", "7a694c", "c4b088", "efe2bc", scale=2.0, edge=.7, bump=.2)
    BOOT = paint("r_cizme", "120c0c", "3f2a20", "866046", scale=2.6, edge=.9, crack=.4)
    IRON = paint("r_demir", "15161d", "474c5a", "a9b0bd", scale=2.4, edge=1.0, stain="8a4a20")
    DARK = paint("r_kara", "050409", "0c0a14", "191524", edge=.1); NUR = paint("r_nur", MAVI, "2a9ad8", "8fdcff", scale=2, edge=0, bump=.1); EYE = light("goz", "3dff9a")
    N1 = V((-.12, -.93, .34)).normalized(); damga(WOOD, LEVHA, (-.08, .155, 1.66), N1, (0, 0, 1), .44, .40, .12); N2 = V((.22, -.93, .28)).normalized(); damga(WOOD, LEVHA2, (.16, .12, 1.26), N2, (0, 0, 1), .42, .27, .09)
    legs = {"on_sol": (.62, -.50, .24, -.2), "on_sag": (-.66, -.44, -.24, -.2), "ark_sol": (.60, .56, .22, .2), "ark_sag": (-.56, .60, -.22, .2)}
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .62)), "yuz": ("govde", (0, -.12, .74)), "levha": ("govde", (.03, .22, .9)), "levha2": ("levha", (.02, .2, 1.3)), "kalp": ("govde", (0, 0, .72)), "goz": ("yuz", (0, -.3, .8))}
    for n, (x, y, hx, hy) in legs.items(): bones[n] = ("govde", (hx, hy, .6)); bones[n + "2"] = (n, (x * .78, y * .78, .56))
    for n, s in (("sol", 1), ("sag", -1)): bones["kol_" + n] = ("govde", (s * .26, -.08, .92)); bones["on_" + n + "3"] = ("kol_" + n, (s * .58, -.2, 1.02))
    b = Beden("MDL_075", bones)
    b.koy(put(orb(.23, NUR, 2, .02), (0, 0, .73)), "kalp")
    b.koy(put(orb(.25, ROOT, 1, .05, 4, scale=(1.05, .9, 1)), (0, .1, .73)), "govde")
    for k, (tilt, spin, r, w) in enumerate(((.2, .3, .29, .075), (1.1, .9, .30, .06), (1.35, 2.5, .29, .07), (.75, 4.2, .31, .055), (1.5, 0, .27, .05))): # Yumak: her halka ayrı bir kök
        q = Matrix.Rotation(spin, 3, 'Z') @ Matrix.Rotation(tilt, 3, 'X'); pts = []
        for i in range(8): a = i / 7 * math.tau * .92; pts.append((q @ V((math.cos(a) * r * (1 + .1 * math.sin(3 * a + k)), math.sin(a) * r, .05 * math.sin(2 * a + k))) + V((0, 0, .73)), w * (1 - .45 * abs(i / 7 - .5) * 2)))
        b.koy(tube(pts, ROOT, 5, .012), "govde")
    # Yüz: iki budak deliği, altında yarık gibi ağız; kaş gibi inen iki kök
    for s in (-1, 1):
        b.koy(put(orb(.095, DARK, 1, 0, scale=(.95, .5, 1.1)), (s * .125, -.285, .80), (0, 0, s * .4)), "yuz"); b.isi(put(orb(.05, EYE, 2, 0, scale=(1, .5, 1.05)), (s * .123, -.325, .80), (0, 0, s * .4)), "goz")
        b.koy(tube([(V((s * .03, -.31, .85)), .02), (V((s * .13, -.33, .905)), .038), (V((s * .24, -.24, .93)), .045), (V((s * .30, -.10, .86)), .02)], ROOT, 5), "yuz")
    for k in range(4): x = (k - 1.5) * .075; b.koy(tube([(V((x, -.27, .70)), .028), (V((x * 1.3, -.33, .56 - .03 * (k % 2))), .004)], THIN, 4), "yuz") # Sakal gibi sarkan kılcal kökler
    for n, (x, y, hx, hy) in legs.items():
        f = V((x, y, 0)); d = V((x, y, 0)).normalized(); how = chain([n, n + "2"], .09)
        b.koy(tube([(V((hx * .5, hy * .5, .66)), .10), (V((x * .45, y * .45, .74)), .088), (V((x * .78, y * .78, .56)), .07), (V((x * .95, y * .95, .26)), .055), (f + V((0, 0, .03)), .05)], ROOT, 5, .012), how)
        for a in (-.6, .1, .7): e = Matrix.Rotation(a, 3, 'Z') @ d; b.koy(tube([(f + V((0, 0, .05)), .034), (f + e * .17 + V((0, 0, .008)), .004)], THIN, 3), n + "2")
        b.koy(tube([(V((x * .55, y * .55, .74)), .03), (V((x * .62, y * .62, .92)), .004)], THIN, 3), n)
    for n, s in (("sol", 1), ("sag", -1)):
        b.koy(tube([(V((s * .12, -.04, .82)), .08), (V((s * .34, -.1, .98)), .066), (V((s * .58, -.2, 1.02)), .055), (V((s * .66, -.42, .86)), .05), (V((s * .6, -.58, .72)), .045)], ROOT, 5, .01), chain(["govde", "kol_" + n, "on_" + n + "3"], .08))
        for q in (-1, 0, 1): b.koy(tube([(V((s * .6, -.56, .74)), .03), (V((s * (.6 + q * .07), -.70, .69 - .02 * abs(q))), .024), (V((s * (.58 + q * .10), -.80, .57)), .004)], THIN, 4), "on_" + n + "3")
    # Zarf: sıkmaktan buruşmuş
    b.koy(put(yaprak([[(-.15, 0, .1), (0, -.025, .1), (.15, .01, .09)], [(-.14, .015, -.1), (.01, -.02, -.1), (.15, .01, -.09)]], PAPER, .008), (.6, -.74, .60), (-.35, .12, .1)), "on_sol3"); damga(PAPER, IADE, (.6, -.75, .60), (0, -1, .35), (.0, 0, 1), .30, .22, .12, don=-.1)
    # Yön levhası: direği köklerin arasına sıkışmış
    b.koy(tube([(V((.02, .16, .66)), .05), (V((.03, .23, 1.0)), .048), (V((0, .21, 1.5)), .044), (V((-.02, .2, 1.95)), .036)], POST, 6, .006), "levha"); b.koy(put(lathe([(.055, 0), (.02, .07)], POST, 6, 0, jag=.03), (-.02, .2, 1.93)), "levha")
    def board(pts, at, n, mat, th=.028):
        n = V(n).normalized(); r = V((0, 0, 1)).cross(n).normalized(); u = n.cross(r); return levha([V(at) + r * x + u * y for x, y in pts], mat, n * th, n * -th)
    b.koy(board([(-.27, -.20), (.25, -.21), (.46, .0), (.24, .21), (-.24, .19), (-.29, .06), (-.24, -.02)], (-.08, .15, 1.66), N1, WOOD), "levha")
    b.koy(board([(-.36, .02), (-.22, -.14), (.24, -.13), (.27, .0), (.23, .15), (-.21, .14)], (.16, .115, 1.26), N2, WOOD), "levha2")
    for at in ((.24, .06, 1.67), (.05, .10, 1.28)): b.koy(put(orb(.026, IRON, 1, 0), at), "levha2" if at[2] < 1.4 else "levha")
    b.koy(tube([(V((.0, .16, .92)), .03), (V((.10, .25, 1.02)), .03), (V((-.05, .30, 1.10)), .026), (V((-.08, .17, 1.17)), .02), (V((.06, .15, 1.22)), .006)], ROOT, 4), "levha")
    # Son taşıyıcının çizmesi: sağ arka ayağa dolanmış
    p = V((-.56, .60, 0)); b.koy(put(lathe([(.075, .02), (.085, .12), (.08, .26), (.1, .3)], BOOT, 7, .008), p + V((0, 0, .0))), "ark_sag2"); b.koy(put(orb(.09, BOOT, 1, 0, scale=(.85, 1.5, .7)), p + V((-.03, -.09, .06))), "ark_sag2")
    def walk(t, amp, lift):
        p = {}
        for n, (x, y, *_r) in legs.items():
            q = 0 if n in ("on_sol", "ark_sag") else .5; a, l = wave(t, 1, q), max(0, wave(t, 1, q + .25)); s = 1 if x > 0 else -1
            p[n] = (-amp * a, -s * lift * l, 0); p[n + "2"] = (amp * .5 * a, s * lift * .9 * l, 0)
        return p
    def idle(t):
        """Durduğu yerde levhasına bakar, kökleriyle toprağı yoklar; içindeki mektup kalp gibi atar."""
        s = wave(t); look = key(t, (0, 0), (.2, 1), (.45, 1), (.65, -.6), (.85, -.6), (1, 0)); tap = max(0, wave(t, 5)) * key(t, (.25, 0), (.35, 1), (.5, 0))
        p = {"govde.p": (0, 0, .018 * s), "govde": (.02 * s, .02 * wave(t, 1, .2), .06 * look), "yuz": (0, 0, .22 * look), "levha": (.03 * wave(t, 1, -.2), .05 * wave(t, 1, .1), .05 * look), "levha2": (0, .06 * wave(t, 2, -.1), 0), "kalp.s": 1 + .09 * max(0, wave(t, 3)) ** 2, "kol_sol": (-.12 - .06 * s, .04 * s, .1 * look), "on_sol3": (-.35 * key(t, (.1, 0), (.25, 1), (.45, 1), (.6, 0)), 0, 0), "kol_sag": (.05 * s, 0, 0), "on_sag3": (.08 * wave(t, 1, .3), 0, 0)}
        for n, (x, *_r) in legs.items(): p[n] = (0, .02 * s * (1 if x > 0 else -1), 0)
        p["on_sag"] = (-.05, .30 * tap, 0); return p
    def run(t):
        """Yengeç gibi çapraz; gövde alçak, levha her adımda geriden savrulur."""
        p = walk(t, .52, .45); s = wave(t); p.update({"govde.p": (.03 * s, 0, -.05 + .035 * wave(t, 2, .1)), "govde": (.16, .07 * s, .08 * wave(t, 1, .25)), "yuz": (-.1, 0, -.08 * wave(t, 1, .25)), "levha": (-.10 + .10 * wave(t, 2, -.15), -.14 * wave(t, 1, -.12), 0), "levha2": (0, .16 * wave(t, 1, -.3), 0), "kol_sol": (-.35 + .25 * s, -.1, 0), "kol_sag": (-.35 - .25 * s, .1, 0), "on_sol3": (-.2, 0, 0), "on_sag3": (-.2 + .2 * s, 0, 0)}); return p
    def attack(t):
        """İki kökünü başının üstüne kaldırıp kamçı gibi yere indirir; levha öne savrulup geri gelir."""
        u = key(t, (0, 0), (.36, 1), (.5, -.1)); d = key(t, (.36, 0), (.5, 1), (.68, .9), (1, 0)); j = yay((t - .5) * 2, 2, 4) if t > .5 else 0
        p = {"govde.p": (0, .12 * u - .24 * d, .10 * u - .14 * d), "govde": (-.32 * u + .36 * d, 0, 0), "yuz": (-.1 * u - .2 * d, 0, 0), "levha": (.25 * u - .15 * d + .22 * j, 0, 0), "levha2": (0, .25 * j, 0), "kol_sol": (-1.7 * u - .25 * d, -.3 * u, .25 * d), "kol_sag": (-1.7 * u - .25 * d, .3 * u, -.25 * d), "on_sol3": (-1.0 * u + .55 * d, 0, 0), "on_sag3": (-1.0 * u + .55 * d, 0, 0), "kalp.s": 1 + .15 * u}
        for n, (x, y, *_r) in legs.items(): f = 1 if y < 0 else -1; p[n] = ((-.25 * u + .1 * d) * f, 0, 0); p[n + "2"] = ((.2 * u) * f, 0, 0)
        return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); p = {"govde.p": (0, .14 * v, -.05 * v), "govde": (-.28 * v, .12 * v, .2 * v), "yuz": (-.2 * v, 0, .2 * v), "levha": (.3 * j, .25 * j, .2 * v), "levha2": (0, .45 * j, 0), "kol_sol": (-.6 * v, -.5 * v, 0), "kol_sag": (-.6 * v, .5 * v, 0), "goz.s": (1.1, 1, 1 - .7 * v), "kalp.s": 1 - .25 * v}
        for n, (x, *_r) in legs.items(): p[n] = (0, -(1 if x > 0 else -1) * .22 * v, 0)
        return p
    def die(t):
        """Düğüm çözülür: kökler dışa açılıp yere serilir, mektubun ışığı söner, levha en son ve ağır ağır devrilir."""
        o = key(t, (0, 0), (.4, 1)); f = key(t, (.42, 0), (.74, 1)); j = yay((t - .74) * 4, 1.5, 4) if t > .74 else 0; q = key(t, (0, 0), (.12, 1), (.3, 0))
        p = {"govde.p": (0, 0, .06 * q - .44 * o), "govde.s": (1 + .22 * o, 1 + .22 * o, 1 - .28 * o), "yuz": (.5 * o, 0, 0), "kalp.s": max(.05, 1 + .3 * q - 1.1 * o), "goz.s": max(.02, 1 - 1.3 * o), "levha": (-.18 * o - .95 * f + .08 * j, .45 * f, 1.0 * f), "levha2": (0, .8 * f + .15 * j, 0), "kol_sol": (.55 * o, .55 * o, .5 * o), "kol_sag": (.55 * o, -.55 * o, -.5 * o), "on_sol3": (.35 * o, .3 * o, 0), "on_sag3": (.35 * o, -.3 * o, 0)}
        for n, (x, y, *_r) in legs.items(): s = 1 if x > 0 else -1; p[n] = (0, -s * .60 * o, s * .35 * o * (1 if y > 0 else -1)); p[n + "2"] = (0, -s * .38 * o, 0)
        return p
    def under(v, spin, up):
        """v=1: bütünüyle toprağın altında. up: kökler başın üstünde toplanmış."""
        p = {"govde.p": (0, 0, -2.25 * v), "govde": (0, 0, spin), "kol_sol": (-1.2 * up, -.9 * up, 0), "kol_sag": (-1.2 * up, .9 * up, 0), "on_sol3": (-.6 * up, 0, 0), "on_sag3": (-.6 * up, 0, 0), "levha": (0, 0, 0)}
        for n, (x, y, *_r) in legs.items(): s = 1 if x > 0 else -1; p[n] = (0, -s * .75 * up, 0); p[n + "2"] = (0, -s * .7 * up, 0)
        return p
    def dive(t):
        """Yükselir, köklerini yukarı toplar, burgu gibi dönerek iner; levha en son kaybolur."""
        u = key(t, (0, 0), (.3, 1)); v = key(t, (.34, 0), (1, 1)); p = under(v ** 1.4, 7.0 * v ** 1.3, u); x, y, z = p["govde.p"]; p["govde.p"] = (.03 * wave(t, 9) * u * (1 - v), 0, z + .16 * u * (1 - v)); p["levha"] = (.1 * u, .12 * wave(t, 5) * v, 0); p["levha2"] = (0, .4 * v, 0); return p
    def burst(t):
        """Önce levhanın ucu titreyerek çıkar (uyarı); sonra bütün kökler açılarak fırlar, havada asılır, çöker."""
        pk = key(t, (0, 0), (.16, 1)); v = 1 - key(t, (.24, 0), (.42, 1)); h = key(t, (.26, 0), (.46, 1), (.68, 0)); q = key(t, (.64, 0), (.72, 1), (1, 0)); up = 1 - key(t, (.36, 0), (.6, 1)); p = under(v, -2.4 * v, up)
        p["govde.p"] = (0, 0, -2.25 * v + .28 * pk * v + .42 * h - .13 * q); p["govde.s"] = (1 - .08 * h + .12 * q, 1 - .08 * h + .12 * q, 1 + .12 * h - .16 * q); p["levha"] = (.25 * h + .2 * q, .1 * wave(t, 10) * v, 0); p["levha2"] = (0, .5 * h, 0); p["kalp.s"] = 1 + .3 * h
        for s, n in ((1, "sol"), (-1, "sag")): p["kol_" + n] = (-1.2 * up - .5 * h, -s * (.9 * up + .7 * h), 0)
        return p
    for n_, sec, f in (("idle", 3.0, idle), ("run", .8, run), ("attack", .7, attack), ("hit", .3, hit), ("die", 1.3, die), ("dive", .9, dive), ("burst", 1.1, burst)): b.klip(n_, sec, f)
    return b.kapat()

def uret():
    from MDL_077 import drover
    reset(75); pisir("koklu", [rootwalker(), drover()])
if __name__ == "__main__": uret()
