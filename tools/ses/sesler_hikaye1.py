"""1. perdenin çevre hikâyeleri (GDD 16, satır 5): lahde vuruş ve içeriden gelen cevap."""
from sesler_zorluk import *


@ses("SFX_366", "taşa parmak boğumuyla vuruş", 3, -15)
def _():
    f = u(.94, 1.07)
    return mix(.5, (0, hit("tas", .75 * f, .7, .4, 1.1), .9), (0, thud(240 * f, 120, .03, .08, 1.6, .6), .5), (.05, hit("tas", 1.3 * f, .3, .2, .5), .12))


@ses("SFX_367", "lahdin içinden tek vuruş: boğuk, ağır, tozlu", 2, -12)
def _():
    f = u(.95, 1.05)
    dust = band(white(1.1), 700, 3800) * env(1.1, (0, 0), (.08, 1), (1, 0), bend=1.6)
    return mix(1.8, (0, thud(118 * f, 44, .07, .34, 3.0, 1.0), 1), (0, band(hit("tas", .4 * f, 1.4, .6, .5), 40, 900), .6), (.09, band(hit("tas", .55 * f, .8, .5, .4), 40, 1400), .2), (.16, dust, .14))
