"""MDL_013 Şifacı: beyaz başlıklı, elinde yeşil iksir."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(13)
def person(robe, trim):
    cone((0, 0, 0.55), 0.42, 0.22, 1.0, robe, sides=10)
    cone((0, 0, 1.08), 0.26, 0.2, 0.14, trim, sides=10)
    ball((0, -0.02, 1.34), 0.22, "e0a878", detail=2)
    for s in (-1, 1):
        cone((s * 0.34, 0, 0.82), 0.11, 0.08, 0.46, robe, sides=8, rot=(0, -s * 0.35, 0))
        ball((s * 0.43, -0.02, 0.58), 0.085, "e0a878")
        box((s * 0.08, -0.22, 1.36), (0.045, 0.03, 0.055), "26202b")
person("2f7a58", "e8e4d8")
ball((0, 0.06, 1.4), 0.27, "e8e4d8", detail=2)
box((0, -0.17, 1.33), (0.32, 0.1, 0.24), "e0a878", bevel=0.04)
for s in (-1, 1):
    box((s * 0.08, -0.23, 1.36), (0.045, 0.02, 0.055), "26202b")
box((0, -0.34, 0.75), (0.07, 0.03, 0.24), "e8e4d8")
box((0, -0.35, 0.79), (0.2, 0.03, 0.07), "e8e4d8")
cone((0.46, -0.1, 0.66), 0.09, 0.04, 0.2, "3dff9a", sides=8, shine=glow("3dff9a", 2))
finish("MDL_013")
