"""port.py for the files that speak of the spots of AutoSpot: Melt is Make with a list for what it holds, Tail has a side,
the spots are in GenAutoCert (C.) and the numbers of a phase conveyor in GenPhaseLag (Lg.). What needs a thought is left.

  python3 explore/genphase/autoport.py FILE.bend [Old=New ...] > model/GenFILE.bend     Old=New: modules renamed too
"""
import re
import sys
from pathlib import Path
from port import port

MODULES = [(m, 'Gen' + m) for m in ('AutoSpot', 'AutoTally', 'AutoTies', 'AutoList', 'AutoState', 'AutoPut', 'AutoStep', 'AutoCount',
                                       'AutoFire', 'AutoGoes', 'AutoEnd', 'AutoSell', 'AutoFuel', 'AutoDrop', 'AutoLand', 'AutoGear', 'AutoEntry', 'Moves', 'Luck', 'PhaseEnd', 'PhaseLink')]


READ = 'step_index Found good_get plain_oven track_plain end_plain lazy_plain fit_plain Twin twin_of queue_twin good_flip r_g under_low under_none'


def names(file):
    t = (Path(__file__).parent.parent.parent / 'model' / file).read_text()
    return {n for m in re.findall(r'(?m)^(?:def|law) ([\w.]+)|^type (\w+)|^  ([A-Z]\w*)\{', t) for n in m if n}


def moved(text, old, new, alias, spot=()):
    """What the file `new` restates of `old` is taken from there, the names in spot from GenAutoSpot."""
    m = re.search(rf'import \./{old}\.bend as (\w+)\n', text)
    if not m: return text
    for ns, a in ((spot, 'Sp'), (names(new + '.bend'), alias)):
        if ns: text = re.sub(rf'(?<![\w.]){m[1]}\.(%s)\b' % '|'.join(sorted(map(re.escape, ns), key=len, reverse=True)), rf'{a}.\1', text)
    if re.search(rf'(?<![\w.]){alias}\.', text): text = text.replace(m[0], m[0] + f'import ./{new}.bend as {alias}\n')
    return text if re.search(rf'(?<![\w.]){m[1]}\.', text) else text.replace(m[0], '')


def spots(text):
    N = r'(\+?[\w.]+(?:\{\})?)'
    text = re.sub(r'\bSp\.(Head|Drain|Link|Tail|Idle|Rest|Spot)\b', r'C.\1', text)
    text = moved(moved(text, 'Drift', 'GenDrift', 'Gd', ('Row', 'Item', 'lowest')), 'Enter', 'GenEnter', 'Gn')
    text = re.sub(r'\bSp\.(apart|whole|half|room|speed|togo_none)\b', r'C.\1', text)
    text = re.sub(r'\bPl\.door_way\b', 'D.way_of', text)
    text = re.sub(r'\bSp\.(lag|lag_of|is_full)\b', r'Lg.\1', text)
    text = re.sub(r'\bSp\.Melt\{' + ', '.join([N] * 9) + r'\}', r'C.Make{\1, \2, \3, \4, \5, \8, \9}', text)
    # coal, sand and silicon of a smelter: one list
    for v in ('+', ''): text = text.replace(f'{v}coal, {v}sand, {v}made', v + 'held')
    text = re.sub(r'\+coal: M?\.?Nat, \+sand: Nat, \+made: Nat', '+held: +List<Nat>', text)
    text = text.replace('  for +coal: Nat\n  for +sand: Nat\n  for +made: Nat\n', '  for +held: +List<Nat>\n')
    text = text.replace('La.more_coal(item, coal), La.more_sand(item, sand), made', 'G.more_at(held, item)').replace('Sp.Melts(', 'Sp.Makes(')
    text = re.sub(r'\bSp\.Melt\{', 'C.Make{', text)
    text = re.sub(r'(\bC\.Make\{[^}\n]*?)\bcoal\b', r'\1held', text)
    text = text.replace('G.Smelt{', 'G.Craft{Sp.r_mk(r), ')
    text = re.sub(r'\bC\.Tail\{' + ', '.join([N] * 6) + r'\}', r'C.Tail{\1, \2, \3, \4, \5, \6, \6s}', text)
    text = re.sub(r'\bPl\.(kind|kinds_of)\b', r'In.\1', text)
    text = re.sub(r'\bPl\.Plan\b', 'Ok.Plan', text)
    text = re.sub(r'\bPl\.(p_kinds|p_outs|p_k)\b', r'S.\1', text)
    text = re.sub(r'\bSp\.(%s)\b' % READ.replace(' ', '|'), r'Rd.\1', text)
    text = re.sub(r'\bS\.(nap|naps|Size)\b', r'In.\1', text)
    text = re.sub(r'Sp\.oven_part\(Sp\.r_t\((\w+|S\.h_r\(\w+\))\), ', r'Sp.oven_part(Sp.r_t(\1), Sp.r_mk(\1), ', text)
    text = text.replace('Sp.is_melt', 'Sp.is_craft')
    return text


def autoport(text, ren=()):
    text = spots(port(text, [*MODULES, *ren]))
    text = re.sub(r'import \./AutoPlan\.bend as Pl\n', '' if 'Pl.' not in text.replace('as Pl', '') else r'\g<0>', text)
    new = ''.join(f'import ./{f}.bend as {a}\n' for f, a in (('GenAutoCert', 'C'), ('GenAutoDoor', 'D'), ('GenAutoSpot', 'Sp'), ('GenAutoInv', 'In'), ('GenAutoOk', 'Ok'), ('GenBlocks', 'G'),
                                                             ('GenAutoRead', 'Rd'), ('GenPhaseLag', 'Lg')) if re.search(rf'(?<![\w.]){a}\.', text) and f'./{f}.bend' not in text)
    text = re.sub(r'(import \./Arith\.bend as A\n)', r'\1' + new, text, count=1)
    return re.sub(r'import \./\w+\.bend as (\w+)\n', lambda m: m[0] if re.search(rf'(?<![\w.]){m[1]}\.', text.replace(m[0], '')) else '', text)


if __name__ == '__main__':
    print(autoport(Path(sys.argv[1]).read_text(), [a.split('=') for a in sys.argv[2:]]), end='')
