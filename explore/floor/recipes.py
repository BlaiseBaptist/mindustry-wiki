#!/usr/bin/env python3
# Writes model/FloorRows.bend (the limits by kind of machine) and a file for every recipe with one
# kind of machine: model/FloorGraphite.bend and so on.
# rows: from explore/floor/least.py (side 1 powered, side 2 with and without power, side 3 powered).
import os
R=[ # name in GenRecipes, words, goal, count, ticks, whole, group, items from outside
 ('silicon','silicon in smelters',2,1,40,536870912,'two',[0,1]),
 ('graphite','graphite in presses',0,1,90,1073741824,'press',[1]),
 ('metaglass','metaglass in kilns',1,1,30,536870912,'two',[0,2]),
 ('pyratite','pyratite in mixers',3,1,80,1073741824,'mixer',[0,1,2]),
 ('blast_compound','blast compound in mixers',1,1,80,1073741824,'two',[0,2]),
 ('sand','sand in pulverizers',0,1,40,536870912,'one',[1]),
 ('phase_fabric','phase fabric in weavers',2,1,120,1073741824,'two',[0,1]),
 ('surge_alloy','surge alloy in smelters',4,1,75,536870912,'surge',[0,1,2,3]),
 ('crucible_silicon','silicon in crucibles, without heat',2,8,90,1073741824,'crucible',[0,1,3])]
# side - 1, power, ports, the scans' limits
G={'one':(0,True,2,[3,4,6,7,8,10,12]),'press':(1,False,2,[6,10,16,20,24,30,36]),'two':(1,True,3,[8,12,16,20,26,30,36]),'mixer':(1,True,4,[8,12,16,20,26,30,36]),
   'surge':(2,True,5,[15,24,33,42,54]),'crucible':(2,True,4,[12,24,33,42,54])}
