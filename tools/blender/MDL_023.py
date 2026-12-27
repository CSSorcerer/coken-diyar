"""MDL_023 salınan çan (TRP_003). Parçalar: taban, can (dönme noktası kirişte, 2.9 m)."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(23)
base = [box((0, 0, 2.95), (0.2, 2.5, 0.2), "4a3b34", bevel=0.03)]
for s in (-1, 1):
    base.append(box((0, s * 1.15, 1.45), (0.2, 0.2, 2.9), "4a3b34", bevel=0.03))
    base.append(box((0, s * 1.15, 0.1), (0.6, 0.42, 0.2), "565d80", bevel=0.04))
bell = [box((0, 0, 2.1), (0.06, 0.06, 1.5), "2a2430"),
        cone((0, 0, 1.25), 0.2, 0.1, 0.18, "c08a3c"),
        cone((0, 0, 0.95), 0.36, 0.2, 0.5, "b07a30", sides=10),
        cone((0, 0, 0.65), 0.46, 0.36, 0.14, "d29b48", sides=10),
        ball((0, 0, 0.54), 0.1, "2a2430")]
join(base, "taban")
pivot(join(bell, "can"), (0, 0, 2.9))
finish("MDL_023", True)
