"""MDL_010 kırık çit."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(10)
for x, h, lean in ((-0.6, 0.75, 0.0), (-0.05, 0.65, 0.12), (0.55, 0.42, -0.3)):
    box((x, 0, h / 2), (0.11, 0.11, h), "1d1a22", rot=(0, lean, 0))
    cone((x + lean * h / 2, 0, h + 0.07), 0.09, 0.0, 0.16, "565d80", sides=4)
box((-0.33, 0, 0.5), (0.62, 0.05, 0.07), "2a2633", rot=(0, 0.08, 0))
box((0.2, -0.02, 0.2), (0.6, 0.05, 0.07), "2a2633", rot=(0, 0.45, 0))
finish("MDL_010")
