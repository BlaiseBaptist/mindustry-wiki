#!/usr/bin/env python3
# Writes model/FloorRecipes.bend: the size limit of every recipe with one kind of machine.
# rows: from explore/floor/least.py (side 1 powered, side 2 with and without power, side 3 powered).
import os
R=[ # name in GenRecipes, words, goal, count, ticks, whole, group
 ('silicon','silicon in smelters',2,1,40,536870912,'two'),
 ('graphite','graphite in presses',0,1,90,1073741824,'press'),
 ('metaglass','metaglass in kilns',1,1,30,536870912,'two'),
 ('pyratite','pyratite in mixers',3,1,80,1073741824,'two'),
 ('blast_compound','blast compound in mixers',1,1,80,1073741824,'two'),
 ('sand','sand in pulverizers',0,1,40,536870912,'one'),
 ('phase_fabric','phase fabric in weavers',2,1,120,1073741824,'two'),
 ('surge_alloy','surge alloy in smelters',4,1,75,536870912,'three'),
 ('crucible_silicon','silicon in crucibles, without heat',2,8,90,1073741824,'three')]
G={'one':(0,True,[3,4,6,7,8]),'press':(1,False,[6,10,16,20,24]),'two':(1,True,[6,10,16,20,26]),'three':(2,True,[12,21,33,42])}
W={'one':'1x1 with power','press':'2x2 without power','two':'2x2 with power','three':'3x3 with power'}
b=lambda x:'True{}' if x else 'False{}'
o=['''import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorSlope.bend as Sl
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T
import ./FloorRoom.bend as R
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# HOW MANY TILES A PRINT NEEDS, recipe by recipe, with nothing left open. Written
# by explore/floor/recipes.py. NAME_size: a copy that must do the work of m
# machines covers at least Ta.limit(rows, side - 1, power, m) tiles, whatever it is
# built of, large power nodes included. NAME_floor: what no answer to a request
# can beat, over all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The limits rise from the first on ----

def quarters_rise(+m: Nat, +s: Nat, +e: Nat) -> Le(Sl.quarters(2n, s, e), Sl.quarters(2n+m, s, e)):
  +c = {1n+Nat.mul(4n, Nat.mul(s, s)) : Nat}
  A.add_le_add_r(Nat.mul(2n, c), Nat.mul(2n+m, c), Nat.mul(4n, e), A.mul_le_mul_r(2n, 2n+m, c, A.zero_le(m)))

def rises(m: Nat, +rows: +List<Nat>, +u: Nat, +power: Bool, +c: Le(Ta.limit(rows, u, power, 1n), F.ceil(Sl.quarters(2n, 1n+u, R.bit(power)), 3n))) -> Le(Ta.limit(rows, u, power, 1n), Ta.limit(rows, u, power, 1n+m)):
  match m:
    case 0n:
      A.le_refl(Ta.limit(rows, u, power, 1n))
    case 1n++p:
      +x = {Sl.quarters(2n, 1n+u, R.bit(power)) : Nat}
      +y = {Sl.quarters(2n+p, 1n+u, R.bit(power)) : Nat}
      A.le_trans(Ta.limit(rows, u, power, 1n), F.ceil(x, 3n), Ta.limit(rows, u, power, 2n+p), c,
        A.le_trans(F.ceil(x, 3n), F.ceil(y, 3n), Ta.limit(rows, u, power, 2n+p),
          F.ceil_least(x, 3n, F.ceil(y, 3n), A.le_trans(x, y, Nat.mul(F.ceil(y, 3n), 4n), quarters_rise(p, 1n+u, R.bit(power)), F.ceil_enough(y, 3n))),
          right_max(Ta.row(rows, 2n+p), F.ceil(y, 3n))))

# ---- The scans, one for each kind of machine ----
''']
o[0]=o[0].replace("def rises(","""def right_max(a: Nat, b: Nat) -> Le(b, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      right_max(p, q)

def rises(""")
for g,(u,p,rows) in G.items():
    o.append(f'''
# {W[g]}.
def {g}_rows() -> +List<Nat>:
  [{', '.join(str(x)+'n' for x in rows)}]

def {g}_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit({g}_rows(), {u}n, {b(p)}, m)

def {g}_scan() -> Yes(Ta.scanned({g}_rows(), T.Job{{{u}n, {b(p)}, 0n, False{{}}}}, 1n)):
  {{==}}

def {g}_least(m: Nat) -> Le({g}_limit(1n), {g}_limit(1n+m)):
  rises(m, {g}_rows(), {u}n, {b(p)}, {{==}})
''')
o.append('\n# ---- The recipes ----\n')
for n,w,goal,c,t,wh,g in R:
    u,p,rows=G[g]
    o.append(f'''
# {w[0].upper()+w[1:]}: {W[g]}.
def {n}_kind() -> FF.Orb:
  FF.Orb{{{goal}n, {c}n, {t}n, {wh}}}

law {n}_size:
  Best.Size(Re.{n}(), Ta.speed({n}_kind()), m => {g}_limit(m))

def {n}_size():
  Ta.size(Re.{n}(), {n}_kind(), {g}_rows(), {u}n, {b(p)}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {g}_scan())

law {n}_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{{Re.{n}(), w, bs}}, F.lowest(~(m => {g}_limit(m)), Best.makers_for(w, Ta.speed({n}_kind()))))

def {n}_floor(w, bs, want):
  Best.floor(~(m => {g}_limit(m)), ~(m => {g}_least(m)), Ta.speed({n}_kind()), {{==}}, L.Request{{Re.{n}(), w, bs}}, want, {n}_size())
''')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','model','FloorRecipes.bend'),'w').write(''.join(o))
