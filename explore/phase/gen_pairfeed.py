# Writes src_bend/WeaverPairFeed.bend and src_bend/WeaverPairTick.bend: what a feed brings to its belt in a tick of
# the 4x3 with two weavers, and the order of the updates after it. Takes over the text of gen_feed.py and gen_tick.py.
import re
from pairlib import *
src = open('explore/phase/gen_feed.py').read()
i = src.index("ENV = '+tm"); j = src.index("s = s.replace(\"# ---- The feed of block 2 ----\"")
body_ = src[i:j]
body_ = re.sub(r"ENV = .*\nENVA = .*\n", "ENV = dec(PENV) + ', ' + dec(MX); ENVA = arg(PENV) + ', ' + arg(MX)\n", body_, count=1)
body_ = body_.replace("(('L',2,0,'East',5),('S',1,1,'East',6))", "(('L',6,0,'South',9),('S',7,1,'South',10))")
body_ = body_.replace("'SOL'", "'LSO'").replace('"SOL"', '"LSO"').replace('On.work(On.Mx{{a, s, p, tn}}, ', "Pa.work({M2X}, ").replace('Se.parts(tm, late, codes)', 'Pa.parts(tm, late, ca, cb)')
def upd(t, rs):
    for a_, b_ in rs:
        assert t.count(a_) == 1, (t.count(a_), a_); t = t.replace(a_, b_)
    return t
# besides, the lead of the belt (WeaverPace.bend) doesn't grow
LEAD = 'T.Le(Pc.lead_of(belt_of({r})), Pc.lead(b))'
body_ = upd(body_, [("Went(rs, most, g, v, level, b, low, n, r))>", "M.Both(Went(rs, most, g, v, level, b, low, n, r), " + LEAD.format(r='r') + "))>"),
  ("  (+q, w) = eh\n", "  (+q, wl) = eh\n  (w, ld) = wl\n"),
  ("+kp: St.Kb(rs, Li.push(b), low, Nat.add(v, g), most),", "+kp: St.Kb(rs, Li.push(b), low, Nat.add(v, g), most), +pc: T.Le(Pc.lead(Li.push(b)), Pc.lead(b)),"),
  ("    went_on(r, rs, most, g, v, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk))))", "    (went_on(r, rs, most, g, v, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk)), (%Equal.sym(On.Bt, belt_of(more(r)), belt_of(r), more_belt(r)) : T.Le(Pc.lead_of(_), Pc.lead(b)); A.le_trans(Pc.lead_of(belt_of(r)), Pc.lead(Li.push(b)), Pc.lead(b), ld, pc)))))"),
  ("+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), ", "+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +okP: M.Yes(Pc.pages_pace(rs, speed)), "),
  ("((({{==}}, ({{==}}, ({{==}}, {{==}}))), e))))", "((({{==}}, ({{==}}, ({{==}}, {{==}}))), e), A.le_refl(Pc.lead(b)))))"),
  ("wt, e, l, tk, kp,", "wt, e, l, tk, kp, Pc.lead_push(b, low, speed, Pc.pace_of(rs, speed, okP, b, low, wt, k), tk),"),
  ("rs, speed, most, okT, g, sk,", "rs, speed, most, okT, okP, g, sk,")])
PENV = ENV
ns = {'dec': dec, 'arg': arg, 'PENV': PENV, 'MX': MX, 'M2X': mx('0') + ', ' + mx('1'), 's': ''}
exec(body_, ns)
s = ns['s']
GEN = 'Fr woke open Went push_count and_true sub_none level_one more went_on level_of count_of belt_of went wakes more_belt no_room room_more'.split()
for n in GEN: s = re.sub(r'(?<![\w.])' + n + r'(?=[({])', 'Fe.' + n, s)
s = re.sub(r': Fr\b', ': Fe.Fr', s).replace('&2, Fr, r', '&2, Fe.Fr, r')
IMPF = IMP.replace('import ./PyraLine', 'import ./WeaverFeed.bend as Fe\nimport ./PyraLine') + '''import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./WeaverPace.bend as Pc
import ./WeaverStep.bend as St
'''
head = IMPF + '''
# What the outside brings to the 4x3 with two weavers (WeaverPair.bend) at the start of a
# tick. The laws that hold for any belt are in WeaverFeed.bend.
# Written by explore/phase/gen_pairfeed.py.

'''
open('explore/phase/src_bend/WeaverPairFeed.bend', 'w').write(head + s)

