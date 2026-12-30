#!/usr/bin/env python3
"""Writes model/KilnAny.bend: the 4x2 with one kiln keeps up for every arrival pattern that keeps the guarantee.
end.py and claim.bend follow those of OneAny.bend."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); MODEL = os.path.join(ROOT, 'model')
from linarith import lin
from share import share
from end import text as END
HEAD = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./KilnClock.bend as K
import ./KilnLine.bend as N
import ./KilnRuns.bend as Q
import ./KilnTick.bend as T1
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The best print for one kiln, the 4x2 of 8 tiles and cost 131, keeps up at every
# rate up to the kiln's 2 metaglass a second, whatever pattern lead and sand come
# in, for every luck, and delivers under both timings (AnyUp of GenUp for the
# recipe metaglass). It never falls more than 4 items behind. Written by
# explore/metaglass/gen/gen_any.py after OneAny.bend.

'''
def fill(t):
    "the innermost @lin{{goal ||| hyp :: proof ||| atom := term}} first"
    def one(m):
        parts = [p.strip() for p in m.group(1).split('|||')]; hy = []; at = {}
        for p in parts[1:]:
            if '::' in p: c, e = p.split('::', 1); hy.append((c.strip(), e.strip()))
            else: k, v = p.split(':=', 1); at[k.strip()] = v.strip()
        return lin(parts[0], hy, at).replace('}', '}\0')
    while '@lin{{' in t: t = re.sub(r'@lin\{\{((?:(?!@lin\{\{).)*?)\}\}(?!\})', one, t, count=1, flags=re.S)
    return t.replace('\0', '')
text = share(HEAD + fill(END), [(a, os.path.join(MODEL, f + '.bend')) for a, f in (('Q', 'KilnRuns'), ('T1', 'KilnTick'), ('K', 'KilnClock'), ('N', 'KilnLine'), ('F', 'FourRuns'))])
open(os.path.join(MODEL, 'KilnAny.bend'), 'w').write(text)
print(len(text.split('\n')), 'lines')