W={'one':'1x1 with power, one item from outside','press':'2x2 without power, one item from outside','two':'2x2 with power, two items from outside','mixer':'2x2 with power, three items from outside','surge':'3x3 with power, four items from outside','crucible':'3x3 with power, three items from outside'}
F={'silicon':'Silicon','graphite':'Graphite','metaglass':'Metaglass','pyratite':'Pyratite','blast_compound':'Blast','sand':'Sand','phase_fabric':'Phase','surge_alloy':'Surge','crucible_silicon':'Crucible'}
here=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','model')
lim=lambda u,p,rows,m: max(rows[min(m,len(rows))-1], -(-(m*(1+4*(u+1)**2)+4*p)//4))
b=lambda x:'True{}' if x else 'False{}'
o=['''import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorRoom.bend as R
import ./FloorSlope.bend as Sl
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# HOW MANY TILES A PRINT NEEDS, by the kind of machine. Written by
# explore/floor/recipes.py. NAME_limit(m): for a copy that must do the work of m
# machines; the recipes' own files prove that. Up to the last of the rows it comes
# from a scan of all boxes, then from FloorSlope.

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

# ---- A scan, row by row ----

def row_add(+a: Nat, +r: +List<Nat>, +j: T.Job, +i: Nat, c: T.Clean(j, i, a), s: Yes(Ta.scanned(r, j, 1n+i))) -> Yes(Ta.scanned(a <> r, j, i)):
  R.and_i(T.shut_all(a, a, j, i, a), Ta.scanned(r, j, 1n+i), c, s)

# The same for the widths of one row: too much for the kernel in one piece.
def width_add(+p: Nat, +j: T.Job, +i: Nat, +a: Nat, c: Yes(T.shut_row(a, 1n+p, j, i, a)), s: Yes(T.shut_all(p, a, j, i, a))) -> Yes(T.shut_all(1n+p, a, j, i, a)):
  R.and_i(T.shut_row(a, 1n+p, j, i, a), T.shut_all(p, a, j, i, a), c, s)

def no_row(+j: T.Job, +i: Nat) -> Yes(Ta.scanned(Nil{}, j, i)):
  {==}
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
open(os.path.join(here,'FloorRows.bend'),'w').write(o[0])
for g,(u,p,po,rows) in G.items():
    N=g[0].upper()+g[1:]; job=f'T.Job{{{u}n, {b(p)}, {po}n, False{{}}}}'
    def tail(m): return "["+", ".join(str(x)+"n" for x in rows[m-1:])+"]"
    joins=''
    for m in range(len(rows),0,-1):
        rest=f'{g}_from_{m+1}()' if m<len(rows) else f'Rows.no_row({job}, {m+1}n)'
        joins+=f'def {g}_from_{m}() -> Yes(Ta.scanned({tail(m)}, {job}, {m}n)):\n  Rows.row_add({rows[m-1]}n, {tail(m+1)}, {job}, {m}n, {g}_{m}(), {rest})\n\n'
    def one(m):
        a=rows[m-1]
        if m<7 or g=='press': return f'def {g}_{m}() -> T.Clean({job}, {m}n, {a}n):\n  {{==}}\n\n'
        out=''.join(f'def {g}_{m}_{w}() -> Yes(T.shut_row({a}n, {w}n, {job}, {m}n, {a}n)):\n  {{==}}\n\n' for w in range(a+1))
        pr=f'{g}_{m}_0()'
        for w in range(a): pr=f'Rows.width_add({w}n, {job}, {m}n, {a}n, {g}_{m}_{w+1}(), {pr})'
        return out+f'def {g}_{m}() -> T.Clean({job}, {m}n, {a}n):\n  {pr}\n\n'
    singles=''.join(one(m) for m in range(1,len(rows)+1))
    o=[f'''import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines {W[g]}.
# Written by explore/floor/recipes.py; {g}_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {{b == True{{}} : Bool}}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def {g}_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([{', '.join(str(x)+'n' for x in rows)}], {u}n, {b(p)}, m)

{singles}{joins}def {g}_table() -> {{[{', '.join(f'{g}_limit({m}n)' for m in range(1,13))}] == [{', '.join(str(lim(u,p,rows,m))+'n' for m in range(1,13))}] : +List<Nat>}}:
  {{==}}

def {g}_least(m: Nat) -> Le({g}_limit(1n), {g}_limit(1n+m)):
  Rows.rises(m, [{', '.join(str(x)+'n' for x in rows)}], {u}n, {b(p)}, {{==}})
''']
    open(os.path.join(here,f'FloorSide{N}.bend'),'w').write(''.join(o))
for n,w,goal,c,t,wh,g,its in R:
    u,p,po,rows=G[g]; assert po==1+len(its); N=g[0].upper()+g[1:]
    o=[f'''import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSide{N}.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR {w.upper()}, with nothing left open. Written by
# explore/floor/recipes.py. {n}_size: a copy that must do the work of m machines
# covers at least Rows.{g}_limit(m) tiles, whatever it is built of, large power
# nodes included. {n}_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {{b == True{{}} : Bool}}

# {W[g]}.
def {n}_kind() -> FF.Orb:
  FF.Orb{{{goal}n, {c}n, {t}n, {wh}}}

def {n}_single() -> Yes(X.single(Re.{n}(), {n}_kind())):
  {{==}}

def {n}_even() -> Yes(O.even({n}_kind())):
  {{==}}

def {n}_clock() -> Yes(FF.clock({n}_kind())):
  {{==}}

law {n}_size:
  Best.Size(Re.{n}(), Ta.speed({n}_kind()), m => Rows.{g}_limit(m))

def {n}_size():
  Ta.size_ports(Re.{n}(), {n}_kind(), [{', '.join(str(x)+'n' for x in rows)}], [{', '.join(str(x)+'n' for x in its)}], {{==}}, {po}n, {{==}}, {u}n, {b(p)}, {n}_single(), {{==}}, {n}_even(), {n}_clock(), {{==}}, {{==}}, Rows.{g}_from_1())

law {n}_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{{Re.{n}(), w, bs}}, F.lowest(~(m => Rows.{g}_limit(m)), Best.makers_for(w, Ta.speed({n}_kind()))))

def {n}_floor(w, bs, want):
  Best.floor(~(m => Rows.{g}_limit(m)), ~(m => Rows.{g}_least(m)), Ta.speed({n}_kind()), {{==}}, L.Request{{Re.{n}(), w, bs}}, want, {n}_size())
''']
    open(os.path.join(here,f'Floor{F[n]}.bend'),'w').write(''.join(o))
