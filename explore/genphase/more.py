# The hand changes after explore/genauto/port2.py for the files about lines and phase conveyors: python3 more.py AutoX
import re, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from phase import general, imports
SRC = Path('/home/user/mindustry-wiki/model')

def sold(s):
    i = s.index('def ship_sold('); j = s.index('def arrive_sold(')
    return s[:i] + '''def ship_sold(goal: Bool, w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.ship(goal, w))):
  match goal w:
    case True{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_succ(sold)
    case False{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

''' + s[j:].replace('ship_sold(item, w)', 'ship_sold(Nat.is_eq(item, goal), w)')

def feed(s):
    s = s.replace('D.Feeds{j, item}', 'D.Feeds{j}').replace('D.dead_part(part, way0, f, item)', 'D.dead_part(part, way0, f, True{})').replace('D.dead_shut(', 'Sh.dead_used(')
    return imports(s, 'import ./GenAutoShut.bend as Sh\n')

def port(name):
    s = subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / f'{name}.bend')], capture_output=True, text=True, check=True).stdout
    fix = globals().get(name[4:].lower())
    if fix: s = fix(s)
    Path(f'model/Gen{name}.bend').write_text(s)

if __name__ == '__main__':
    for n in sys.argv[1:]: port(n)
