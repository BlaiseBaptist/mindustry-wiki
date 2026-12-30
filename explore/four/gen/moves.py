import re
src=open('model/Blocks.bend').read()
ps=re.search(r'type Part is Data:\n((?:  .*\n)+)',src).group(1)
cs=re.search(r'type Cell is Data:\n((?:  .*\n)+)',src)
def args(s):
    d=0;n=1 if s else 0
    for ch in s:
        if ch in '<(':d+=1
        if ch in '>)':d-=1
        if ch==',' and d==0:n+=1
    return n
P=[(a,args(b)) for a,b in re.findall(r'^  (\w+)\{(.*)\}',ps,re.M)]
def pat(p,pl='+'): return f"B.{p[0]}{{{', '.join(f'{pl}y{i}' for i in range(p[1]))}}}"
S='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FourBoard.bend as F
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Li
import ./Timing.bend as T

# Where the items of the 24-tile print go: ore from an end into one of the four
# smelters, silicon from a smelter onto its half's belt, ore over a link to its
# end; and what it means that nobody takes one. For every luck and timing.

# ---- A fact about every door of a block ----

def every(~Good: Mo.Door -> Bool, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{e, r}:
      Good(e) && every(~Good, r)

def every_in(~Good: Mo.Door -> Bool, es: +List<Mo.Door>, +d: Mo.Door, i: Mo.In(d, es), +h: M.Yes(every(~Good, es))) -> M.Yes(Good(d)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(Good(d)), i)
    case Con{+e, +r}:
      match i:
        case Inl{q}:
          %q : M.Yes(Good(_))
          M.left(Good(e), every(~Good, r), h)
        case Inr{j}:
          every_in(~Good, r, d, j, M.right(Good(e), every(~Good, r), h))

def around(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+w, r}:
      every(~Good, Mo.beyond(ps, B.plain(i), item, w)) && around(~Good, ps, i, item, r)

def around_near(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws), +h: M.Yes(around(~Good, ps, i, item, ws))) ->
    M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))), n)
    case Con{+w, +r}:
      match n:
        case Inl{q}:
          %q : M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, _)))
          M.left(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h)
        case Inr{j}:
          around_near(~Good, ps, i, item, r, y, j, M.right(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h))

def out_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, F.near(l, i, ws))) -> Mo.Near(y, ws):
  Lu.from_order(y, B.row_at(B.orders_of(l), i), ws, n)

def in_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws)) -> Mo.Near(y, F.near(l, i, ws)):
  Lu.in_order(y, B.row_at(B.orders_of(l), i), ws, n)

# ---- A block that takes nothing: the end of a link, for any other source ----

