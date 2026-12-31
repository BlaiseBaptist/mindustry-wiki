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

CAPS = Path(__file__).resolve().parent / 'caps.txt'

def tie(s):
    s = general(s)
    # one head for each item: written new, for a list of caps (caps.txt)
    i = s.index('# ---- One head for each item ----'); j = s.index('# ---- Without its credit ----')
    s = s[:i] + CAPS.read_text() + s[j:]
    # the rule has the maker in it
    s = s.replace('ts, o, g, vq, vs, m, owed', 'ts, mk, short, late, o, g, vq, vs, m, owed').replace('+ts: M.Timing, +o: U32', '+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32')
    s = s.replace('  for +ts: M.Timing\n', '  for +ts: M.Timing\n  for +mk: G.Maker\n  for +short: Nat\n  for +late: Nat\n').replace('Pl.Plan', 'Ok.Plan').replace('Pl.Lip', 'C.Lip').replace('Pl.Onto', 'C.Onto').replace('Pl.Thru', 'C.Thru')
    # stand_note and set_same of AutoPaid, which needs more than this file does
    q = subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / 'AutoPaid.bend')], capture_output=True, text=True, check=True).stdout
    a = q.index('def set_same('); b = q.index('# ---- The line one update later ----')
    s = s.replace('# ---- Without its credit ----\n', '# ---- Without its credit ----\n\n' + q[a:b].rstrip() + '\n').replace('Pd.stand_note(', 'stand_note(')
    # an end and its side
    k = s.index('# ---- The other head ----'); h, t = s[:k], s[k:]
    t = t.replace("    case o:\n      G.makes_of(Sp.r_mk(r))", "    case o:\n      0n")
    t = re.sub(r'item, from\)', 'item, from, side)', t).replace('from, same', 'from, side, same').replace('from, {==}', 'from, side, {==}').replace('_, _s}', '_, side}')
    t = t.replace('''r2, h2, _, side}} : Maybe<&2, C.Spot>}
        gx''', '''r2, h2, _, side}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Game.Rot, y => side_of(y), C.Tail{False{}, it, 0n, 0n, 0n, fa, fas}, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, it, k2, r2, h2, fa, _}} : Maybe<&2, C.Spot>}
        gx''')
    t = t.replace('+quick, +side, +due, +s9}', '+quick, +sd, +due, +s9}').replace('quick, side, due, s9}', 'quick, sd, due, s9}')
    t = t.replace('def link_like(', """def side_of(x: C.Spot) -> Game.Rot:
  match x:
    case C.Tail{fresh, item, n, r, h, from, side}:
      side
    case o:
      Game.East{}

def link_like(""")
    t = t.replace('{List.get(&2, C.Spot, ks, far) == Some{C.Tail{False{}, item, 0n, 0n, 0n, j, js}} : Maybe<&2, C.Spot>})', 'Sigma<&2, &2, Game.Rot, +side => {List.get(&2, C.Spot, ks, far) == Some{C.Tail{False{}, item, 0n, 0n, 0n, j, side}} : Maybe<&2, C.Spot>}>)')
    return imports(h + t, 'import ./Game.bend as Game\nimport ./GenAutoList.bend as Ls\nimport ./GenMoves.bend as Mo\n')

KIN = ('head_none', 'link_none', 'tail_none', 'lane_none', 'alike_val', 'kin_sum')

def kin(s):
    s = s.replace('Ta.when(', 'C.when(').replace('froms', 'side')
    s = re.sub(r'\+from: Nat(?!, \+side)', '+from: Nat, +side: Game.Rot', s).replace('h2, from, item', 'h2, from, side, item')
    s = re.sub(rf'\bdef ({"|".join(KIN)})\(', r'def \1(+qq: Ta.Of, ', s)
    s = re.sub(rf'(?<!def )(?<![\w.])({"|".join(KIN)})\(', r'\1(qq, ', s)
    # the three that look at what is counted: the maker's numbers are in qq
    out = []
    for b in re.split(r'(?m)^(?=def |# )', s):
        if re.match(r'def (head|link|tail)_none', b):
            b = b.replace('+qq: Ta.Of', 'qq: Ta.Of').replace('  match k:', '  match qq k:')
            b = re.sub(r'(?m)^    case ', '    case Ta.Of{+mk, +short} ', b).replace('m2, Sp.worth(it)', 'm2, G.ticks_of(mk)')
        elif b.startswith('def none_by') or b.startswith('def none_when'): pass
        out.append(b)
    # a line of another item: its count is 0
    s = ''.join(out).replace('+no: M.Yes(Bool.not(Nat.is_eq(item, it)))', '+no: M.No(Nat.is_eq(item, it))').replace('M.Yes(Bool.not(Nat.is_eq(_, it)))', '{M.ones(Nat.is_eq(_, it)) == 0n : Nat}')
    i = s.index('def limit_off('); j = s.index('def limit_kin(')
    s = s[:i] + s[i:j].replace('Ti.lim_other(i2, it, ', 'Ti.lim_other(Nat.is_eq(i2, it), ').replace('\n        no))', '\n        Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(item, it), False{}, no)))') + s[j:]
    return imports(s, 'import ./Game.bend as Game\nimport ./GenBlocks.bend as G\n')

def ported(name):
    return subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / f'{name}.bend')], capture_output=True, text=True, check=True).stdout

def paid(s):
    # stand_note and set_same are in GenAutoTie
    a = s.index('def set_same('); b = s.index('# ---- The line one update later ----')
    s = general(s[:a] + s[b:]).replace('D.Feeds{j, item}', 'D.Feeds{j}')
    s = re.sub(r'(?<![\w.])(set_same|stand_note)\(', r'Ti.\1(', s)
    # three small laws of AutoOpen
    o = ported('AutoOpen'); a = o.index('# An empty belt never refuses.'); b = o.index('def empty_runs(')
    o = o[a:b].replace('M.Load', 'G.Load').replace('M.Empty', 'G.Empty').replace('M.One', 'G.One').replace('M.Two', 'G.Two').replace('M.Three', 'G.Three').replace('Dr.lowest(', 'Sp.lowest(').replace('Dr.Row(', 'Sp.Row(')
    k = s.index('def bare_low('); s = s[:k] + o + s[k:]
    s = re.sub(r'\bOp\.(one_of|empty_shut|low_empty)\(', r'\1(', s)
    return imports(s, 'import ./GenAutoTie.bend as Ti\n')

def port(name):
    s = subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / f'{name}.bend')], capture_output=True, text=True, check=True).stdout
    fix = globals().get(name[4:].lower())
    if fix: s = fix(s)
    Path(f'model/Gen{name}.bend').write_text(s)

if __name__ == '__main__':
    for n in sys.argv[1:]: port(n)
