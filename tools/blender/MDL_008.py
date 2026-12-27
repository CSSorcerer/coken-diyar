"""MDL_008 fener: direk ve sıcak ışıklı cam."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(8)
box((0, 0, 0.09), (0.45, 0.45, 0.18), "4a4a68", bevel=0.04)
cone((0, 0, 0.9), 0.07, 0.05, 1.5, "1d1a22", sides=6)
box((0, 0, 1.66), (0.36, 0.36, 0.06), "1d1a22")
box((0, 0, 1.88), (0.27, 0.27, 0.36), "ffd36b", shine=glow("ffd36b", 4))
for x in (-0.15, 0.15):
    for y in (-0.15, 0.15):
        box((x, y, 1.88), (0.04, 0.04, 0.42), "1d1a22")
cone((0, 0, 2.2), 0.32, 0.02, 0.26, "1d1a22", sides=4, rot=(0, 0, 0.785))
finish("MDL_008")
