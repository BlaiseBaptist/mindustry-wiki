"""port.py for the files that speak of the spots of AutoSpot: Melt is Make with a list for what it holds, Tail has a side,
the spots are in GenAutoCert (C.) and the numbers of a phase conveyor in GenPhaseLag (Lg.). What needs a thought is left.

  python3 explore/genphase/autoport.py FILE.bend [Old=New ...] > model/GenFILE.bend     Old=New: modules renamed too
"""
import re
import sys
from pathlib import Path
from port import port

MODULES = [(m, 'Gen' + m) for m in ('AutoSpot', 'AutoTally', 'AutoTies', 'AutoList', 'AutoState', 'AutoPut', 'AutoStep', 'AutoCount',
                                       'AutoFire', 'AutoGoes', 'AutoEnd', 'AutoSell', 'AutoFuel', 'AutoDrop', 'AutoLand', 'Moves', 'Luck', 'PhaseEnd', 'PhaseLink')]


READ = 'step_index Found good_get plain_oven track_plain end_plain lazy_plain fit_plain Twin twin_of queue_twin good_flip belt_cell r_g under_low under_none'
SUMS = ('sum_set sum_up sum_dn drop_same sum_same seen get_set get_other seen_s for_outlets seen_val seen_same open_other open_at open_same '
        'outlet_as owes_same s_same told_seen told_same outlets_same')


def spots(text):
    N = r'(\+?[\w.]+(?:\{\})?)'
    text = re.sub(r'\bSp\.(Head|Drain|Link|Tail|Idle|Rest|Spot)\b', r'C.\1', text)
    text = re.sub(r'\bSp\.(lag|lag_of|is_full)\b', r'Lg.\1', text)
    text = re.sub(r'\bSp\.Melt\{' + ', '.join([N] * 9) + r'\}', r'C.Make{\1, \2, \3, \4, \5, \8, \9}', text)
    text = re.sub(r'\bC\.Tail\{' + ', '.join([N] * 6) + r'\}', r'C.Tail{\1, \2, \3, \4, \5, \6, \6s}', text)
    text = re.sub(r'\bPl\.(kind|kinds_of)\b', r'In.\1', text)
    text = re.sub(r'\bPl\.Plan\b', 'Ok.Plan', text)
    text = re.sub(r'\bPl\.(p_kinds|p_outs|p_k)\b', r'S.\1', text)
    text = re.sub(r'\bSp\.(%s)\b' % READ.replace(' ', '|'), r'Rd.\1', text)
    text = re.sub(r'\bTa\.(%s)\b' % SUMS.replace(' ', '|'), r'Ss.\1', text)
    text = re.sub(r'\bS\.(nap|naps|Size)\b', r'In.\1', text)
    text = re.sub(r'Sp\.oven_part\(Sp\.r_t\((\w+|S\.h_r\(\w+\))\), ', r'Sp.oven_part(Sp.r_t(\1), Sp.r_mk(\1), ', text)
    text = text.replace('Sp.is_melt', 'Sp.is_craft')
    return text


def autoport(text, ren=()):
    text = spots(port(text, [*MODULES, *ren]))
    text = re.sub(r'import \./AutoPlan\.bend as Pl\n', '' if 'Pl.' not in text.replace('as Pl', '') else r'\g<0>', text)
    new = ''.join(f'import ./{f}.bend as {a}\n' for f, a in (('GenAutoCert', 'C'), ('GenAutoInv', 'In'), ('GenAutoOk', 'Ok'), ('GenBlocks', 'G'),
                                                             ('GenAutoRead', 'Rd'), ('GenAutoSum', 'Ss'), ('GenPhaseLag', 'Lg')) if re.search(rf'(?<![\w.]){a}\.', text) and f'./{f}.bend' not in text)
    return re.sub(r'(import \./Arith\.bend as A\n)', r'\1' + new, text, count=1)


if __name__ == '__main__':
    print(autoport(Path(sys.argv[1]).read_text(), [a.split('=') for a in sys.argv[2:]]), end='')
