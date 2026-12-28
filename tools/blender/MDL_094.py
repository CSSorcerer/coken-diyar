"""MDL_094 Drowned Clerk / Boğulmuş Memur (ENM_030): dalga indiğinde masasındaydı ve kalkmadı; sayfa bitmemişti. Dalga onu almaya eğildi, tam o anda dakika durdu: su hâlâ
sırtında asılı, ensesine düşmek üzere. İçinde bir balık yüzer (LETTER_19'daki alıcı odur). Açık sicilinde adresler, karşılarında neden: sea, sea, fish, sea. Kocaman damgası
RETURNED der. Siperliği alnına itili, kalemi kulağının arkasında: mesai sürüyor. Eteğinde tuz çizgisi: suyun ilk geldiği boy.
Klipler: idle run attack hit die + stamp (.714 sn; .5'te sicile basar, damgalı yaprak fırlar). Atlas MDL_095 ile ortak: assets/textures/damgali_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

def clerk():
    ROBE = islak(paint("m_cubbe", "0b0d1c", "2b3152", "6c7596", scale=2.2, stroke=(2.2, 2.2, .4), bump=.6, edge=.8, stain="1c4a4a"), .30, .62); SLEEVE = paint("m_kolluk", "06070c", "16181f", "474c58", scale=2.6, edge=.9); SKIN = paint("m_deri", "3a5a60", "8fb0ac", "dcece0", scale=2.6, edge=.5, bump=.3)
    PAPER = paint("m_kagit", "8a7c5e", "d8caa0", "f6ecd0", scale=2, edge=.6, bump=.2); COVER = paint("m_kapak", "1c0a0a", "5c2420", "a45a44", scale=2.6, edge=1.0); WOOD = paint("m_sap", "20120a", "7a4a28", "cc9458", scale=3, stroke=(2, 2, .4), edge=1.0); VIZ = paint("m_siper", "04140e", "14503a", "58b088", scale=2.4, edge=1.0, bump=.2)
    WAVE = dalga("m_dalga"); POOL = dalga("m_birikinti", "02141a", "0a4650", kopuk_=.12); FISH = paint("m_balik", "5c6a70", "b4bcae", "f4f0d8", scale=4, edge=.8); HAIR = paint("m_sac", "0a1012", "2c3a3a", "6e8480", scale=3, stroke=(3, 3, .4), edge=.7); BRASS = paint("m_pirinc", "2a1a0c", "8a6028", "ecc070", scale=3, edge=1.0); EYE = light("goz", "3dff9a")
    BK = V((.13, -.40, .80)); BN = V((0, -.62, .78)).normalized(); BU = V((0, .78, .62)).normalized() # Sicilin ortası, yüzünün yönü, yukarısı
    damga(PAPER, SICIL, BK, BN, BU, .44, .30, .08); damga(WOOD, IADE_, (-.36, -.36, .70), (0, -1, .15), (0, 0, 1), .20, .15, .12)
    b = Beden("MDL_094", {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .04, .46)), "gogus": ("govde", (0, .04, .74)), "kafa": ("gogus", (0, -.07, 1.02)), "goz": ("kafa", (0, -.22, 1.10)), "dalga": ("kok", (0, .30, .06)), "dalga2": ("dalga", (0, .40, .62)), "dalga3": ("dalga2", (0, .36, 1.12)), "balik": ("dalga2", (-.21, .24, 1.16)),
        "kol_sol": ("gogus", (.20, .0, .93)), "on_sol": ("kol_sol", (.31, -.02, .72)), "el_sol": ("on_sol", (.24, -.30, .70)), "defter": ("el_sol", tuple(BK)), "yaprak": ("defter", tuple(BK)), "kol_sag": ("gogus", (-.20, .0, .93)), "on_sag": ("kol_sag", (-.33, .0, .72)), "el_sag": ("on_sag", (-.36, -.27, .78)),
        "etek_on": ("govde", (0, -.10, .46)), "etek_ark": ("govde", (0, .16, .46)), "ayak_sol": ("kok", (.10, -.12, .05)), "ayak_sag": ("kok", (-.10, -.12, .05)), "damla": ("kok", (0, 0, .5)), "su": ("kok", (0, .05, .0))})
    K = b.koy
    # Cübbe: beli dar, eteği ağır; önü ve arkası ayrı sallanır
    def cub(co):
        if co.z > .50: return chain(["govde", "gogus"], .10)(co)
        w = soft((.50 - co.z) / .22); return {"govde": 1 - w, "etek_on" if co.y < .03 else "etek_ark": w}
    K(put(tube([(V((0, .05, .035)), .315), (V((0, .05, .20)), .275), (V((0, .05, .42)), .205), (V((0, .05, .56)), .185), (V((0, .03, .78)), .205), (V((0, .0, .95)), .175), (V((0, -.03, 1.03)), .085)], ROBE, 10, .012), scale=(1.06, 1, 1)), cub)
    for s in (-1, 1): K(put(block((.12, .22, .07), SLEEVE, 0, 0, .02), (s * .10, -.24, .04)), "ayak_sol" if s > 0 else "ayak_sag")
    K(tube([(p, .022) for p in halka_yol(.20, .52, 8, .195, y=.05)], COVER, 4), "govde"); K(levha([(-.10, -.19, .935), (.0, -.235, .875), (.10, -.19, .935), (.04, -.15, 1.00), (-.04, -.15, 1.00)], PAPER, (0, -.012, 0), (0, .006, 0)), "gogus"); K(diken((0, -.225, .90), (.01, -.245, .66), .034, SLEEVE, 4), "gogus") # Yaka ve ıslak kravat
    # Baş: kel, iki yanda ıslak saç; siperlik alna itili
    H = V((0, -.12, 1.13)); K(put(orb(.128, SKIN, 2, .004, scale=(.94, 1.0, 1.10)), H), "kafa"); K(put(orb(.034, SKIN, 0, 0, scale=(.8, 1.1, 1.3)), H + V((0, -.135, -.01))), "kafa")
    for s in (-1, 1):
        b.isi(put(orb(.030, EYE, 1, 0, scale=(1.15, .6, .85)), H + V((s * .050, -.112, .030))), "goz"); K(put(orb(.062, HAIR, 1, .006, scale=(.55, 1.2, 1.0)), H + V((s * .115, .03, .01))), "kafa"); K(diken(H + V((s * .115, -.01, .0)), H + V((s * .135, -.03, -.15)), .030, HAIR, 3), "kafa")
    K(tube([(p, .014) for p in halka_yol(.130, H.z + .075, 8, .135, y=H.y)], SLEEVE, 3), "kafa"); K(etek([(.128, .135, H.z + .070, 0, H.y), (.175, .24, H.z + .150, 0, H.y)], -1.15, 1.15, 5, VIZ, .006), "kafa"); K(tube([(H + V((.125, -.10, .055)), .013), (H + V((.15, .09, .10)), .013)], WOOD, 4), "kafa")
    # Asılı dalga: arkasından kalkar, başının üstünde kıvrılır, düşmez
    prof = [(.30, .10, .34, .04), (.36, .34, .40, .10), (.40, .66, .44, .16), (.41, .98, .42, .20), (.37, 1.28, .33, .19), (.30, 1.47, .16, .13), (.24, 1.47, .02, .06)]
    rows = [[V((w * x, y - k * x * x, z + (R(-.02, .02) if i else 0) - (.06 * x * x if i > 4 else 0))) for x in (-1, -.55, 0, .55, 1)] for i, (w, z, y, k) in enumerate(prof)]
    ch = chain(["dalga", "dalga2", "dalga3"], .18); K(yaprak(rows, WAVE, .035), ch)
    for k, (x, l) in enumerate(((-.23, .13), (-.12, .20), (.0, .15), (.12, .22), (.23, .12))): p = V((x, .03 - .05 * abs(x), 1.455 - .06 * (x / .24) ** 2)); K(diken(p, p + V((x * .15, -.10, -l)), .055, WAVE, 4), "dalga3")
    for p, r in (((-.10, -.10, 1.40), .022), ((.17, -.13, 1.30), .026), ((-.40, .10, .80), .026), ((.42, .12, 1.02), .022), ((-.36, .02, .42), .024), ((.38, -.05, .36), .028)): K(damla(p, r, WAVE, 4), "damla")
    K(put(lathe([(.46, .004), (.40, .022), (.20, .028)], POOL, 11, 0), (0, .10, 0), scale=(1, .92, 1)), "su")
    F = V((-.21, .24, 1.16)); K(put(orb(.058, FISH, 1, 0, scale=(1.65, .5, .85)), F), "balik"); K(levha([F + V(q) for q in ((.08, 0, 0), (.155, 0, .055), (.13, 0, 0), (.155, 0, -.055))], FISH, (0, -.006, 0), (0, .006, 0)), "balik")
    # Kollar: kara kolluklar
    for n, s in (("sol", 1), ("sag", -1)):
        S, E, W = (V(iskelet._heads[q + n]) for q in ("kol_", "on_", "el_")); K(tube([(S + V((-s * .07, 0, .0)), .078), (S.lerp(E, .3), .080), (E, .066)], ROBE, 6, .004), chain(["gogus", "kol_" + n, "on_" + n], .05)); K(tube([(S.lerp(E, .85), .058), (E.lerp(W, .3), .072), (E.lerp(W, .92), .088)], SLEEVE, 6), chain(["kol_" + n, "on_" + n], .04)); K(put(orb(.056, SKIN, 1, .003), W), "el_" + n)
    # Sicil
    bx = V((1, 0, 0)); sayfa = lambda x0, x1, u0, u1, h0, h1: [BK + bx * x0 + BU * u0 + BN * h0, BK + bx * x1 + BU * u0 + BN * h1, BK + bx * x1 + BU * u1 + BN * h1, BK + bx * x0 + BU * u1 + BN * h0]
    for s in (-1, 1): K(levha(sayfa(0, s * .235, -.165, .165, -.045, -.020)[::s], COVER, tuple(BN * .010), tuple(-BN * .010)), "defter"); K(levha(sayfa(0, s * .215, -.150, .150, -.012, .006)[::s], PAPER, tuple(BN * .004), tuple(-BN * .026)), "defter")
    K(levha([q + BN * .012 for q in sayfa(-.01, -.205, -.14, .14, .0, .010)[::-1]], PAPER, tuple(BN * .004), tuple(-BN * .004)), "yaprak")
    # Damga: ahşap topuz, pirinç bilezik, geniş taban
    P = V((-.36, -.27, .78)); K(tube([(P + V((0, 0, .14)), .020), (P + V((0, 0, .10)), .052), (P + V((0, 0, .03)), .040), (P + V((0, -.02, -.04)), .030)], WOOD, 6), "el_sag"); K(put(block((.21, .15, .10), WOOD, 0, 0, .012), P + V((0, -.03, -.085))), "el_sag"); K(put(block((.225, .165, .028), COVER, 0, 0, 0), P + V((0, -.03, -.148))), "el_sag"); K(tube([(P + V((0, -.02, -.02)), .046), (P + V((0, -.02, -.045)), .046)], BRASS, 6), "el_sag")
    def su(t, n=1, g=1.0):
        """Su kendi zamanında kıpırdar: düşmek ister, düşemez; damlalar olduğu yerde titrer; balık yüzmeye devam eder."""
        return {"dalga": (.02 * wave(t, n) * g, 0, 0), "dalga2": (.05 * wave(t, n, -.12) * g, .03 * wave(t, n, .2) * g, 0), "dalga3": (.09 * wave(t, n, -.25) * g, .04 * wave(t, n, .05) * g, 0), "damla.p": (0, 0, .012 * wave(t, 2 * n)), "balik.p": (.10 * wave(t, n), 0, .05 * wave(t, 2 * n, .1)), "balik": (0, 0, .35 * wave(t, 4 * n)), "su.s": (1 + .03 * wave(t, n), 1 + .03 * wave(t, n, .25), 1)}
    def idle(t):
        """Satır arar, bulur, damgayı havada tutar, vazgeçer; bir ara ensesinde asılı duran suya bakmadan omzunu çeker."""
        s = wave(t, 2); rd = key(t, (.05, 0), (.15, 1), (.42, 1), (.50, 0)); u = key(t, (.44, 0), (.52, 1), (.60, 1), (.68, 0)); sh = key(t, (.74, 0), (.79, 1), (.88, 0)); sc = wave(t, 3)
        return ekle(su(t, 2, 1), {"govde.p": (.01 * wave(t), 0, .006 * s), "gogus": (.10 + .03 * s, .03 * wave(t), 0), "kafa": (-.20 + .30 * rd - .06 * sh, .08 * sh, .16 * rd * sc - .22 * sh), "kol_sol": (-.06 * rd, 0, 0), "el_sol": (.03 * s, 0, 0), "kol_sag": (-.50 * u + .03 * s, 0, .10 * u), "on_sag": (-.40 * u, 0, .35 * u), "gogus.p": (0, 0, .02 * sh), "etek_on": (.02 * s, 0, 0), "etek_ark": (-.02 * s, 0, 0), "goz.s": (1, 1, goz_kirp(t, .47) * goz_kirp(t, .90)), "yaprak": (0, .03 * wave(t, 3), 0)})
    def run(t):
        """Sırtında bütün bir dalgayla yürümek: öne kapanır, küçük memur adımları atar; su hep bir adım geriden gelir."""
        s, c = wave(t), wave(t, 1, .25); return ekle(su(t, 1, 1.6), {"govde.p": (.02 * s, 0, .03 * abs(c) - .02), "govde": (.12, .05 * s, .08 * c), "gogus": (.20, -.05 * s, -.10 * c), "kafa": (-.42 + .05 * wave(t, 2), 0, .04 * c), "ayak_sol.p": (0, -.17 * c, .10 * max(0, -s)), "ayak_sag.p": (0, .17 * c, .10 * max(0, s)), "etek_on": (.10 * wave(t, 2, .1) - .10, 0, .12 * c), "etek_ark": (.26 + .10 * wave(t, 2), 0, .12 * c), "kol_sol": (-.10 + .06 * c, 0, 0), "kol_sag": (.30 * s, 0, 0), "on_sag": (-.20, 0, 0), "dalga": (.10, 0, 0), "dalga2": (.06 * wave(t, 2, -.2), .08 * c, 0), "yaprak": (0, .25 * max(0, c), 0)})
    def attack(t):
        """Damgayı başının üstüne kaldırır, seni evrak sayar."""
        u = key(t, (0, 0), (.45, 1), (.58, 1.06), (.70, 0)); d = key(t, (.58, 0), (.70, 1), (.84, .9), (1, 0)); return ekle(su(t, 1, .5), {"govde": (-.06 * u + .20 * d, 0, .30 * u - .30 * d), "govde.p": (0, .04 * u - .12 * d, -.04 * d), "gogus": (-.22 * u + .40 * d, 0, .22 * u - .28 * d), "kafa": (.10 * u - .25 * d, 0, -.30 * u + .30 * d), "kol_sag": (-2.0 * u - 1.0 * d, 0, 0), "on_sag": (-.75 * u + .30 * d, 0, 0), "el_sag": (.9 * u + .65 * d, 0, 0), "kol_sol": (.35 * u + .1 * d, -.3 * d, 0), "dalga2": (-.15 * u + .20 * d, 0, 0), "dalga3": (-.18 * u + .40 * d, 0, 0), "etek_on": (-.2 * d, 0, 0), "etek_ark": (.25 * d, 0, 0), "goz.s": 1 + .25 * u})
    def stamp(t):
        """.714 sn: damgaya hohlar (uyarı), sicile indirir; .5'te basılan yaprak sana doğru kopar. Yeni yaprak yerini alır."""
        h = key(t, (0, 0), (.28, 1), (.46, 1), (.58, 0)); u = key(t, (.40, 0), (.56, 1), (.68, 0)); d = key(t, (.62, 0), (.70, 1), (.82, .8), (1, 0)); f = key(t, (.70, 0), (.92, 1)) if t < .94 else 0; v = 1 if t < .70 else (max(.02, 1 - (t - .70) / .22) if t < .93 else key(t, (.93, .02), (1, 1)))
        return ekle(su(t, 1, .5), {"gogus": (.05 * h - .16 * u + .26 * d, 0, .10 * h - .12 * d), "govde.p": (0, 0, -.04 * d), "kafa": (.22 * h + .05 * d, 0, -.22 * h), "kol_sag": (-.75 * h - 1.0 * u - .45 * d, 0, .20 * h + .35 * d), "on_sag": (-1.05 * h - .30 * u - .20 * d, 0, .50 * h + .55 * d), "el_sag": (1.0 * h + .9 * u + .45 * d, 0, -.5 * h - .6 * d), "kol_sol": (.10 * d - .10 * u, 0, 0), "defter": (.14 * d, 0, 0), "yaprak.p": (-.02 * f, -.80 * f, .16 * f), "yaprak": (.9 * f, .6 * f, 0), "yaprak.s": v, "dalga3": (.18 * d, 0, 0), "goz.s": (1 + .2 * u, 1, 1 - .5 * h + .4 * d)})
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return ekle(su(t, 1, 1), {"govde.p": (0, .10 * v, 0), "gogus": (-.32 * v, .10 * v, .22 * v), "kafa": (-.28 * v, .15 * v, .2 * v), "kol_sol": (-.35 * v, -.45 * v, 0), "kol_sag": (-.3 * v, .55 * v, 0), "etek_on": (-.25 * v, 0, 0), "dalga2": (.20 * v, 0, .1 * v), "dalga3": (.42 * v, 0, 0), "goz.s": (1.2, 1, 1 - .75 * v)})
    def die(t):
        """İçindeki su boşalır: dalga sonunda iner, üstünden geçer; cübbe boş kalıp çöker, sicil kapanır, balık birikintide bir kez çırpınır."""
        g = key(t, (0, 0), (.16, 1), (.42, 0)); w = key(t, (.10, 0), (.48, 1)); f = key(t, (.28, 0), (.68, 1)); j = yay((t - .68) * 3, 1.5, 4) if t > .68 else 0; fl = max(0, wave(t, 5)) * key(t, (.55, 0), (.62, 1), (.95, 0))
        return {"govde.p": (0, -.06 * f, -.36 * f), "govde": (-.10 * g + .10 * f, 0, 0), "gogus": (-.22 * g + .95 * f, .12 * f, .15 * f), "gogus.p": (0, -.02 * f, -.06 * f), "gogus.s": (1 + .12 * f, 1 + .1 * f, 1 - .35 * f), "kafa": (-.40 * g + .45 * f + .05 * j, .35 * f, .3 * f), "kol_sol": (-.6 * g + .1 * f, -.55 * f, 0), "kol_sag": (-.9 * g - .3 * f, .65 * f, 0), "el_sag": (.6 * f, .6 * f, 0), "defter": (.55 * f, 0, 0), "yaprak.p": (0, -.25 * f, .02 * f), "etek_on.s": (1 + .35 * f, 1 + .4 * f, 1 - .72 * f), "etek_ark.s": (1 + .35 * f, 1 + .4 * f, 1 - .72 * f), "etek_on": (-.3 * f, 0, 0), "etek_ark": (.3 * f, 0, 0),
            "dalga": (.75 * w, 0, 0), "dalga.s": (1 + .25 * w, 1, max(.03, 1 - 1.0 * w)), "dalga2": (.35 * w, 0, 0), "dalga3": (.6 * w, 0, 0), "damla.p": (0, 0, -.6 * w), "damla.s": max(.02, 1 - w), "su.s": (1 + .75 * f, 1 + .75 * f, 1), "balik.p": (0, -.55 * w, -1.10 * w + .16 * fl), "balik": (1.2 * w, .9 * fl, .4 * w), "goz.s": max(.02, 1 - 1.5 * f)}
    for n, sec, f in (("idle", 4.6, idle), ("run", .8, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.3, die), ("stamp", .714, stamp)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_095 import lantern
    reset(94); pisir("damgali", [clerk(), lantern()])
if __name__ == "__main__": uret()
