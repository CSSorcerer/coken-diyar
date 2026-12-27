"""MDL_015 sandık: demir kuşaklı."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(15)
box((0, 0, 0.3), (1.3, 0.8, 0.6), "8a5a30", bevel=0.04)
cone((0, 0, 0.6), 0.4, 0.4, 1.3, "a06c38", sides=8, rot=(0, 1.5708, 0))
for x in (-0.48, 0.48):
    box((x, 0, 0.31), (0.1, 0.84, 0.63), "565d80")
    cone((x, 0, 0.6), 0.43, 0.43, 0.1, "565d80", sides=8, rot=(0, 1.5708, 0))
box((0, -0.43, 0.58), (0.18, 0.06, 0.22), "ffd36b", bevel=0.02)
finish("MDL_015")
