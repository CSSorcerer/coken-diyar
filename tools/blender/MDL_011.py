"""MDL_011 koli."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(11)
box((0, 0, 0.2), (0.52, 0.42, 0.4), "b98a52", bevel=0.03, rot=(0, 0, 0.3))
box((0, 0, 0.21), (0.1, 0.44, 0.41), "4a3220", rot=(0, 0, 0.3))
finish("MDL_011")