def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def no_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def and_right(a: Bool, +b: Bool, h: {a && b == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd({b == True{} : Bool}, A.false_true(h))

def span_shut(+u: Bool, +k: Bool, +c: B.Cell, +n: M.Yes(Bool.not(k)), h: {B.taken(B.guard(u && (k || False{}), c)) == True{} : Bool}) -> Empty:
  +a = {and_right(u, k || False{}, yes_room(u && (k || False{}), c, h)) : {k || False{} == True{} : Bool}}
  shut_link(k, n, a)

def shut_link(k: Bool, +n: M.Yes(Bool.not(k)), h: {k || False{} == True{} : Bool}) -> Empty:
  match k:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(h)

def closed(to: Maybe<&2, B.Way>, f: B.From) -> Bool:
  match to:
    case None{}:
      Bool.not(B.link_of(f))
    case Some{w}:
      False{}

def span_door(to: Maybe<&2, B.Way>, +ph: Bool, +pw: Bool, +op: B.Sides, +nr: +List<B.Way>, c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +ok: M.Yes(closed(to, f)), h: {B.taken(B.take(Some{B.Span{ph, pw, to, op, nr}}, c, dir, f, item, False{})) == True{} : Bool}) -> Empty:
  match to c:
    case None{} Some{B.Stock{+a, +b, +s, +tk, +tn, +bf, +ct, +hd}}:
      span_shut(Nat.is_lt(Nat.add(a, Nat.add(b, s)), 10n), B.link_of(f), B.stock_add(item, a, b, s, tk, tn, bf, ct, hd), ok, h)
@@CELLS@@
    case Some{w} c:
      A.false_true(ok)

# ---- Ore into a smelter ----

def small(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case o:
      False{}

def first_four(to: Maybe<&2, Nat>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{k}:
      small(k)

def ore_part(p: B.Part, +to: Maybe<&2, Nat>, +f: B.From) -> Bool:
  match p:
    case B.Oven{a, b, c, d}:
      first_four(to)
    case B.Span{a, b, c, d, e}:
      closed(c, f)
    case o:
      False{}

def ore_ok(e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, None{}}:
      False{}
    case Mo.Door{to, dir, f, Some{p}}:
      ore_part(p, to, f)

def ore(o: En.Ore, +p: F.Pot) -> Nat:
  match o:
    case En.Coal{}:
      F.p_coal(p)
    case En.Sand{}:
      F.p_sand(p)

def more(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{}:
      F.Pot{1n+F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}
    case En.Sand{}:
      F.Pot{F.p_coal(p), 1n+F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

# v: one more ore in one of the smelters, which had room.
def OreIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &w:F.Who -> &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+ore(o, F.pot(w, z)), 10n) &
    {v == F.work_at(b, F.set_pot(w, more(o, F.pot(w, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def oven_in(o: En.Ore, w: F.Who, +t2: U32, +t3: U32, +nr: +List<B.Way>, +on: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  +h: {Mo.takes(F.cells(b, z), En.item(o), Mo.Door{Some{F.who_at(w)}, dir, f, Some{B.Oven{on, t2, t3, nr}}}) == True{} : Bool}) ->
    OreIn(o, b, z, todo, Mo.land(Mo.Door{Some{F.who_at(w)}, dir, f, Some{B.Oven{on, t2, t3, nr}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o w:
@@OVENS@@

def ore_door(o: En.Ore, d: Mo.Door, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +ok: M.Yes(ore_ok(d)),
  +h: {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool}) -> OreIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match d:
@@DOORS@@

def ores(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +ok: M.Yes(ore_ok(d)),
  +tk: {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool}, end: {v == Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) -> OreIn(o, b, z, todo, v):
  (+g1, y) = x
  (+g2, +e) = y
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), ds)), end) : OreIn(o, b, z, todo, _)
  %Equal.sym(+List<B.Cell>, ds, F.cells(b, F.with_flips(g1, g2, z)), e) : OreIn(o, b, z, todo, Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), _)))
  ore_door(o, d, b, z, todo, k, g1, g2, ok, tk)

def ends_ok(o: En.Ore, +t: M.Timing, +l: B.Luck) -> M.Yes(around(~ore_ok, F.parts(t, l), F.end_at(o), En.item(o), F.end_base(o))):
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

law ore_lands:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, F.near(l, F.end_at(o), F.end_base(o)))
  for x: Mo.Landing(F.parts(t, l), k, En.item(o), Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), y), F.work_at(b, z, todo), v)
  OreIn(o, b, z, todo, v)

def ore_lands(o, t, l, b, z, todo, k, y, v, n, x):
  (+ds, x1) = x
  (+d, x2) = x1
  (fl, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  ores(o, t, l, b, z, todo, k, v, ds, d,
    every_in(~ore_ok, Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), y), d, i,
      around_near(~ore_ok, F.parts(t, l), F.end_at(o), En.item(o), F.end_base(o), y, out_ways(l, F.end_at(o), F.end_base(o), y, n), ends_ok(o, t, l))),
    tk, end, F.turned(t, l, b, z, ds, fl))

# ---- Nobody takes the ore ----

def or_no_l(a: Bool, -b: Bool, h: {a || b == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))
    case False{}:
      {==}

def or_no_r(a: Bool, +b: Bool, h: {a || b == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))
    case False{}:
      h

def no_in(es: +List<Mo.Door>, +cells: +List<B.Cell>, +item: M.Item, n: Nat, +h: {Mo.any(es, cells, item) == False{} : Bool}) -> {Mo.any(List.drop(&2, Mo.Door, es, n), cells, item) == False{} : Bool}:
  match es n:
    case es 0n:
      h
    case Nil{} 1n+k:
      h
    case Con{+e, +r} 1n+k:
      no_in(r, cells, item, k, or_no_r(Mo.takes(cells, item, e), Mo.any(r, cells, item), h))

def not_way(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +i: Nat, +item: M.Item, +to: Nat, +dir: Game.Rot, +h: {Mo.would(F.parts(t, l), F.cells(b, z), B.plain(i), item, B.Way{to, dir}) == False{} : Bool}) ->
    {Mo.any(Mo.beyond(F.parts(t, l), B.plain(i), item, B.Way{to, dir}), F.cells(b, z), item) == False{} : Bool}:
  %Mo.accepts_is(3n, List.get(&2, B.Part, F.parts(t, l), to), List.get(&2, B.Cell, F.cells(b, z), to), F.parts(t, l), F.cells(b, z), Some{to}, dir, B.plain(i), item,
      F.valves(t, l, b, z), Mo.sound_get(F.parts(t, l), F.cells(b, z), to, F.valves(t, l, b, z)), {==}) : {_ == False{} : Bool}
  h

def ten(+n: Nat, +h: {Nat.is_lt(n, 10n) == False{} : Bool}) -> T.Le(10n, n):
  A.le_of_lt_false(n, 10n, h)

# The gate reaches all four smelters.
def way_up(o: En.Ore) -> B.Way:
  match o:
    case En.Coal{}:
      B.Way{6n, Game.North{}}
    case En.Sand{}:
      B.Way{7n, Game.North{}}

def full_at(o: En.Ore, w: F.Who, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z,
  +h: {Mo.any(Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), way_up(o)), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, ore(o, F.pot(w, z))):
  match o w:
@@FULL@@

law ore_full:
  for o: En.Ore
  for +w: F.Who
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +no: Mo.Nobody(F.near(l, F.end_at(o), F.end_base(o)), F.parts(t, l), F.cells(b, z), B.plain(F.end_at(o)), En.item(o))
  T.Le(10n, ore(o, F.pot(w, z)))

def ore_full(o, w, t, l, b, z, no):
  match o:
    case En.Coal{}:
      full_at(En.Coal{}, w, t, l, b, z, not_way(t, l, b, z, 4n, M.Coal{}, 6n, Game.North{},
        Lu.not_one(B.Way{6n, Game.North{}}, F.near(l, 4n, F.base_p()), F.parts(t, l), F.cells(b, z), B.plain(4n), M.Coal{}, in_ways(l, 4n, F.base_p(), B.Way{6n, Game.North{}}, Inr{Inr{Inl{{==}}}}), no)))
    case En.Sand{}:
      full_at(En.Sand{}, w, t, l, b, z, not_way(t, l, b, z, 5n, M.Sand{}, 7n, Game.North{},
        Lu.not_one(B.Way{7n, Game.North{}}, F.near(l, 5n, F.base_q()), F.parts(t, l), F.cells(b, z), B.plain(5n), M.Sand{}, in_ways(l, 5n, F.base_q(), B.Way{7n, Game.North{}}, Inr{Inr{Inl{{==}}}}), no)))
'''
C=[(a,args(b)) for a,b in re.findall(r'^  (\w+)\{(.*)\}',cs.group(1),re.M)]
S=S.replace('@@CELLS@@','\n'.join(['    case None{} None{}:\n      A.false_true(h)']+[f"    case None{{}} Some{{{pat(c,'')}}}:\n      A.false_true(h)" for c in C if c[0]!='Stock']))
who=['A','C','D','E']; pf={'A':'a','C':'c','D':'d','E':'e'}
ov=''
for o,fld in (('Coal','p_coal'),('Sand','p_sand')):
    for w in who:
        x=f'F.{fld}(F.z_{pf[w]}(z))'
        ov+=f'''    case En.{o}{{}} F.{w}{{}}:
      +e = {{yes_room(Nat.is_lt({x}, 10n), F.smelt(more(En.{o}{{}}, F.z_{pf[w]}(z))), h) : {{Nat.is_lt({x}, 10n) == True{{}} : Bool}}}}
      (F.{w}{{}}, (g1, (g2, (A.succ_le_of_lt({x}, 10n, e),
        (%Equal.sym(Bool, Nat.is_lt({x}, 10n), True{{}}, e) : {{B.stored(B.guard(_, F.smelt(more(En.{o}{{}}, F.z_{pf[w]}(z)))), False{{}}, Some{{F.who_at(F.{w}{{}})}}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.{w}{{}}, more(En.{o}{{}}, F.pot(F.{w}{{}}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}}
         {{==}})))))
'''
S=S.replace('@@OVENS@@\n',ov)
dd='    case Mo.Door{+to, +dir, +f, None{}}:\n      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, None{}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))\n'
for p in P:
    if p[0]=='Oven':
        for i,w in enumerate(who):
            dd+=f'    case Mo.Door{{Some{{{i}n}}, +dir, +f, Some{{{pat(p)}}}}}:\n      oven_in(o, F.{w}{{}}, y1, y2, y3, y0, dir, f, b, z, todo, k, g1, g2, h)\n'
        for to,pt in (('Some{4n+j}','Some{4n+(+j)}'),('None{}','None{}')):
            dd+=f'    case Mo.Door{{{pt}, +dir, +f, Some{{{pat(p)}}}}}:\n      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{{{to}, dir, f, Some{{{pat(p,"")}}}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))\n'
    else:
        pr='A.false_true(ok)'
        if p[0]=='Span': pr='span_door(y2, y0, y1, y3, y4, B.cell_at(F.cells(b, z), to), dir, f, En.item(o), ok, h)'
        dd+=f'    case Mo.Door{{+to, +dir, +f, Some{{{pat(p)}}}}}:\n      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{{to, dir, f, Some{{{pat(p,"")}}}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), {pr})\n'
S=S.replace('@@DOORS@@\n',dd)
order={'Coal':['C','D','q','E','A'],'Sand':['E','D','A','C','p']}
fu=''
for o,fld in (('Coal','p_coal'),('Sand','p_sand')):
    base=f'Mo.beyond(F.parts(t, l), B.plain({4 if o=="Coal" else 5}n), M.{o}{{}}, way_up(En.{o}{{}}))'
    for w in who:
        n=order[o].index(w); x=f'F.{fld}(F.z_{pf[w]}(z))'; cell=f'F.smelt(more(En.{o}{{}}, F.z_{pf[w]}(z)))'
        fu+=f'''    case En.{o}{{}} F.{w}{{}}:
      ten({x}, no_room(Nat.is_lt({x}, 10n), {cell},
        or_no_l(B.taken(B.guard(Nat.is_lt({x}, 10n), {cell})), Mo.any(List.drop(&2, Mo.Door, {base}, {n+1}n), F.cells(b, z), M.{o}{{}}),
          no_in({base}, F.cells(b, z), M.{o}{{}}, {n}n, h))))
'''
S=S.replace('@@FULL@@\n',fu)
# move shut_link before span_shut
a=S.index('def span_shut('); c=S.index('def shut_link('); e=S.index('def closed(')
S=S[:a]+S[c:e]+S[a:c]+S[e:]
open('model/FourMoves.bend','w').write(S)
