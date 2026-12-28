#!/usr/bin/env python3
"""Writes tests/model/law.bend: the filed prints as designs, their legality under
model/Law.bend as kernel checks, and a main that runs one print at six supplies.

usage: prints.py > tests/model/law.bend      (from the repo root)
Blocks marked "outside" in a fixture are left out: model/Blocks.bend puts its own there."""
import glob, importlib.util, json, os
from fractions import Fraction

spec = importlib.util.spec_from_file_location('fixture', 'explore/fable-flow/fixture.py')
F = importlib.util.module_from_spec(spec); spec.loader.exec_module(F)
STEP = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}
CARRY = {'phase-conveyor': 30, 'conveyor': 4}

def size(t): return {'silicon-smelter': 2, 'distributor': 2, 'mass-driver': 3}.get(t['block'], 1)

def print_only(d):
    tiles = [dict(t) for t in d['tiles'] if not t.get('outside')]
    cells = {(t['x'] + i, t['y'] + j) for t in tiles for i in range(size(t)) for j in range(size(t))}
    here = {(t['x'], t['y']) for t in tiles}
    grid = [t for t in tiles if t['block'] == 'power-node']
    for t in tiles:
        if t.get('links'): t['links'] = [p for p in t['links'] if tuple(p) in here]
    def inner(p, side):  # a port may be written on a block outside
        dx, dy = STEP[side]
        for _ in range(4):
            if p in cells: break
            p = (p[0] - dx, p[1] - dy)
        return p
    ins = d.get('print', {}).get('ports') or d['inlets']
    ins = [dict(i, **dict(zip('xy', inner((i['x'], i['y']), i['from'])))) for i in ins]
    outs = [dict(o, **dict(zip('xy', inner((o['x'], o['y']), o['side'])))) for o in d['outlets']]
    assert all((i['x'], i['y']) in cells for i in ins + outs)
    return dict(tiles=tiles, inlets=ins, outlets=outs, nodes=[[grid[0]['x'], grid[0]['y']]])

def rate(r):
    r = Fraction(str(r)) if not isinstance(r, Fraction) else r
    return f'R.Rate{{{r.numerator}n, {r.denominator - 1}n}}'

def carry(p, i):
    b = next(t['block'] for t in p['tiles'] if (t['x'], t['y']) == (i['x'], i['y']))
    return CARRY.get(b, 11)

print('''import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# Written by explore/law/prints.py. The filed prints are legal under
# model/Law.bend; a print with two inlets per item where one is enough is not.
# main runs a print at more supply than it uses: a test, not a proof.
''')
prints = []
for f in ['tests/fixtures/banks/4x2.json'] + sorted(glob.glob('tests/fixtures/banks/tricks/*.json'),
                                                    key=lambda f: int(os.path.basename(f)[1:].split('-')[0])) \
        + ['explore/law/k2-cost126.json', 'explore/law/k2-cost127.json', 'explore/law/k3-cost185.json', 'explore/law/k4-cost277.json', 'explore/law/bridge-end.json', 'explore/law/joined.json']:
    if not os.path.exists(f): continue
    d = json.load(open(f)); name = 'p_' + os.path.basename(f)[:-5].replace('-', '_')
    p = print_only(d); k = sum(t['block'] == 'silicon-smelter' for t in p['tiles'])
    w = Fraction(str(d.get('want', Fraction(3 * k, 2)))); prints.append((name, w, p))
    print(F.design(name, p))
    rich = name == 'p_joined'
    want = 'False' if rich else 'True'
    print(f'def {name}_ask() -> R.Request:\n  R.Request{{{rate(w)}, {rate(Fraction(31) if rich else w)}, {rate(Fraction(31) if rich else 2 * w)}}}\n')
    print(f'def {name}_legal() -> {{L.legal({name}(), {name}_ask()) == {want}{{}} : Bool}}:\n  {{==}}\n')
    if rich: print(f'def {name}_blocks_legal() -> {{B.legal({name}(), {name}_ask()) == True{{}} : Bool}}:\n  {{==}}\n')
print('''def upto(n: Nat, t: V.Tally<B.Live>) -> V.Tally<B.Live>:
  V.count(~B.Live, ~B.beat, n, t)

def fault_of(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def silicon_of(t: V.Tally<B.Live>) -> Nat:
  match t:
    case V.Tally{a, b, c, s}:
      a

def told(+before: Nat, x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{+a, b, c, s}:
      Nat.show(Nat.sub(a, before)) ++ (" " ++ Nat.show(M.ones(fault_of(s))))

def later(+t: V.Tally<B.Live>, +n: Nat) -> String:
  told(silicon_of(t), upto(n, t))

# name, supply, 1 if the law asks for this supply, silicon in n ticks after as many to start, fault
def show(+name: String, +d: B.Design, +rs: +List<R.Rate>, +q: R.Request, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(L.offers(d, rs, q))) ++ (" " ++
    later(upto(n, V.fresh(B.Live, B.init(B.Job{L.supplied(d, rs), t, B.no_luck()}))), n)))))
''')
print('''# A reversed order is an order of the 4x2's site; one that repeats a block is not.
def reversed_order() -> {L.is_order(L.Built{List.reverse(&2, Nat, L.filed_order(B.init(B.job(p_4x2()))))}, B.job(p_4x2())) == True{} : Bool}:
  {==}

def repeated_order() -> {L.is_order(L.Built{[0n, 0n]}, B.job(p_4x2())) == False{} : Bool}:
  {==}

# The law asks for 2 percent more than p_k2_cost126 uses; main shows it stop there.
def asked_126() -> {L.offers(p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost126_ask()) == True{} : Bool}:
  {==}

# Not asked: less than is used, or more than a conveyor carries.
def too_little() -> {L.offers(p_k2_cost126(), [R.Rate{2n, 0n}], p_k2_cost126_ask()) == False{} : Bool}:
  {==}

def too_much() -> {L.offers(p_k2_cost126(), [R.Rate{5n, 0n}], p_k2_cost126_ask()) == False{} : Bool}:
  {==}
''')
TICKS = int(os.environ.get('TICKS', 3600)); only = os.environ.get('ONLY', '').split()
print('def main() -> IO(Unit):\n  do IO<Unit>:')
for name, w, p in prints:
    if only and name not in only: continue
    use = [w * (2 if i['item'] == 'sand' else 1) for i in p['inlets']]
    n = {it: sum(i['item'] == it for i in p['inlets']) for it in ('coal', 'sand')}
    use = [u / n[i['item']] for u, i in zip(use, p['inlets'])]
    top = [Fraction(carry(p, i)) for i in p['inlets']]
    coal = [i['item'] == 'coal' for i in p['inlets']]
    cases = {'x1': use, 'x1.02': [min(u * Fraction(51, 50), t) for u, t in zip(use, top)],
             'x1.2': [min(u * Fraction(6, 5), t) for u, t in zip(use, top)],
             'coal-max': [t if c else u for u, t, c in zip(use, top, coal)],
             'sand-max': [u if c else t for u, t, c in zip(use, top, coal)], 'both-max': top}
    for c, rs in cases.items():
        for t in ('Nominal', 'Float'):
            print(f'    show("{name} {c} {t} want {TICKS * w // 60}", {name}(), [{", ".join(map(rate, rs))}], {name}_ask(), M.{t}{{}}, {TICKS}n)')
