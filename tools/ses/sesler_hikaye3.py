"""3. perdenin küçük hikâyeleri (GDD 16: 27): boş kanarya kafesinden gelen üç nota ve kafes kırılınca kalan iki nota."""
from sentez import *
from sesler_dunya import ses


def _nota(f, d, sus):
    """Kuş ıslığı: hafif titrek, başı nefesli; arkasında kafes telinin inceden cevabı."""
    t = T(d)
    kus = np.sin(TAU * f * t + 1.1 * np.sin(TAU * 21 * t) + .8 * np.exp(-t * 26)) * env(d, (0, 0), (.08, 1), (.55, .62), (1, 0))
    nefes = band(white(d), f * 1.4, f * 3.2) * env(d, (0, 0), (.1, .6), (.5, .2), (1, 0))
    return mix(d + sus, (0, kus, .55), (0, nefes, .12), (.02, modes(d + sus - .02, [f * .5, f * 1.004, f * 2.01], [.35, .22, .1], [sus * .5, sus * .35, sus * .2]), .3))


@ses("SFX_377", "boş kafesten üç nota: şarkının kalan başı", 1, -20)
def _():
    return mix(1.75, (0, _nota(1174, .26, .5), .8), (.36, _nota(1480, .24, .5), .85), (.74, _nota(1760, .42, .55), .9))


@ses("SFX_378", "kafes kırıldı: iki nota, daha kısa ve alçak", 1, -20)
def _():
    return mix(1.15, (0, _nota(1174, .18, .35), .8), (.27, _nota(932, .3, .5), .75))
