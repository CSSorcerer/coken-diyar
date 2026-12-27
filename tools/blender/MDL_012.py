"""MDL_012 Satıcı: şapkalı, dolu sırt küfeli."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(12)
def person(robe, trim):
    cone((0, 0, 0.55), 0.42, 0.22, 1.0, robe, sides=10)
    cone((0, 0, 1.08), 0.26, 0.2, 0.14, trim, sides=10)
    ball((0, -0.02, 1.34), 0.22, "e0a878", detail=2)
    for s in (-1, 1):
        cone((s * 0.34, 0, 0.82), 0.11, 0.08, 0.46, robe, sides=8, rot=(0, -s * 0.35, 0))
        ball((s * 0.43, -0.02, 0.58), 0.085, "e0a878")
        box((s * 0.08, -0.22, 1.36), (0.045, 0.03, 0.055), "26202b")
person("8a5a2a", "c89040")
box((0, -0.3, 0.62), (0.34, 0.06, 0.55), "d8c8a0")
cone((0, 0, 1.52), 0.34, 0.3, 0.05, "4a3220", sides=10)
cone((0, 0, 1.64), 0.2, 0.15, 0.22, "4a3220", sides=10)
box((0, 0.42, 0.95), (0.66, 0.36, 0.62), "b98a52", bevel=0.04)
box((0, 0.42, 1.38), (0.42, 0.3, 0.24), "8a6a40", bevel=0.04, rot=(0, 0, 0.2))
box((0, -0.19, 1.24), (0.2, 0.08, 0.07), "4a3220")
finish("MDL_012")
