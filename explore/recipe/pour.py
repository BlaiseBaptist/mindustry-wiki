"""Writes model/GenPour.bend: the law for recipes whose goal is a liquid. The hand-written part is parts/pour.bend; the
proofs about copies are those of GenCopies.bend and GenWet.bend with other names."""
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent.parent
COPIES, WET = [(ROOT / 'model' / f).read_text() for f in ('GenCopies.bend', 'GenWet.bend')]


def block(text, name):
    i = text.index(f'\ndef {name}(') + 1
    return text[i:text.index('\n\n', i) + 1].rstrip() + '\n'


def outer(text, names, prefix):
    for n in names:
        text = re.sub(rf'(?<![\w.]){n}\(', f'{prefix}.{n}(', text)
    return text


defs = re.findall(r'^def (\w+)\(', COPIES, re.M)
mine = {'legal_copies', 'offered', 'keeps_go', 'keeps_copies', 'Core'}
out = [(Path(__file__).parent / 'parts/pour.bend').read_text().rstrip() + '\n', '# ---- Copies, as in GenCopies ----\n']
for n in ('legal_copies', 'offered', 'keeps_go', 'keeps_copies'):
    b = outer(block(COPIES, n), [d for d in defs if d not in mine], 'C')
    b = re.sub(r'\bUp\.AnyUp\b', 'AnyPour', b)
    b = b.replace('C.Placed(', 'C.Placed(').replace('L.legal(', 'legal(').replace('L.ports_ok(', 'ports_ok(').replace('L.holds(', 'holds(')
    b = b.replace('B.some_outlet(outs)', 'Bool.not(B.some_outlet(outs))')
    # Only the start under Float is in the law.
    b = b.replace('L.Steady(', 'Flows(')
    b = re.sub(r'(?:L\.start\(G\.Job\{rec, [^\n]*?, M\.Nominal\{\}, l\}\)|Up\.begin\(rec, p, cs, M\.Nominal\{\}, l\)),\s*', '', b)
    b = b.replace('C.shared_steady(rec, w, j,', 'shared_flow(G.toils_of(rec), rec, w, j,')
    out.append(b)
tail = (Path(__file__).parent / 'parts/pour_best.bend').read_text()
wells = lambda s: re.sub(r'W\.works\(', 'works(', re.sub(r'W\.Wet\b', 'Well', s))
law = WET[WET.index('law floor:'):WET.index('# ---- Copies of a print')]
tail = tail.replace('FLOOR\n', wells(block(WET, 'floor_go') + '\n' + law.rstrip() + '\n\n')).replace('LOWER\n', wells(block(WET, 'lower_floor')) + '\n')
out.append('def Yes(b: Bool) -> Data:\n  {b == True{} : Bool}\n')
# Total cost: GenWet's text about wells.
cost = WET[WET.index('def Cheapest('):]
cost = wells(cost)
out.append(tail.rstrip() + '\n\n' + cost.rstrip())
(ROOT / 'model/GenPour.bend').write_text('\n'.join(out) + '\n')
