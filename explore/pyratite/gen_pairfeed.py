# Writes src_bend/PyraPairFeed.bend and src_bend/PyraPairTick.bend: what a feed brings to its belt in a tick of
# the 4x3 with two mixers, and the order of the updates after it. Takes over the text of gen_feed.py and gen_tick.py.
import re
from pairlib import *
src = open('explore/pyratite/gen_feed.py').read()
i = src.index("ENV = '+tm"); j = src.index("s = s.replace(\"# ---- The feed of block 5 ----\"")
body_ = src[i:j]
body_ = re.sub(r"ENV = .*\nENVA = .*\n", "ENV = dec(PENV) + ', ' + dec(MX); ENVA = arg(PENV) + ', ' + arg(MX)\n", body_, count=1)
body_ = body_.replace("(('L',5,0,'East',7),('S',1,1,'East',8),('C',6,2,'South',9))", "(('L',6,0,'South',10),('S',7,1,'South',11),('C',8,2,'East',12))")
body_ = body_.replace("'SOLC'", "'LSCO'").replace('"SOLC"', '"LSCO"').replace('On.work(On.Mx{{a, s, c, p, tn}}, ', "Pa.work({M2X}, ").replace('Se.parts(tm, late, codes)', 'Pa.parts(tm, late, ca, cb)')
PENV = ENV
ns = {'dec': dec, 'arg': arg, 'PENV': PENV, 'MX': MX, 'M2X': mx('0') + ', ' + mx('1'), 's': ''}
exec(body_, ns)
s = ns['s']
GEN = 'Fr woke open Went push_count and_true sub_none level_one more went_on level_of count_of belt_of went wakes more_belt no_room room_more'.split()
for n in GEN: s = re.sub(r'(?<![\w.])' + n + r'(?=[({])', 'Fe.' + n, s)
s = re.sub(r': Fr\b', ': Fe.Fr', s).replace('&2, Fr, r', '&2, Fe.Fr, r')
IMPF = IMP.replace('import ./PyraLine', 'import ./PyraFeed.bend as Fe\nimport ./PyraLine') + '''import ./PyraTable.bend as Ta
import ./Rate.bend as R
'''
head = IMPF + '''
# What the outside brings to the 4x3 with two mixers (PyraPair.bend) at the start of a
# tick. The laws that hold for any belt are in PyraFeed.bend.
# Written by explore/pyratite/gen_pairfeed.py.

'''
open('explore/pyratite/src_bend/PyraPairFeed.bend', 'w').write(head + s)

# ---- PyraPairTick ----
src = open('explore/pyratite/gen_tick.py').read()
BE = [('L', 6, 0, 'South', 10, 'I', 'q', 'C1', 'On.quick()', 'a'), ('S', 7, 1, 'South', 11, 'I', 'q', 'C1', 'On.quick()', 's'), ('C', 8, 2, 'East', 12, 'I', 'qc', 'C2', 'On.quick()', 'c')]
a = src.index('# ---- Each feed ----'); b = src.index('# ---- The order ----')
t = src[a:b].replace("'SOLC'", "'LSCO'").replace('"SOLC"', '"LSCO"').replace('On.work(On.Mx{{a, s, c, p, tn}}, ', "Pa.work({M2X}, ").replace('Se.parts(tm, late, codes)', 'Pa.parts(tm, late, ca, cb)').replace('Fe.End_', 'Pf.End_').replace('Fe.rounds_', 'Pf.rounds_')
def feed(i, it, rot, back, c): return f'G.Feed{{Some{{{i}n}}, Game.{rot}{{}}, {back}n, {it}n, R.Rate{{M.ones({c}), 0n}}}}'
ns = {'BE': BE, 'feed': feed, 'M2X': mx('0') + ', ' + mx('1'), 's': '', 'ENV': dec(PENV) + ', ' + dec(MX), 'ENVA': arg(PENV) + ', ' + arg(MX)}
exec(t, ns)
s = f'''def feeds(+c0: Bool, +c1: Bool, +c2: Bool) -> +List<G.Feed>:
  [{', '.join(feed(b[1], b[2], b[3], b[4], f'c{b[2]}') for b in BE)}]

{ns['s']}def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{{}}, todo, s, 14n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 56n):
  @lin{{{{ r + (r + 0) + o <= 56 ||| r + s <= 14 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{{}}) }}}}

'''
V = ['vl', 'vs', 'vc', 'vo']; HS = ['ha', 'hb', 'hl', 'hs', 'hc', 'ho']
KS = [(0, '1n', 'ua'), (1, '1n', 'ub'), (6, 'vl', 'ul'), (7, 'vs', 'us'), (8, 'vc', 'uc'), (9, 'vo', 'uo')]
for X, i, *_ in BE:
    x = X.lower(); addn = lambda v: f'Nat.add({v}, M.ones(woke))' if v in ('v' + x, 'u' + x) else v
    seats = ''.join(f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' if n == i else f'(Or.none_more(Tu.Of{{{n}n}}, woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' for (n, v, u), h in zip(KS, HS))
    s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in UN + V)}, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(56n, Nil{{}}, todo, {', '.join(UN + V)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(56n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(addn(u) for u in UN + V)}, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 14n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 14n)}}
  {seats}(Or.none_more(Tu.Past{{14n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))){')' * 6}

'''
open('explore/pyratite/src_bend/PyraPairTick.bend', 'w').write(IMPF + '''import ./PyraOrder.bend as Or
import ./PyraPairFeed.bend as Pf
import ./PyraPairOrder.bend as Od
import ./PyraTurns.bend as Tu

# A tick of the 4x3 with two mixers begins: each feed as a whole, and the order after it.
# Written by explore/pyratite/gen_pairfeed.py and fill.py.

''' + s)
