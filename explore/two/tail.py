"""The second half of model/TwoRuns.bend: the invariant. gen.py appends it. The parts are in tail/, in this order:
gen_r.py rounding, sp.b spacing on a belt, gen_v.py a belt's visit, gen_l.py the coal and sand lines, gen_d.py the feeds,
gen_m.py and gen_u.py a smelter's update, gen_w.py the update order, gen_x.py and gen_y.py the loop over it.
gen_X.py writes X.b. belts.py gives the travel times of the two kinds of belts; macro.py fills in the arithmetic."""
import os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import belts
from macro import fill
from order import order
PARTS = ['r', 'sp', 'v', 'l', 'd', 'm', 'u', 'w', 'x', 'y', 't', 'e', 'f']
def tail():
    out = [belts.text('f'), belts.text('o')]
    with tempfile.TemporaryDirectory() as d:
        for p in PARTS:
            src = os.path.join(HERE, 'tail', p + '.b')
            if not os.path.exists(src):
                subprocess.run([sys.executable, os.path.join(HERE, 'tail', 'gen_' + p + '.py')], cwd=d, check=True)
                src = os.path.join(d, p + '.b')
            out.append(order(fill(open(src).read())))
    return '\n'.join(out)
