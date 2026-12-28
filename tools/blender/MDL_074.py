"""MDL_074 Bellcap / Çan Mantarı (ENM_011): Son Posta şapelinin yutulan çanı. Kaybolanlar için çalınırdı (kuşağında yazar); dili bezle sarılı, ses veremez.
Boyunduruğu hâlâ tepesinde, kopuk ipi yanında sallanır. Çatlağından mavi ışık sızar: içinde duaya karışmış mektuplar var.
Klipler: idle run attack hit die + cast (çanı geriye yatırıp yere vurur: zehir halkası) heal (sessiz çalar: iki yana üç salınım). Atlas MDL_073 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *

def bellcap():
    BELL = paint("b_can", "1a1710", "5e4f2e", "ac9054", scale=1.7, crack=.4, bump=.55, edge=1.0, stain="1f8a7c", moss=.34, moss_color="3a6a4a", stroke=(1.2, 1.2, .5))
    IN = paint("b_ic", "05060a", "10141a", "222a2c", scale=1.5, edge=.2)
    FLESH = paint("b_govde", "4c4152", "9c8c90", "dccdb8", scale=2, stroke=(2.4, 2.4, .35), bump=.6, edge=.6, stain="6a5a80")
    ROOT = paint("b_kok", "231a26", "584850", "9a8882", scale=3, stroke=(1.6, 1.6, .5), bump=.7, edge=.7)
    WOOD = paint("b_tahta", "1a1412", "57402f", "9c7d5c", scale=2, stroke=(.4, 3, 3), bump=.7, edge=.8, moss=.2, moss_color="3a6a4a")
    IRON = paint("b_demir", "15161d", "474c5a", "a9b0bd", scale=2.4, crack=.3, edge=1.0, stain="8a4a20")
    CLOTH = paint("b_bez", "3a3440", "8a7e78", "cfc2a6", scale=2.6, stroke=(2, 2, .6), edge=.6, stain="5a4a3a")
    ROPE = paint("b_ip", "3a2c1c", "8a7048", "cdb684", scale=4, edge=.5)
    CAP = sapka(paint("b_mantar", "3c1a10", "9a5a2c", "deb070", scale=2.2, edge=.7), benek=.5, benek_renk="f0e2c0", kenar=.0, solungac=16)
    PALE = sapka(paint("b_soluk", "10203c", "3a5c88", "94bcd4", scale=2.2, edge=.7), kenar=.7, damar=.6, solungac=16)
    NUR = paint("b_nur", MAVI, MAVI, MAVI, edge=0, bump=.05); EYE = light("goz", "3dff9a")
    for a in (0, math.tau / 3, math.tau * 2 / 3): n = V((math.sin(a), -math.cos(a), 0)); damga(BELL, CAN_YAZI, V((0, 0, .79)) + n * .55, n, (0, 0, 1), .74, .33, .3)
    b = Beden("MDL_074", {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .22)), "can": ("govde", (0, 0, .78)), "dil": ("can", (0, -.36, .98)), "ip": ("can", (-.56, 0, 1.5)), "ip2": ("ip", (-.6, 0, 1.18)), "mantar": ("can", (.3, .1, 1.24)), "goz": ("can", (0, -.45, 1.08)),
        "bacak_sol": ("kok", (.19, 0, .27)), "bacak_sag": ("kok", (-.19, 0, .27))})
    b.koy(lathe([(.2, .2), (.33, .26), (.34, .42), (.27, .62), (.25, .95)], FLESH, 9, .02), chain(["govde", "can"], .14))
    bell = lathe([(.22, 1.2), (.4, .98), (.52, .66), (.60, .56), (.68, .56), (.665, .64), (.575, .74), (.53, .92), (.50, 1.1), (.42, 1.26), (.26, 1.35), (.1, 1.37)], BELL, 16, .008)
    for v in bell.data.vertices: # Dudağında kopuk bir diş, yanında göçük: düştüğü gün
        a = math.atan2(v.co.y, v.co.x)
        if abs(a - .15) < .28 and v.co.z < .7: v.co.z += .13 * (1 - abs(a - .15) / .28); v.co.x *= .95
        d = (v.co - V((-.36, -.42, .95))).length
        if d < .3: v.co.x += .07 * (1 - d / .3); v.co.y += .07 * (1 - d / .3)
    b.koy(bell, "can")
    b.koy(put(orb(.42, IN, 1, 0, scale=(1, 1, .3)), (0, 0, .86)), "can")
    for s in (-1, 1): # Ses delikleri: içinden bakar
        b.koy(put(orb(.1, IN, 2, 0, scale=(.85, .45, 1.35)), (s * .175, -.482, 1.06), (.12, s * .28, s * .35)), "can"); b.isi(put(orb(.056, EYE, 1, 0, scale=(.85, .5, 1.3)), (s * .172, -.528, 1.06), (.12, s * .28, s * .35)), "goz")
    crack = [(.32, .60), (.36, .70), (.30, .82), (.42, .93), (.37, 1.03), (.47, 1.14)]
    b.koy(tube([(V((math.sin(a) * r, -math.cos(a) * r, z)), w) for (a, z), r, w in zip([(x * 2.2, z) for x, z in crack], (.665, .605, .56, .54, .52, .5), (.022, .018, .02, .014, .014, .004))], NUR, 3), "can")
    # Boyunduruk: bir ucu kırık; iki demir kulp
    b.koy(put(block((1.16, .2, .19), WOOD, .015, 0, .03), (-.03, 0, 1.5), (0, -.07, 0)), "can")
    for y, z in ((-.05, 1.60), (.05, 1.54)): b.koy(tube([(V((.52, y, z - .06)), .055), (V((.76, y * 1.6, z + .02)), .004)], WOOD, 4), "can")
    for x in (-.17, .17): b.koy(put(block((.075, .25, .3), IRON, .006, 0, 0), (x, 0, 1.47)), "can")
    b.koy(tube([(V((-.55, 0, 1.55)), .032), (V((-.575, 0, 1.38)), .03), (V((-.6, 0, 1.18)), .03), (V((-.61, -.01, .95)), .034), (V((-.62, -.02, .82)), .06), (V((-.63, -.02, .72)), .02)], ROPE, 5), chain(["ip", "ip2"], .08))
    b.koy(put(lathe([(.125, 0), (.13, .05), (.125, .1)], ROPE, 7, 0), (-.55, 0, 1.44), (0, 1.5, 0), (.9, 1, .9)), "can")
    # Dil: bezle sarılmış, konuşmasın diye
    b.koy(tube([(V((0, -.36, .98)), .028), (V((0, -.4, .66)), .032)], IRON, 5), "dil"); b.koy(put(orb(.125, CLOTH, 2, .02, 6, scale=(1, 1, 1.15)), (0, -.41, .56)), "dil"); b.koy(put(lathe([(.09, 0), (.1, .025), (.09, .05)], ROPE, 7, 0), (0, -.405, .62)), "dil")
    b.koy(tube([(V((.05, -.45, .5)), .03), (V((.09, -.49, .4)), .022), (V((.08, -.5, .33)), .003)], CLOTH, 4), "dil")
    # Omzunda sofra kurmuş mantarlar
    for x, y, z, r, m, a in ((.33, .06, 1.24, .2, CAP, .5), (.44, -.12, 1.1, .12, PALE, .8), (.18, .27, 1.3, .13, PALE, .2), (.47, .2, 1.06, .1, CAP, .9)):
        q = V((math.sin(a) * .13, .02, .14)); p = V((x, y, z)); b.koy(tube([(p - q * .3, r * .3), (p + q, r * .22)], FLESH, 5), "mantar"); b.koy(put(kap(r, r * .62, m, 9 if r > .15 else 6, .05, sark=.02, halka=(.75, .35), alt=()), p + q * .95, (-.2, a * .6, 0)), "mantar")
    b.koy(put(raf(.2, CAP, 4), (-.3, .43, .98), (0, 0, math.pi - .6)), "can")
    for s, m in ((1, "sol"), (-1, "sag")):
        b.koy(tube([(V((s * .17, 0, .36)), .16), (V((s * .21, -.02, .16)), .13), (V((s * .22, -.04, .02)), .16)], FLESH, 7), "bacak_" + m)
        for q in (-1, 0, 1): b.koy(tube([(V((s * .22 + q * .08, -.12, .06)), .055), (V((s * .22 + q * .14, -.3, .012)), .008)], ROOT, 4), "bacak_" + m)
    def ring(a, lag): return {"can": (0, a, 0), "dil": (0, -a * 1.7 + lag, 0), "ip": (0, -a * .8 + lag, 0), "ip2": (0, -a * .5 + lag * 1.4, 0), "mantar": (0, lag * .5, 0)}
    def idle(t):
        """Ağır ağır, sessizce çalar."""
        a = .085 * wave(t); p = ring(a, .10 * wave(t, 1, -.2)); p.update({"govde.p": (.02 * wave(t), 0, .012 * wave(t, 2, .1)), "govde.s": (1 + .02 * wave(t, 2, .1), 1 + .02 * wave(t, 2, .1), 1 - .02 * wave(t, 2, .1)), "govde": (0, -.03 * wave(t), 0)})
        p["can"] = (-.10 + .025 * wave(t, 2), a, .05 * wave(t, 1, .2)); k = key(t, (.42, 1), (.45, .1), (.48, .1), (.52, 1)); p["goz.s"] = (1, 1, k); return p
    def run(t):
        """Çanın ağırlığını bir ayaktan ötekine devirir: önce gövde, sonra çan, en son dil."""
        s, h = wave(t), abs(wave(t, 1, .25)); p = ring(.24 * wave(t, 1, -.08), .22 * wave(t, 1, -.25))
        p.update({"govde.p": (.08 * s, 0, .08 * h - .05), "govde": (.10, .10 * s, .08 * s), "govde.s": (1.06 - .06 * h, 1.06 - .06 * h, .9 + .1 * h), "bacak_sol": (-.6 * wave(t, 1, .02), 0, 0), "bacak_sag": (.6 * wave(t, 1, .02), 0, 0), "bacak_sol.p": (0, 0, .13 * max(0, wave(t, 1, .27))), "bacak_sag.p": (0, 0, .13 * max(0, wave(t, 1, .77)))})
        x, y, z = p["can"]; p["can"] = (.06 + .07 * wave(t, 2, .1), y, .1 * s); return p
    def attack(t):
        """Çanı yana kurar, dudağıyla biçer gibi savurur; ip ve dil arkadan yetişir."""
        w = key(t, (0, 0), (.36, 1), (.56, -1), (.72, -.75), (1, 0)); lag = key(t, (.1, 0), (.46, 1), (.7, -1), (.85, .35), (1, 0)); f = key(t, (.36, 0), (.54, 1), (.7, .8), (1, 0))
        return {"govde.p": (.10 * w, -.2 * f, -.05 * abs(w)), "govde": (.2 * f, .14 * w, .5 * w), "can": (-.15 + .55 * f, .42 * w, .35 * w), "dil": (-.5 * f, .8 * lag, 0), "ip": (.4 * f, .9 * lag, 0), "ip2": (.3 * f, .7 * lag, 0), "mantar": (0, .3 * lag, 0), "bacak_sol": (-.35 * f, 0, 0), "bacak_sag": (.3 * f, 0, 0), "goz.s": (1, 1, 1 - .4 * abs(w))}
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); return {"govde.p": (0, .1 * v, -.02 * v), "govde": (-.18 * v, .08 * v, 0), "can": (-.28 * v, .16 * j, .1 * v), "dil": (.9 * v, .5 * j, 0), "ip": (.6 * v, .5 * j, 0), "ip2": (.5 * v, .4 * j, 0), "mantar": (.3 * v, .2 * j, 0), "goz.s": (1.1, 1, 1 - .75 * v)}
    def cast(t):
        """0-0.62 çömelir, çanı geriye yatırır, dili görünür; 0.7'de dudağı yere vurur, halka oradan yayılır."""
        u = key(t, (0, 0), (.45, 1), (.6, 1.08), (.7, 0)); d = key(t, (.6, 0), (.7, 1), (.84, .9), (1, 0)); j = yay((t - .7) / .3, 3, 3) if t > .7 else 0; sh = u * wave(t, 12) * .03
        return {"govde.p": (sh, .08 * u - .05 * d, .06 * u - .2 * d), "govde.s": (1 - .05 * u + .22 * d, 1 - .05 * u + .22 * d, 1 + .1 * u - .3 * d), "can": (-.62 * u + .12 * d, sh * 2 + .10 * j, 0), "can.p": (0, 0, .05 * u - .12 * d), "dil": (-.45 * u + .9 * j, sh * 5, 0), "ip": (.6 * u + .5 * j, .3 * j - .5 * d, 0), "ip2": (.4 * u, .4 * j - .5 * d, 0), "mantar": (.1 * u + .3 * j, .1 * j, 0), "mantar.s": 1 + .22 * u - .1 * d, "bacak_sol": (0, -.25 * d, 0), "bacak_sag": (0, .25 * d, 0), "goz.s": (1 + .15 * u, 1, 1 + .25 * u - .7 * d)}
    def heal(t):
        """Sessiz çan: üç tam salınım; ses yerine omzundaki mantarlar nefes verir."""
        e = key(t, (0, 0), (.2, 1), (.8, 1), (1, 0)); a = .46 * e * wave(t, 3); p = ring(a, .5 * e * wave(t, 3, -.2)); p.update({"govde.p": (.09 * e * wave(t, 3, -.05), 0, .05 * e), "govde": (0, -.12 * e * wave(t, 3), 0), "mantar.s": 1 + .28 * e * max(0, wave(t, 6, -.1)), "bacak_sol": (0, -.12 * e, 0), "bacak_sag": (0, .12 * e, 0), "goz.s": (1, 1, 1 - .8 * e)}); x, y, z = p["can"]; p["can"] = (-.12 * e, y, z); return p
    def die(t):
        """Dizleri çözülür, çan omuzdan kayar, yana devrilir, bir tur yalpalar; dili bezinden kurtulup son kez vurur (gerçek ses tam 0.56'da)."""
        k = key(t, (0, 0), (.28, 1)); f = key(t, (.24, 0), (.56, 1)); r = key(t, (.56, 0), (.74, 1), (.9, .55), (1, .7)); j = yay((t - .56) / .44, 2, 3) if t > .56 else 0; up = key(t, (.56, 0), (.62, 1), (.68, 0))
        return {"govde.p": (-.04 * f, .02, -.08 * k - .08 * f), "govde.s": (1 + .2 * k + .1 * f, 1 + .2 * k + .1 * f, 1 - .3 * k - .5 * f), "govde": (0, .1 * k, 0), "can.s": (1, 1, 1), "can": (0, .12 * k + 1.42 * f, 1.0 * f + .5 * r), "can.p": (.32 * f + .16 * r, -.1 * f, -.0 * k + .07 * f + .06 * up), "dil": (.8 * j - .3 * f, -1.25 * f + .9 * j, 0), "ip": (.3 * f, -.9 * f + .4 * j, 0), "ip2": (.2 * f, -.5 * f, 0),
            "mantar": (0, .3 * j, 0), "mantar.s": 1 - .3 * r, "bacak_sol": (-.3 * k, -.6 * f, 0), "bacak_sag": (-.2 * k, .5 * f, 0), "goz.s": (1, 1, max(.02, 1 - f))}
    for n_, sec, f in (("idle", 2.8, idle), ("run", 1.0, run), ("attack", .7, attack), ("hit", .3, hit), ("die", 1.4, die), ("cast", 1.25, cast), ("heal", 1.6, heal)): b.klip(n_, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_073 import uret; uret()
