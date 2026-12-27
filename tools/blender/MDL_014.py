"""MDL_014 Bilge: sivri şapkalı, sakallı, asalı."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(14)
def person(robe, trim):
    cone((0, 0, 0.55), 0.42, 0.22, 1.0, robe, sides=10)
    cone((0, 0, 1.08), 0.26, 0.2, 0.14, trim, sides=10)
    ball((0, -0.02, 1.34), 0.22, "e0a878", detail=2)
    for s in (-1, 1):
        cone((s * 0.34, 0, 0.82), 0.11, 0.08, 0.46, robe, sides=8, rot=(0, -s * 0.35, 0))
        ball((s * 0.43, -0.02, 0.58), 0.085, "e0a878")
        box((s * 0.08, -0.22, 1.36), (0.045, 0.03, 0.055), "26202b")
person("4a3a8a", "c8a840")
cone((0, -0.17, 1.12), 0.02, 0.17, 0.4, "e8e4d8", sides=6)
cone((0, 0, 1.55), 0.38, 0.34, 0.05, "3a2c70", sides=10)
cone((0, 0.05, 1.85), 0.24, 0.0, 0.62, "3a2c70", sides=8, rot=(-0.18, 0, 0))
cone((-0.48, -0.06, 0.8), 0.03, 0.03, 1.55, "4a3220", sides=6)
ball((-0.48, -0.06, 1.68), 0.11, "8fd0ff", shine=glow("8fd0ff", 3))
finish("MDL_014")
