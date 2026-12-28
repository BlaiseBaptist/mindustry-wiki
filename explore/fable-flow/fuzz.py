#!/usr/bin/env python3
"""Compares model/Blocks.bend with explore/sim2 on random sites.

usage: fuzz.py BEND TIMING(Nominal|Float) CASES.jsonl
Each line of CASES is one site as a scratch tool on explore/sim2 writes it (its `cases::random`):
the placed buildings, the feeds, the grid's nodes, every building's neighbours, and what every
building holds after each tick. The site is given to Blocks.plant_of and Blocks.start as it is.
"""
import json
import os
import subprocess
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fixture  # noqa: E402

ITEMS = ['Sand', 'Coal', 'Silicon']
SHIFT = 16
NAMES = dict(fixture.BLOCKS, **{'item-void': 'Void'})


def site(c):
    link = lambda p: f'Game.Link{{{p[0] + SHIFT}n, {p[1] + SHIFT}n}}'
    rows = []
    for t in c['places']:
        item = f"Some{{M.{ITEMS[t['item']]}{{}}}}" if t['item'] is not None else 'None{}'
        to = f"Some{{{link(t['to'])}}}" if t['to'] else 'None{}'
        links = '[' + ', '.join(link(p) for p in t['links'] or []) + ']'
        rows.append(f"      B.Tile{{B.{NAMES[t['block']]}{{}}, {t['x'] + SHIFT}n, {t['y'] + SHIFT}n, "
                    f"Game.{fixture.ROTS[t['rot']]}{{}}, {item}, {to}, {links}}}")
    feeds = []
    for f in c['feeds']:
        r = Fraction(str(f['rate'])) / 60
        feeds.append(f"B.Feed{{Some{{{f['entry']}n}}, Game.{fixture.ROTS[c['places'][f['back']]['rot']]}{{}}, {f['back']}n, "
                     f"M.{ITEMS[f['item']]}{{}}, R.Rate{{{r.numerator}n, {r.denominator - 1}n}}}}")
    grid = ', '.join(f'{g}n' for g in c['grid'])
    return ("def fx() -> B.Site:\n  B.Site{[\n" + ',\n'.join(rows) + "],\n    [" + ',\n     '.join(feeds)
            + f"],\n    [{grid}], Nil{{}}}}\n")


def program(c, timing):
    ticks = len(c['holds']) - 1
    main = fixture.HOLDS.split('def main()')[0] + f'''def main() -> IO(Unit):
  loop({ticks}n, 0n, V.fresh(B.Live, B.Live{{B.plant_of(fx(), M.{timing}{{}}, {fixture.luck(c['near'])}),
    B.start(fx(), {fixture.luck(c['near'])}, False{{}})}}))
'''
    return fixture.HEAD + site(c) + main


if __name__ == '__main__':
    bend, timing, path = sys.argv[1:4]
    here = os.path.dirname(os.path.abspath(__file__))
    gen = os.path.join(here, 'gen_fuzz.bend')
    same = differ = 0
    for line in open(path):
        c = json.loads(line)
        open(gen, 'w').write(program(c, timing))
        out = subprocess.run([bend, gen], capture_output=True, text=True).stdout.split('\n')
        blocks = sorted({t['block'] for t in c['places']})
        for mine, theirs in zip(out, c['holds']):
            if mine.split() != theirs.split():
                a, b = mine.split(), theirs.split()
                where = [(k - 1, c['places'][k - 1]['block'], a[k], b[k]) for k in range(1, min(len(a), len(b))) if a[k] != b[k]]
                print(f"seed {c['seed']}: DIFFERENT at tick {b[0]}: {where[:4]} {mine[:80] if len(a) != len(b) else ''}")
                differ += 1
                break
        else:
            same += 1
        os.remove(gen)
    print(f'{same} sites equal at every tick, {differ} different')
