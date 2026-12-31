# What the writers of the BlastChain files share: the short machine of the 4x3 (BlastChainPlant.bend).
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(f'{HERE}/../../..')
sys.path.insert(0, f'{HERE}/..')
from fill import fill
MP = [('a', 'Nat'), ('s', 'Nat'), ('c', 'Nat'), ('y', 'Nat'), ('pP', 'U32'), ('tP', 'Nat')]
MB = [('d', 'Nat'), ('e', 'Nat'), ('pB', 'U32'), ('tB', 'Nat')]
BELTS = 'SKLDO'; BARE = ['x0', 'x1', 'x2', 'x3']
# belt: block, item, block in front, way, what the mixer holds of it
BLOCK = {'S': (3, 1, 0, 'South', 's'), 'K': (6, 2, 2, 'East', 'c'), 'L': (7, 0, 2, 'South', 'a'), 'D': (8, 3, 4, 'South', 'd'), 'O': (9, 4, 14, 'East', None)}
SPEED = {'S': 'On.slow()', 'K': 'On.quick()', 'L': 'On.quick()', 'D': 'On.quick()', 'O': 'On.slow()'}
BACK = {'x0': 10, 'x1': 11, 'x2': 12, 'x3': 13}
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
IMPORTS = {}
def write(name, text, own=None):
    """Fills the arithmetic in and writes model/NAME.bend; own: the alias of the file itself, dropped."""
    text = fill(text)
    if own: text = re.sub(rf'(?<![\w.]){own}\.', '', text)
    open(f'{ROOT}/model/{name}.bend', 'w').write(text.rstrip() + '\n'); print(name, text.count('\n'), 'lines')
