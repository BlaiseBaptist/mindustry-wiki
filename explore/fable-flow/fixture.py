#!/usr/bin/env python3
"""Turns a print fixture (tests/fixtures/banks/**/*.json) into a Bend design for model/Blocks.bend.

usage: fixture.py NAME FILE.json          prints `def NAME() -> B.Design`
       fixture.py --trace N NAME FILE.json  prints a whole program that lists the totals of N ticks

Every tile of the file is placed, the outside belts too, and the ports are the file's.
"""
import json
import sys
from fractions import Fraction

BLOCKS = {
    'silicon-smelter': 'Smelter', 'power-node': 'Node', 'conveyor': 'Conveyor', 'titanium-conveyor': 'Titanium',
    'armored-conveyor': 'Armored', 'plastanium-conveyor': 'Plastanium', 'junction': 'Junction',
    'bridge-conveyor': 'Bridge', 'phase-conveyor': 'Phase', 'sorter': 'Sorter', 'inverted-sorter': 'Inverted',
    'router': 'Router', 'distributor': 'Distributor', 'overflow-gate': 'Overflow', 'underflow-gate': 'Underflow',
    'unloader': 'Unloader', 'mass-driver': 'Driver',
}
ROTS = ['East', 'North', 'West', 'South']
SIDES = {'east': 'East', 'north': 'North', 'west': 'West', 'south': 'South'}
ITEMS = {'sand': 'Sand', 'coal': 'Coal', 'silicon': 'Silicon'}


def design(name, d):
    tiles = d['tiles']
    x0 = min(t['x'] for t in tiles)
    y0 = min(t['y'] for t in tiles)
    size = lambda t: 2 if t['block'] == 'silicon-smelter' or t['block'] == 'distributor' else 3 if t['block'] == 'mass-driver' else 1
    width = max(t['x'] + size(t) for t in tiles) - x0
    height = max(t['y'] + size(t) for t in tiles) - y0
    link = lambda p: f'Game.Link{{{p[0] - x0}n, {p[1] - y0}n}}'
    rows = []
    for t in tiles:
        item = f"Some{{M.{ITEMS[t['item']]}{{}}}}" if t.get('item') else 'None{}'
        to = f"Some{{{link(t['to'])}}}" if t.get('to') else 'None{}'
        links = '[' + ', '.join(link(p) for p in t.get('links') or []) + ']'
        rows.append(f"      B.Tile{{B.{BLOCKS[t['block']]}{{}}, {t['x'] - x0}n, {t['y'] - y0}n, "
                    f"Game.{ROTS[t.get('rot', 0)]}{{}}, {item}, {to}, {links}}}")
    ins = []
    for i in d.get('inlets', []):
        r = Fraction(str(i['rate']))
        ins.append(f"P.Inlet{{{i['x'] - x0}n, {i['y'] - y0}n, Game.{SIDES[i['from']]}{{}}, M.{ITEMS[i['item']]}{{}}, "
                   f"R.Rate{{{r.numerator}n, {r.denominator - 1}n}}}}")
    outs = [f"P.Outlet{{{o['x'] - x0}n, {o['y'] - y0}n, Game.{SIDES[o['side']]}{{}}}}" for o in d.get('outlets', [])]
    grid = [link(p) for p in d.get('nodes', [])[:1]]  # the grid connects to the first
    return (f"def {name}() -> B.Design:\n  B.Design{{B.Layout{{{width}n, {height}n, [\n" + ',\n'.join(rows) + "]},\n"
            + "    [" + ',\n     '.join(ins) + "],\n    [" + ',\n     '.join(outs) + "],\n    [" + ', '.join(grid) + "]}\n")


HEAD = '''import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

'''

TRACE = '''
def line(t: Nat, x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{a, b, c, s}:
      Nat.show(t) ++ ":" ++ Nat.show(a) ++ "/" ++ Nat.show(b) ++ "/" ++ Nat.show(c)

def loop(n: Nat, +t: Nat, +x: V.Tally<B.Live>) -> IO(Unit):
  match n:
    case 0n:
      IO.print(line(t, x))
    case 1n+p:
      do IO<Unit>:
        IO.print(line(t, x))
        loop(p, 1n+t, V.count(~B.Live, ~B.beat, 1n, x))

def main() -> IO(Unit):
  loop(%dn, 0n, V.fresh(B.Live, B.init(B.Job{%s(), M.%s{}, B.no_luck()})))
'''

if __name__ == '__main__':
    args = sys.argv[1:]
    if args[0] == '--trace':
        ticks, timing, name, path = int(args[1]), args[2], args[3], args[4]
        print(HEAD + design(name, json.load(open(path))) + TRACE % (ticks, name, timing))
    else:
        print(design(args[0], json.load(open(args[1]))))
