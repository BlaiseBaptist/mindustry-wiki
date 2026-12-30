#!/usr/bin/env python3
"""Writes model/KilnTick.bend: the invariant of the 4x2 with one kiln, kept by every visit of the update loop and by
every tick. loop.py and tick.py follow those of FourRuns.bend; the outlet belt, the end of a craft and the account
are the kiln's own. With an argument: only the loop, into model/KilnDraft.bend."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); MODEL = os.path.join(ROOT, 'model')
import const, loop
from share import share
draft = len(sys.argv) > 1
const.start('kt')
HEAD = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./KilnClock.bend as K
import ./KilnLine.bend as N
import ./KilnRuns.bend as Q
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# One tick of the 4x2 with one kiln (KilnRuns.mtick) keeps the invariant, whatever
# comes in at the inlets, for every neighbour order and both timings, as long as
# no inlet owes more than its guarantee says. Written by
# explore/metaglass/gen/gen_tick.py after FourRuns.bend and OneAny.bend. New for the
# kiln: the outlet belt holds two items for a moment, a craft may end a tick early
# under Float, and the demand is paid by what is sold, the same for both timings.

# ---- Numbers ----

'''
body = loop.text()
if not draft:
    import tick
    body += tick.text()
text = share(HEAD + const.facts() + body, [('Q', os.path.join(MODEL, 'KilnRuns.bend')), ('K', os.path.join(MODEL, 'KilnClock.bend')),
    ('N', os.path.join(MODEL, 'KilnLine.bend')), ('F', os.path.join(MODEL, 'FourRuns.bend'))])
out = 'KilnDraft.bend' if draft else 'KilnTick.bend'
open(os.path.join(MODEL, out), 'w').write(text)
print(out, len(text.split('\n')), 'lines')
