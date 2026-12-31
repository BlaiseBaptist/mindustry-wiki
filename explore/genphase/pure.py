"""python3 explore/genphase/pure.py DIR: writes model/GenPhaseLag.bend: all laws of AutoNight, AutoMorn, AutoHop, AutoExit and
AutoIntake in DIR (model/ of claude/bend2-auto) that name no spot, block or item: they hold for any recipe as they are."""
import re, sys
from pathlib import Path
from port import ROOT
D = Path(sys.argv[1])
OK = {'A', 'M', 'T', 'St', 'Arr', 'Nat', 'Bool', 'List', 'Equal', 'Empty', 'Maybe'}
def items(f):
    s = (D / f'{f}.bend').read_text()
    imps = dict((a, m) for m, a in re.findall(r'^import \./(\w+)\.bend as (\w+)', s, re.M))
    out, notes = [], []
    for part in re.split(r'\n\n+', s):
        ls = part.split('\n')
        while ls and ls[0].startswith('#'): ls = ls[1:]
        for m in re.finditer(r'(?ms)^(def|law) ([\w.]+)[:(].*?(?=^(?:def|law) |\Z)', '\n'.join(ls)):
            note = [l for l in part.split('\n')[:len(part.split('\n')) - len(ls)] if not l.startswith('# --')]
            out.append((m[1], m[2], ('\n'.join(note) + '\n' if note and m.start() == 0 else '') + m[0].rstrip()))
    return imps, out
sp = items('AutoSpot')[1]
got = [t for k, n, t in sp if n in ('lag', 'lag_of', 'is_full')]
have = {'lag', 'lag_of', 'is_full'}
for f in ('AutoNight', 'AutoMorn', 'AutoHop', 'AutoExit', 'AutoIntake'):
    imps, its = items(f)
    its = [(k, n, re.sub(r'\bSp\.(lag|lag_of|is_full)\b', r'\1', t)) for k, n, t in its]
    names = {n for k, n, t in its}
    bad = set()
    while True:
        new = {n for k, n, t in its if n not in bad and (
            {a for a in re.findall(r'(?<![\w.])([A-Z]\w*)\.', re.sub(r'#.*', '', t))} - OK or
            any(x in bad for x in re.findall(r'(?<![\w.])([a-zA-Z_]\w*)(?=\()', t)))}
        if not new: break
        bad |= new
    for k, n, t in its:
        if n in bad or n in have and k == 'def' and not any(x == n and y == 'law' for y, x, _ in its): continue
        got.append(t); have.add(n)
HEAD = '''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# How many of the next items an inlet on a phase conveyor may refuse (lag), and what follows for the credit of its line:
# all laws of AutoNight, AutoMorn, AutoHop, AutoExit and AutoIntake that name no block and no item, so they hold for any
# recipe. Collected by explore/genphase/pure.py. q: what an item is worth, owed: what a tick asks, h and g: credits.

'''
(ROOT / 'model/GenPhaseLag.bend').write_text(HEAD + '\n\n'.join(got) + '\n')
print(len(got), sorted(have))
