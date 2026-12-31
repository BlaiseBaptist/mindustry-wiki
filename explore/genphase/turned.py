"""Writes tests/model/gen-auto-phase.bend: GenAutoOk.ok on prints with a phase conveyor at an inlet, its link coming from
each of the four sides, and certificates that must not pass.   python3 explore/genphase/turned.py > tests/model/gen-auto-phase.bend"""
import copy, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent / 'genauto'))
from classify import load, SIZE
from cert import HEAD, text
SIDE = ['east', 'north', 'west', 'south']


def turn(d):
    """A quarter turn to the left."""
    d = copy.deepcopy(d)
    at = {(t['x'] + a, t['y'] + b): (t['x'], t['y']) for t in d['tiles'] for a in range(SIZE.get(t['block'], 1)) for b in range(SIZE.get(t['block'], 1))}
    size = {(t['x'], t['y']): SIZE.get(t['block'], 1) for t in d['tiles']}
    spot = lambda x, y, n=1: (12 - y - n, x)
    link = lambda l: list(spot(*l, size.get(tuple(l), 1)))
    for t in d['tiles']:
        t['x'], t['y'] = spot(t['x'], t['y'], size[t['x'], t['y']]); t['rot'] = ((t.get('rot') or 0) + 1) % 4
        if t.get('links'): t['links'] = [link(l) for l in t['links']]
        if t.get('to'): t['to'] = link(t['to'])
    if d.get('nodes'): d['nodes'] = [link(l) for l in d['nodes']]
    for q, k in [(i, 'from') for i in d['inlets']] + [(o, 'side') for o in d['outlets']]:
        q['x'], q['y'] = spot(q['x'], q['y']); q[k] = SIDE[(SIDE.index(q[k]) + 1) % 4]
    return d


bank = {n: d for _, n, d in load(['blast/k4-6x4', 'tricks/k4-6x4-cost277'])}
print(HEAD + '''
# GenAutoOk.ok on prints with a phase conveyor at an inlet, worked out by the kernel. Written by explore/genphase/turned.py.
''')
d = bank['blast/k4-6x4']; good = None
for name in ('south', 'east', 'north', 'west'):
    rec, t = text(name, d); print(t); good = good or t
    print(f'def ok_{name}() -> M.Yes(Ok.ok(Rs.{rec}(), {name}(), cert_{name}())):\n  {{==}}\n'); d = turn(d)
rec2, t = text('silicon4', bank['tricks/k4-6x4-cost277']); print(t); print(f'def ok_silicon4() -> M.Yes(Ok.ok(Rs.{rec2}(), silicon4(), cert_silicon4())):\n  {{==}}\n')
cert = good[good.index('  C.Cert{'):].rstrip()
print('# ---- Not ok: the first print with one thing wrong ----\n')
tail, link = 'C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.South{}}', 'C.Link{False{}, 2n, 0n, False{}, False{}, 5n}'
for name, why, a, b in [
        ('side', 'the link comes from another side', tail, tail.replace('South', 'North')),
        ('item', 'the end is for the other item', tail, tail.replace('2n', '0n', 1)),
        ('from', 'the end names another block', tail, tail.replace('11n', '4n')),
        ('far', 'the link names another block', link, link.replace('5n', '4n')),
        ('kind', 'the end is said to do nothing', tail, 'C.Idle{False{}}'),
        ('lone', 'the line is said to be the end alone', 'C.Line{2n, [11n, 5n], C.Thru{5n}}', 'C.Line{2n, [5n], C.Thru{5n}}'),
        ('belt', 'the line is said to start with a belt', 'C.Line{2n, [11n, 5n], C.Thru{5n}}', 'C.Line{2n, [11n], C.Onto{True{}}}')]:
    assert cert.count(a) == 1, name
    print(f'# {why}\ndef no_{name}() -> M.No(Ok.ok(Rs.{rec}(), south(), {cert.replace(a, b).strip()})):\n  {{==}}\n')
# Without a feed for the node the print has no power.
bad = good.replace('def south()', 'def dark()').replace(', [Game.Link{0n, 3n}]}}', ', []}}')
assert bad != good
print('# the node has no power from outside\n' + bad[:bad.index('def cert_')] + f'def no_dark() -> M.No(Ok.ok(Rs.{rec}(), dark(), cert_south())):\n  {{==}}')
