"""MDL_016 altın yığını."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(16)
for x, y, z in ((0, 0, 0.03), (0.13, 0.08, 0.03), (-0.12, 0.09, 0.03), (0.02, -0.12, 0.03), (0.04, 0.03, 0.09), (-0.03, 0.0, 0.15)):
    cone((x, y, z), 0.09, 0.09, 0.055, "ffcc40", sides=8, rot=(random.uniform(-.2, .2), random.uniform(-.2, .2), 0), vary=0.15)
finish("MDL_016")
