"""beside.py TREES : writes model/LastCrossTrees.bend from what `beside TREES` wrote."""
import sys
R = ['East', 'North', 'West', 'South']; I = ['Coal', 'Sand']
rows = [l.split(None, 5) for l in open(sys.argv[1])]
o = '''import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as V
import ./LastCrossBoard.bend as CB
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./Machine.bend as M

# The trees for a print with a crossed inlet: the phase conveyor of that inlet, without a link, stands on tile a, and the other
# raw item comes in at tile c, beside a and on the same side. Printed by explore/columns/beside.py from explore/columns `beside`;
# the kernel checks them. A Starve leaf for silicon says that no tile takes the silicon of that smelter.

'''
for n, a, c, d, i, t in rows:
    k = f'{n.lower()}{a}{c}{"cs"[int(i)]}'
    o += f'''def {k}() -> B.Tree:
  {t.strip()}

def {k}_ok() -> M.Yes(CB.check({k}(), T{n}.foot(), T{n}.lamps(), CB.start(T{n}.full(), {a}n, {c}n, Game.{R[int(d)]}{{}}, B.{I[int(i)]}{{}}), B.{I[int(i)]}{{}})):
  {{==}}

'''
open('model/LastCrossTrees.bend', 'w').write(o.rstrip() + '\n')
