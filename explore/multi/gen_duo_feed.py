#!/usr/bin/env python3
"""Writes src/MultiDuoFeed.bend: the rounds of the three feeds of the 6x4 with two crucibles, from the multi-press's one feed (src/MultiFeed.bend)."""
import os, re
from gen_duo_five import five
H = os.path.dirname(os.path.abspath(__file__))
s = five(open(f'{H}/src/MultiFeed.bend').read())
s = s[s.index('def gives.at('):s.index('# ---- The feed of block 1 ----')]
NM = {8: 'S', 9: 'C', 10: 'Y'}
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiDuoOne.bend as D
import ./MultiDuoRounds.bend as Fe
import ./MultiOne.bend as On
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# What the outside brings to the 6x4 with two crucibles at the start of a tick: the
# rounds of its feeds for sand (belt 8), coal (9) and pyratite (10). The same for
# each as MultiFeed.bend; written by explore/multi/gen_duo_feed.py.
''']
def belts(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
LOCAL = ['gives.at', 'ripe', 'stuck', 'same', 'End', 'step', 'rounds.at']
GEN = ['belt_of', 'level_of', 'count_of', 'went_on', 'level_one', 'push_count', 'push_five', 'Rises', 'room_more', 'no_room', 'wakes', 'woke', 'more', 'open', 'went', 'Went', 'Fr']
for k, sup, item, d in ((8, 11, 0, 'South'), (9, 12, 1, 'North'), (10, 13, 3, 'North')):
    t = s
    # the state in short form
    def work(m): return m
    out, i = '', 0
    while True:
        j = t.find('On.work(a, p, tn, ', i)
        if j < 0: out += t[i:]; break
        out += t[i:j]; p = j + len('On.work(a, p, tn, '); q, dep = p, 0
        while t[q] != ',' or dep:
            dep += (t[q] in '({[') - (t[q] in ')}]'); q += 1
        assert t[q:q + 7] == ', O, z,', t[q:q + 30]
        out += f'D.work(m, mb, O, Q, {belts(k, t[p:q])}, z0, z1, z3,'; i = q + 7
    t = out
    oth = [NM[i] for i in NM if i != k]
    t = t.replace('+a: Nat, +p: U32, +tn: Nat, +O: On.Bt, +z: Nat', '+m: Cu.Kt, +mb: Cu.Kt, ' + ', '.join(f'+{x}: On.Bt' for x in oth) + ', +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat')
    t = t.replace('a, p, tn, O, z', 'm, mb, ' + ', '.join(oth) + ', O, Q, z0, z1, z3')
    t = t.replace('+codes: +List<Nat>', '+na: +List<Nat>, +nb: +List<Nat>').replace('codes', 'na, nb')
    # the count of rounds is called m in the original
    t = re.sub(r'\bm: Nat\b', 'mm: Nat', t); t = t.replace('match m:', 'match mm:').replace('match m ok:', 'match mm ok:').replace('G.fill.go(m,', 'G.fill.go(mm,').replace('End(m,', 'End(mm,').replace('End(1n+m,', 'End(1n+mm,').replace('Nat.add(m, Li', 'Nat.add(mm, Li').replace('stuck(m,', 'stuck(mm,').replace('case +m False', 'case +mm False')
    t = t.replace('Some{3n}', f'Some{{{k}n}}').replace('Game.South{}', f'Game.{d}{{}}').replace('B.supply(5n), 1n,', f'B.supply({sup}n), {item}n,').replace(f'5n, 1n, 1n,', f'{sup}n, 1n, {item}n,')
    t = t.replace('Li.load(1n,', f'Li.load({item}n,').replace('True{}, ' + f'Li.load({item}n, b), 1n, 0', 'True{}, ' + f'Li.load({item}n, b), {item}n, 0').replace('Li.enter(b, 1n,', f'Li.enter(b, {item}n,')
    t = re.sub(r', 3n, (M\.wake|todo)', rf', {k}n, \1', t).replace('wakes(k, n, 3n, todo)', f'wakes(k, n, {k}n, todo)').replace('Se.parts(', 'D.parts(')
    for g in GEN: t = re.sub(rf'(?<![\w.]){g}(?=[({{])', f'Fe.{g}', t)
    t = re.sub(r'([:(] ?)Fr\b', r'\1Fe.Fr', t); t = t.replace('&2, Fr,', '&2, Fe.Fr,').replace('case Fr', 'case Fe.Fr')
    for g in LOCAL: t = re.sub(rf'(?<![\w.]){re.escape(g)}\(', f'{g}_{k}(' if '.' not in g else f'{g.split(".")[0]}_{k}.at(', t)
    o.append(f'# ---- Belt {k} ----\n'); o.append(t)
open(f'{H}/src/MultiDuoFeed.bend', 'w').write('\n'.join(o))
