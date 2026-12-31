#!/usr/bin/env python3
"""Writes model/ChainBeat.bend: GenAutoClock of claude/bend2-genauto f686e02e with the few definitions it takes from GenAutoCert and
GenAutoSpot, so that their many imports aren't needed. python3 explore/chains2/clock.py CLOCK CERT SPOT (those three files)."""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
clk, cert, spot = (open(p).read() for p in sys.argv[1:4])
def take(t, n): return re.search(rf'^(?:# [^\n]*\n)*def {n}\(.*?(?=\n\n|\Z)', t, re.M | re.S).group(0) + '\n\n'
defs = ''.join(take(cert, n) for n in ('pace', 'after', 'left', 'quiet', 'unripe', 'beat_ok', 'clock_ok')) + ''.join(take(spot, n) for n in ('gain', 'full', 'Between', 'Timed', 'moved'))
body = clk[clk.index('# The clock of a craft'):]
i = body.index('# ----'); body = body[:i] + '# Written by explore/chains2/clock.py from GenAutoClock.bend, GenAutoCert.bend and GenAutoSpot.bend of\n# claude/bend2-genauto f686e02e (session recipe).\n\n' + defs + body[i:]
body = re.sub(r'(?<![\w.])(C|Sp)\.(?=[a-zA-Z])', '', body).replace('GenAutoCert.clock_ok', 'clock_ok')
head = 'import Base\nimport ./Arith.bend as A\nimport ./GenAutoRound.bend as Ro\nimport ./GenBlocks.bend as G\nimport ./GenLaw.bend as L\nimport ./Machine.bend as M\nimport ./Timing.bend as T\n\n'
open(ROOT + '/model/ChainBeat.bend', 'w').write(head + body.rstrip() + '\n')
