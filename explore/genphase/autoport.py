"""port.py for the files that speak of the spots of AutoSpot: Melt is Make with a list for what it holds, Tail has a side,
the spots are in GenAutoCert (C.) and the numbers of a phase conveyor in GenPhaseLag (Lg.). What needs a thought is left.

  python3 explore/genphase/autoport.py FILE.bend [Old=New ...] > model/GenFILE.bend     Old=New: modules renamed too
"""
import re
import sys
from pathlib import Path
from port import port

MODULES = [(m, 'Gen' + m) for m in ('AutoSpot', 'AutoTally', 'AutoTies', 'Moves', 'Luck', 'PhaseEnd', 'PhaseLink')]


def spots(text):
    N = r'(\+?[\w.]+(?:\{\})?)'
    text = re.sub(r'\bSp\.(Head|Drain|Link|Tail|Idle|Rest|Spot)\b', r'C.\1', text)
    text = re.sub(r'\bSp\.(lag|lag_of|is_full)\b', r'Lg.\1', text)
    text = re.sub(r'\bSp\.Melt\{' + ', '.join([N] * 9) + r'\}', r'C.Make{\1, \2, \3, \4, \5, \8, \9}', text)
    text = re.sub(r'\bC\.Tail\{' + ', '.join([N] * 6) + r'\}', r'C.Tail{\1, \2, \3, \4, \5, \6, \6s}', text)
    text = text.replace('Sp.is_melt', 'Sp.is_craft')
    return text


def autoport(text, ren=()):
    text = spots(port(text, [*MODULES, *ren]))
    new = 'import ./GenAutoCert.bend as C\n' + ('import ./GenPhaseLag.bend as Lg\n' if 'Lg.' in text else '')
    return re.sub(r'(import \./Arith\.bend as A\n)', r'\1' + new, text, count=1)


if __name__ == '__main__':
    print(autoport(Path(sys.argv[1]).read_text(), [a.split('=') for a in sys.argv[2:]]), end='')