# ---- WeaverPairTick ----
src = open('explore/phase/gen_tick.py').read()
BE = [('L', 6, 0, 'South', 9, 'I', 'q', 'C1', 'On.quick()', 'a'), ('S', 7, 1, 'South', 10, 'I', 'qc', 'C2', 'On.quick()', 's')]
a = src.index('# ---- Each feed ----'); b = src.index('# ---- The order ----')
t = src[a:b].replace("'SOL'", "'LSO'").replace('"SOL"', '"LSO"').replace('On.work(On.Mx{{a, s, p, tn}}, ', "Pa.work({M2X}, ").replace('Se.parts(tm, late, codes)', 'Pa.parts(tm, late, ca, cb)').replace('Fe.End_', 'Pf.End_').replace('Fe.rounds_', 'Pf.rounds_')
t = upd(t, [("b, low, n, r))>", "b, low, n, r), T.Le(Pc.lead_of(Fe.belt_of(r)), Pc.lead(b))))>"), ("Fe.Went(rs,", "M.Both(Fe.Went(rs,"),
  ("+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), ", "+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +okP: M.Yes(Pc.pages_pace(rs, speed)), "),
  ("rs, speed, most, okT, g, sk,", "rs, speed, most, okT, okP, g, sk,")])
def feed(i, it, rot, back, c): return f'G.Feed{{Some{{{i}n}}, Game.{rot}{{}}, {back}n, {it}n, R.Rate{{M.ones({c}), 0n}}}}'
ns = {'BE': BE, 'feed': feed, 'M2X': mx('0') + ', ' + mx('1'), 's': '', 'ENV': dec(PENV) + ', ' + dec(MX), 'ENVA': arg(PENV) + ', ' + arg(MX)}
exec(t, ns)
s = f'''def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [{', '.join(feed(b[1], b[2], b[3], b[4], f'c{b[2]}') for b in BE)}]

{ns['s']}def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{{}}, todo, s, 12n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 48n):
  @lin{{{{ r + (r + 0) + o <= 48 ||| r + s <= 12 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{{}}) }}}}

'''
V = ['vl', 'vs', 'vo']; HS = ['ha', 'hb', 'hl', 'hs', 'ho']
KS = [(0, '1n', 'ua'), (1, '1n', 'ub'), (6, 'vl', 'ul'), (7, 'vs', 'us'), (8, 'vo', 'uo')]
for X, i, *_ in BE:
    x = X.lower(); addn = lambda v: f'Nat.add({v}, M.ones(woke))' if v in ('v' + x, 'u' + x) else v
    seats = ''.join(f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' if n == i else f'(Or.none_more(Tu.Of{{{n}n}}, woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' for (n, v, u), h in zip(KS, HS))
    s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in UN + V)}, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(48n, Nil{{}}, todo, {', '.join(UN + V)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(48n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(addn(u) for u in UN + V)}, s2, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r5) = r3
  (hp, r6) = r5
  (hr, hf) = r6
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 12n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 12n)}}
  {seats}(Or.none_more(Tu.Past{{12n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))){')' * 5}

'''
open('explore/phase/src_bend/WeaverPairTick.bend', 'w').write(IMPF + '''import ./WeaverOrder.bend as Or
import ./WeaverPairFeed.bend as Pf
import ./WeaverPairOrder.bend as Od
import ./PyraTurns.bend as Tu

# A tick of the 4x3 with two weavers begins: each feed as a whole, and the order after it.
# Written by explore/phase/gen_pairfeed.py and fill.py.

''' + s)
