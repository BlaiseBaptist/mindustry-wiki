#!/usr/bin/env python3
"""Writes model/FiveIn.bend, the coal feed of FiveBelt.five(), from the coal feed of model/ThreeIn.bend."""
import re
s=open('model/ThreeIn.bend').read()
lane=s[s.index('def InNew('):s.index('# ---- Room on a belt ----')]
feed=s[s.index('# n items more leave less room.'):s.index('# ---- Sand: belt 9 ----')]
def names(t):
    t=re.sub(r'Th\.e_([ogv])\((d_e\(d\)|e)\)',r'Cl.d_\1(Ff.e_d(\2))',t)
    t=t.replace('Th.Lane(','Track(').replace('Th.lane_','track_')
    t=re.sub(r'Th\.(Strip|s_load|s_low|s_nap|s_due|Z)\b',r'F.\1',t)
    t=t.replace('Th.Env','Ff.Env').replace('Th.e_k','Ff.e_k').replace('Th.plan','Ff.plan').replace('Th.z_coal','F.z_k')
    return t
lane=names(lane); feed=names(feed)
i=feed.index('def with_coal('); j=feed.index('def coal_work(')
feed=feed[:i]+'def with_coal(+z: F.Z, +s: F.Strip) -> F.Z:\n  F.set_lane(F.Kay{}, s, z)\n\n'+feed[j:]
feed=feed.replace('Th.work_at(','F.work_at(Ff.e_b(d_e(d)), ').replace('Some{8n}','Some{13n}').replace('M.Coal{}, 8n','M.Coal{}, 13n').replace('woke, 8n','woke, 13n').replace('60n), 8n','60n), 13n').replace('11n','17n').replace('Game.North{}','Game.South{}').replace('belt 8','belt 13')
feed=re.sub(r'(def why_no|def no_push|def less_room)',r'\1',feed)
# the general parts are already in ThreeIn
for a,b in (('# n items more leave less room.','# ---- A feed ----'),('def no_push(','# ---- Coal: belt 13 ----')):
    i=feed.index(a); j=feed.index(b); feed=feed[:i]+feed[j:]
feed=re.sub(r'(?<![\w.])(less_room|row_room|few_room|push_room|why_no)\(',r'In.\1(',feed)
o='''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./FiveCoal.bend as Cl
import ./FiveFacts.bend as Ff
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Stock.bend as St
import ./ThreeIn.bend as In
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The coal feed of the print with five smelters at the start of a tick: coal goes
# onto belt 13, by whatever supply. As ThreeIn.bend, from which
# explore/three/gen/in5.py writes this file.

def Track(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip) -> Data:
  M.Both(Dr.Row(o, v, c, it, F.s_due(s), F.s_load(s)), M.Both(T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), j, c)), St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat})))

def track_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip, all: Track(o, v, c, j, it, s)) -> Dr.Row(o, v, c, it, F.s_due(s), F.s_load(s)):
  (x0, (x1, x2)) = all
  x0

def track_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip, all: Track(o, v, c, j, it, s)) -> T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), j, c)):
  (x0, (x1, x2)) = all
  x1

'''+lane+feed
open('model/FiveIn.bend','w').write(o.rstrip()+'\n')
