"""MDL_020 aşağı inen merdiven (bölge çıkışı)."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(20)
box((0, 0, 0.03), (1.5, 1.7, 0.06), "0c0b16")
for n in range(4):
    box((0, -0.62 + n * 0.36, 0.2 - n * 0.045), (1.2, 0.34, 0.05), ["8089ab", "6a7396", "4a4a68", "2e2d4c"][n])
for s in (-1, 1):
    box((s * 0.78, 0, 0.3), (0.2, 1.8, 0.6), "565d80", bevel=0.04)
    cone((s * 0.78, 0.8, 1.05), 0.14, 0.11, 1.1, "6a7396", sides=6)
box((0, 0.8, 1.68), (1.95, 0.3, 0.24), "6a7396", bevel=0.05)
box((0, 0.64, 1.68), (0.3, 0.06, 0.16), "8fd0ff", shine=glow("8fd0ff", 1.5))
finish("MDL_020")
