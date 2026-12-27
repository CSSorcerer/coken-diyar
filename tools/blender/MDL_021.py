"""MDL_021 dikenli plaka (TRP_001). Parçalar: taban, diken."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(21)
base = [box((0, 0, 0.03), (1.7, 1.7, 0.06), "b0805c", bevel=0.02)]
spikes = []
for x in range(3):
    for y in range(3):
        at = ((x - 1) * 0.5, (y - 1) * 0.5)
        base.append(cone((*at, 0.065), 0.13, 0.13, 0.02, "120f1c", sides=6))
        spikes.append(cone((*at, 0.4), 0.09, 0.0, 0.8, "f0f4ff", sides=5))
join(base, "taban")
join(spikes, "diken")
finish("MDL_021", True)
