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

MK = 'Sp.r_mk(S.h_r(e))'

def one_block(s):
    """The laws about one phase conveyor alone: they are in GenPhaseDoor and take the item with its place among the needs."""
    out = []
    for b in re.split(r'(?m)^(?=def |law |# )', s):
        mk = MK if 'S.Hall' in b or re.search(r'\(e, |, e, ', b) else 'mk' if '+mk: G.Maker' in b else 'Sp.r_mk(r0)' if '+r0: Sp.Rule' in b else 'Sp.r_mk(r)'
        out.append(re.sub(r'\bPh\.(door_asks|span_lands)\(item, ', rf'Dn.\1(Sp.ore({mk}, item), ', b))
    return re.sub(r'\bPh\.(span_of|stock_wakes)\(', r'Dn.\1(', ''.join(out))

def thru(s):
    s = general(s).replace('Pl.opens_up(', 'Ok.opens_up(').replace('Arr.fill_same(', 'Fl.fill_same(')
    # the end knows its side
    s = s.replace('0n, j, js}', '0n, j, side}').replace('+n2: Nat, ', '+n2: Nat, +side: Game.Rot, ').replace('  for +n2: Nat\n', '  for +n2: Nat\n  for +side: Game.Rot\n').replace('had, n2, dir', 'had, n2, side, dir')
    i = s.index('def done_link('); j = s.index('def item_in_with(')
    s = s[:i] + s[i:j].replace('def done_link(', 'def done_link(+mk: G.Maker, ').replace('Sp.r_mk(r)', 'mk') + s[j:].replace('done_link(p, ', f'done_link({MK}, p, ')
    return imports(one_block(s), 'import ./GenPhaseDoor.bend as Dn\nimport ./GenAutoOk.bend as Ok\nimport ./GenAutoFill.bend as Fl\n')

def port(name):
    s = subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / f'{name}.bend')], capture_output=True, text=True, check=True).stdout
    fix = globals().get(name[4:].lower())
    if fix: s = fix(s)
    Path(f'model/Gen{name}.bend').write_text(s)

if __name__ == '__main__':
    for n in sys.argv[1:]: port(n)
