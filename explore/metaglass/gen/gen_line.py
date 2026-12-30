#!/usr/bin/env python3
"""Writes model/KilnLine.bend: the schedule of an inlet belt of the 4x2 (one item each 30 ticks) and its feed.
line.py, lists.py and feed.py are those of FourRuns.bend with the kiln's numbers, the feed's templates those of OneAny.bend."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); MODEL = os.path.join(ROOT, 'model')
import const, line, feed
from share import share
from linarith import lin
const.start('kl')
HEAD = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./FourRuns.bend as F
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The inlet belts of the 4x2 with one kiln: when the items on a belt and the next
# one from outside must be there (Sch30), what an inlet still has to bring (K30),
# and that a visit and a feed keep both. A kiln takes one lead and one sand each
# 30 ticks, so both belts have the same schedule. Written by
# explore/metaglass/gen/gen_line.py after FourRuns.bend and OneAny.bend, from
# which what doesn't depend on the maker is taken.

# ---- Numbers ----

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}
# ---- How far an item is from the end of its belt ----

'''
def fill(t):
    def one(m):
        parts = [p.strip() for p in m.group(1).split('|||')]; hy = []; at = {}
        for p in parts[1:]:
            if '::' in p: c, e = p.split('::', 1); hy.append((c.strip(), e.strip()))
            else: k, v = p.split(':=', 1); at[k.strip()] = v.strip()
        return lin(parts[0], hy, at)
    return re.sub(r'@lin\{\{(.*?)\}\}', one, t, flags=re.S)
def read(n): return open(os.path.join(HERE, n)).read()
def drop(t, name):
    a = t.index('\ndef %s(' % name) + 1; c = t.rfind('\n\n', 0, a) + 2; b = t.find('\n\n', a); b = len(t) if b < 0 else b + 2
    return t[:c] + t[b:]
fd = feed.feed(30, 1); fd = fd[:fd.index('# Between the rounds of a feed')].replace('# ---- The feed of belt 1 (period 30) ----', '# ---- What a feed does to the schedule ----')
for n in ('k_pick30', 'k_cap30'): fd = drop(fd, n)
belts = ''
for k in '12':
    t = read('feed_belt.bend').replace('@kn', k + 'n').replace('@k', k)
    t = re.sub(r'@Cn\(([^,)]*), ([^,)]*), ([^,)]*)\)', r'F.Cn(\1, \2, \3, na, nb)' if k == '1' else r'F.Cn(\1, \2, na, \3, nb)', t)
    belts += t + '\n'
body = line.common() + line.line(30) + feed.common() + '\n# ---- The backlog and what is owed ----\n\n' + fill(read('hold.bend')) + '\n' + fd + '\n' + fill(read('feed_shared.bend')) + '\n' + fill(belts)
text = share(HEAD + const.facts() + body, [('F', os.path.join(MODEL, 'FourRuns.bend'))])
open(os.path.join(MODEL, 'KilnLine.bend'), 'w').write(text)
print(len(text.split('\n')), 'lines')
