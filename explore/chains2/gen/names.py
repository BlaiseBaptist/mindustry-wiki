"""What the writers of the ChainGlass files share: the print and the short machine of it. After explore/blast/chain/names.py of
claude/bend2-blast a4dbc9a1. P: the pulverizer, B: the machine it feeds."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(f'{HERE}/../../..')
sys.path.insert(0, HERE)
from fill import fill
from gen_belt import table
F_ = 'ChainGlass'        # how the files begin
KP, KB = 'Rs.pulverizer_in_metaglass_from_scrap()', 'Rs.kiln_in_metaglass_from_scrap()'; REC = 'Rs.metaglass_from_scrap()'
# block: type, x, y, size, way, set item, links (the site is moved by 4)
TILES = [(f'Factory{{{KP}}}', 4, 5, 1, 'East', None, ''), (f'Factory{{{KB}}}', 5, 4, 2, 'East', None, ''),
         ('Inverted{}', 4, 4, 1, 'East', 0, ''), ('Sorter{}', 7, 4, 1, 'East', 0, ''), ('Node{}', 7, 5, 1, 'East', None, [(0, 1), (1, 0)]),
         ('Titanium{}', 4, 3, 1, 'North', None, ''), ('Titanium{}', 8, 4, 1, 'West', None, ''), ('Conveyor{}', 3, 4, 1, 'West', None, ''),
         ('Conveyor{}', 4, 2, 1, 'North', None, ''), ('Conveyor{}', 9, 4, 1, 'West', None, ''), ('Void{}', 2, 4, 1, 'West', None, '')]
OWN = 5; NBL = len(TILES); FU = 4 * NBL         # FU: the most steps of an update loop
SITE = (4, 2); COST = 191
INLET = [('L', 0, 0, 'South'), ('D', 3, 0, 'East')]; OUTLET = (0, 0, 'West')
TP, TB = 40, 30; SAND, GOAL = 2, 1
LB = TB - 1; IDB = 402; TOPP = 360; TOPB = IDB + TB     # least steps of a craft of B; the bounds in the work of a step
def side(p, q):
    (x, y, n), (u, v, m) = p, q; over = lambda a, n, b, m: a < b + m and b < a + n
    if u == x + n and over(y, n, v, m): return 'East'
    if x == u + m and over(y, n, v, m): return 'West'
    if v == y + n and over(x, n, u, m): return 'North'
    if y == v + m and over(x, n, u, m): return 'South'
NB = {i: [(j, side(TILES[i][1:4], TILES[j][1:4])) for j in range(NBL) if j != i and side(TILES[i][1:4], TILES[j][1:4])] for i in range(NBL)}
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
def near4(i): d = {r: j for j, r in NB[i]}; return 'On.four(' + ', '.join(f'Some{{{d[r]}n}}' if r in d else 'None{}' for r in ('East', 'North', 'West', 'South')) + ')'
MP = [('q', 'Nat'), ('y', 'Nat'), ('pP', 'U32'), ('tP', 'Nat')]
MB = [('a', 'Nat'), ('e', 'Nat'), ('pB', 'U32'), ('tB', 'Nat')]
HP = lambda q='q', y='y': f'[0n, 0n, {y}, {q}]'      # what the craft cells hold
HB = lambda a='a', e='e': f'[{a}, 0n, {e}, 0n]'
BELTS = 'LDO'; BARE = ['x0', 'x1']
# belt: block, item, block in front, way, what the machine holds of it, the machine
BLOCK = {'L': (5, 3, 2, 'North', 'q'), 'D': (6, 0, 3, 'West', 'a'), 'O': (7, 1, 10, 'West', None)}
FEEDS = {'L': 0, 'D': 1}
SPEED = {'L': 'On.quick()', 'D': 'On.quick()', 'O': 'On.slow()'}
BACK = {'x0': 8, 'x1': 9}
STILL = [2, 3, 4, 10]; ENDS = [10]       # ENDS: those of them that the order starts with
IDX = {X: BLOCK[X][0] for X in BELTS}
_t = table(18790482, (1,), True); HALF = next(s[0][0] for s, n in _t.items() if n == 1); MOST_OUT = max(_t.values())   # the outlet belt: its item leaves at the next visit
def dec(l): return ', '.join(f'+{n}: {t}' for n, t in l)
MIX = dec(MP + MB); BT = ', '.join(f'+{k}: On.Bt' for k in BELTS); XS = ', '.join(f'+{x}: Nat' for x in BARE)
LISTS = '+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat'
def names(d): return re.findall(r'(?:^|, )\+?(\w+):', d)
def args(d): return ', '.join(names(d))
def cells(**k):
    g = lambda n: k.get(n, n)
    return f"Pl.cells(Pl.Mp{{{', '.join(g(n) for n, _ in MP)}}}, Pl.Mb{{{', '.join(g(n) for n, _ in MB)}}}, {', '.join(g(n) for n in list(BELTS) + BARE)})"
def work(**k):
    g = lambda n: k.get(n, n)
    return cells(**k).replace('Pl.cells(', 'Pl.work(')[:-1] + f", {g('done')}, {g('todo')}, {g('sold')})"
MODS = {'A': 'Arith', 'B': 'Blocks', 'Game': 'Game', 'G': 'GenBlocks', 'L': 'GenLaw', 'Rs': 'GenRecipes', 'Lu': 'Luck', 'M': 'Machine', 'P': 'Ports', 'S': 'AnySupply', 'R': 'Rate', 'T': 'Timing', 'Lw': 'Law',
        'Be': 'ChainBeat', 'Lo': 'ChainBits', 'Ws': 'ChainStore', 'Ti': 'ChainTime', 'Ot': 'ChainOut', 'Wp': F_ + 'Pot', 'Pl': F_ + 'Plant', 'Cs': F_ + 'Steps', 'Co': F_ + 'Order', 'Bp': F_ + 'Loop', 'Bm': F_ + 'Mix', 'Bf': F_ + 'Feed', 'Wh': F_ + 'Whole', 'Ne': F_ + 'Next', 'Ru': F_ + 'Runs', 'St': F_ + 'Start', 'Cl': F_ + 'Close', 'An': F_ + 'Any',
        'Cr': 'PyraCredit', 'Fe': 'PyraFeed', 'Fi': 'PyraFill', 'In': 'PyraIn', 'Li': 'PyraLine', 'On': 'PyraOne', 'Or': 'PyraOrder', 'Ou': 'PyraOut', 'Ps': 'ChainBits', 'Su': 'PyraSums', 'Ta': 'PyraTable', 'Tk': 'PyraTick', 'Tu': 'PyraTurns', 'Ga': 'PyraGate',
        'Bl': 'PyraBelt', 'La': 'PyraLast', 'C': 'GenCopies', 'Up': 'GenUp', 'X': 'GenBest', 'Nu': 'ChainNumbers', 'I': '../Inventory', 'Pn': 'ChainBits', 'Pr': 'ChainBits', 'Pw': 'ChainBits'}
def write(name, note, text, own=None):
    """Fills the arithmetic in, adds the imports that are used and writes model/NAME.bend; own: the alias of the file itself, dropped."""
    text = fill(text)
    for z in ('Ps', 'Pn', 'Pr', 'Pw'): text = re.sub(rf'(?<![\w.]){z}\.(?=[a-zA-Z])', 'Lo.', text)
    if own: text = re.sub(rf'(?<![\w.]){own}\.(?=[a-zA-Z])', '', text)
    used = [a for a in MODS if re.search(rf'(?<![\w.]){a}\.[a-zA-Z]', text)]
    imp = 'import Base\n' + ''.join(sorted(f'import ./{MODS[a]}.bend as {a}\n'.replace('./../', '../') for a in used))
    open(f'{ROOT}/model/{name}.bend', 'w').write(imp + '\n' + ''.join(f'# {l}\n' if l else '#\n' for l in note.strip().split('\n')) + '\n' + text.strip() + '\n'); print(name, text.count('\n'), 'lines')
